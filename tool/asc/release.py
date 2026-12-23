"""Prepare (and, with --submit, send to App Review) an App Store version of com.samt.ruqya.

Usage: python release.py <version> <build> [--screenshots] [--submit]
Texts, screenshots and review notes come from store/ios/. Safe to run again: it updates what exists.
Needs ASC_CONTACT_FIRST, ASC_CONTACT_LAST, ASC_CONTACT_PHONE and ASC_CONTACT_EMAIL in the environment
the first time (App Review contact; kept out of this public repository).
"""
import hashlib, json, os, sys, time
from asc import call, find_app, upload

STORE = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', 'store', 'ios'))
SITE = 'https://samt-qa.github.io/AlRuqyah-AlShariyyah/'
SHOT_SETS = {'APP_IPHONE_67': 'iphone_6.9', 'APP_IPAD_PRO_3GEN_129': 'ipad_13'}
LIVE = ('READY_FOR_DISTRIBUTION', 'READY_FOR_SALE', 'REPLACED_WITH_NEW_VERSION')
flags = {a for a in sys.argv[1:] if a.startswith('--')}
version, build = [a for a in sys.argv[1:] if not a.startswith('--')]


def text(name):
    with open(os.path.join(STORE, name), encoding='utf-8') as f:
        return f.read().strip()


def body(kind, attributes, id=None, **rel):
    d = {'type': kind, 'attributes': attributes}
    if id:
        d['id'] = id
    if rel:
        d['relationships'] = {k: {'data': {'type': t, 'id': i}} for k, (t, i) in rel.items()}
    return {'data': d}


def upsert_locales(list_path, kind, parent, texts):
    """Creates or updates one localization per locale; returns {locale: id}."""
    have = {l['attributes']['locale']: l['id'] for l in call('GET', list_path)['data']}
    for code, attrs in texts.items():
        if code in have:
            call('PATCH', f'/{kind}/{have[code]}', json=body(kind, attrs, have[code]))
        else:
            have[code] = call('POST', f'/{kind}', json=body(kind, {'locale': code, **attrs}, **parent))['data']['id']
    return have


def replace_screenshots(loc_id):
    for s in call('GET', f'/appStoreVersionLocalizations/{loc_id}/appScreenshotSets')['data']:
        if s['attributes']['screenshotDisplayType'] in SHOT_SETS:
            call('DELETE', f"/appScreenshotSets/{s['id']}")
    for display, folder in SHOT_SETS.items():
        sset = call('POST', '/appScreenshotSets', json=body('appScreenshotSets', {'screenshotDisplayType': display},
                    appStoreVersionLocalization=('appStoreVersionLocalizations', loc_id)))['data']['id']
        path = os.path.join(STORE, 'screenshots', folder)
        for name in sorted(f for f in os.listdir(path) if f.endswith('.png')):
            with open(os.path.join(path, name), 'rb') as f:
                data = f.read()
            shot = call('POST', '/appScreenshots', json=body('appScreenshots', {'fileName': name, 'fileSize': len(data)},
                        appScreenshotSet=('appScreenshotSets', sset)))['data']
            upload(shot['attributes']['uploadOperations'], data)
            call('PATCH', f"/appScreenshots/{shot['id']}", json=body('appScreenshots',
                 {'uploaded': True, 'sourceFileChecksum': hashlib.md5(data).hexdigest()}, shot['id']))


app = find_app()
versions = call('GET', f"/apps/{app['id']}/appStoreVersions", params={'filter[platform]': 'IOS'})['data']
ver = next((v for v in versions if v['attributes']['versionString'] == version), None)
if ver is None:
    attrs = {'versionString': version, 'copyright': f"{time.strftime('%Y')} Samt for Software Solutions", 'releaseType': 'AFTER_APPROVAL'}
    draft = next((v for v in versions if v['attributes']['appStoreState'] == 'PREPARE_FOR_SUBMISSION'), None)
    if draft:  # a new app record starts with an empty "1.0" version: rename it
        ver = call('PATCH', f"/appStoreVersions/{draft['id']}", json=body('appStoreVersions', attrs, draft['id']))['data']
    else:
        ver = call('POST', '/appStoreVersions', json=body('appStoreVersions', {'platform': 'IOS', **attrs},
                   app=('apps', app['id'])))['data']
