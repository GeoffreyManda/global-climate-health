library(data.table)
library(FNN)
setDTthreads(2)
dir.create("results/empirical",showWarnings=FALSE)
write=function(d,x)fwrite(d,paste0("results/empirical/",x,".csv"),na="NA")
# E1 E3 E4: same quality-screened 2023 station sample as the programme.
inv=readLines("data/ghcnd-stations.txt")
regions=data.table(id=substr(inv,1,11),state=substr(inv,39,40))
st=merge(fread("../results/stations_2023.csv")[field=="TMAX"],regions,by="id",all.x=T)
stopifnot(!anyDuplicated(st$id))
daily=fread(cmd="gzip -dc ../sources/2023.csv.gz | LC_ALL=C awk -F, '$3==\"TMAX\" && $6==\"\" && $4!=-9999 {print $1,$2,$4}'",header=F,col.names=c("id","day","value"),showProgress=F)
daily=daily[id%in%st$id]
stopifnot(!anyDuplicated(daily,by=c("id","day")),sum(st$days)==nrow(daily))
daily[,temp:=value/10]
t=merge(st,daily[,.(n=.N,t35=sum(temp>=35),t40=sum(temp>=40),maximum=max(temp),p95=quantile(temp,.95)),by=id],by="id")
t[,p35:=t35/n]
# E3: distance to closest station over unit sphere. No interpolation across missing records.
s=as.data.table(readxl::read_excel("data/facilities.xlsx"))
s=s[!is.na(Lat)&!is.na(Long)&abs(Lat)<=90&abs(Long)<=180&!(Lat==0&Long==0)]
cart=function(lat,lon){a=lat*pi/180;b=lon*pi/180;cbind(cos(a)*cos(b),cos(a)*sin(b),sin(a))}
nn=get.knnx(cart(t$lat,t$lon),cart(s$Lat,s$Long),k=1)
s[, `:=`(km=12742*asin(pmin(1,nn$nn.dist[,1]/2)),station=t$id[nn$nn.index[,1]],p35=t$p35[nn$nn.index[,1]],t35=t$t35[nn$nn.index[,1]],n=t$n[nn$nn.index[,1]])]
E3=rbindlist(lapply(c(10,25,50,100),function(radius)s[,.(radius_km=radius,locations=.N,matched=sum(km<=radius),stations=uniqueN(station[km<=radius]),at_least_one_day35=sum(km<=radius&t35>=1),at_least_30_days35=sum(km<=radius&t35>=30),mean_fraction35=if(any(km<=radius))mean(p35[km<=radius])else NA_real_),by=Country]))
write(E3,"E3_facility_station")
write(s[km<=25,.(sites=.N,median_km=median(km),days=first(n),days35=first(t35)),by=.(Country,station)],"E3_station_clusters")
print(E3[,.(sites=sum(matched),experienced_35=sum(at_least_one_day35),experienced_30=sum(at_least_30_days35),countries=sum(matched>0)),by=radius_km])
# E1 State-level co-occurrence, not a zone verification. UTC start day +/- one date.
zones=rbindlist(lapply(list.files("data",pattern="^iem_2023_.*csv$",full.names=T),function(f)fread(f,select=c("wfo","utc_issue","phenomena","eventid","ugc","vtec_year"))))
zones[,state:=substr(ugc,1,2)]
alerts=unique(zones[,.(firstday=as.IDate(substr(min(utc_issue),1,10))),by=.(state,wfo,phenomena,eventid,vtec_year)][,.(state,firstday,phenomena)])
us=merge(daily,t[cc=="US"&!is.na(state)&state!="  ",.(id,state,p95)],by="id")
us[,date:=as.IDate(as.character(day),format="%Y%m%d")]
us=us[,.(stations=.N,any35=any(temp>=35),any95=any(temp>p95),share95=mean(temp>p95),share35=mean(temp>=35)),by=.(state,date)]
write(rbindlist(lapply(-1:1,function(h){
 a=merge(copy(alerts)[,date:=firstday+h],us,by=c("state","date"),all.x=T)
 a[,.(date_offset=h,starts=.N,joined=sum(!is.na(stations)),states=uniqueN(state[!is.na(stations)]),any35=sum(any35,na.rm=T),any95=sum(any95,na.rm=T),mean_station_fraction35=mean(share35,na.rm=T),mean_station_fraction95=mean(share95,na.rm=T)),by=phenomena]
})),"E1_station_dates")
# E4 country territories in NOAA FIPS mapping. Exclude ambiguous FIPS codes.
codes=fread("../sources/countries.csv",na.strings="")[!is.na(FIPS),.(cc=FIPS,iso=`ISO3166-1-Alpha-3`)]
codes=codes[,if(.N==1).SD,by=cc]
wx=merge(t,codes,by="cc")[,.(stations=.N,p35=mean(p35),tmean=mean(t)),by=iso]
ilo=fread("data/injuries.csv")[sex=="SEX_T"&classif1=="MIG_STATUS_TOTAL"&time==2023&is.finite(obs_value)]
ilo=ilo[,if(.N==1).SD,by=ref_area]
cross=merge(ilo,wx,by.x="ref_area",by.y="iso")
write(cross,"E4_area_overlap")
write(rbindlist(lapply(c(1,5,10,20),function(k)cross[stations>=k,.(minimum_stations=k,areas=.N,median_nonfatal_rate=median(obs_value),median_station_fraction35=median(p35),rank_corr=cor(obs_value,p35,method="spearman"))])),"E4_ecological_sensitivity")
