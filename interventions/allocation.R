# Uses the common campaign crosswalk and clinic records in spray.R
frontier=function(yr){
 a=s[round==yr]
 t0=year(a$opening[1])*12+month(a$opening[1])
 k=sort(unique(a$clinic))
 n=nrow(a)
 masks=0:(2^n-1)
 X=sapply(0:(n-1),function(i) as.numeric(bitwAnd(masks,2^i)>0))
 M=outer(a$clinic,k,'==')*a$target_spray
 Q=X%*%M
 used=rowSums(Q)
 reach=sweep(Q,2,colSums(M),'/')
 equity=rowMeans(reach)
 stopifnot(length(k)==7,max(used)==sum(a$target_spray),min(reach)==0,max(reach)==1)
 rbindlist(lapply(c(6,12),function(h){
 b=d[t<t0&t>=t0-h,.(cases=sum(cases_on),months=.N),village][match(k,village)]
 stopifnot(all(b$months==h),sum(b$cases)>0)
 score=drop(reach%*%b$cases)/sum(b$cases)
 rbindlist(lapply(c('start30','end30','start60'),function(window){
 actual=switch(window,start30=a$lag<30,end30=as.integer(a$date_end-a$opening)<30,start60=a$lag<60)
 cap=sum(a$target_spray[actual])
 ix=1+sum(actual*2^(0:(n-1)))
 stopifnot(used[ix]==cap)
 feasible=which(used<=cap)
 rbindlist(lapply(c(NA,0,.25,.5,.75,1),function(w){
 if(is.na(w)) i=ix else {
 u=(1-w)*score[feasible]+w*equity[feasible]
 ties=feasible[u>=max(u)-1e-12]
 i=ties[which.max(score[ties])]
 stopifnot((1-w)*score[i]+w*equity[i]>= (1-w)*score[ix]+w*equity[ix]-1e-10)
 }
 stopifnot(sum(a$target_spray[X[i,]==1])==used[i],used[i]<=cap)
 data.table(round=yr,months=h,window,rule=if(is.na(w))'observed' else 'optimised',weight=w,capacity=cap,used=used[i],feasible=length(feasible),prior_cases=sum(b$cases),case_share=score[i],mean_reach=equity[i],zero_clinics=sum(reach[i,]==0),villages=paste(a$village[X[i,]==1],collapse='|'))
 }))
 }))
 }))
}
fwrite(rbindlist(lapply(2015:2018,frontier)),'results/F4_priority.csv')