print('version', version, ver['attributes']['appStoreState'])
first_release = not any(v['attributes']['appStoreState'] in LIVE for v in versions)

found = call('GET', '/builds', params={'filter[app]': app['id'], 'filter[version]': build,
                                       'filter[preReleaseVersion.version]': version})['data']
if not found or found[0]['attributes']['processingState'] != 'VALID':
    sys.exit(f"build {build}: {found[0]['attributes']['processingState'] if found else 'not found'}")
call('PATCH', f"/appStoreVersions/{ver['id']}/relationships/build", json={'data': {'type': 'builds', 'id': found[0]['id']}})
print('build', build, 'attached')

meta = json.loads(text('store_meta.json'))
news = {} if first_release else json.loads(text(f'whats_new/{version}.json'))  # Apple rejects it on a first release
texts = {}
for code, m in meta.items():
    texts[code] = {'description': text(f'description_{code[:2]}.txt'), 'keywords': m['keywords'],
                   'promotionalText': m['promotionalText'], 'supportUrl': SITE, 'marketingUrl': SITE}
    if code in news:
        texts[code]['whatsNew'] = news[code]
locs = upsert_locales(f"/appStoreVersions/{ver['id']}/appStoreVersionLocalizations", 'appStoreVersionLocalizations',
                      {'appStoreVersion': ('appStoreVersions', ver['id'])}, texts)
print('version texts saved:', ', '.join(texts))
if '--screenshots' in flags:
    for code in texts:
        replace_screenshots(locs[code])
        print('screenshots uploaded:', code)

infos = call('GET', f"/apps/{app['id']}/appInfos")['data']
info = next((i for i in infos if i['attributes'].get('state') not in LIVE), None)
if info:
    upsert_locales(f"/appInfos/{info['id']}/appInfoLocalizations", 'appInfoLocalizations', {'appInfo': ('appInfos', info['id'])},
                   {c: {'name': m['name'], 'subtitle': m['subtitle'], 'privacyPolicyUrl': SITE + 'privacy.html'} for c, m in meta.items()})
    print('names and privacy URL saved')

review = {'demoAccountRequired': False, 'notes': text('review_notes.txt')}
for field, var in (('contactFirstName', 'FIRST'), ('contactLastName', 'LAST'), ('contactPhone', 'PHONE'), ('contactEmail', 'EMAIL')):
    if os.environ.get(f'ASC_CONTACT_{var}'):
        review[field] = os.environ[f'ASC_CONTACT_{var}']
detail = call('GET', f"/appStoreVersions/{ver['id']}/appStoreReviewDetail").get('data')
if detail:
    call('PATCH', f"/appStoreReviewDetails/{detail['id']}", json=body('appStoreReviewDetails', review, detail['id']))
else:
    call('POST', '/appStoreReviewDetails', json=body('appStoreReviewDetails', review, appStoreVersion=('appStoreVersions', ver['id'])))
print('review notes saved')

if '--submit' in flags:
    sub = call('POST', '/reviewSubmissions', json=body('reviewSubmissions', {'platform': 'IOS'}, app=('apps', app['id'])))['data']['id']
    call('POST', '/reviewSubmissionItems', json=body('reviewSubmissionItems', {}, reviewSubmission=('reviewSubmissions', sub),
         appStoreVersion=('appStoreVersions', ver['id'])))
    done = call('PATCH', f'/reviewSubmissions/{sub}', json=body('reviewSubmissions', {'submitted': True}, sub))
    print('submitted:', done['data']['attributes']['state'])
