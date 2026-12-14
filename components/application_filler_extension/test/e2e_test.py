#!/usr/bin/env python3
"""Loads the extension in a headless Chrome and fills the pages in test/forms.

Needs the Firebase emulators; see README.md. Every value below is made up.
"""
import base64
import functools
import http.server
import json
import os
import subprocess
import sys
import tempfile
import threading
import time
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
PROJECT = 'demo-job-radar'
AUTH = 'localhost:9099'
FIRESTORE = 'localhost:8080'
PROFILE = {
    'fullName': 'Ana Souza Lima', 'email': 'ana@example.com', 'phone': '+5581900000000',
    'cpf': '000.000.001-91', 'birthDate': '05/02/1990', 'country': 'Brasil', 'state': 'Pernambuco',
    'city': 'Recife', 'postalCode': '50000-000', 'linkedIn': 'linkedin.com/in/ana-example', 'currentCompany': 'Acme',
    'yearsOfExperience': '7', 'salaryExpectation': 'R$ 12.000',
}
ANSWERS = {'Type of contract': 'PJ', 'Notice period': '30 days', 'Were you referred by someone': 'Não',
           'Are you currently based in LATAM?': 'Sim', 'What is your gender identity?': 'Never sent'}


def post(url, data, headers=None):
    request = urllib.request.Request(url, json.dumps(data).encode(),
                                     {'Content-Type': 'application/json', **(headers or {})})

    return json.load(urllib.request.urlopen(request))


class Browser:
    """Chrome's debugging protocol over its pipe: no extra packages needed."""

    def __init__(self, data_dir):
        to_chrome, self.writer = os.pipe()
        self.reader, from_chrome = os.pipe()
        command = ['bash', '-c', f'exec 3<&{to_chrome} 4>&{from_chrome}; exec "$@"', 'chrome',
                   os.environ.get('CHROME', 'google-chrome'), '--headless=new', '--no-first-run',
                   '--remote-debugging-pipe', '--enable-unsafe-extension-debugging',
                   f'--user-data-dir={data_dir}', '--lang=en', 'about:blank']
        self.process = subprocess.Popen(command, pass_fds=(to_chrome, from_chrome),
                                        stderr=subprocess.DEVNULL, env={**os.environ, 'LANGUAGE': 'en'})
        os.close(to_chrome)
        os.close(from_chrome)
        self.buffer = b''
        self.last_id = 0

    def call(self, method, params=None, session=None):
        self.last_id += 1
        message = {'id': self.last_id, 'method': method, 'params': params or {}}

        if session:
            message['sessionId'] = session

        os.write(self.writer, json.dumps(message).encode() + b'\0')

        while True:
            while b'\0' not in self.buffer:
                chunk = os.read(self.reader, 1 << 16)

                if not chunk:
                    raise RuntimeError('Chrome closed')

                self.buffer += chunk

            raw, self.buffer = self.buffer.split(b'\0', 1)
            answer = json.loads(raw)

            if answer.get('id') == self.last_id:
                if 'error' in answer:
                    raise RuntimeError(f'{method}: {answer["error"]}')

                return answer['result']

    def open(self, url):
        target = self.call('Target.createTarget', {'url': url})['targetId']
        session = self.call('Target.attachToTarget', {'targetId': target, 'flatten': True})['sessionId']
        page = functools.partial(self.evaluate, session)
        wait_for(lambda: page('document.readyState === "complete" && location.href !== "about:blank"'))

        return page

    def evaluate(self, session, expression):
        result = self.call('Runtime.evaluate', {'expression': expression, 'awaitPromise': True,
                                                'returnByValue': True}, session)

        if 'exceptionDetails' in result:
            raise RuntimeError(result['exceptionDetails'])

        return result['result'].get('value')


def wait_for(condition, seconds=15):
    for _ in range(seconds * 10):
        if condition():
            return

        time.sleep(0.1)

    raise AssertionError('Timed out')


def serve():
    class Handler(http.server.SimpleHTTPRequestHandler):
        def log_message(self, *_):
            pass

    server = http.server.ThreadingHTTPServer(('localhost', 0), functools.partial(Handler, directory=HERE / 'forms'))
    threading.Thread(target=server.serve_forever, daemon=True).start()

    return f'http://localhost:{server.server_port}'


def create_user():
    user = post(f'http://{AUTH}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo-key',
                {'email': f'ana{time.time_ns()}@example.com', 'password': 'secret123', 'returnSecureToken': True})
    text = lambda value: {'stringValue': value}
    fields = {
        'values': {'mapValue': {'fields': {name: text(value) for name, value in PROFILE.items()}}},
        'answers': {'arrayValue': {'values': [
            {'mapValue': {'fields': {'question': text(question), 'answer': text(answer)}}}
            for question, answer in ANSWERS.items()]}},
    }
    documents = f'projects/{PROJECT}/databases/(default)/documents'
    post(f'http://{FIRESTORE}/v1/{documents}:commit',
         {'writes': [{'update': {'name': f'{documents}/users/{user["localId"]}/profile/main', 'fields': fields}}]},
         {'Authorization': 'Bearer owner'})

    return user


