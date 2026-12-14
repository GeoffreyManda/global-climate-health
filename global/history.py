import csv,re,statistics,collections,subprocess
pdf=subprocess.check_output(['pdftotext','-layout','data/vicedo.pdf','-']).decode()
table=pdf.split('Table S5. Summary')[-1]
countries={r['name']:r['iso3'] for r in csv.DictReader(open('../results/screening_frame.csv'))}
countries.update({'Czech Republic':'CZE','Netherland':'NLD','Puertorico':'PRI','UK':'GBR','USA':'USA','South Korea':'KOR','Taiwan':'TWN','Iran':'IRN','Moldova':'MDA','Vietnam':'VNM'})
rows=[]
for line in table.splitlines():
 if '[' not in line:continue
 c=re.split('  +',line.split('[')[0].strip())[-2]
 vals=re.findall(r'-?\d+(?:\.\d+)?',line.split(c)[-1])
 if len(vals)!=7:print(line);continue
 rows.append((countries[c],*map(float,vals)))
assert len(rows)==732
groups=collections.defaultdict(list)
for r in rows:groups[r[0]].append(r)
assert len(groups)==43
total=sum(r[4] for r in rows)
with open('results/F1_attribution.csv','w') as f:
 w=csv.writer(f);w.writerow(['iso3','locations','annual_rounded_sum','location_median_fraction_pct','positive_lower_limits','negative_estimates','sum_excluding_area'])
 for k,v in sorted(groups.items()):
  s=sum(r[4] for r in v)
  w.writerow([k,len(v),s,statistics.median(r[1] for r in v),sum(r[2]>0 for r in v),sum(r[1]<0 for r in v),total-s])
print(total,len(groups),len(rows),sum(r[2]>0 for r in rows),sum(r[1]<0 for r in rows))
assert abs(total-9702)<=366
