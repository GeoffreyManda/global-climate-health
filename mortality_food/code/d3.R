source('code/link.R');library(fixest);setFixest_nthreads(2)
w=weather()
stations=unique(w[,.(station,lat,lon)])
x=fread(cmd="gzip -dc data/WFP/*.csv.gz|LC_ALL=C awk 'NR==1 || !/^package,/'",colClasses=c(market='character',item='character'))
x=x[month>='1991-01' & month<='2025-12' & category=='cereals and tubers']
x[, `:=`(yr=as.integer(substr(month,1,4)),mo=as.integer(substr(month,6,7)),marketid=.GRP),by=.(package,market)]
x[,t:=12*yr+mo]
coord=unique(x[,.(marketid,lat,lon)])
coord=coord[marketid %in% coord[,.N,by=marketid][N==1,marketid]]
coord=cbind(coord,near(coord,stations))
x=merge(x,coord[km<=100,.(marketid,station,km)],by='marketid')
x=x[,.(price=median(price)),by=.(marketid,package,item,currency,t,mo,station,km)]
x[,series:=.GRP,by=.(marketid,item,currency)]
setkey(x,series,t)
for(h in c(-3,-2,-1,0:6)){
 x[,paste0('p',h):=x[.(series,t+h),price]]
}
x=merge(x,w[,.(station,t,anom,hot)],by=c('station','t'))
x=x[complete.cases(x)&(hot==1|abs(anom)<=.5)]
x[, `:=`(national=.GRP),by=.(package,currency,item,t)]
x[,local:=.GRP,by=.(series,mo)]
fwrite(x[,.(records=.N,markets=uniqueN(marketid),stations=uniqueN(station),extreme=sum(hot),first=min((t-1)%/%12),last=max((t-1)%/%12)),by=package],'results/D3_linked.csv')
out=list()
for(k in c(50,100))for(h in c(-3,-2,0:6)){
 x[,delta:=log(get(paste0('p',h)))-log(get('p-1'))]
 fit=feols(delta~hot|local+national,x[km<=k],vcov=~station+t,notes=FALSE)
 keep=x[km<=k][obs(fit)]
 out[[length(out)+1]]=data.table(km=k,h=h,log_change=coef(fit)['hot'],se=se(fit)['hot'],observations=nobs(fit),hot_records=sum(keep$hot),stations=uniqueN(keep$station),markets=uniqueN(keep$marketid),packages=uniqueN(keep$package))
}
out=rbindlist(out);fwrite(out,'results/D3_local_prices.csv');print(out[h==6])