def check(name, actual, expected):
    if actual != expected:
        raise AssertionError(f'{name}\n  expected {expected!r}\n  got      {actual!r}')

    print(f'ok  {name}')


def run(browser, extension_dir, site):
    extension = browser.call('Extensions.loadUnpacked', {'path': str(extension_dir)})['id']
    popup = browser.open(f'chrome-extension://{extension}/popup.html')
    ask = lambda message: popup(f'chrome.runtime.sendMessage({json.dumps(message)})')
    account = lambda: ask({'type': 'status'})['result']['account']
    check('signed out at first', account(), None)

    user = create_user()
    # Already expired, so that filling also has to refresh it.
    session = {'id': user['localId'], 'email': user['email'], 'isGuest': False, 'accessToken': 'expired',
               'refreshToken': user['refreshToken'], 'expiresAt': '2020-01-01T00:00:00.000Z'}
    page = browser.open(f'{site}/mixed.html')
    page(f'localStorage.setItem("feature_auth_session", JSON.stringify(JSON.stringify({json.dumps(session)})))')
    wait_for(account)
    check('takes the sign-in from the website', account()['email'], user['email'])

    resume = {'name': 'cv.pdf', 'type': 'application/pdf', 'base64': base64.b64encode(b'%PDF-1.4 test').decode()}
    popup(f'chrome.storage.local.set({json.dumps({"resume": resume})})')

    def fill(name):
        form = browser.open(f'{site}/{name}')
        tab = popup(f'chrome.tabs.query({{}}).then((tabs) => tabs.findLast((tab) => tab.url?.endsWith("{name}")).id)')
        answer = ask({'type': 'fill', 'tabId': tab})

        if 'error' in answer:
            raise AssertionError(answer)

        values = form('Object.fromEntries([...document.querySelectorAll("input, select, textarea")].map((item) => '
                      '[item.name + (item.type === "radio" ? ":" + item.value : "") || item.id, item.type === "file" '
                      '? [...item.files].map((file) => file.name + " " + file.size).join() '
                      ': ["radio", "checkbox"].includes(item.type) ? item.checked : item.value]))')

        return form, values, answer['result']

    form, values, result = fill('inhire.html')
    check('InHire-like form', values, {
        'name': 'Ana Souza Lima', 'document.value': '000.000.001-91', 'isNotBrazilian': False,
        'email': 'ana@example.com', 'phoneCountry': 'Estados Unidos +1', 'phone': '+5581900000000',
        'linkedinUsername': 'https://linkedin.com/in/ana-example', 'district': 'Recife', 'region': '', 'resume': 'cv.pdf 13',
        'salaryExpectation': 'R$ 12.000,00', 'contractType:PJ': True, 'contractType:CLT': False,
        'isIndication:false': True, 'isIndication:true': False, 'questionsDiversity.genderIdentity': '',
        'privacyPolicy': False,
    })
    check('a React page notices the change', form('window.reactName'), 'Ana Souza Lima')
    check('reports what is left', result['left'], ['State', 'What is your gender identity?'])
    check('never submits', form('window.submitted'), False)
    form('document.getElementById("region").disabled = false')
    ask({'type': 'fill', 'tabId': popup('chrome.tabs.query({}).then((tabs) => tabs.findLast((tab) => tab.url?.endsWith("inhire.html")).id)')})
    check('filling again gets the fields that opened', form('document.getElementById("region").value'), 'Pernambuco')

    form, values, result = fill('mixed.html')
    check('other forms', values, {
        'firstname': 'Ana', 'lastname': 'Souza Lima', '9cf9': '+5581900000000',
        '9fe2': 'https://linkedin.com/in/ana-example', 'org': 'Acme', 'city': 'Already here', 'country': 'BR',
        'uf': 'PE', 'birth': '1990-02-05', 'hourly': '', 'kotlin': '', 'years': '7', 'name2': '', 'postcode': '',
        'github_question': '', 'notice': '30 days', 'picker': '', 'cpf': '', 'password': '',
        'latam:true': True, 'latam:false': False, 'coverLetterFile': '', 'candidate.cv': 'cv.pdf 13',
    })
    check('never submits', form('window.submitted'), False)

    page('localStorage.removeItem("feature_auth_session")')
    wait_for(lambda: account() is None)
    check('signing out on the website signs the extension out', account(), None)
    check('and nothing fills anymore', ask({'type': 'fill', 'tabId': 1}).get('error'), 'signedOut')


def main():
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as temporary:
        folder = Path(temporary)
        env = folder / 'env'
        env.write_text(f'FIREBASE_PROJECT_ID={PROJECT}\nFIREBASE_API_KEY=demo-key\n'
                       f'AUTH_EMULATOR_HOST={AUTH}\nFIRESTORE_EMULATOR_HOST={FIRESTORE}\n')
        subprocess.run([sys.executable, HERE.parent / 'build.py', '--dev', '--env', env, '--output', folder / 'build'],
                       check=True, stdout=subprocess.DEVNULL)
        browser = Browser(folder / 'profile')

        try:
            run(browser, folder / 'build/chrome', serve())
        finally:
            browser.process.terminate()
            browser.process.wait()


main()
