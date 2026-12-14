"""Public survey file inventory and published benchmarks. Never infer access to unit records."""
from fetch import get,base
import csv,json,collections
spec={'countries':'countries?perpage=1000','surveys':'surveys?perpage=1000','indicators':'indicators?perpage=10000',
'datasets':'datasets?perpage=20000','national':'data?indicatorIds=CH_DIAR_C_DIA,CN_NUTS_C_HA2,CN_NUTS_C_WH2,CM_ECMT_C_NNR&perpage=5000'}
spec.update({f'datasets{i}':f'datasets?perpage=5000&page={i}' for i in [2,3,4]})
receipt=[];d={}
for label,suffix in spec.items():
 name='dhs_'+label+'.json'
 receipt.append(get((name,'https://api.dhsprogram.com/rest/dhs/'+suffix)))
 r=json.load(open(base/name));assert r['TotalPages']==(4 if label.startswith('datasets')else 1)
 d[label]=r['Data']
with open(base/'dhs_manifest.csv','w') as f:csv.writer(f).writerows([['name','url','file_time_utc','sha256']]+receipt)
countries={r['DHS_CountryCode']:r['ISO3_CountryCode'] for r in d['countries']}
files=collections.defaultdict(set)
for k,rows in d.items():
 if k.startswith('datasets'):
  for r in rows:files[r['SurveyId']].add(r['FileType'])
ix={r['SurveyId']:r for r in d['surveys']}
obs=collections.defaultdict(dict)
mapping={'CM_ECMT_C_NNR':'neonatal_per_1000','CH_DIAR_C_DIA':'diarrhoea_pct','CN_NUTS_C_HA2':'stunting_pct','CN_NUTS_C_WH2':'wasting_pct'}
for r in d['national']:
 if r['IsPreferred']!=1 or not r['IsTotal']:continue
 sid=r['SurveyId'];k=mapping[r['IndicatorId']]
 assert k not in obs[sid]
 obs[sid][k]=r['Value']
 ix.setdefault(sid,r)
with open('results/DHS_survey_screen.csv','w') as f:
 w=csv.writer(f);w.writerow(['iso','area','survey','from','to','birth_file','child_file','household_member_file','individual_file','gps_file',*mapping.values()])
 for sid,r in sorted(ix.items()):
  w.writerow([countries.get(r['DHS_CountryCode']),r['CountryName'],sid,r.get('FieldworkStart'),r.get('FieldworkEnd'),*[int(t in files[sid])for t in ['Births Recode',"Children's Recode",'Household Member Recode','Individual Recode','Geographic Data']],*[obs[sid].get(t)for t in mapping.values()]])
print(len(ix),'DHS survey records',sum(bool(v) for v in obs.values()),'with preferred results')
