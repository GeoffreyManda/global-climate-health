from pathlib import Path
import concurrent.futures, subprocess, hashlib, csv, datetime, os
base=Path(__file__).resolve().parent
urls={
 'countries.csv':'https://raw.githubusercontent.com/datasets/country-codes/main/data/country-codes.csv',
 '2023.csv.gz':'https://noaa-ghcn-pds.s3.amazonaws.com/csv.gz/by_year/2023.csv.gz',
 'stations_inventory.txt':'https://noaa-ghcn-pds.s3.amazonaws.com/ghcnd-inventory.txt',
 'ghcn_countries.txt':'https://www.ncei.noaa.gov/pub/data/ghcn/daily/ghcnd-countries.txt',
 'neo.json':'https://api.worldbank.org/v2/country/all/indicator/SH.DYN.NMRT?format=json&per_page=30000',
 'wb.json':'https://api.worldbank.org/v2/country?format=json&per_page=400',
 'birth.json':'https://api.worldbank.org/v2/country/all/indicator/SP.DYN.CBRT.IN?format=json&per_page=30000',
 'population.json':'https://api.worldbank.org/v2/country/all/indicator/SP.POP.TOTL?format=json&per_page=30000',
 'noaa_readme.txt':'https://www.ncei.noaa.gov/pub/data/ghcn/daily/readme.txt'}
def get(item):
 name,url=item
 p=base/name
 if not p.exists():
  t=p.with_suffix(p.suffix+'.part')
  ret=subprocess.run(['curl','-fsSL','--max-time','900','-C','-','--retry','2',url,'-o',str(t)])
  if ret.returncode or not t.exists() or t.stat().st_size<500: print('Unavailable',name);return
  t.replace(p)
 print(name,p.stat().st_size,flush=True)
 return [name,url,datetime.datetime.fromtimestamp(p.stat().st_mtime,datetime.timezone.utc).isoformat(),hashlib.file_digest(p.open('rb'),'sha256').hexdigest()]
if __name__=='__main__':
 with concurrent.futures.ThreadPoolExecutor(4) as ex: rows=list(ex.map(get,urls.items()))
 with (base/'manifest.csv').open('w') as f:
  w=csv.writer(f);w.writerow(['name','url','file_time_utc','sha256']); w.writerows(x for x in rows if x)
