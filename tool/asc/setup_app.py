"""One-time app settings for com.samt.ruqya: categories, content rights, age rating, free price, availability.

Usage: python setup_app.py. Safe to run again.
"""
import requests
from asc import API, call, find_app, hdr

NONE, MILD = 'NONE', 'INFREQUENT_OR_MILD'
app = find_app()
info = next(i for i in call('GET', f"/apps/{app['id']}/appInfos")['data'] if i['attributes']['state'] == 'PREPARE_FOR_SUBMISSION')


def exists(path):
    return requests.get(API + path, headers=hdr(), timeout=60).ok


call('PATCH', f"/apps/{app['id']}", json={'data': {'type': 'apps', 'id': app['id'],
     'attributes': {'contentRightsDeclaration': 'USES_THIRD_PARTY_CONTENT'}}})
call('PATCH', f"/appInfos/{info['id']}", json={'data': {'type': 'appInfos', 'id': info['id'], 'relationships': {
     'primaryCategory': {'data': {'type': 'appCategories', 'id': 'REFERENCE'}},
     'secondaryCategory': {'data': {'type': 'appCategories', 'id': 'BOOKS'}}}}})
print('content rights and categories saved')

# Sections on healing verses, visiting the sick, honey and black seed: mild health content. No other rated content.
rating = {k: NONE for k in ('alcoholTobaccoOrDrugUseOrReferences', 'contests', 'gamblingSimulated', 'gunsOrOtherWeapons',
          'profanityOrCrudeHumor', 'sexualContentGraphicAndNudity', 'sexualContentOrNudity', 'horrorOrFearThemes',
          'matureOrSuggestiveThemes', 'violenceCartoonOrFantasy', 'violenceRealistic',
          'violenceRealisticProlongedGraphicOrSadistic')}
rating.update({k: False for k in ('advertising', 'gambling', 'lootBox', 'messagingAndChat', 'parentalControls', 'ageAssurance',
               'socialMedia', 'socialMediaAgeRestricted', 'unrestrictedWebAccess', 'userGeneratedContent',
               'sharedLocation', 'datingAndRelationships')})
rating.update(medicalOrTreatmentInformation=MILD, healthOrWellnessTopics=True)
call('PATCH', f"/ageRatingDeclarations/{info['id']}", json={'data': {'type': 'ageRatingDeclarations', 'id': info['id'], 'attributes': rating}})
print('age rating:', call('GET', f"/appInfos/{info['id']}")['data']['attributes']['appStoreAgeRating'])

if not exists(f"/apps/{app['id']}/appPriceSchedule/manualPrices"):
    points = call('GET', f"/apps/{app['id']}/appPricePoints", params={'filter[territory]': 'USA', 'limit': 200})['data']
    free = next(p['id'] for p in points if float(p['attributes']['customerPrice']) == 0)
    call('POST', '/appPriceSchedules', json={'data': {'type': 'appPriceSchedules', 'relationships': {
        'app': {'data': {'type': 'apps', 'id': app['id']}},
        'baseTerritory': {'data': {'type': 'territories', 'id': 'USA'}},
        'manualPrices': {'data': [{'type': 'appPrices', 'id': '${free}'}]}}},
        'included': [{'type': 'appPrices', 'id': '${free}', 'attributes': {'startDate': None},
                      'relationships': {'appPricePoint': {'data': {'type': 'appPricePoints', 'id': free}}}}]})
print('price: free')

# EU: off until the account declares its DSA trader status (as for the company's other apps).
# China mainland: off, religious apps need a local permit there.
OFF = set('AUT BEL BGR HRV CYP CZE DNK EST FIN FRA DEU GRC HUN IRL ITA LVA LTU LUX MLT NLD POL PRT ROU SVK SVN ESP SWE CHN'.split())
if not exists(f"/apps/{app['id']}/appAvailabilityV2"):
    lands = [t['id'] for t in call('GET', '/territories', params={'limit': 200})['data']]
    call('POST', API.replace('/v1', '/v2') + '/appAvailabilities', json={'data': {'type': 'appAvailabilities',
         'attributes': {'availableInNewTerritories': True}, 'relationships': {
             'app': {'data': {'type': 'apps', 'id': app['id']}},
             'territoryAvailabilities': {'data': [{'type': 'territoryAvailabilities', 'id': '${%s}' % t} for t in lands]}}},
         'included': [{'type': 'territoryAvailabilities', 'id': '${%s}' % t, 'attributes': {'available': t not in OFF},
                       'relationships': {'territory': {'data': {'type': 'territories', 'id': t}}}} for t in lands]})
    print('available in', len([t for t in lands if t not in OFF]), 'of', len(lands), 'territories')
