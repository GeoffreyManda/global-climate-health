import csv
with open('results/A_series_observed.csv','w') as f:
 w=csv.writer(f)
 w.writerow(['study','scenario','unit_scale','denominator','events','modelled_difference','low','high','standard_error_56day','sensitivity_min','sensitivity_max'])
 for id,scale in zip(['A1','A2','A3','A4'],[100000,1000,1000,10000]):
  src='calendar_cohort' if id=='A1' else 'competing'
  sens=list(csv.DictReader(open('results/'+id+'_sensitivity.csv')))
  for r in csv.DictReader(open('results/'+id+'_'+src+'.csv')):
   if r['scenario']=='observed':continue
   scenarios=[float(z['rd']) for z in sens if z['scenario']==r['scenario']]
   assert abs(scenarios[0]-float(r['rd']))<1e-10
   w.writerow([id,r['scenario'],scale,r['denominator'],r['outcomes'],*[round(v*scale,6) for v in [float(r['rd']),float(r['low']),float(r['high']),float(r['se_HAC56']),min(scenarios),max(scenarios)]]])
