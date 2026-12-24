# Real botanical morphometric measurements, not field trials or exhaustive mass compositions.
library(agriCoDA)
a <- commandArgs(trailingOnly=TRUE); out <- if(length(a)) a[1] else "."
d <- datasets::iris; x <- as.matrix(d[,1:4]); s <- coda_size_shape(x); p <- coda_pca(x)
fit <- coda_allometry(x)
tab <- data.frame(Species=levels(d$Species), n=as.integer(table(d$Species)), geometric_mean_size_cm=as.numeric(tapply(s$size,d$Species,function(v)exp(mean(log(v))))))
write.csv(tab,file.path(out,"iris_size.csv"),row.names=FALSE)
coda_report(list(Description="Iris, four commensurable linear dimensions in cm; pooled allometry is descriptive and may reflect species differences.",Sizes=tab,Variance=p$variance_fraction,Slopes=fit$absolute_log_slopes),file.path(out,"iris_report.html"),overwrite=TRUE)
