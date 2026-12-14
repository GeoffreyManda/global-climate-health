"""Audit cached empirical results, retaining no household data or identifiers."""
import csv,math,zipfile,io,itertools,collections
from pathlib import Path
def rows(name):return list(csv.DictReader(open('results/'+name+'.csv')))
for row in rows('C4_noJuly1995'):
 assert abs(float(row['estimate'])-float(row['positive'])-float(row['negative']))<1e-8
assert {int(z['horizon']) for z in rows('C1_summer')}=={8,15}
assert sum(int(x['monitor_days']) for x in rows('C2_coverage'))==len(rows('C2_linked'))
assert all(int(x['cvd'])<=int(x['death']) for x in rows('C2_linked'))
assert min(int(x['index_days']) for x in rows('C2_joint_support') if x['min_monitors']=='2')<10
assert all(int(x['days'])==int(x['controls'])+int(x['hot']) for x in rows('C3_older_counts'))
for r in rows('D2_positivity'):
 a=[z for z in rows('D2_paired_months') if z['action']==r['action']]
 assert len(a)==int(r['pairs'])
 prop=lambda n,d:sum(int(z[n]) for z in a)/sum(int(z[d]) for z in a)
 assert math.isclose(prop('cases','tested')-prop('prev','prevtests'),float(r['difference_positivity']))
assert len(rows('D3_panel_fetch'))==len(rows('D3_screen'))==100
assert len(list(Path('data/WFP').glob('*.csv.gz')))==100
for k in ['50','100']:
 a=[r for r in rows('D3_local_prices') if r['km']==k]
 assert {int(z['h']) for z in a}=={-3,-2,*range(7)}
 assert len(set(z['observations']for z in a))==1
assert all(int(r['linked'])==int(rows('D4_Nigeria')[0]['valid'])for r in rows('D4_gridded'))
print('Additional empirical linkage and aggregation checks passed.')
