"""Public inputs only. Reuse verified downloads, never silently replace a snapshot."""
import datetime, hashlib, subprocess, csv, concurrent.futures, json
from pathlib import Path
assert Path('code/fetch.py').exists(),'Run from adaptation/'
D=Path('data'); D.mkdir(exist_ok=True)
URL={
'facilities.xlsx':'https://ndownloader.figshare.com/files/14379593',
'action_plans.csv':'https://raw.githubusercontent.com/sparklabnyc/heat_health_action_plan_registry/c8515fe706745c4cfa5a2c3ed5e5e7c9f6f44141/plans_index.csv',
'cmip6.csv':'https://storage.googleapis.com/cmip6/pangeo-cmip6.csv',
'injuries.csv':'https://rplumber.ilo.org/data/indicator/?id=INJ_NFTL_SEX_MIG_RT_A&type=code&format=csv',
'economies.json':'https://api.worldbank.org/v2/country?format=json&per_page=500'}
for code in ['SH.DYN.MORT','SH.DYN.NMRT','SH.XPD.GHED.PC.CD','SP.POP.TOTL']:
 URL[code+'.json']=f'https://api.worldbank.org/v2/country/all/indicator/{code}?date=2023&format=json&per_page=500'
for y in [2023,2024]:
 for ph,s in [('HT','Y'),('EH','W')]:
  URL[f'iem_{y}_{ph}.csv']=f'https://mesonet.agron.iastate.edu/cgi-bin/request/gis/watchwarn.py?sts={y}-01-01T00:00Z&ets={y+1}-01-01T00:00Z&limitps=yes&phenomena={ph}&significance={s}&accept=csv'
f=D/'sources.json'
previous=json.loads(f.read_text()) if f.exists() else {}
def get(item):
 name,url=item; p=D/name
 if not p.exists():
  tmp=p.with_suffix(p.suffix+'.part')
  subprocess.run(['curl','-fsSL','--max-time','120','--retry','2',url,'-o',str(tmp)],check=True)
  if name.endswith('.json'):
   r=json.loads(tmp.read_bytes()); assert r[0]['pages']==1 and r[0]['total']==len(r[1])
  elif name.endswith('.csv'):
   with tmp.open() as stream: assert len(next(csv.reader(stream)))>5
  tmp.rename(p)
 d=hashlib.sha256(p.read_bytes()).hexdigest()
 row=dict(url=url,sha256=d,retrieved_utc=datetime.datetime.fromtimestamp(p.stat().st_mtime,datetime.timezone.utc).isoformat())
 if name in previous:
  assert previous[name]['url']==url and previous[name]['sha256']==d, name
  row=previous[name]
 print(name,p.stat().st_size,flush=True)
 return name,row
with concurrent.futures.ThreadPoolExecutor(4) as ex: records=dict(ex.map(get,URL.items()))
f.write_text(json.dumps(records,indent=2,sort_keys=True)+'\n')
