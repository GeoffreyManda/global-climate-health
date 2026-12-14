import csv
codes={}
for i in csv.DictReader(open('../sources/countries.csv')):
 for z in i['FIPS'].split(','):
  if len(z)==2:codes[z]=i['ISO3166-1-Alpha-3']
codes.update(dict(RI='SRB',KV='XKX',JN='SJM',SV='SJM',JQ='UMI',LQ='UMI',MQ='UMI',WQ='UMI',EU='ATF',JU='ATF',TE='ATF'))
with open('data/keys.csv','w') as f:
 w=csv.writer(f);w.writerow(['cc','iso3']);w.writerows(codes.items())
