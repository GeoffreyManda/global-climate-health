from pathlib import Path
import concurrent.futures,hashlib,subprocess,json
base='https://raw.githubusercontent.com/urbanales/MCC-HEWS/d12c2278890f206a42ea68693003b137020dd828/data/'
D=Path('data')
urls={name:base+name for name in ['eu_cities.csv','eu_countries.csv','hws_ind.csv','af_table_countries_hws0.csv','af_table_countries_hws1.csv','ansimlist_1_hws0.csv','ansimlist_1_hws1.csv','afsimlist_1_hws0.csv','afsimlist_1_hws1.csv']}
urls['ghcnd-countries.txt']='https://www.ncei.noaa.gov/pub/data/ghcn/daily/ghcnd-countries.txt'
urls['ghcnd-stations.txt']='https://www.ncei.noaa.gov/pub/data/ghcn/daily/ghcnd-stations.txt'
def fetch(k):
 p=D/k
 if not p.exists():
  tmp=p.with_suffix(p.suffix+'.part')
  subprocess.run(['curl','-fsSL','--max-time','240','--retry','2',urls[k],'-o',str(tmp)],check=True)
  tmp.rename(p)
 assert p.stat().st_size>500
 return k,dict(url=urls[k],sha256=hashlib.sha256(p.read_bytes()).hexdigest())
with concurrent.futures.ThreadPoolExecutor(5) as pool:r=dict(pool.map(fetch,urls))
f=D/'empirical_sources.json'
if f.exists():assert all(r[k]==v for k,v in json.loads(f.read_text()).items())
f.write_text(json.dumps(r,sort_keys=True,indent=2)+'\n')
