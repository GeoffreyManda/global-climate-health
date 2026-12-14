# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5","numcodecs==0.17.1"]
# ///
"""Stream CMIP6 into global diagnostics. No health parameters are inferred here."""
import csv, subprocess, json, concurrent.futures, hashlib, re, calendar
from pathlib import Path
import numpy as np
from numcodecs import get_codec
out=Path('results')
base=Path('adaptation/results/F1_F2_CMIP6_sources.csv')
def run(row):
 scenario=row['experiment_id'];freq=row['table_id'];url=row['zstore'].replace('gs://','https://storage.googleapis.com/')
 label=f'{freq}_{scenario}'
 target=out/f'climate_{label}.csv'
 receipt=target.with_suffix('.json')
 if receipt.exists() and target.exists() and json.loads(receipt.read_text()).get('source')==url and hashlib.sha256(target.read_bytes()).hexdigest()==json.loads(receipt.read_text())['output_sha256']:return
 hashes={}
 def fetch(path):
  data=subprocess.check_output(['curl','--max-time','160','--retry','3','-fsSL',url+path])
  hashes[path]=hashlib.sha256(data).hexdigest()
  return data
 meta=json.loads(fetch('.zmetadata'))['metadata']
 def dec(name,i):
  z=meta[name+'/.zarray']
  assert z['order']=='C' and not z['filters']
  b=fetch(name+'/'+str(i)+'.0'*(len(z['chunks'])-1))
  if z['compressor']:b=get_codec(z['compressor']).decode(b)
  return np.frombuffer(b,dtype=z['dtype']).reshape(z['chunks'])
 def axis(name):
  z=meta[name+'/.zarray'];n=z['shape'][0];k=z['chunks'][0]
  return np.concatenate([dec(name,i)for i in range((n+k-1)//k)])[:n]
 t=axis('time');lat=axis('lat');lon=axis('lon')
 units=meta['time/.zattrs']['units']
 assert meta['time/.zattrs']['calendar'] in ('noleap','365_day') and meta['tas/.zattrs']['units']=='K'
 assert '1850-01-' in units and np.allclose(np.diff(lat),1) and np.allclose(np.diff(lon),1.25)
 days=t/(24 if units.startswith('hours') else 1)+(15.5 if '01-16' in units else .5 if '12:00' in units else 0)
 yr=1850+(days//365).astype(int)
 assert np.all(np.diff(days)>0)
 print(label,min(yr),max(yr),units,flush=True)
 if freq=='day':
  keep=(yr>=2010)&(yr<=2014)
  assert np.allclose(np.diff(days),1)
 else:keep=(yr>=1995)&(yr<=2014) if not scenario.startswith('ssp') else ((yr>=2031)&(yr<=2050))|((yr>=2081)&(yr<=2100))
 assert len(set(yr[keep]))==(5 if freq=='day' else 40 if scenario.startswith('ssp') else 20)
 for y in set(yr[keep]):assert (yr==y).sum()==(365 if freq=='day' else 12)
 w=np.cos(np.deg2rad(lat));w=w/w.sum();k=meta['tas/.zarray']['chunks'][0];records=[]
 for i in np.unique(np.where(keep)[0]//k):
  v=dec('tas',i)
  idx=np.where(keep & (np.arange(len(t))//k==i))[0]
  for j in idx:
   a=v[j%k].astype(float)-273.15
   assert np.all(np.isfinite(a)) and a.min()>-130 and a.max()<90
   records.append([scenario,freq,yr[j],float(days[j]%365),float(w@a.mean(axis=1)),float(w@(a>30).mean(axis=1))])
 with target.open('w')as f:
  c=csv.writer(f);c.writerow(['scenario','frequency','year','day_offset','global_mean_C','fraction_globe_above_30C']);c.writerows(records)
 receipt.write_text(json.dumps(dict(source=url,hashes=hashes,grid=[len(lat),len(lon)],metadata=meta['time/.zattrs'],output_sha256=hashlib.sha256(target.read_bytes()).hexdigest()),indent=2))
 print('Done',label,len(records),flush=True)
if __name__=='__main__':
 rows=[r for r in csv.DictReader(base.open()) if r['source_id']=='GFDL-ESM4' and r['member_id']=='r1i1p1f1' and r['grid_label']=='gr1' and (r['table_id']=='Amon' or (r['table_id']=='day' and not r['experiment_id'].startswith('ssp')))]
 assert len(rows)==6
 with concurrent.futures.ThreadPoolExecutor(3) as pool:list(pool.map(run,rows))
 summaries=[]
 for r in rows:
  period={}
  for a in csv.DictReader(open(out/('climate_'+r['table_id']+'_'+r['experiment_id']+'.csv'))):
   y=int(a['year']);period.setdefault(y,[]).append([float(a['global_mean_C']),float(a['fraction_globe_above_30C'])])
  for y,v in sorted(period.items()):
   weights=[calendar.monthrange(2001,i+1)[1]for i in range(12)] if len(v)==12 else np.ones(365)
   summaries.append([r['experiment_id'],r['table_id'],y,*np.average(v,axis=0,weights=weights)])
 with open(out/'F1_F2_global_temperature.csv','w') as f:
  w=csv.writer(f);w.writerow(['experiment','frequency','year','area_weighted_mean_C','area_time_fraction_above_30C']);w.writerows(summaries)
