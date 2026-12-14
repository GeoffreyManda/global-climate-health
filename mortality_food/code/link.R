library(data.table);setDTthreads(2)
weather=function(){
 w=fread(cmd='gzip -dc data/monthly.csv.gz')
 stopifnot(!anyDuplicated(w,by=c('station','yr','mo')),all(abs(w$lat)<=90),all(abs(w$lon)<=180))
 clim=w[yr<=2020,.(n=.N,mu=mean(temp),sig=sd(temp),p95=quantile(temp,.95,type=1)),by=.(station,mo)][n>=20 & sig>0]
 full=clim[,.N,by=station][N==12,station]
 w=merge(w[station%in%full],clim,by=c('station','mo'))
 w[, `:=`(anom=(temp-mu)/sig,hot=as.integer(temp>p95),t=12*yr+mo)]
 w
}
near=function(x,stations){
 xyz=function(z){
  la=z$lat*pi/180;lo=z$lon*pi/180
  cbind(cos(la)*cos(lo),cos(la)*sin(lo),sin(la))
 }
 g=xyz(stations)
 a=xyz(x);indices=split(seq_len(nrow(a)),ceiling(seq_len(nrow(a))/100))
 m=unlist(lapply(indices,function(j)max.col(tcrossprod(a[j,,drop=FALSE],g),ties.method='first')),use.names=FALSE)
 data.table(station=stations$station[m],km=2*6371*asin(pmin(1,sqrt(rowSums((a-g[m,])^2))/2)))
}
