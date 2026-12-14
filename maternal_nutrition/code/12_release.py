"""Combine independently checked public source receipts with observed table checks."""
from pathlib import Path
import csv, hashlib, re
receipt=[]
for manifest in ['public_sources','extension_sources']:
 rows=list(csv.DictReader(open('results/'+manifest+'.csv')))
 for row in rows:
  p=Path('data')/row['name']
  with p.open('rb') as f:assert hashlib.file_digest(f,'sha256').hexdigest()==row['sha256']
 receipt.append((manifest,len(rows),'Raw-file hashes match the extraction manifests'))
for link in re.findall(r'\]\(([^)]+)\)',Path('README.md').read_text()):
 if not link.startswith('http'):assert Path(link).exists(),link
for id in ['A1','A2','A3','A4']:
 rows=list(csv.DictReader(open('results/'+id+'_sensitivity.csv')))
 assert {r['scenario'] for r in rows}>={'observed','cool'}
 assert all(0<=float(r['risk'])<=1 for r in rows if r['scenario']!='interaction')
 assert all(abs(float(r['rd']))<=1 for r in rows)
 receipt.append((id,len(rows),'Observed scenario risks and differences in permissible ranges'))
with open('results/A_series_checks.csv','w') as f:
 w=csv.writer(f);w.writerow(['source','checked_rows','check']);w.writerows(receipt)
