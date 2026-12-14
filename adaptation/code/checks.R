source("code/estimators.R")
set.seed(20261214)
fail=function(expr)stopifnot(inherits(try(force(expr),silent=T),"try-error"))
# Synthetic checks only; generated in memory. All decisions have follow-up.
d=CJ(cluster=as.character(1:20),episode=1:50)
d[, `:=`(cluster=factor(cluster),season=factor(1+episode%%2),fold=1+episode%%5,decision=.I,forecast=rnorm(.N),pre_rate=rnorm(.N),n=500,eligible=1,active=0,present=1,linked28=1,scheduled=500,youngest=18,time0=0,last_covariate=-1)]
d[,A:=rbinom(.N,1,plogis(.2*forecast))]
d[,y:=rbinom(.N,n,plogis(-3+.1*forecast-.2*A))]
covars=c("cluster","season","forecast","pre_rate")
for(id in c("E1","E3","E4")){
 z=initiation(d,id,covars)
 expected=(plogis(-3)-plogis(-3.2))*if(id=="E4")10000 else 1e5
 stopifnot(abs(z$estimate$prevented/expected-1)<.25,nrow(z$balance)==4)
 fail(initiation(copy(d)[1,last_covariate:=2],id,covars))
}
fail(initiation(copy(d)[1,active:=1],"E1",covars))
fail(initiation(copy(d)[1,linked28:=0],"E3",covars))
fail(initiation(copy(d)[1,scheduled:=600],"E4",covars))
panel=CJ(site=1:6,year=1:9)
panel[, `:=`(adopt=c(3,3,5,6,0,0)[site],weight=1,source_standard="common",verified=1)]
panel[,rate:=100+year+site-6*(year>=adopt&adopt>0)]
dif=staggered(panel)
stopifnot(all(dif[lag>=0,prevented]==6),all(dif[lag==-2,prevented]==0))
fail(staggered(copy(panel)[1,verified:=0]))
tc=travel(data.table(births=c(3,2,1),hot=1,disrupted=0,quintile=1,minutes=c(61,60,NA)))
stopifnot(tc[cut==60,unknown]==1,tc[cut==60,known_share_beyond]==.6)
f=data.table(location="fixture",population=1e6,baseline=50,age="all",year=2004,model="x",draw=1,member=c(1,2,1),experiment=c("historical","historical","natural"),heat=c(5,7,3),cold=c(3,3,4))
stopifnot(attribution(f)$net==2);fail(attribution(f[1:2]))
g=CJ(climate=0:1,demography=0:1,adapt=0:1)
g[, `:=`(location="dummy",age="all",model="x",ssp="a",period="p",draw=1,population=1e5,outside=0,deaths=10+climate+2*demography-3*adapt+6*climate*demography)]
dec=decompose(g)
stopifnot(all(dec$climate_share==4),all(dec$demographic_share==5),all(dec$adaptation_share== -3))
fail(decompose(g[-1]))
stopifnot(sdg(data.table(location="a",scenario="s",draw=1,pneonatal=.012,ppost_conditional=.0131))$p_above_under5==0)
a=CJ(t=0:10,draw=1:2)
a[, `:=`(location="a",programme="x",horizon=10,currency_year="synthetic",intervention_cost=as.numeric(t<10),care_cost=0,societal_extra=0,dalys_averted=(draw==1)*2*(t<10))]
s=economic(a,1)$summary
stopifnot(all(s[discount==0,evpi]==5),all(s$p_cost_effective==.5),all(s$mean_five_year_budget==5))
fail(economic(a[-1],1))
p=CJ(option=c("A","B"),group=c("low","high"))
p[, `:=`(people=100,health=ifelse(group=="low",5,15),gain=ifelse(group=="low"&option=="A",5,ifelse(group=="high"&option=="B",6,0)),displaced=0,spend=10,prerequisite="-",current=as.integer(option=="A"))]
t=portfolio(p,10)
stopifnot(t[max_net==TRUE,selection]=="B",t[max_ede==TRUE,selection]=="A",nrow(t)==3)
fail(portfolio(p,5))
cat("Passed E1–E4 and F1–F4 synthetic estimator checks and rejection tests. No observed effects estimated.\n")
