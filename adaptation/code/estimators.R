library(data.table)
setDTthreads(2)
# Refuse silent deletion. Columns are intentionally harmonised, not raw registry fields.
require_fields=function(d,cols){
 if(!nrow(d)||length(setdiff(cols,names(d)))||anyNA(d[,..cols]))stop("Incomplete input: ",paste(cols,collapse=", "))
 for(n in cols)if(is.numeric(d[[n]])&&!all(is.finite(d[[n]])))stop("Non-finite ",n)
}
# Cross-fitted one-step marginal risk differences for initiation contrasts E1, E3, E4.
# One row per eligible decision with outcome count y, at-risk n. pscore fitted at decision level.
# fold must keep dependence groups together. For E1 use weather episodes as folds.
initiation=function(d,id,covars,trim=0){
 d=copy(as.data.table(d)); require_fields(d,c("decision","fold","cluster","episode","A","y","n","time0","last_covariate","eligible",covars))
 stopifnot(id%in%c("E1","E3","E4"), !anyDuplicated(d$decision),all(d$time0>=d$last_covariate),all(d$eligible==1),
           all(d$n>0 & d$y>=0 & d$y<=d$n),all(d$A%in%0:1),uniqueN(d$fold)>=2,trim>=0,trim<.5,
           all(d[,uniqueN(fold),by=episode]$V1==1))
 # E1 requires within-jurisdiction, within-season comparisons.
 if(id=="E1"){
  require_fields(d,c("season","active","forecast","pre_rate"))
  stopifnot(all(d$active==0),all(d[,uniqueN(A),by=.(cluster,season)]$V1==2),all(c("cluster","season","forecast","pre_rate")%in%covars))
 }
 if(id=="E3"){require_fields(d,c("linked28","present"));stopifnot(all(d$linked28==1&d$present==1))}
 if(id=="E4"){require_fields(d,c("youngest","scheduled"));stopifnot(all(d$youngest>=18 & d$n==d$scheduled))}
 d[,risk:=y/n]
 out=rbindlist(lapply(unique(d$fold),function(j){
   tr=d[fold!=j]; te=d[fold==j]
   if(uniqueN(tr$A)!=2)stop("Both interventions required in each training set")
   g=glm(reformulate(covars,"A"),family=binomial(),data=tr)
   fit=glm(reformulate(c("A",covars),"risk"),family=quasibinomial(),weights=n,data=tr)
   if(!g$converged||!fit$converged||anyNA(coef(g))||anyNA(coef(fit)))stop("Nonidentified regression")
   te[,p:=predict(g,te,type="response")]
   for(a in 0:1){
     nd=copy(te); nd[,A:=a]
     te[,(paste0("m",a)):=predict(fit,nd,type="response")]
   }
   te
 }))
 if(any(out$p<1e-6|out$p>1-1e-6))stop("Near-deterministic assignment; redesign comparison")
 out[,prop:=pmin(1-trim,pmax(trim,p))]
 out[, `:=`(r0=m0+(1-A)*(risk-m0)/(1-prop),r1=m1+A*(risk-m1)/prop,iw=n*ifelse(A==1,1/prop,1/(1-prop)))]
 scale=if(id=="E4")10000 else 100000
 est=out[,.(decisions=.N,denominator=sum(n),under0=weighted.mean(r0,n),under1=weighted.mean(r1,n),min_p=min(p),max_p=max(p),effective_decisions=sum(iw)^2/sum(iw^2))]
 est[,prevented:=(under0-under1)*scale]
 # Two-way cluster sandwich with intersections removed. Flag small cluster counts.
 out[,influence:=n*(scale*(r0-r1)-est$prevented)/sum(n)]
 ss=function(k)sum(out[,sum(influence),by=k]$V1^2)
 v=ss("cluster")+ss("episode")-ss(c("cluster","episode"))
 est[, `:=`(se=if(v>0)sqrt(v) else NA_real_,clusters=uniqueN(out$cluster),episodes=uniqueN(out$episode))]
 est[, `:=`(ci_low=prevented-1.96*se,ci_high=prevented+1.96*se)]
 bal=rbindlist(lapply(covars,function(nm){
  if(!is.numeric(out[[nm]]))return(NULL)
  out[,.(variable=nm,unweighted=weighted.mean(get(nm),n),weighted=weighted.mean(get(nm),iw)),by=A]
 }))
 list(estimate=est,balance=bal)
}
# E2 requires rates already standardised to a common heat distribution.
staggered=function(panel){
 d=copy(as.data.table(panel));require_fields(d,c("site","year","adopt","verified","rate","weight","source_standard"))
 stopifnot(!anyDuplicated(d,by=c("site","year")),all(d$verified==1),uniqueN(d$source_standard)==1,all(d$weight>0),all(d[,uniqueN(adopt),by=site]$V1==1))
 rbindlist(lapply(sort(unique(d[adopt>0,adopt])),function(g)rbindlist(lapply(c(-2L,0:2),function(k){
   base=d[year==g-1,.(site,adopt,b=rate,w=weight)]
   z=merge(base,d[year==g+k,.(site,rate)],by="site")
   z=z[adopt==g|adopt==0|adopt>max(g,g+k)]
   z[,treated:=as.integer(adopt==g)]
   if(uniqueN(z$treated)<2)return(data.table(cohort=g,lag=k,treated_n=sum(z$treated),controls=sum(1-z$treated),prevented=NA_real_))
   z[,diff:=rate-b]
   data.table(cohort=g,lag=k,treated_n=sum(z$treated),controls=sum(1-z$treated),prevented=z[treated==0,weighted.mean(diff,w)]-z[treated==1,weighted.mean(diff,w)])
 }))))
}
# E3 geographical extension: missing services retained as unknown.
travel=function(x){
 d=as.data.table(x);require_fields(d,c("births","hot","disrupted","quintile"))
 stopifnot(all(d$births>=0),all(is.na(d$minutes)|d$minutes>=0),all(d$quintile%in%1:5))
 rbindlist(lapply(c(30,60,120),function(cut)d[hot==1,.(cut=cut,births=sum(births),unknown=sum(births[is.na(minutes)]),known_share_beyond=if(sum(births[!is.na(minutes)])>0)weighted.mean(minutes>cut,births,na.rm=T) else NA_real_),by=.(quintile,disrupted)]))
}
# F1: inputs are annual deaths integrated from the distributed lag response, carried by member.
attribution=function(x){
 d=copy(as.data.table(x)); key=c("location","age","year","model","draw")
 require_fields(d,c(key,"member","experiment","population","baseline","heat","cold"))
 stopifnot(!anyDuplicated(d,by=c(key,"experiment","member")),all(d$population>0),
   all(d$experiment%in%c("historical","natural")),all(d[,uniqueN(experiment),by=key]$V1==2),
   all(d[,uniqueN(population),by=key]$V1==1),all(d[,uniqueN(baseline),by=key]$V1==1))
 z=d[,.(heat=mean(heat),cold=mean(cold),members=.N,pop=first(population)),by=c(key,"experiment")]
 z=z[,.(heat=heat[experiment=="historical"]-heat[experiment=="natural"],cold=cold[experiment=="historical"]-cold[experiment=="natural"],n_historical=members[experiment=="historical"],n_natural=members[experiment=="natural"],population=first(pop)),by=key]
 z[, `:=`(net=heat+cold,per100k=1e5*(heat+cold)/population)][]
}
# F2: eight factorial scenarios for each combination of SSP, period, draw and model.
decompose=function(x){
 d=copy(as.data.table(x));k=c("location","age","model","ssp","period","draw")
 require_fields(d,c(k,"climate","demography","adapt","deaths","population","outside"))
 stopifnot(all(d$population>0),all(d$deaths>=0),all(d$outside>=0&d$outside<=1),
   all(unlist(d[,.(climate,demography,adapt)])%in%0:1))
 d[,idx:=1L+4L*climate+2L*demography+adapt]
 stopifnot(all(d[,.N,by=k]$N==8),!anyDuplicated(d,by=c(k,"idx")))
 shapley=function(y){
   out=sapply(c(4L,2L,1L),function(bit){
    m=(0:7)[bitwAnd(0:7,bit)==0]
    sum((y[1+m+bit]-y[1+m])*c(2,1,1,2)/6)
   })
   stopifnot(abs(sum(out)-(y[8]-y[1]))<1e-7*max(1,max(abs(y))))
   c(y[1],y[8],out)
 }
 d[order(idx),{
  mat=rbind(shapley(deaths),shapley(1e5*deaths/population))
  data.table(measure=c("annual_deaths","rate_100k"),reference=mat[,1],future=mat[,2],climate_share=mat[,3],demographic_share=mat[,4],adaptation_share=mat[,5],max_outside=max(outside))
 },by=k]
}
sdg=function(x){
 d=as.data.table(x);require_fields(d,c("location","scenario","draw","pneonatal","ppost_conditional"))
 stopifnot(all(d$pneonatal>=0&d$pneonatal<=1&d$ppost_conditional>=0&d$ppost_conditional<=1),!anyDuplicated(d,by=c("location","scenario","draw")))
 d[,.(p_above_neonatal=mean(pneonatal>.012),p_above_under5=mean(pneonatal+(1-pneonatal)*ppost_conditional>.025)),by=.(location,scenario)]
}
# F3: incremental stream supplied by paired intervention/comparator cohorts.
# Exposure years 1:10, annual rows from t=0 to declared lifetime horizon, annual incremental costs and health.
economic=function(x,thresholds,rates=c(0,.03,.05)){
 d=copy(as.data.table(x));k=c("location","programme","draw","currency_year")
 require_fields(d,c(k,"t","horizon","intervention_cost","care_cost","societal_extra","dalys_averted"))
 stopifnot(all(d$t>=0 & d$t==floor(d$t)),all(d$horizon>=10),all(thresholds>0),all(rates>=0),
   !anyDuplicated(d,by=c(k,"t")),all(d[,uniqueN(horizon)==1 && min(t)==0&&max(t)==horizon[1]&&.N==1+horizon[1],by=k]$V1))
 d[,budget:=intervention_cost+care_cost]
 v=rbindlist(lapply(rates,function(r)d[,.(discount=r,health=sum(dalys_averted/(1+r)^t),public=sum(budget/(1+r)^t),societal=sum((budget+societal_extra)/(1+r)^t),five_year_budget=sum(budget[t<5])),by=k]))
 v=melt(v,id.vars=c(k,"discount","health","five_year_budget"),variable.name="perspective",value.name="cost")
 v=rbindlist(lapply(thresholds,function(w)copy(v)[, `:=`(threshold=w,nmb=w*health-cost,break_even_dalys=cost/w)]))
 s=v[,.(draws=.N,mean_nmb=mean(nmb),p_cost_effective=mean(nmb>0),evpi=mean(pmax(nmb,0))-max(0,mean(nmb)),mean_cost=mean(cost),mean_dalys=mean(health),mean_five_year_budget=mean(five_year_budget)),by=.(location,programme,currency_year,perspective,threshold,discount)]
 list(draws=v,summary=s)
}
# F4 exact enumeration of a small portfolio. One row per incremental tranche and group.
portfolio=function(x,budget,epsilon=1){
 d=copy(as.data.table(x));require_fields(d,c("option","group","people","health","gain","displaced","spend","prerequisite","current"))
 stopifnot(budget>=0,epsilon>=0,all(d$people>0&d$health>0&d$spend>=0),all(d$current%in%0:1),
   !anyDuplicated(d,by=c("option","group")),all(d[,uniqueN(people)==1&&uniqueN(health)==1,by=group]$V1),
   all(d[,uniqueN(spend)==1&&uniqueN(prerequisite)==1&&uniqueN(current)==1,by=option]$V1))
 ops=unique(d[,.(option,spend,prerequisite,current)])
 groups=unique(d[,.(group,people,health)])
 n=nrow(ops)
 stopifnot(n<=16,nrow(d)==n*nrow(groups),all(ops$prerequisite%in%c("-",ops$option)))
 sets=rbindlist(lapply(0:(2^n-1),function(mask){
  chosen=ops[as.logical(as.integer(intToBits(mask)[1:n]))]
  cost=sum(chosen$spend)
  if(cost>budget||any(!chosen$prerequisite%in%c("-",chosen$option)))return(NULL)
  g=copy(groups);g[,delta:=0]
  if(nrow(chosen))g[d[option%in%chosen$option,.(add=sum(gain-displaced)),by=group],on="group",delta:=i.add]
  g[,h:=health+delta/people]
  if(min(g$h)<=0)stop("Undefined equally distributed equivalent health")
  ede=if(epsilon==1)exp(weighted.mean(log(g$h),g$people)) else weighted.mean(g$h^(1-epsilon),g$people)^(1/(1-epsilon))
  data.table(selection=if(nrow(chosen))paste(chosen$option,collapse="+") else "none",spend=cost,net_health=sum(g$delta),absolute_gap=diff(range(g$h)),ede=ede,current=setequal(chosen$option,ops[current==1,option]))
 }))
 stopifnot(sum(sets$current)==1)
 sets[, `:=`(max_net=net_health==max(net_health),max_ede=ede==max(ede))]
 sets[]
}
