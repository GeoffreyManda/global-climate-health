# Residence-based calibration of the A-series models. No individual identifiers.
library(data.table); library(splines)
setDTthreads(2)
.libPaths(c('data/library',.libPaths()))
if(!requireNamespace('read.dbc',quietly=T))stop('Install CRAN archive read.dbc 1.2.0 in data/library.')
parse=function(v)as.IDate(sprintf('%08d',as.integer(v)),format='%d%m%Y')
yearset=2022:2024
ensure=function(x,y){stopifnot(all(year(x)==y));x}
b=rbindlist(lapply(yearset,function(y){
 s=fread(paste0('data/sinasc',if(y==2022)''else y,'_sp.csv'),colClasses='character')
 s[,.(fetal=FALSE,end=ensure(parse(DTNASC),y),gw=as.integer(SEMAGESTAC),maternal=as.integer(IDADEMAE),singleton=GRAVIDEZ=='1',phase='live')]
}))
mort=rbindlist(lapply(yearset,function(y){
 s=fread(paste0('data/sim',if(y==2022)''else y,'_sp.csv'),colClasses='character')
 stopifnot(all(s$TIPOBITO=='2'))
 s[,.(death=ensure(parse(DTOBITO),y),birth=parse(DTNASC))]
}))
f=rbindlist(lapply(yearset,function(y){
 s=as.data.table(read.dbc::read.dbc(sprintf('data/DOFET%02d.ftp.dbc',y%%100),as.is=T))
 stopifnot(all(s$TIPOBITO=='1'))
 s[CODMUNRES=='355030',.(fetal=TRUE,end=ensure(parse(DTOBITO),y),gw=as.integer(SEMAGESTAC),maternal=as.integer(IDADEMAE),singleton=GRAVIDEZ=='1',phase=as.character(OBITOPARTO))]
}))
events=rbind(b,f)
events[,yr:=year(end)]
audit=events[,.(records=.N,known_gestation_22_45=sum(gw%between%c(22,45),na.rm=T),known_singleton=sum(singleton,na.rm=T),known_age_10_55=sum(maternal%between%c(10,55),na.rm=T)),by=.(yr,fetal)]
fwrite(audit,'results/registry_2022_24.csv')
print(audit)
mort[,age:=as.integer(death-birth)]
fwrite(mort[,.(deaths=.N,no_birthdate=sum(is.na(birth)),negative_calendar_age=sum(age<0,na.rm=T),calendar_age_0_27=sum(age%between%c(0,27),na.rm=T)),by=year(death)],'results/deaths_2022_24.csv')
readcov=function(p){
 x=jsonlite::read_json(p,simplifyVector=T)
 stopifnot(x$utc_offset_seconds==0)
 z=as.data.table(x$hourly)
 z[,stamp:=as.POSIXct(time,format='%Y-%m-%dT%H:%M',tz='UTC')]
 stopifnot(all(diff(as.numeric(z$stamp))==3600))
 z[,d:=as.IDate(format(stamp,tz='America/Sao_Paulo',format='%Y-%m-%d'))]
 z[,h:=as.integer(format(stamp,tz='America/Sao_Paulo',format='%H'))]
 z
}
w1=readcov('data/sp_utc.json')
w2=readcov('data/sp_23_24.json')
w=rbind(w1[d>=as.IDate('1991-01-01') & d<=as.IDate('2022-12-31')],w2[d>=as.IDate('2023-01-01')])
stopifnot(all(diff(as.numeric(w$stamp))==3600))
# d is the local calendar day on which the night ENDS at 06:00.
w[,d:=d+(h>=18)]
w=w[h>=18|h<6,.(tmin=min(temperature_2m),dew=mean(dew_point_2m),nh=.N),by=d][d%between%as.IDate(c('1991-01-02','2024-12-31'))]
stopifnot(all(w$nh%in%11:13),!anyNA(w))
cut=w[d%between%as.IDate(c('1991-01-02','2021-01-01')),quantile(tmin,.95,type=1)]
w[,talt:=pmin(tmin,pmax(tmin-1,cut))]
pm=readcov('data/sp_pm_2022_24.json')[,.(pm=mean(pm2_5),hp=.N),by=d][hp==24]
stopifnot(!anyNA(pm),min(pm$pm)>=0)
wx=merge(w,pm,by='d',all.x=T)
for(v in c('tmin','talt','dew','pm'))wx[,(paste0(v,'7')):=frollmean(get(v),7)]
stopifnot(!anyDuplicated(wx$d),all(diff(as.numeric(wx$d))==1))
fwrite(wx[d>=as.IDate('2021-01-01')],'results/observed_meteorology.csv')
# Logistic regression using at-risk and competing event counts. Direct grouped scores.
fit=function(X,y,n){
 stopifnot(all(y<=n),all(n>=0),sum(y)>0,!anyNA(X))
 beta=c(qlogis(sum(y)/sum(n)),rep(0,ncol(X)-1))
 for(k in 1:55){
  mu=plogis(drop(X%*%beta));info=crossprod(X,X*(n*mu*(1-mu)))
  step=solve(info,crossprod(X,y-n*mu))
  step=step/max(1,max(abs(X%*%step))/2)
  beta=beta+drop(step)
  if(max(abs(step))<1e-8)break
 }
 stopifnot(k<55,abs(sum(n*plogis(X%*%beta)-y))<.001)
 list(beta=beta,bread=solve(info),score=X*(y-n*plogis(drop(X%*%beta))))
}
season=function(x){
 x[,doy:=as.numeric(date-as.IDate('2022-01-01'))]
 x[, `:=`(trend=doy/365.25,s1=sin(2*pi*doy/365.25),c1=cos(2*pi*doy/365.25),s2=sin(4*pi*doy/365.25),c2=cos(4*pi*doy/365.25))]
 x
}
# Sandwich using score totals by date, preserving short-term autocorrelation.
hac=function(psi,days,L){
 m=rowsum(psi,as.integer(days),reorder=T)
 z=matrix(0,max(as.integer(days))-min(as.integer(days))+1,ncol(m))
 z[as.integer(rownames(m))-min(as.integer(days))+1,]=m
 S=crossprod(z)
 for(i in 1:L){
  a=crossprod(z[1:(nrow(z)-i),,drop=F],z[(i+1):nrow(z),,drop=F]);S=S+(a+t(a))*(1-i/(L+1))
 }
 S
}
# Analytic derivative of standardised discrete cumulative incidence.
# P(event type 1) = live. P(event type 2) = (1-live)*fetal|no live.
# Work with complete weather paths following cohort entry, never assign factual risk after the event.
calc=function(x,X,Y,m1,m2=NULL,kind='live',single=FALSE){
 p=plogis(drop(X%*%m1$beta)); q=if(is.null(m2))rep(0,length(p))else plogis(drop(Y%*%m2$beta))
 leaf=kind=='fetal'
 h=if(leaf)(1-p)*q else p
 out=if(single) x$at else x$startn
 # Same number of calendar intervals per hypothetical cohort.
 size=if(single)1L else uniqueN(x$t)
 stopifnot(nrow(x)%%size==0)
 T=matrix(h,size);S=matrix((1-p)*(1-q),size)
 surv=future=matrix(1,size,ncol(T))
 future[size,]=0
 if(size>1L){
  for(i in 2:size)surv[i,]=surv[i-1,]*S[i-1,]
  for(i in (size-1):1)future[i,]=T[i+1,]+S[i+1,]*future[i+1,]
 }
 g=as.vector(surv)*out/sum(out[seq.int(1,nrow(x),size)])
 F=as.vector(future)
 gradP=g*p*(1-p)*((if(leaf)-q else 1)-(1-q)*F)
 gradQ=g*(1-p)*q*(1-q)*((if(leaf)1 else 0)-F)
 list(risk=sum(h*g),grad=c(drop(crossprod(X,gradP)),if(!is.null(m2))drop(crossprod(Y,gradQ))else NULL))
}
pack=function(project,x,scenarios,psi,den,event,other,L=28L){
 v=hac(psi,x$date,L)
 v2=hac(psi,x$date,L*2L)
 out=rbindlist(lapply(names(scenarios),function(k){
  a=scenarios[[k]];b=scenarios[[1]]
  g=a$grad-b$grad;rd=a$risk-b$risk
  se=sqrt(drop(t(g)%*%v%*%g));se2=sqrt(drop(t(g)%*%v2%*%g))
  data.table(study=project,scenario=k,denominator=den,outcomes=event,competing=other,risk=a$risk,rd=rd,se_HAC28=se,se_HAC56=se2,low=rd-1.96*se,high=rd+1.96*se)
 }))
 out
}
neonatal=function(lag=2L,startday=3L){
 # Time zero at start of calendar day 3. Night beginning day 1 and ending day 2 precedes day 3.
 first=as.IDate('2022-01-01');last=as.IDate('2024-12-31')-27L
 births=b[end%between%c(first,last),.(live=.N),by=.(birth=end)]
 d=mort[birth%between%c(first,last)&age%between%c(0,27),.(events=.N),by=.(birth,age)]
 x=merge(CJ(birth=births$birth,age=0:27),births,by='birth')
 x=merge(x,d,by=c('birth','age'),all.x=T);x[is.na(events),events:=0L]
 setorder(x,birth,age)
 x[,at:=live-shift(cumsum(events),fill=0L),by=birth]
 stopifnot(all(x$at>=x$events))
 stopifnot(startday>=lag+1L)
 x=x[age>=startday];x[, `:=`(date=birth+age,t=age,expdate=birth+age+1L-lag)]
 x=merge(x,wx[,.(expdate=d,tmin,talt,dew)],by='expdate',all.x=T)
 setorder(x,birth,t);x[,startn:=at[1],by=birth]; x=season(x)
 X=model.matrix(~factor(age)+trend+s1+c1+s2+c2+factor(weekdays(date))+dew+tmin,x)
 Xa=X;Xa[,'tmin']=x$talt
 m=fit(X,x$events,x$at)
 cc=list(observed=calc(x,X,NULL,m),cool=calc(x,Xa,NULL,m))
 pack('A1',x,cc,m$score%*%m$bread,x[t==startday,sum(startn)],sum(x$events),0L)
}
pregnancy=function(id,offset=3L,unknown=FALSE,exclude_intra=FALSE){
 # Sensitivity retaining fetal records with unknown maternal age / plurality
 # by selecting all pregnancies versus primary complete-age singleton set.
 start=if(id=='A2')22L else 28L
 last=if(id=='A4')41L else 36L
 v=copy(events[gw%between%c(start,45)])
 if(exclude_intra)v=v[phase!='2'|is.na(phase)]
 if(!unknown)v=v[singleton==TRUE&maternal%between%c(10,55)]
 v[,origin:=end-7L*gw-offset]
 first_origin=as.IDate('2022-01-01')-7L*start+7L
 if(id=='A3')first_origin=as.IDate('2022-08-06')+8L-7L*start
 final_origin=as.IDate('2024-12-31')-328L
 v=v[origin%between%c(first_origin,final_origin)]
 v[,agegroup:=if(unknown)'all' else fifelse(maternal<25,'young',fifelse(maternal<35,'middle','older'))]
 v[,stratum:=.GRP,by=.(origin,agegroup)]
 v0=v[,.(startn=.N,origin=first(origin),agegroup=first(agegroup)),by=stratum]
 h=v[gw<=last,.(live=sum(!fetal),still=sum(fetal)),by=.(stratum,t=gw)]
 x=merge(CJ(stratum=v0$stratum,t=start:last),v0,by='stratum')
 x=merge(x,h,by=c('stratum','t'),all.x=T)
 x[is.na(live),`:=`(live=0L,still=0L)]
 setorder(x,stratum,t)
 x[,at:=startn-shift(cumsum(live+still),fill=0L),by=stratum]
 x[,date:=origin+t*7L]
 x=merge(x,wx[,.(date=d+1L,tmin=tmin7,talt=talt7,dew=dew7,pm=pm7)],by='date',all.x=T)
 setorder(x,stratum,t)
 x=season(x)
 stopifnot(all(x$at>=x$live+x$still),sum(x$live)==v[gw<=last&!fetal,.N],sum(x$still)==v[gw<=last&fetal,.N])
 if(id=='A3')stopifnot(all(is.finite(x$pm)))
 if(id=='A2')x[!t%between%c(23,28),talt:=tmin]
 if(id=='A3')x[t==28L,talt:=tmin]
 x[,palt:=ifelse(t==28L,pm,0.9*pm)]
 # Candidate joint shifts constrained by observed weeks in the same broad humidity and temperature range.
 if(id=='A3'){
  support=unique(x[t>28L,.(date,dew,tmin,talt,pm,palt)])
  stopifnot(!anyDuplicated(support$date))
  support[,ok:=vapply(seq_len(.N),function(i){
   j=abs(dew-dew[i])<=2 & abs(tmin-talt[i])<=1
   sum(j)>=10 && min(pm[j])<=palt[i] && max(pm[j])>=pm[i]
  },logical(1))]
  x[date%in%support[ok==FALSE,date],`:=`(talt=tmin,palt=pm)]
  if(offset==3L&&!unknown&&!exclude_intra)fwrite(support,'results/A3_joint_support.csv')
 }
 stopifnot(all(is.finite(x$tmin)),all(is.finite(x$dew)))
 rhs='trend+s1+c1+s2+c2+dew+tmin'
 if(!unknown)rhs=paste(rhs,'+agegroup')
 if(id=='A3')rhs=paste(rhs,'+pm+tmin:pm')
 X=model.matrix(as.formula(paste('~factor(t)+',rhs)),x)
 Y=model.matrix(as.formula(paste('~ns(t,3)+',rhs)),x)
 m1=fit(X,x$live,x$at)
 m2=fit(Y,x$still,x$at-x$live)
 scenario=function(heat=FALSE,poll=FALSE){
  a=X;b=Y
  if(heat){a[,'tmin']=x$talt;b[,'tmin']=x$talt}
  if(poll){a[,'pm']=x$palt;b[,'pm']=x$palt}
  if(id=='A3'){
   a[,'tmin:pm']=a[,'tmin']*a[,'pm']
   b[,'tmin:pm']=b[,'tmin']*b[,'pm']
  }
  calc(x,a,b,m1,m2,if(id=='A4')'fetal'else'live',id=='A4')
 }
 scenarios=list(observed=scenario(),cool=scenario(TRUE))
 if(id=='A3'){
  scenarios$pm=scenario(FALSE,TRUE)
  scenarios$both=scenario(TRUE,TRUE)
 }
 psi=cbind(m1$score%*%m1$bread,m2$score%*%m2$bread)
 out=pack(id,x,scenarios,psi,if(id=='A4')sum(x$at) else nrow(v),if(id=='A4')sum(x$still)else sum(x$live),if(id=='A4')sum(x$live)else sum(x$still))
 if(id=='A3'){
  g=scenarios$both$grad-scenarios$cool$grad-scenarios$pm$grad+scenarios$observed$grad
  diff=scenarios$both$risk-scenarios$cool$risk-scenarios$pm$risk+scenarios$observed$risk
  r=copy(out[1]);r[, `:=`(scenario='interaction',risk=NA_real_,rd=diff,se_HAC28=sqrt(drop(t(g)%*%hac(psi,x$date,28)%*%g)),se_HAC56=sqrt(drop(t(g)%*%hac(psi,x$date,56)%*%g)))]
  r[, `:=`(low=rd-1.96*se_HAC28,high=rd+1.96*se_HAC28)]
  out=rbind(out,r)
 }
 out[, `:=`(origins=uniqueN(x$origin),pregnancies=nrow(v),dates=uniqueN(x$date),first_origin=first_origin,final_origin=final_origin)]
 out
}
if(sys.nframe()==0){
 a=neonatal()
 fwrite(a,'results/A1_calendar_cohort.csv'); print(a)
 fwrite(rbindlist(list(primary=a,day4=neonatal(2L,4L),day4_lag=neonatal(3L,4L),day7=neonatal(2L,7L)),idcol='assumption'),'results/A1_sensitivity.csv')
 for(id in c('A2','A3','A4')){
  out=pregnancy(id)
  fwrite(out,paste0('results/',id,'_competing.csv'));print(out)
 }
}
