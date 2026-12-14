library(data.table)
setDTthreads(2)
source_env=new.env()
load('data/chicago.rda',envir=source_env)
y=as.data.table(source_env$chicagoNMMAPS)
pop=fread('data/pop.csv')
stopifnot(nrow(y)==5114,all(diff(y$date)==1),all(y$death>=y$cvd))
y[,population:=1000*pop$ILCOOK1POP[match(year,year(pop$observation_date))]]
stopifnot(all(is.finite(y$population)),all(y$population>1e6))
src=jsonlite::read_json('data/weather.json',simplifyVector=T)
stopifnot(src$hourly_units$temperature_2m=='°C',src$utc_offset_seconds==0)
hours=seq(as.POSIXct('1986-07-01 00:00',tz='UTC'),as.POSIXct('2020-12-31 23:00',tz='UTC'),by='hour')
stopifnot(identical(format(hours,'%Y-%m-%dT%H:%M',tz='UTC'), src$hourly$time), all(is.finite(src$hourly$temperature_2m)))
tz='America/Chicago'
w=data.table(date=as.Date(hours,tz=tz),h=as.integer(format(hours,'%H',tz=tz)),t=src$hourly$temperature_2m)
w[,start:=date-as.integer(h<6L)]
pairs=w[,.(day=max(t[h>=6&h<18],-Inf),night=min(t[h>=18|h<6],Inf),n=.N),by=start][n>=23]
pairs[,mean_t:=w[,.(mt=mean(t)),by=date]$mt[match(start,unique(w$date))]]
stopifnot(all(pairs$n %in% 23:25),all(diff(pairs$start)==1),all(is.finite(pairs$day)),all(is.finite(pairs$night)))
ref=pairs[year(start)>=1991 & year(start)<=2020]
q=function(v,p)as.numeric(quantile(v,p,type=1))
pops=pairs[start %in% y$date]
stopifnot(identical(pops$start,y$date))
fwrite(data.table(death=sum(y$death),days=nrow(y),temperature_cor=cor(y$temp,pops$mean_t),mean_bias=mean(pops$mean_t-y$temp),rmse=sqrt(mean((pops$mean_t-y$temp)^2)),day95=q(ref$day,.95),night95=q(ref$night,.95),recognized_cell_lat=src$latitude,recognized_cell_lon=src$longitude,reference_days=nrow(ref)), 'results/C_exposure_audit.csv')
fwrite(pairs,'results/C_hourly_pairs.csv')
hol=as.Date(timeDate::holidayNYSE(1987:2000))
y[,holiday:=as.integer(date %in% hol)]
y[,year_day:=.I]
fwrite(y[,.(date,death,cvd,population,holiday)],'results/C_daily.csv')
