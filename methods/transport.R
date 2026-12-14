# Spatial extrapolation stress test only. Outcomes here are temperature summaries.
library(data.table);library(FNN)
setDTthreads(2)
v=fread('results/M4_station_holdout.csv')
# Combine Jan Mayen and Svalbard under the common reporting unit.
v[cc=='JN',cc:='SV']
v[,band:=cut(abs(lat),breaks=c(-1,23.436,66.564,90),labels=c('tropical','midlatitude','polar'))]
xyz=function(x){lat=x$lat*pi/180;lon=x$lon*pi/180;cbind(cos(lat)*cos(lon),cos(lat)*sin(lon),sin(lat))}
calc=function(x,group){
 g=x[[group]]
 rbindlist(lapply(unique(g),function(k){
   s=x[g!=k];test=x[g==k]
   a=get.knnx(xyz(s),xyz(test),k=5)
   w=1/pmax(a$nn.dist,1e-8)^2
   p=rowSums(matrix(s$t[a$nn.index],ncol=5)*w)/rowSums(w)
   data.table(validation=group,omitted=as.character(k),n=nrow(test),mae=mean(abs(p-test$t)),bias=mean(p-test$t),median_km=median(12742*asin(a$nn.dist[,1]/2)))
 }))
}
r=v[,rbind(calc(.SD,'cc'),calc(.SD,'band')),by=field]
stopifnot(sum(r$n)==2*nrow(v),all(is.finite(r$mae)))
print(r[,.(units=.N,n=sum(n),location_weighted_mae=weighted.mean(mae,n),group_weighted_mae=mean(mae)),by=.(field,validation)])
fwrite(r,'results/M3_spatial_holdout.csv')
