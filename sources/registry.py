"""Registry candidates and coding checks. No clinical effects or promises of access."""
import csv,collections,json,zipfile,io,urllib.parse
from fetch import get,base
from pathlib import Path
out=Path('results')
def save(p,rows):
 with open(p,'w')as f:
  w=csv.DictWriter(f,fieldnames=rows[0]);w.writeheader();w.writerows(rows)
receipts=[];records=[]
for name,q in [('B2','"severe acute malnutrition" OR "severe wasting"'),('D2','"indoor residual spraying" AND malaria'),('C3','"heat" AND ("older adults" OR "elderly")')]:
 url='https://clinicaltrials.gov/api/v2/studies?'+urllib.parse.urlencode({'query.term':q,'pageSize':1000,'countTotal':'true','fields':'NCTId,BriefTitle,OverallStatus,StudyType,LocationCountry,StartDate,CompletionDate,IPDSharing,HasResults'})
 file=name+'_trials.json'
 receipts.append(get((file,url)))
 r=json.load(open(base/file));assert len(r['studies'])==r['totalCount']
 for item in r['studies']:
  p=item['protocolSection'];a=p['identificationModule']
  places=sorted(set(x.get('country','') for x in p.get('contactsLocationsModule',{}).get('locations',[])))
  records.append(dict(study=name,NCT=a['nctId'],title=a.get('briefTitle'),status=p['statusModule']['overallStatus'],design=p.get('designModule',{}).get('studyType'),ipd_statement=p.get('ipdSharingStatementModule',{}).get('ipdSharing'),results_posted=item.get('hasResults'),countries='|'.join(places)))
save(out/'registry_candidates.csv',records)
surveys=[]
for i,u in [('lsms','ps=1000'),('lsms2','ps=100&page=2')]:
 receipts.append(get((i+'.json','https://microdata.worldbank.org/index.php/api/catalog/search?collection=lsms&'+u)))
 data=json.load(open(base/(i+'.json')))['result']
 for row in data['rows']:
  surveys.append({k:row.get(k) for k in ['idno','nation','title','year_start','year_end','repositoryid','form_model','doi']})
assert len(set(i['idno'] for i in surveys))==data['found']
save(out/'D4_survey_candidates.csv',surveys)
for name in ['mort_country_codes','morticd10_part6','mort_availability']:
 receipts.append(get((name+'.zip','https://cdn.who.int/media/docs/default-source/world-health-data-platform/mortality-raw-data/'+name+'.zip')))
with open(base/'registry_manifest.csv','w')as f:csv.writer(f).writerows([['name','url','file_time_utc','sha256']]+receipts)
def raw(name):
 with zipfile.ZipFile(base/(name+'.zip')) as z:
  yield from csv.DictReader(io.TextIOWrapper(z.open(z.namelist()[0]),encoding='latin-1'))
codes={x['country']:x['name'] for x in raw('mort_country_codes')}
d=collections.defaultdict(collections.Counter)
for r in raw('morticd10_part6'):
 k=(r['Country'],r['Year'],r['List'])
 z=d[k];z['records']+=1
 if r['Cause'].startswith('I') and r['Cause'][1:3].isdigit():
  z['cardio']+=1
  if r['Deaths1']=='':z['missing']+=1
save(out/'C2_ICD_screen.csv',[dict(country_id=c,country=codes.get(c),year=y,list_id=l,records=z['records'],I_chapter_rows=z['cardio'],I_rows_without_count=z['missing'])for (c,y,l),z in sorted(d.items())])
print(len(records),len(surveys),len(d))
