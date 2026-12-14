"""Public study-locality proxies only. No person data transmitted."""
import json,subprocess,hashlib,time,csv
from pathlib import Path
from urllib.parse import urlencode
sites=[
('Bangladesh','Mirpur, Dhaka',23.81,90.36,'Asia/Dhaka'),
('Brazil','Fortaleza',-3.78,-38.58,'America/Fortaleza'),
('India','Vellore',12.92,79.13,'Asia/Kolkata'),
('Nepal','Bhaktapur',27.67,85.43,'Asia/Kathmandu'),
('Pakistan','Naushahro Feroze',26.84,68.12,'Asia/Karachi'),
('Peru','Loreto near Iquitos',-3.78,-73.28,'America/Lima'),
('South Africa','Venda near Thohoyandou',-22.97,30.46,'Africa/Johannesburg'),
('Tanzania','Haydom',-4.20,35.42,'Africa/Dar_es_Salaam'),
('Burkina Faso','Fada N Gourma',12.06,.36,'Africa/Ouagadougou')]
data=Path('data');data.mkdir(exist_ok=True)
def get(site):
 country,place,lat,lon,tz=site
 u='https://archive-api.open-meteo.com/v1/archive?'+urlencode(dict(latitude=lat,longitude=lon,start_date='1991-01-01',end_date='2020-12-31',daily='temperature_2m_max,temperature_2m_min,precipitation_sum',models='era5_land',timezone=tz,elevation='nan'))
 file=data/(country.replace(' ','_')+'.json')
 if not file.exists() or not any(json.loads(file.read_bytes())['daily']['temperature_2m_max']):
  for j in range(4):
   a=subprocess.run(['curl','-LsS','--max-time','60',u],capture_output=True)
   if a.returncode==0 and b'"daily":' in a.stdout:
    file.write_bytes(a.stdout);break
   print(country,a.stdout[:140],flush=True);time.sleep(20*(j+1))
 z=json.loads(file.read_bytes());assert len(z['daily']['time'])==10958
 print(country,z['latitude'],z['longitude'],flush=True)
 return [country,place,lat,lon,tz,z['latitude'],z['longitude'],file,hashlib.sha256(file.read_bytes()).hexdigest(),u]
if __name__=="__main__":
 with open('results/weather_sources.csv','w') as f:
  w=csv.writer(f);w.writerow(['country','locality','lat','lon','tz','grid_lat','grid_lon','file','sha256','url'])
  for site in sites:w.writerow(get(site));f.flush()
