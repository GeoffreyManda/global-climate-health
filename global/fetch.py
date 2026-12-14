import hashlib,subprocess,csv,concurrent.futures
from pathlib import Path
src={'mass.json':'https://zenodo.org/api/records/14004322','mass.zip':'https://zenodo.org/records/14004322/files/results_parquet.zip','vicedo.pdf':'https://researchonline.lshtm.ac.uk/4660970/1/Vicedo-Cabrera_etal_2021-The%20burden_of_heat-related_mortality.pdf'}
for s in ('cost-healthy-diet','share-healthy-diet-unaffordable'):
 for ext in ('.csv','.metadata.json'):src[s+ext]='https://ourworldindata.org/grapher/'+s+ext
manifest=Path('results/source_hashes.csv')
prior={r['name']:r['sha256'] for r in csv.DictReader(open(manifest))} if manifest.exists() else {}
def get(k):
 p=Path('data')/k
 if not p.exists():
  tmp=Path(str(p)+'.part')
  subprocess.run(['curl','-fLsS','--retry','3','-C','-',src[k],'-o',str(tmp)],check=True)
  tmp.rename(p)
 with p.open('rb') as f:h=hashlib.file_digest(f,'sha256').hexdigest()
 assert not prior or h==prior[k],k
 return k,src[k],p.stat().st_size,h
with concurrent.futures.ThreadPoolExecutor(4) as ex:out=list(ex.map(get,src))
with open(manifest,'w') as f:
 w=csv.writer(f);w.writerow(['name','url','bytes','sha256']);w.writerows(out)
