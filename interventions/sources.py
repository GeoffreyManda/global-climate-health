import json,csv,hashlib,subprocess
from pathlib import Path
src={
 'tree.json':'https://files.data.gouv.fr/meteofrance/data/vigilance/vigilance-hexagone-tree.json',
 'guide.pdf':'https://static.data.gouv.fr/resources/vigilance-meteorologique-archivee/20260402-152640/donnees-expertisees-descriptif-technique-vigilance-metropole-20230911.pdf',
 'communes.json':'https://geo.api.gouv.fr/communes?fields=code,codeDepartement,population,centre&format=json',
 'mort.xlsx':'https://www.insee.fr/fr/statistiques/fichier/8885057/T1_DECES_JOUR_DEP_REG_FR_2026_01.xlsx',
 'mort24.zip':'https://www.insee.fr/fr/statistiques/fichier/8630202/FD_DEC_2024_csv.zip',
 'wards.json':'https://zenodo.org/api/records/22108128',
 'wards.xlsx':'https://zenodo.org/records/22108128/files/EnHance_public_dataset.xlsx',
 'spray.json':'https://zenodo.org/api/records/10626879',
 'moz.xml':'https://pmc-oa-opendata.s3.amazonaws.com/PMC7948350.1/PMC7948350.1.xml',
 'mango.xml':'https://pmc-oa-opendata.s3.amazonaws.com/PMC6711495.1/PMC6711495.1.xml',
 'stage4.R':'https://raw.githubusercontent.com/urbanales/MCC-HEWS/d12c2278890f206a42ea68693003b137020dd828/04.stage4_final_analysis_and_reporting.R'}
for file in ['dallas_harris_tarrant_annual_claimsemployment.csv','README.md','R1_FINALCODE_all_season_analyses_Dallas_tarrant_GITHUB.R']:
 src[file]='https://raw.githubusercontent.com/schinasi/dallas_restbreaks_constructionworkers/01db729ab7065758a3ac24cea7209ec3764a8a83/'+file
for local,remote in [('country.csv','CIL_HumanHealth_March2026-country_data.csv'),('region.csv','CIL_HumanHealth_March2026-region_data.csv'),('cil.md','README.md')]:
 src[local]='https://raw.githubusercontent.com/ClimateImpactLab/data-adaptation-report-mortality/main/'+remote
m=Path('results/source_receipts.csv')
old={r['file']:r['sha256'] for r in csv.DictReader(open(m))} if m.exists() else {}
rows=[]
for k,u in src.items():
 p=Path('data')/k
 if not p.exists():
  raw=subprocess.check_output(['curl','-fsSL','--retry','3','--max-time','90',u])
  if old:assert hashlib.sha256(raw).hexdigest()==old[k],k
  p.write_bytes(raw)
 digest=hashlib.sha256(p.read_bytes()).hexdigest()
 assert not old or digest==old[k],k
 rows.append([k,u,p.stat().st_size,digest])
assert hashlib.md5(Path('data/wards.xlsx').read_bytes()).hexdigest()=='081ba3be935850d21cce44f95776499f'
with m.open('w') as f:
 w=csv.writer(f);w.writerow(['file','url','size','sha256']);w.writerows(rows)
