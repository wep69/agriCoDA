# GEMAS soil survey (external, not redistributed). Descriptive analysis only.
library(agriCoDA)
if(!requireNamespace("robCompositions",quietly=TRUE)){message("SKIP: robCompositions unavailable");quit(status=0)}
a <- commandArgs(trailingOnly=TRUE); out <- if(length(a)) a[1] else "."
e <- new.env();utils::data("gemas",package="robCompositions",envir=e)
d <- as.data.frame(e$gemas); nm <- tolower(names(d)); idx <- match(c("sand","silt","clay"),nm)
if(anyNA(idx)) stop("Inspect dataset schema; no guessed columns.")
x <- as.matrix(d[,idx]); colnames(x)<-c("sand","silt","clay")
# Explicit complete-positive subset for descriptive logratio analysis; report exclusions.
if(!is.numeric(x))stop("Non-numeric texture fields; inspect source.")
keep <- apply(x,1,function(v)all(is.finite(v)&v>0)); if(sum(keep)<3) stop("Insufficient positive complete rows.")
xx<-x[keep,,drop=FALSE]; ed<-coda_eda(xx,total=100); pc<-coda_pca(xx)
coda_report(list(Description="European GEMAS survey; pooled descriptive texture, no independence or causal claims.",Data_audit=coda_audit(x),Rows=c(total=nrow(x),retained=sum(keep),excluded=sum(!keep)),Center_percent=ed$center,Variation=ed$variation,PCA=pc$variance_fraction),file.path(out,"gemas_report.html"),overwrite=TRUE)
