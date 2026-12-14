library(data.table);library(fixest);setFixest_nthreads(1)
readm=function(t,f,n) {
 p=Sys.glob(paste0('../inputs/maled/*_',t,'.txt.zip'))
 x=fread(cmd=sprintf("unzip -p %s | LC_ALL=C cut -f%s",shQuote(p),f),sep="\t",header=T,quote="",na.strings=c("", "NA"),colClasses="character")
 setnames(x,strsplit(n,' ')[[1]])}
h=readm("Households","1,2","hh site")
p=merge(h,readm("Participants","1,2,9,12,13,18,23","id hh last dob bw incomplete sex"),by="hh")
p[,dob:=as.IDate(dob)]
a=merge(h,readm("Household_repeated_measures","2,3,18,20,21,22,37","hh age target level score day wash"),by="hh")
m=fread("data/measurements.tsv.gz",sep="\t",na.strings=c("", "NA"),colClasses="character")
setnames(m,c("id","age","care","onset","z","day","diar"))
m=merge(m,p,by="id")
m[,':='(age=as.integer(age),day=as.IDate(day),z=as.numeric(z))]
b=as.data.table(haven::read_dta(Sys.glob("../inputs/mango/*main-outcomes*.dta")))
