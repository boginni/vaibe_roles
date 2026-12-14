#!/usr/bin/env python3
"""Builds the extension for Chrome and Firefox into build/application_filler_extension.

Takes the Firebase project from the same .env the app uses. --dev also reads
the sign-in from http://localhost and uses the emulators set in .env.
"""
import argparse
import json
import shutil
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
VERSION = '0.1.0'
FORM_HOSTS = [
    'greenhouse.io', 'lever.co', 'ashbyhq.com', 'workable.com', 'recruitee.com',
    'inhire.app', 'gupy.io', 'smartrecruiters.com', 'teamtailor.com', 'breezy.hr',
    'bamboohr.com',
]


def read_env(path):
    lines = path.read_text().splitlines() if path.exists() else []
    pairs = [line.split('=', 1) for line in lines if '=' in line and not line.startswith('#')]

    return {name.strip(): value.strip().strip('"\'') for name, value in pairs}


def create_config(env, is_dev):
    project, key = env.get('FIREBASE_PROJECT_ID'), env.get('FIREBASE_API_KEY')

    if not project or not key:
        raise SystemExit('FIREBASE_PROJECT_ID and FIREBASE_API_KEY are missing from the .env file')

    auth, firestore = (
        (env.get(name) if is_dev else None) for name in ('AUTH_EMULATOR_HOST', 'FIRESTORE_EMULATOR_HOST')
    )
    origins = [f'https://{project}.web.app', f'https://{project}.firebaseapp.com']

    return {
        'projectId': project,
        'apiKey': key,
        'siteUrl': origins[0],
        'siteOrigins': origins + (['http://localhost'] if is_dev else []),
        'tokenUrl': (f'http://{auth}/' if auth else 'https://') + 'securetoken.googleapis.com/v1/token',
        'firestoreUrl': f'http://{firestore}/v1' if firestore else 'https://firestore.googleapis.com/v1',
        'formHosts': FORM_HOSTS,
    }


def create_manifest(browser, config, is_dev):
    is_firefox = browser == 'firefox'
    icons = {size: f'icons/icon-{size}.png' for size in ('192', '512')}
    manifest = {
        'manifest_version': 3,
        'name': '__MSG_name__',
        'description': '__MSG_description__',
        'version': VERSION,
        'default_locale': 'en',
        'icons': icons,
        'action': {'default_popup': 'popup.html', 'default_icon': icons},
        'options_ui': {'page': 'options.html', 'open_in_tab': True},
        'permissions': ['activeTab', 'scripting', 'storage'],
        'optional_host_permissions': [f'https://*.{host}/*' for host in FORM_HOSTS],
        'background': {
            'type': 'module',
            **({'scripts': ['background.js']} if is_firefox else {'service_worker': 'background.js'}),
        },
        'content_scripts': [{
            'matches': [f'{origin}/*' for origin in config['siteOrigins']],
            'js': ['session_sync.js'],
        }],
    }

    if is_dev:
        manifest['host_permissions'] = ['http://localhost/*']

    if is_firefox:
        manifest['browser_specific_settings'] = {'gecko': {
            'id': 'application-filler@flutter-jobs.bfranca.dev',
            'strict_min_version': '140.0',
            'data_collection_permissions': {'required': ['authenticationInfo', 'personallyIdentifyingInfo']},
        }}

    return manifest


def build(env_path, output, is_dev):
    config = create_config(read_env(env_path), is_dev)

    for browser in ('chrome', 'firefox'):
        target = output / browser
        shutil.rmtree(target, ignore_errors=True)
        shutil.copytree(HERE / 'src', target)
        (target / 'icons').mkdir(exist_ok=True)

        for size in ('192', '512'):
            shutil.copy(ROOT / f'web/icons/Icon-{size}.png', target / f'icons/icon-{size}.png')

        (target / 'config.js').write_text(f'export const config = {json.dumps(config, indent=2)};\n')
        (target / 'manifest.json').write_text(json.dumps(create_manifest(browser, config, is_dev), indent=2))
        print(target)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--dev', action='store_true')
    parser.add_argument('--env', type=Path, default=ROOT / '.env')
    parser.add_argument('--output', type=Path, default=ROOT / 'build/application_filler_extension')
    arguments = parser.parse_args()
    build(arguments.env, arguments.output, arguments.dev)
