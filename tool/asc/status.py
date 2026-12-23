"""Print App Store versions, recent builds and review submissions."""
from asc import call, find_app

app = find_app()

for v in call('GET', f"/apps/{app['id']}/appStoreVersions", params={'filter[platform]': 'IOS', 'limit': 5})['data']:
    print('VERSION', v['attributes']['versionString'], v['attributes']['appStoreState'])
for b in call('GET', '/builds', params={'filter[app]': app['id'], 'sort': '-uploadedDate', 'limit': 5})['data']:
    print('BUILD', b['attributes']['version'], b['attributes']['processingState'])
for s in call('GET', '/reviewSubmissions', params={'filter[app]': app['id'], 'limit': 5})['data']:
    print('SUBMISSION', s['attributes']['state'], s['attributes'].get('submittedDate'))
