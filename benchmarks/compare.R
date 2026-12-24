library(agriCoDA)
args <- commandArgs(trailingOnly=TRUE); output <- if(length(args)) args[1] else "backend_results.csv"
set.seed(9090)
x <- matrix(exp(rnorm(240)),40,6,dimnames=list(NULL,paste0("p",1:6)))
rows <- list()
check <- function(label,pkg,ours,theirs,tol=1e-8) {
  res <- if(!requireNamespace(pkg,quietly=TRUE)) list(status="skip_missing_dependency",error=NA_real_,ours_seconds=NA_real_,reference_seconds=NA_real_,message="not installed") else tryCatch({
    t1<-system.time(a<-ours())[3];t2<-system.time(b<-theirs())[3]
    a<-as.numeric(a);b<-as.numeric(b);stopifnot(length(a)==length(b),all(is.finite(a)),all(is.finite(b)))
    e<-max(abs(a-b)); list(status=if(e<=tol)"pass" else "fail",error=e,ours_seconds=unname(t1),reference_seconds=unname(t2),message="absolute tolerance")
  },error=function(e)list(status="error",error=NA_real_,ours_seconds=NA_real_,reference_seconds=NA_real_,message=conditionMessage(e)))
  rows[[length(rows)+1L]] <<- data.frame(comparison=label,backend=pkg,version=if(requireNamespace(pkg,quietly=TRUE))as.character(utils::packageVersion(pkg)) else NA_character_,tolerance=tol,as.data.frame(res))
}
check("CLR", "compositions", function() coda_clr(x), function() compositions::clr(compositions::acomp(x)))
check("ILR distances", "compositions", function() as.matrix(coda_dist(x)), function() as.matrix(dist(compositions::ilr(compositions::acomp(x)))))
check("ChiPower distances", "easyCODA", function() as.matrix(dist(coda_chipower(x,.5)$coordinates)),function() as.matrix(dist(easyCODA::chiPower(x,power=.5))),1e-7)
check("PCA eigenvalues", "stats", function() coda_pca(x)$eigenvalues,function() head(prcomp(coda_clr(x))$sdev^2,5))
check("Log-contrast OLS fitted values", "stats", function() {z<-coda_ilr(x);y<-z[,1]+sin(seq_len(nrow(x))); predict(coda_logcontrast(x,y),x)},function(){z<-log(x[,1:5]/x[,6]); y<-coda_ilr(x)[,1]+sin(seq_len(nrow(x)));fitted(lm(y~z))})
check("Haar energy", "waveslim", function(){z<-x[1:32,];w<-coda_wavelet(coda_ts(z,1:32));sum(w$energy)+w$approximation_energy},function(){z<-coda_ilr(x[1:32,]);sum(vapply(seq_len(ncol(z)),function(j)sum(unlist(waveslim::dwt(z[,j],wf="haar",n.levels=5))^2),numeric(1)))})
check("VAR(1) predictions", "vars",function(){d<-coda_dynamic(coda_ts(x,1:nrow(x)),lag=1);coda_forecast(d,h=1)$ilr},function(){z<-coda_ilr(x);v<-vars::VAR(z,p=1,type="const");vapply(predict(v,n.ahead=1)$fcst,function(m)m[1,"fcst"],numeric(1))})
check("Ordinary kriging prediction", "gstat",function(){xy<-cbind(seq_len(nrow(x)),sin(seq_len(nrow(x))));p<-predict(coda_kriging(x,xy,range=5,nugget=.1),rbind(c(4.5,0),c(8.5,0)));p$ilr[,1]},function(){xy<-cbind(seq_len(nrow(x)),sin(seq_len(nrow(x))));z<-coda_ilr(x);d<-data.frame(x=xy[,1],y=xy[,2],z=z[,1]);gstat::krige(z~1,locations=~x+y,data=d,newdata=data.frame(x=c(4.5,8.5),y=0),model=gstat::vgm(1,"Exp",5,.1))$var1.pred},1e-7)
tab<-do.call(rbind,rows);write.csv(tab,output,row.names=FALSE);print(tab);if(any(tab$status%in%c("fail","error")))quit(status=1)
