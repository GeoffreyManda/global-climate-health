library(data.table);library(fixest);setDTthreads(2);setFixest_nthreads(2)
files=unzip('data/deaths_fr.zip',list=TRUE)$Name
raw=rbindlist(lapply(grep('^DC_',files,value=TRUE),function(f){
 x=fread(cmd=paste('unzip -p data/deaths_fr.zip',f),select=c('ADEC','MDEC','JDEC','ANAIS','MNAIS','JNAIS','COMDOM'),colClasses='character')
 x[,city:=fcase(COMDOM%in%c(75056,75101:75120),'Paris',COMDOM%in%c(69123,69381:69389),'Lyon',COMDOM%in%c(13055,13201:13216),'Marseille')]
 x=x[!is.na(city)]
 x[,(names(x)[1:6]):=lapply(.SD,as.integer),.SDcols=1:6]
 x[,age:=ADEC-ANAIS-as.integer(MDEC*100+JDEC<MNAIS*100+JNAIS)]
 x[!(MNAIS%in%1:12&JNAIS%in%1:31&age%in%0:120),age:=NA_integer_]
 x[,older65:=fifelse(ADEC-ANAIS>65 & ADEC-ANAIS<=120,TRUE,fifelse(ADEC-ANAIS<65 & ADEC>=ANAIS,FALSE,age>=65))]
 x[,older85:=fifelse(ADEC-ANAIS>85 & ADEC-ANAIS<=120,TRUE,fifelse(ADEC-ANAIS<85 & ADEC>=ANAIS,FALSE,age>=85))]
 x[,date:=as.IDate(sprintf('%04d-%02d-%02d',ADEC,MDEC,JDEC))]
 x[,.(deaths=sum(older65,na.rm=T),unknown=sum(is.na(older65)),d85=sum(older85,na.rm=T)),by=.(city,date)]
}))
stopifnot(!anyDuplicated(raw,by=c('city','date')))
fwrite(raw[,.(dates=.N,older=sum(deaths),age_missing=sum(unknown),first=min(date),last=max(date)),by=city],'results/C3_coverage.csv')
d=rbindlist(lapply(unique(raw$city),function(cc){
 m=jsonlite::read_json(paste0('data/',cc,'.json'),simplifyVector=T)
 w=data.table(date=as.IDate(m$daily$time),high=m$daily$temperature_2m_max)
 stopifnot(all(diff(w$date)==1),all(is.finite(w$high)))
 cut=quantile(w[year(date)<=2020,high],c(.95),type=1)
 mid=quantile(w[year(date)<=2020 & month(date)%in%5:9,high],c(.4,.6),type=1)
 z=merge(w[year(date)>=2018],raw[city==cc],by='date',all.x=TRUE)
 z[,city:=cc]
 z[,`:=`(future30=shift(frollsum(deaths,30,align='left'),type='lead'),future85=shift(frollsum(d85,30,align='left'),type='lead'),extreme=as.integer(high>cut),control=between(high,mid[1],mid[2]))]
 z[!is.na(future30) & month(date)%in%5:9 & (extreme==1 | (control&high<=cut))]
}))
d[,`:=`(block=paste(city,format(date,'%Y-%m')),ym=format(date,'%Y-%m'),dow=weekdays(date),season=paste(city,year(date)))]
d=d[,if(uniqueN(extreme)==2).SD,by=block]
r=rbindlist(lapply(list(2018:2023,c(2018,2019,2022,2023)),function(years){
 x=d[year(date)%in%years]
 rbindlist(lapply(c('future30','future85'),function(v){
  m=feols(as.formula(paste(v,'~extreme|block+dow')),x,vcov=~season)
  data.table(years=length(years),outcome=v,sites=uniqueN(x$city),days=nobs(m),hot=sum(x$extreme),controls=sum(1-x$extreme),clusters=uniqueN(x$season),diff=coef(m)['extreme'],se=se(m)['extreme'])
 }))
}))
print(r);fwrite(r,'results/C3_older_counts.csv')
