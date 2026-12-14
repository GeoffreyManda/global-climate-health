library(data.table);setDTthreads(2)
x=fread(cmd='unzip -p ../mortality_food/data/deaths_fr.zip DC_20222023_det.csv',select=c('ADEC','MDEC','JDEC','COMDOM'),colClasses='character')[ADEC=='2023']
x[,dep:=substr(COMDOM,1,2)]
y=fread(cmd='unzip -p data/mort24.zip',select=c('ADEC','MDEC','JDEC','DEPDOM'),colClasses='character')
setnames(y,'DEPDOM','dep')
z=rbind(x[,.(ADEC,MDEC,JDEC,dep)],y)
z=z[MDEC%in%c('05','06','07','08','09','5','6','7','8','9')]
z[,date:=as.IDate(sprintf('%s-%02d-%02d',ADEC,as.integer(MDEC),as.integer(JDEC)))]
z=z[!is.na(date),.(n=.N),.(dep,date)]
r=as.data.table(readxl::read_excel('data/mort.xlsx',sheet=2,skip=5,col_names=c('dep','name','date','n')))
r[,date:=as.IDate(date)]
r=r[year(date)==2025&month(date)%in%5:9,.(dep,date,n)]
d=rbind(z,r)
d=d[dep%in%c(sprintf('%02d',setdiff(1:95,20)),'2A','2B')]
stopifnot(!anyDuplicated(d,by=c('dep','date')),uniqueN(d$dep)==96)
fwrite(d,'data/outcomes.csv')
print(d[,.(days=.N,depts=uniqueN(dep),events=sum(n),missing=sum(is.na(n))),year(date)])
