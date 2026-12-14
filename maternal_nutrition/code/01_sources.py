"""Public inputs only. No person-level exports, credential use or reidentification."""
import csv, subprocess, hashlib, concurrent.futures, zipfile, io, json
from pathlib import Path
src={
 'climaterna.json':'https://redu.unicamp.br/api/datasets/:persistentId/?persistentId=doi:10.25824/redu/ZE4IJM',
 'jme.xlsx':'https://cdn.who.int/media/docs/default-source/child-growth/child-growth-standards/jme-database-march2026-edition.xlsx?sfvrsn=19e265c4_3',
 'sinasc.zip':'https://s3.sa-east-1.amazonaws.com/ckan.saude.gov.br/SINASC/csv/SINASC_2022_csv.zip',
 'sim.zip':'https://s3.sa-east-1.amazonaws.com/ckan.saude.gov.br/SIM/csv/Mortalidade_Geral_2022_csv.zip',
 'econ.json':'https://api.worldbank.org/v2/country?format=json&per_page=400',
 'fies.json':'https://api.worldbank.org/v2/country/all/indicator/SN.ITK.MSFI.ZS?format=json&per_page=30000&date=2010:2025',
 'sp.json':'https://archive-api.open-meteo.com/v1/archive?latitude=-23.55&longitude=-46.63&start_date=1991-01-01&end_date=2022-12-31&hourly=temperature_2m,dew_point_2m&models=era5_land&timezone=America%2FSao_Paulo&elevation=nan',
 'sp_utc.json':'https://archive-api.open-meteo.com/v1/archive?latitude=-23.55&longitude=-46.63&start_date=1990-12-30&end_date=2023-01-02&hourly=temperature_2m,dew_point_2m&models=era5_land&timezone=GMT&elevation=nan'}
def get(item):
 name,url=item
 p=Path('data')/name
 if not p.exists():
  temp=p.with_suffix(p.suffix+'.part')
  subprocess.run(['curl','-fsSL','--max-time','360','--retry','2',url,'-o',str(temp)],check=True)
  temp.rename(p)
 with p.open('rb') as f: digest=hashlib.file_digest(f,'sha256').hexdigest()
 return name,url,p.stat().st_size,digest
Path('data').mkdir(exist_ok=True)
Path('results').mkdir(exist_ok=True)
with concurrent.futures.ThreadPoolExecutor(4) as ex: rows=list(ex.map(get,src.items()))
with open('results/public_sources.csv','w') as f:
 w=csv.writer(f);w.writerow(['name','url','bytes','sha256']); w.writerows(rows)
for name in ['sinasc','sim']:
 with zipfile.ZipFile('data/'+name+'.zip') as z:
  assert len(z.namelist())==1
  with z.open(z.namelist()[0]) as f:
   reader=csv.reader(io.TextIOWrapper(f,encoding='latin1'),delimiter=';')
   header=next(reader)
   fields=['CODMUNRES','SEMAGESTAC','GRAVIDEZ','IDADEMAE','DTNASC']+(['DTOBITO','TIPOBITO','OBITOPARTO'] if name=='sim' else ['DTULTMENST','TPMETESTIM'])
   ix=[header.index(k) for k in fields]; n=0
   with open('data/'+name+'_sp.csv','w') as f2:
    writer=csv.writer(f2);writer.writerow(fields)
    for row in reader:
     if not row:continue
     assert len(row)==len(header)
     n+=1
     if row[ix[0]]=='355030': writer.writerow([row[j] for j in ix])
   print(name,n)
   Path('results/'+name+'_rows.txt').write_text(str(n)+'\n')
