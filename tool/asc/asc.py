"""App Store Connect API helper for com.samt.ruqya (no secrets here).

Key settings are read from ios/asc_api.env (git-ignored, see store/ios/README.md).
Python deps: pyjwt[crypto], requests  ->  python3 -m venv ~/.appstoreconnect/venv &&
~/.appstoreconnect/venv/bin/pip install 'pyjwt[crypto]' requests
"""
import os, sys, time
import jwt, requests

ENV_FILE = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'ios', 'asc_api.env')
with open(ENV_FILE) as f:
    ENV = dict(line.strip().split('=', 1) for line in f if '=' in line and not line.startswith('#'))
KEY_ID, ISSUER = ENV['ASC_KEY_ID'], ENV['ASC_ISSUER_ID']
with open(os.path.expanduser(ENV['ASC_KEY_PATH'])) as f:
    KEY = f.read()
API = 'https://api.appstoreconnect.apple.com/v1'


def hdr():
    now = int(time.time())
    tok = jwt.encode({'iss': ISSUER, 'iat': now, 'exp': now + 1100, 'aud': 'appstoreconnect-v1'},
                     KEY, algorithm='ES256', headers={'kid': KEY_ID, 'typ': 'JWT'})
    return {'Authorization': f'Bearer {tok}', 'Content-Type': 'application/json'}


def call(method, path, **kw):
    url = path if path.startswith('http') else API + path
    for i in range(6):
        try:
            r = requests.request(method, url, headers=hdr(), timeout=120, **kw)
            break
        except requests.exceptions.RequestException as e:
            print('retry', method, path, e.__class__.__name__)
            time.sleep(10 * (i + 1))
    else:
        sys.exit('network failed')
    if r.status_code >= 400:
        sys.exit(f'{method} {path} -> {r.status_code}: {r.text[:1500]}')
    return r.json() if r.text else {}


def upload(op_list, data):
    for op in op_list:
        r = requests.request(op['method'], op['url'], timeout=300,
                             headers={x['name']: x['value'] for x in op['requestHeaders']},
                             data=data[op['offset']:op['offset'] + op['length']])
        if r.status_code >= 400:
            sys.exit(f'upload -> {r.status_code}: {r.text[:300]}')


BUNDLE_ID = 'com.samt.ruqya'


def find_app():
    apps = call('GET', '/apps', params={'filter[bundleId]': BUNDLE_ID})['data']
    if not apps:
        sys.exit(f'No App Store Connect record for {BUNDLE_ID}: create it on the web first (see store/ios/README.md).')
    return apps[0]
