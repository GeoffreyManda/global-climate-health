library(data.table)
setDTthreads(2)
validate=function(x,fields,key){
 stopifnot(is.data.table(x),all(fields%in%names(x)),!anyNA(x[,..fields]),!anyDuplicated(x[,..key]))
}
# C2: Seven complete days following an observed exposure day, within location.
C2=function(x){
 validate(x,c('date','cvd','all_death','population','heat','pm25','holiday'), 'date')
 stopifnot(all(diff(x$date)==1),all(x$cvd<=x$all_death),all(x$pm25>=0),all(x$population>0))
 x=copy(x)
 x[, `:=`(future_cases=shift(frollsum(cvd,7,align='left'),type='lead'),
          denom=shift(frollmean(population/1e5,7,align='left'),type='lead'),t=.I,dow=factor(weekdays(date)))]
 x=x[!is.na(future_cases)]
 args=expand.grid(heat=quantile(x$heat,c(.5,.95)),pm25=quantile(x$pm25,c(.5,.95)))
 # Require observations within 0.4 SD of each requested joint contrast.
 support=apply(args,1,function(z)sum(abs(x$heat-z[1])<.4*sd(x$heat)&abs(x$pm25-z[2])<.4*sd(x$pm25)))
 stopifnot(all(support>=10))
 m=mgcv::gam(future_cases~te(heat,pm25,k=c(5,5))+s(t,k=6*uniqueN(year(x$date)))+dow+holiday+
             offset(log(denom)),data=x,family=quasipoisson(),method='REML')
 rates=apply(args,1,function(z)mean(predict(m,transform(x,heat=z[1],pm25=z[2],denom=1),type='response')))
 c(reference=rates[1],heat_delta=rates[2]-rates[1],pm_delta=rates[3]-rates[1],
   joint_delta=rates[4]-rates[1],additive_interaction=sum(rates*c(1,-1,-1,1)),min_support=min(support))
}
# C3: each row is a fully observed 30-day episode. death_before is a competing first event.
C3=function(x){
 validate(x,c('id','date','age','site','conditions','heat','prior_days','observed','admission_day','death_day','frailty'),c('id','date'))
 stopifnot(all(x$age>=65),all(x$prior_days>=365),all(x$observed==1),all(x$heat%in%0:1),
           all(x$admission_day>=1&x$death_day>=1),!any(x$admission_day==x$death_day & x$death_day<=30))
 x=copy(x)
 x[, `:=`(group=pmin(conditions,2),season=factor(month(date)),
            death30=as.numeric(death_day<=30),event=factor(fifelse(death_day<admission_day&death_day<=30,'death_before',fifelse(admission_day<=30,'admit','none'))))]
 x[,{
  stopifnot(uniqueN(heat)==2,uniqueN(event)==3)
  m=nnet::multinom(event~heat+age+frailty+factor(site)+season,data=.SD,trace=FALSE,maxit=500)
  d=glm(death30~heat+age+frailty+factor(site)+season,data=.SD,family=binomial())
  stopifnot(m$convergence==0,d$converged)
  p=function(a)mean(predict(m,transform(.SD,heat=a),type='probs')[,'admit'])
  q=function(a)mean(predict(d,transform(.SD,heat=a),type='response'))
  .(records=.N,admission_rd=p(1)-p(0),death_rd=q(1)-q(0))
 },by=group]
}
# D1: blocks ending 15 days before interview, inclusive of days 15 and 28.
D1=function(x){
 validate(x,c('id','stratum','psu','weight','age','interview','start','end','heat','water','sanitation','rain','wealth','locality','diarrhoea'), 'id')
 stopifnot(all(x$age%in%0:59),all(x$weight>0),all(x$interview-x$start==28),all(x$interview-x$end==15),all(x$heat%in%0:1))
 x=copy(x);x[,season:=factor(month(interview))]
 des=survey::svydesign(ids=~psu,strata=~stratum,weights=~weight,data=x,nest=TRUE)
 fit=survey::svyglm(diarrhoea~heat*(water+sanitation)+splines::ns(age,3)+rain+wealth+factor(locality)+season,des,family=quasibinomial())
 stopifnot(!anyNA(coef(fit)))
 x[,{
  p=function(v)weighted.mean(as.numeric(predict(fit,transform(.SD,heat=v,water=watergroup,sanitation=sangroup),type='response',se.fit=FALSE)),weight)
  .(rd=p(1)-p(0),n=.N)
 },by=.(watergroup=water,sangroup=sanitation)]
}
# D2: complete documented district-day trajectories with start-of-day actions.
D2=function(x){
 fields=c('district','trial','day','spray','scheduled','cases','py','tests','forecast','resistance','nets','staff','stock','history','coverage')
 validate(x,fields,c('district','trial','day'));x=copy(x);setorder(x,district,trial,day)
 stopifnot(all(x$tests>=x$cases),all(x$py>0),all(x$scheduled%in%0:179),
  all(x[,.(ok=identical(as.integer(day),0:179)&&sum(spray)<=1&&uniqueN(scheduled)==1),by=.(district,trial)]$ok))
 x[,prior:=shift(cumsum(spray),fill=0),by=.(district,trial)]
 # Conditional probability of starting today, among those not yet started.
 pool=x[prior==0&day<=pmax(scheduled,29)]
 m=glm(spray~splines::ns(day,3)+I(day==scheduled)+forecast+resistance+nets+staff+stock+history+coverage,data=pool,family=binomial())
 stopifnot(m$converged)
 x[,p:=predict(m,newdata=x,type='response')]
 rbindlist(lapply(c('signal30','calendar'),function(g){
  z=copy(x)
  # A 30-day grace period includes day zero. Calendar policy requires an exact recorded date.
  z[,req:=if(g=='signal30') fifelse(day==29 & prior==0,1,-1) else fifelse(day<scheduled,0,fifelse(day==scheduled,1,-1))]
  z[,keep:=cummin(as.numeric(req==-1|req==spray)),by=.(district,trial)]
  z[,prob:=fifelse(req==-1,1,fifelse(req==1,p,1-p))]
  stopifnot(all(z[keep==1,prob]>0))
  z[,w:=cumprod(1/pmax(prob,1e-12)),by=.(district,trial)]
  z=z[keep==1]
  stopifnot(uniqueN(z$day)==180)
  # Standardise counts to the original day-specific person-time, retaining grace-period outcomes.
  a=z[,.(rate=sum(w*cases)/sum(w*py),pos=sum(w*cases)/sum(w*tests),ess=sum(w)^2/sum(w^2)),by=day]
  a[x[,.(denom=sum(py)),by=day],denom:=i.denom,on='day']
  data.table(strategy=g,rate_1000=1000*weighted.mean(a$rate,a$denom),expected_cases=sum(a$denom*a$rate),positivity=mean(a$pos),min_effective_trials=min(a$ess),max_weight=max(z$w))
 }))
}
# D3: nutrient matrix rows match constraints, columns match products. Units per edible kg.
basket=function(price,grams,edible,cpi,nutrients,lower,upper,cap){
 stopifnot(ncol(nutrients)==length(price),length(grams)==length(price),length(edible)==length(price),length(cpi)==1,cpi>0,
   nrow(nutrients)==length(lower),length(lower)==length(upper),length(cap)==length(price),all(price>0),all(grams>0),all(edible>0&edible<=1))
 cost=price*1000/(grams*edible*cpi)
 fit=lpSolve::lp('min',cost,rbind(nutrients,nutrients,diag(length(cost))),
   c(rep('>=',length(lower)),rep('<=',length(upper)+length(cap))),c(lower,upper,cap))
 if(fit$status==2)return(NA_real_)
 stopifnot(fit$status==0,all(nutrients%*%fit$solution>=lower-1e-6),all(nutrients%*%fit$solution<=upper+1e-6))
 fit$objval
}
D3=function(x){
 validate(x,c('market','month_index','origin','cost','heat','rain','conflict'),c('market','month_index'))
 x=copy(x);setorder(x,market,month_index)
 stopifnot(all(x$cost>0),all(x[,.(ok=all(diff(month_index)==1)),by=market]$ok))
 rbindlist(lapply(c(-3,-2,0:6),function(h){
   x[,delta:=shift(log(cost),abs(h),type=if(h<0)'lag' else 'lead')-shift(log(cost)),by=market]
   m=fixest::feols(delta~heat+rain+conflict|market+month_index,x,vcov=~market+origin,notes=FALSE)
   stopifnot('heat'%in%names(coef(m)))
   data.table(h=h,n=nobs(m),log_difference=coef(m)['heat'],se=fixest::se(m)['heat'])
 }))
}
# D4: baseline heat class high (1) versus typical (0); dietary mediator intervention draws
# from typical-season conditional distribution given the same post-shock income and illness.
D4=function(x){
 validate(x,c('id','age','weight','enrol','plant','harvest','dietdate','visit','heat','wealth','rain','income','ill','death','dead_before_diet'), 'id')
 stopifnot(all(x$age%in%6:35),all(x$weight>0),all(x$enrol<x$plant & x$plant<x$harvest & x$harvest<x$dietdate & x$dietdate<x$visit),
           all(x$visit-x$harvest>=166 & x$visit-x$harvest<=196),all(x$death%in%0:1))
 x=copy(x)
 stopifnot(all(x$dead_before_diet<=x$death),!anyNA(x[dead_before_diet==0,diet]),!anyNA(x[death==0,wasted]))
 x[,failure:=ifelse(death==1,1,wasted)]
 early=if(any(x$dead_before_diet==1))glm(dead_before_diet~income+ill+heat+wealth+rain+age,x,family=quasibinomial(),weights=weight) else NULL
 late=x[dead_before_diet==0]
 f1=lm(income~heat+wealth+rain+age,x,weights=weight)
 f2=glm(ill~income+heat+wealth+rain+age,x,family=quasibinomial(),weights=weight)
 f3=lm(diet~ill+income+heat+wealth+rain+age,late,weights=weight)
 f4=glm(failure~heat*diet+ill+income+wealth+rain+age,late,family=quasibinomial(),weights=weight)
 fd=glm(death~heat*diet+ill+income+wealth+rain+age,late,family=quasibinomial(),weights=weight)
 fw=glm(wasted~heat*diet+ill+income+wealth+rain+age,x[death==0],family=quasibinomial(),weights=weight)
 risk=function(a,b){
  u=copy(x);u[,heat:=a];u[,income:=predict(f1,u)+resid(f1)]

  # integrate over illness by enumerating each state
  pi=predict(f2,u,type='response')
  mat=Reduce('+',lapply(0:1,function(i){
   z=copy(u);z[,ill:=i]
   pe=if(is.null(early))0 else predict(early,z,type='response')
   z[,diet:=predict(f3,transform(z,heat=b))+rep_len(resid(f3),.N)]
   pdeath=predict(fd,z,type='response')
   cbind(composite=pe+(1-pe)*predict(f4,z,type='response'),death=pe+(1-pe)*pdeath,alive_wasted=(1-pe)*(1-pdeath)*predict(fw,z,type='response'))*if(i==1)pi else (1-pi)
  }))
  apply(mat,2,weighted.mean,w=x$weight)
 }
 rbind(observed=risk(x$heat,x$heat),typical=risk(0,0),shift_diet=risk(x$heat,0))
}
