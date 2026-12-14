"""Cross-check compiled results against the reported pilot denominators."""
from pathlib import Path
import csv,re,hashlib
def read(p):
 with open(p) as f:return list(csv.DictReader(f))
p=Path('README.md')
for f in [p,*Path('.').glob('*/README.md'),Path('methods/design.md'),Path('global/D3_manuscript.md'),Path('adaptation/empirical.md'),Path('interventions/warnings.md'),Path('interventions/sensitivity.md'),Path('interventions/heat_bands.md'),Path('DATA.md')]:
 for dest in re.findall(r'\]\(([^)]+)\)',f.read_text()):
  if not dest.startswith(('http','#')):assert (f.parent/dest.split('#')[0]).exists(),dest
for id in [x+str(i)for x in 'ABCDEF' for i in range(1,5)]+['M'+str(i)for i in range(1,7)]:
 assert ('| '+id+' |' in p.read_text()) or ('| '+id+' (' in p.read_text()) or ('| ['+id+']' in p.read_text()),id
assert len(read('results/study_by_area.csv'))==6000
reports=read('maternal_nutrition/results/synthetic_tests.csv')
assert len(reports)==8 and all(x['passed']=='TRUE' for x in reports)
a=read('maternal_nutrition/results/A2_conditional_livebirth_pilot.csv')[0]
assert (a['singletons'],a['preterm'])==('78729','6977')
m=read('mortality_food/results/D3_screen.csv')
assert len(m)==100 and sum(int(i['rows'])for i in m)==4715749 and sum(int(i['candidate_rows'])for i in m)==2960208
d=read('results/DHS_survey_screen.csv')
for var,x,n in [('neonatal_per_1000','birth_file',202),('diarrhoea_pct','child_file',188)]:
 assert len([r for r in d if r[var] and r['gps_file']==r[x]=='1'])==n
assert sum(int(r['events'])for r in read('adaptation/results/E1_warning_summary.csv'))==3998
assert sum(int(r['records'])for r in read('adaptation/results/E2_registry.csv'))==240
assert sum(int(r['inventory_rows'])for r in read('adaptation/results/E3_inventory.csv'))==98745
assert len(read('results/M6_partial_delivery.csv'))==12
assert sum(int(r['n'])for r in read('results/M3_spatial_holdout.csv') if r['validation']=='cc')==17650
paths=sorted(p for p in Path('.').rglob('*') if p.is_file() and p.suffix in {'.R','.py','.sh','.md'} and not set(p.parts).intersection({'data','inputs','.venv','.git'}))
with open('results/code.sha256','w') as f:
 for p in paths:print(hashlib.sha256(p.read_bytes()).hexdigest(),p,file=f,sep='  ')
print('Checked programme links, all 30 identifiers, source denominators, extensions and',len(paths),'code or documentation hashes.')
