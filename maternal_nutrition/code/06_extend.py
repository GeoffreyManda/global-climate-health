"""Extend municipal resident cohort by two adjacent calendar years."""
from pathlib import Path
import concurrent.futures, csv, io, hashlib, subprocess, zipfile
base='https://s3.sa-east-1.amazonaws.com/ckan.saude.gov.br'
src={'sp_pm25.json':'https://air-quality-api.open-meteo.com/v1/air-quality?latitude=-23.55&longitude=-46.63&start_date=2021-01-01&end_date=2023-01-01&hourly=pm2_5&domains=cams_global&timezone=GMT',
'sp_pm_2022_24.json':'https://air-quality-api.open-meteo.com/v1/air-quality?latitude=-23.55&longitude=-46.63&start_date=2022-08-04&end_date=2025-01-02&hourly=pm2_5&domains=cams_global&timezone=GMT',
'sp_23_24.json':'https://archive-api.open-meteo.com/v1/archive?latitude=-23.55&longitude=-46.63&start_date=2022-12-29&end_date=2025-01-02&hourly=temperature_2m,dew_point_2m&models=era5_land&timezone=GMT&elevation=nan'}
for y in (2023,2024):
 src[f'sinasc{y}.zip']=base+f'/SINASC/csv/SINASC_{y}_csv.zip'
 src[f'sim{y}.zip']=base+f'/SIM/csv/Mortalidade_Geral_{y}_csv.zip'
for y in (22,23,24):
 src[f'DOFET{y}.ftp.dbc']=f'ftp://ftp.datasus.gov.br/dissemin/publicos/SIM/CID10/DOFET/DOFET{y}.dbc'
src['read.dbc_1.2.0.tar.gz']='https://cran.r-project.org/src/contrib/Archive/read.dbc/read.dbc_1.2.0.tar.gz'
def pull(item):
 name,url=item
 p=Path('data')/name
 if not p.exists():
  temp=p.with_suffix(p.suffix+'.part')
  subprocess.run(['curl','-fsSL','--max-time','360','--retry','2',url,'-o',str(temp)],check=True)
  temp.rename(p)
 with p.open('rb') as f: digest=hashlib.file_digest(f,'sha256').hexdigest()
 print(name,p.stat().st_size,flush=True)
 if name.endswith('.zip'):
  with zipfile.ZipFile(p) as z:
   print(z.namelist(),flush=True)
   with z.open(next(n for n in z.namelist() if n.lower().endswith('.csv'))) as f:
    lines=io.TextIOWrapper(f,encoding='latin1')
    header=next(lines).upper().strip().replace('"','').split(';')
    print(name,header[:5],flush=True)
    fields=['CODMUNRES','SEMAGESTAC','GRAVIDEZ','IDADEMAE','DTNASC']+(['DTOBITO','TIPOBITO','OBITOPARTO'] if name.startswith('sim') else ['DTULTMENST','TPMETESTIM'])
    ix=[header.index(k) for k in fields]; n=0
    with open('data/'+p.stem+'_sp.csv','w') as f2:
     writer=csv.writer(f2);writer.writerow(fields)
     for row in csv.reader(lines,delimiter=';'):
      if not row:continue
      assert len(row)==len(header)
      n+=1
      if row[ix[0]]=='355030': writer.writerow([row[j] for j in ix])
    print(name,n,flush=True)
    Path('results/'+p.stem+'_rows.txt').write_text(str(n)+'\n')
 return name,url,p.stat().st_size,digest
with concurrent.futures.ThreadPoolExecutor(4) as ex: rows=list(ex.map(pull,src.items()))
with open('results/extension_sources.csv','w') as f:
 w=csv.writer(f);w.writerow(['name','url','bytes','sha256']); w.writerows(rows)
