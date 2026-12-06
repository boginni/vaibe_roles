#!/usr/bin/env python3
import argparse
import fcntl
import json
import os
import signal
import subprocess
import sys
import threading
import time
from datetime import datetime, timezone

import gi

gi.require_version('Gtk', '3.0')
try:
    gi.require_version('AyatanaAppIndicator3', '0.1')
    from gi.repository import AyatanaAppIndicator3 as AppIndicator
except (ValueError, ImportError):
    gi.require_version('AppIndicator3', '0.1')
    from gi.repository import AppIndicator3 as AppIndicator
from gi.repository import GLib, Gtk

APP_ID = 'flutter-jobs-collector'
MAX_WAIT = 60 * 60
MIN_WAIT = 60
RETRY_AFTER_FAILURE = 15 * 60
LOG_LIMIT = 1024 * 1024


def parse_time(value):
    if not value:
        return None
    return datetime.fromisoformat(value.replace('Z', '+00:00'))


def format_time(value):
    local = value.astimezone()
    if local.date() == datetime.now().astimezone().date():
        return local.strftime('%H:%M')
    return local.strftime('%d/%m %H:%M')


class Tray:
    def __init__(self, collector, env_file, icons, state_dir):
        self.collector = collector
        self.env_file = env_file
        self.log_path = os.path.join(state_dir, 'collector.log')
        self.status = None
        self.running = False
        self.next_tick_at = 0

        self.indicator = AppIndicator.Indicator.new(
            APP_ID,
            f'{APP_ID}-waiting',
            AppIndicator.IndicatorCategory.APPLICATION_STATUS,
        )
        self.indicator.set_icon_theme_path(icons)
        self.indicator.set_title('Flutter Jobs collector')
        self.indicator.set_status(AppIndicator.IndicatorStatus.ACTIVE)

        menu = Gtk.Menu()
        self.state_item = self._item(menu, 'Starting…', None)
        self.last_item = self._item(menu, 'No check yet', None)
        menu.append(Gtk.SeparatorMenuItem())
        self.check_item = self._item(menu, 'Check now', lambda _: self.tick('--now'))
        self.pause_item = self._item(menu, 'Pause', lambda _: self.toggle_pause())
        self._item(menu, 'Open log', lambda _: self.open_log())
        menu.append(Gtk.SeparatorMenuItem())
        self._item(menu, 'Quit', lambda _: Gtk.main_quit())
        menu.show_all()
        self.indicator.set_menu(menu)

        GLib.timeout_add_seconds(30, self.on_clock)
        GLib.idle_add(self.tick)

    def _item(self, menu, label, on_activate):
        item = Gtk.MenuItem(label=label)
        if on_activate is None:
            item.set_sensitive(False)
        else:
            item.connect('activate', on_activate)
        menu.append(item)
        return item

    def on_clock(self):
        if not self.running and time.time() >= self.next_tick_at:
            self.tick()
        return True

    def toggle_pause(self):
        paused = bool(self.status and self.status['isPaused'])
        self.tick('--resume' if paused else '--pause')

    def tick(self, *args):
        if self.running:
            return False
        self.running = True
        self.check_item.set_sensitive(False)
        self.pause_item.set_sensitive(False)
        self.state_item.set_label('Checking whether a search is due…')
        threading.Thread(target=self._run, args=args).start()
        return False

    def _run(self, *args):
        env = dict(os.environ, JOB_RADAR_ENV_FILE=self.env_file)
        status = None
        last_line = ''
        try:
            process = subprocess.Popen(
                [self.collector, '--status-json', *args],
                cwd=os.path.dirname(self.collector),
                env=env,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                text=True,
            )
            with self._open_log() as log:
                for line in process.stdout:
                    if line.startswith('STATUS '):
                        status = json.loads(line[len('STATUS '):])
                        continue
                    log.write(line)
                    log.flush()
                    last_line = line.strip() or last_line
                    if ' run started ' in f' {line} ':
                        GLib.idle_add(self.show_searching)
            code = process.wait()
        except OSError as error:
            code, last_line = -1, str(error)
        GLib.idle_add(self.finish, status, code, last_line)

    def _open_log(self):
        if os.path.exists(self.log_path) and os.path.getsize(self.log_path) > LOG_LIMIT:
            os.replace(self.log_path, self.log_path + '.1')
        return open(self.log_path, 'a', encoding='utf-8')

    def show_searching(self):
        self.indicator.set_icon_full(f'{APP_ID}-searching', 'Searching')
        self.state_item.set_label('Searching job sources…')
        return False

    def finish(self, status, code, last_line):
        self.running = False
        self.check_item.set_sensitive(True)
        self.pause_item.set_sensitive(True)

        if status is None:
            self._show('error', "Collector couldn't run, see the log")
            self.last_item.set_label(last_line[:80] or f'Exit code {code}')
            self.next_tick_at = time.time() + RETRY_AFTER_FAILURE
            return False

        self.status = status
        self.pause_item.set_label('Resume' if status['isPaused'] else 'Pause')
        self.last_item.set_label(self._describe_last_run(status.get('lastRun')))
        next_check = parse_time(status.get('nextCheckAt'))
        last_error = (status.get('lastRun') or {}).get('error')

        if status['hasPendingRequest'] and next_check:
            self._show('waiting', f'Check requested: runs at {format_time(next_check)}')
        elif status['isPaused']:
            self._show('paused', 'Paused')
        elif last_error:
            self._show('error', 'Last check failed, see the log')
        elif next_check:
            self._show('waiting', f'Next check at {format_time(next_check)}')
        else:
            self._show('waiting', 'Waiting')

        wait = MAX_WAIT
        if next_check:
            seconds = (next_check - datetime.now(timezone.utc)).total_seconds() + 5
            wait = min(MAX_WAIT, max(MIN_WAIT, seconds))
        self.next_tick_at = time.time() + wait
        return False

    def _show(self, icon, text):
        self.indicator.set_icon_full(f'{APP_ID}-{icon}', text)
        self.state_item.set_label(text)

    def _describe_last_run(self, run):
        if not run:
            return 'No check yet'
        text = (
            f"Last check {format_time(parse_time(run['finishedAt']))}: "
            f"{run['foundJobs']} found, {run['newJobs']} new"
        )
        failed = len(run.get('failedSources') or [])
        if failed:
            text += f", {failed} source{'s' if failed > 1 else ''} failed"
        return text

    def open_log(self):
        if not os.path.exists(self.log_path):
            open(self.log_path, 'a').close()
        subprocess.Popen(['xdg-open', self.log_path])


def main():
    parser = argparse.ArgumentParser(description='Flutter Jobs collector tray icon')
    parser.add_argument('--collector', required=True, help='compiled collector executable')
    parser.add_argument('--env-file', required=True, help='collector settings file')
    parser.add_argument('--icons', default=os.path.join(os.path.dirname(__file__), 'icons'))
    args = parser.parse_args()

    state_home = os.environ.get('XDG_STATE_HOME') or os.path.expanduser('~/.local/state')
    state_dir = os.path.join(state_home, APP_ID)
    os.makedirs(state_dir, exist_ok=True)

    lock = open(os.path.join(state_dir, 'tray.pid'), 'a+')
    try:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        print('The collector tray is already running.', file=sys.stderr)
        return
    lock.seek(0)
    lock.truncate()
    lock.write(str(os.getpid()))
    lock.flush()

    Tray(args.collector, args.env_file, args.icons, state_dir)
    for signum in (signal.SIGINT, signal.SIGTERM):
        GLib.unix_signal_add(GLib.PRIORITY_DEFAULT, signum, Gtk.main_quit)
    Gtk.main()


if __name__ == '__main__':
    main()
