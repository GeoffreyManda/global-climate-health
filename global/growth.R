library(data.table);library(fixest);setDTthreads(2);setFixest_nthreads(1)
src='../inputs/maled/'
gettab=function(type,cols,nm){
 x=fread(cmd=paste('unzip -p',paste0(src,'*_',type,'.txt.zip'),'| cut -f',cols),sep='\t',quote='',colClasses='character',na.strings=c('','NA'))
 setnames(x,nm)}
p=merge(gettab('Participants','1,2,12,13,23',c('id','hh','date','bw','sex')),gettab('Households','1,2',c('hh','site')),by='hh')
p[,dob:=as.IDate(date)]
x=fread(cmd='gzip -dc data/growth.gz',na.strings=c('','NA'),colClasses=c('character','integer','numeric','character','numeric','numeric','numeric'))
setnames(x,c('id','age','old','measure','cm','kg','oldw'))
x=merge(x,p,by='id')
stopifnot(nrow(x)==68541,nrow(p)==2145)
g=anthro::anthro_zscores(ifelse(x$sex=='Male',1,2),x$age,weight=x$kg,lenhei=x$cm,measure=tolower(substr(x$measure,1,1)))
x[,':='(z=g$zlen,wh=g$zwfl)]
fwrite(x[,.(n=.N,paired=sum(complete.cases(z,old)),mean_abs=mean(abs(z-old),na.rm=T),diff_gt_point1=sum(abs(z-old)>.1,na.rm=T),wpaired=sum(complete.cases(wh,oldw)),wmean_abs=mean(abs(wh-oldw),na.rm=T)),site],'results/B1_agreement.csv')
d=x[between(age,700,760)&between(z,-6,6)][order(abs(age-730),age),.SD[1],id]
w=x[age>=183&age<1826&between(wh,-5,5)]
w[,band:=cut(age,c(183,365,731,1096,1461,1826),right=F)]
fwrite(w[,.(visits=.N,children=uniqueN(id),wasted=sum(wh< -2),visit_pct=mean(wh< -2)*100),.(site,band)],'results/B1_wasting.csv')
y=merge(p,d[,.(id,z,age)],by='id',all.x=T)
y[,seen:=as.integer(!is.na(z))]
bounds=function(y)y[,.(enrolled=.N,measured=sum(seen),observed_nonstunted=sum(z>= -2,na.rm=T),lower=mean(seen==1&z>= -2),upper=mean(seen==0|z>= -2)),site]
fwrite(bounds(y),'results/B1_bounds.csv')
wx=rbindlist(lapply(fread('../cohorts/results/weather_sources.csv')$file,function(f){
 j=jsonlite::fromJSON(paste0('../cohorts/',f))$daily
 data.table(site=gsub('_',' ',tools::file_path_sans_ext(basename(f))),day=as.IDate(j$time),temp=j$temperature_2m_max)}))
wx[,hot:=as.numeric(temp>quantile(temp,.95)),.(site,month(day))]
wx[,heat:=frollsum(hot,365,align='left')/10,site]
y=merge(y,wx[,.(site,dob=day,heat)],by=c('site','dob'),all.x=T)
rain=jsonlite::fromJSON('../cohorts/data/rain.json',simplifyVector=FALSE)
r=rbindlist(lapply(seq_along(rain),function(i){a=rain[[i]]$daily; data.table(site=fread('../cohorts/results/weather_sources.csv')$country[i],dob=as.IDate(unlist(a$time)),prec=frollsum(unlist(a$precipitation_sum),365,align='left')/100)}))
y=merge(y,r,by=c('site','dob'),all.x=T)
y=y[site!='Pakistan']
y[,':='(bw=as.numeric(bw),season=paste(site,month(dob)),yr=year(dob),bmonth=month(dob))]
y[,miss:=is.na(bw)];y[miss==T,bw:=median(y$bw,na.rm=T)]
stopifnot(!anyNA(y$heat),!anyNA(y$prec))
est=function(y,mode){
 y=copy(y)
 y[,wt:=1]
 if(mode!='complete'){
 pr=predict(glm(seen~site+sex+bw+miss+factor(yr)+factor(bmonth)+heat+prec,y,family=binomial()),type='response')
 y[,wt:=1/pr]
 if(mode=='trim')y[,wt:=pmin(wt,quantile(wt,.99))]
 }
 u=y[seen==1]
 m=feols(z~heat+prec+sex+age|season+yr,u,weights=~wt,notes=F)
 c(b=unname(coef(m)['heat']),n=nrow(u),ess=sum(u$wt)^2/sum(u$wt^2),maxwt=max(u$wt))
}
out=rbindlist(lapply(c('complete','weighted','trim'),function(j){
 co=est(y,j);omit=sapply(unique(y$site),function(s)est(y[site!=s],j)[1])
 se=sqrt(6/7*sum((omit-mean(omit))^2))
 data.table(method=j,beta=co[1],n=co[2],ess=co[3],maxwt=co[4],se=se,low=co[1]-qt(.975,6)*se,high=co[1]+qt(.975,6)*se)
}))
fwrite(out,'results/B1_weighted.csv');print(out)
