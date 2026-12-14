import csv,math,re,xml.etree.ElementTree as ET
def save(k,head,rows):
 with open('results/'+k+'.csv','w') as f:
  w=csv.writer(f);w.writerow(head.split());w.writerows(rows)
def table(t):
 return [[''.join(x.itertext()).strip() for x in r] for r in t.findall('.//tr')]
d=ET.parse('data/moz.xml')
costs=table(d.find(".//table-wrap[@id='Tab4']"))
eff=table(d.find(".//table-wrap[@id='Tab5']"))
num=lambda x:float(x.replace(',','').rstrip('*'))
annual=[]
for yr,i in [(2016,3),(2017,5)]:
 total=num(costs[11][i])
 assert abs(sum(num(r[i]) for r in costs[2:11])-total)<.05
 annual.append([yr,total,num(costs[6][i]),num(costs[6][i])/total,num(costs[13][i]),num(costs[14][i])])
save('F3_actual','year total insecticide share per_protected community_wide',annual)
sc=[]
for j,cohort in [(1,'under_five'),(4,'all_ages')]:
 for ci,ii,pers in [(3,12,'direct'),(4,13,'direct_indirect')]:
  assert 'ICER' in eff[ii][0] and 'DALYs' in eff[10][0]
  cost=num(eff[ci][j]);dalys=num(eff[10][j]);reported=num(eff[ii][j])
  for price in (155,490.20,1470.60):
   sc.append([cohort,pers,cost,dalys,cost/dalys,reported,price,price*dalys-cost,dalys-cost/price,max(0,cost-price*dalys)])
save('F3_tradeoffs','cohort perspective incremental_cost dalys ratio_of_means reported_icer threshold net_monetary_benefit net_dalys required_saving',sc)
budget=[]
for horizon in (5,10):
 for r in (0,.03,.05):
  for yr,total,*_ in annual+[['mean',sum(a[1] for a in annual)/2]]:
   budget.append([horizon,yr,r,total,sum(total/(1+r)**t for t in range(horizon))])
save('F3_resource_scenarios','years campaign_basis discount annual_economic_cost present_cost',budget)
trial=ET.parse('data/mango.xml')
relapse=next(r for r in table(trial) if r[0]=='Relapse')
a={r['arm']:r for r in csv.DictReader(open('results/B2_windows.csv'))}
bounds=[]
for arm,j in [('Reduced',1),('Standard',3)]:
 row=a[arm];n=int(row['assigned']);rec=int(row['recovered']);R=int(re.search(r'\((\d+)\)',relapse[j+1])[1])
 assert int(relapse[j])==rec
 low=max(0,int(row['observed_to_180'])-R)
 hi=rec-max(0,R-int(row['extends_beyond_180']))
 bounds.append([arm,n,rec,R,100*(rec-R)/n,100*low/n,100*hi/n])
save('B2_status','arm assigned recovered recorded_relapse recovery_without_recorded_relapse_pct conditional_day180_lower conditional_day180_upper',bounds)
x,y=bounds
p=x[4]/100;q=y[4]/100
def wilson(p,n):
 z=1.95996398454;v=1+z*z/n;c=(p+z*z/(2*n))/v;t=z*math.sqrt(p*(1-p)/n+z*z/(4*n*n))/v
 return c-t,c+t
l,h=wilson(p,x[1]);u,v=wilson(q,y[1])
save('B2_difference','recorded_diff_pp low high conditional_day180_low conditional_day180_high',[[100*(p-q),100*(p-q-math.hypot(p-l,v-q)),100*(p-q+math.hypot(h-p,q-u)),x[5]-y[6],x[6]-y[5]]])
