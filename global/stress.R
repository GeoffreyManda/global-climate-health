library(data.table);library(fixest)
setFixest_nthreads(1)
x=fread('results/nutrition_panel.csv')
x=merge(x,fread('results/D3_annual.csv')[,.(iso3,yr,station=t)],by=c('iso3','yr'),all.x=T)
res=list()
for(k in c('price','share')){
 y=x[is.finite(get(k))]
 for(test in c('grid_all','grid_common','station_common','grid_no_station','grid_first_difference','grid_both_clocks','grid_single_cell_excluded','grid_pretrend','grid_exclude_2020_21')){
 u=copy(y)
 tr='anom'
 if(test%in%c('grid_common','station_common'))u=u[is.finite(station)]
 if(test=='station_common')tr='station'
 if(test=='grid_no_station')u=u[!is.finite(station)]
 if(test=='grid_exclude_2020_21')u=u[!yr%in%2020:2021]
 if(test=='grid_single_cell_excluded')u=u[iso3%in%fread('results/area_weights.csv')[,.(mx=max(wt)),iso3][mx<.5,iso3]]
 if(test=='grid_first_difference'){
 setorder(u,iso3,yr)
 u[,':='(diff=get(k)-shift(get(k)),danom=anom-shift(anom),gap=yr-shift(yr)),iso3]
 u=u[gap==1]
 tr='danom'}
 if(test=='grid_pretrend')tr='future'
 formula=if(test=='grid_first_difference')'diff~danom|yr' else paste(k,'~',tr,ifelse(test=='grid_both_clocks','+future',''),'|iso3+yr')
 m=feols(as.formula(formula),u,vcov=~iso3,notes=F)
 ci=confint(m)
 res[[length(res)+1]]=data.table(outcome=k,test=test,n=nobs(m),areas=uniqueN(u$iso3[obs(m)]),term=names(coef(m)),estimate=as.numeric(coef(m)),lo=ci[,1],hi=ci[,2])
 }}
fwrite(rbindlist(res),'results/D3_checks.csv')
comparisons=list()
for(k in c('price','share')){
 y=x[is.finite(get(k))]
 y[,gap:=as.integer(!is.finite(station))]
 stopifnot(y[,max(uniqueN(gap)),iso3][,max(V1)]==1)
 m=feols(as.formula(paste(k,'~anom+anom:gap|iso3+yr^gap')),y,vcov=~iso3)
 pair=y[gap==0]
 stack=rbind(pair[,.(iso3,yr,y=get(k),temp=anom,sensor=0)],pair[,.(iso3,yr,y=get(k),temp=station,sensor=1)])
 p=feols(y~temp+temp:sensor|iso3^sensor+yr^sensor,stack,vcov=~iso3)
 for(j in c('without_minus_with_station_coverage','station_minus_grid_paired')){
 obj=if(startsWith(j,'without'))m else p
 ci=confint(obj)[2,]
 comparisons[[length(comparisons)+1]]=data.table(outcome=k,contrast=j,difference=as.numeric(coef(obj)[2]),lo=as.numeric(ci[1]),hi=as.numeric(ci[2]))
 }}
fwrite(rbindlist(comparisons),'results/D3_differences.csv')
