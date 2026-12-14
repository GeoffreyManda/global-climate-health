"""Screen indexed trial descriptions for the intervention AND its paired endpoint."""
from pathlib import Path
import csv,subprocess,hashlib,json,re,urllib.parse,time
criteria={
'B2':('"severe acute malnutrition" OR "severe wasting"',r'heat protection|shaded|cooling|thermal protection|cooler appointments|heat alert',r'relapse|sustained recovery|180 days|six months|6 months'),
'D2':('"indoor residual spraying" AND malaria',r'forecast|climate.trigger|early warning|rainfall.trigger|weather.trigger',r'case|incidence|infection'),
'E1':('"heat warning" OR "heat alert" OR "heat health warning" OR "heatwave warning"',r'warn|alert',r'mortality|deaths?'),
'E2':('"heat action plan" OR "heat health action plan" OR "heat response plan"',r'heat.{0,20}plan',r'mortality|deaths?'),
'E3':('("air conditioning" OR "indoor cooling" OR "cooling infrastructure") AND (hospital OR inpatient)',r'air.condition|cooling infrastructure|indoor cooling',r'mortality|deaths?'),
'E4':('("heat stress" OR "extreme heat") AND (workers OR occupational) AND (rest OR shade)',r'rest break|water.{0,25}rest|shade|work.rest',r'injur|accident|heat illness|heat.related illness')}
out=[];matches=[];receipts=[]
for k,(term,pattern,end) in criteria.items():
 params={'query.term':term,'pageSize':100,'countTotal':'true','fields':'NCTId,BriefTitle,InterventionName,InterventionDescription,BriefSummary,PrimaryOutcomeMeasure,SecondaryOutcomeMeasure,OverallStatus,HasResults,IPDSharing'}
 trials=[];i=0
 while True:
  url='https://clinicaltrials.gov/api/v2/studies?'+urllib.parse.urlencode(params)
  file=Path('data')/f'protocol_{k}_{i}.json'
  if not file.exists():
   b=subprocess.check_output(['curl','-fsSL','--retry','3','--max-time','90',url]);json.loads(b);file.write_bytes(b);time.sleep(.4)
  d=json.loads(file.read_bytes());trials+=d['studies'];receipts.append([k,i,url,hashlib.sha256(file.read_bytes()).hexdigest()])
  if i==0:total=d['totalCount']
  if not d.get('nextPageToken'):break
  params['pageToken']=d['nextPageToken'];i+=1
 assert len(trials)==total==len({r['protocolSection']['identificationModule']['nctId'] for r in trials})
 for t in trials:
  p=t['protocolSection'];a=p['identificationModule'];inter=json.dumps([a['briefTitle'],p.get('armsInterventionsModule',{}),p.get('descriptionModule',{})]);outcome=json.dumps(p.get('outcomesModule',{}))
  hits=[bool(re.search(pattern,inter,re.I)),bool(re.search(end,outcome,re.I))]
  matches.append([k,a['nctId'],a['briefTitle'],*map(int,hits),int(t.get('hasResults',False)),p.get('ipdSharingStatementModule',{}).get('ipdSharing','')])
 rows=[r for r in matches if r[0]==k];paired=[r for r in rows if r[3] and r[4]]
 out.append([k,term,pattern,end,len(rows),sum(r[3]for r in rows),len(paired),sum(r[5] for r in paired)])
 print(k,out[-1][-4:],flush=True)
for f,headers,rows in [('search','study query intervention_words outcome_words screened intervention_hit both_hits both_posted',out),('trials','study NCT title intervention_hit endpoint_hit posted ipd',matches),('receipts','study page url sha256',receipts)]:
 with open('results/trial_'+f+'.csv','w') as stream:
  w=csv.writer(stream);w.writerow(headers.split());w.writerows(rows)
