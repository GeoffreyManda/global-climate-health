library(data.table)
f='data/wards.xlsx'
x=as.data.table(readxl::read_excel(f))
m=as.data.table(readxl::read_excel(f,sheet=2))
stopifnot(nrow(x)==58,nrow(m)==48,all(m$month%in%6:9),!anyDuplicated(x,by=c('ward','room_anonymized')),!anyDuplicated(m,by=c('ward','month','threshold_C')),all(x$data_coverage_percent>=98),all(m$rooms_affected<=m$rooms_valid))
stopifnot(all(x$degree_hours_above_26C_Kh>=x$degree_hours_above_28C_Kh),all(x$degree_hours_above_28C_Kh>=x$degree_hours_above_30C_Kh))
w=x[,.(rooms=.N,cooled=sum(active_cooling=='Yes'),beds=sum(beds),median_Kh=median(degree_hours_above_26C_Kh),mean_Kh=mean(degree_hours_above_26C_Kh),bed_mean_Kh=weighted.mean(degree_hours_above_26C_Kh,beds),max_spell_h=max(longest_continuous_period_above_26C_h_L26),mean_nights_pct=mean(nights_above_26C_percent_P26)),ward]
stopifnot(all(w$cooled==0|w$cooled==w$rooms),sum(w$cooled)==40)
fwrite(w,'results/E3_wards.csv')
s=m[,.(hours=sum(valid_room_hours),above=sum(affected_room_hours),pct=100*sum(affected_room_hours)/sum(valid_room_hours)),.(ward,threshold_C)]
fwrite(s,'results/E3_hours.csv')
d=m[ward=='General ward 1',.(month,threshold_C,uncooled=100*affected_room_hours/valid_room_hours)]
d=merge(d,m[ward=='General ward 2',.(month,threshold_C,cooled=100*affected_room_hours/valid_room_hours)],by=c('month','threshold_C'))
d[,difference_pp:=cooled-uncooled]
fwrite(d,'results/E3_months.csv')
print(w);print(s[threshold_C==26])
