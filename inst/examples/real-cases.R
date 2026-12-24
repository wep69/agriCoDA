# agriCoDA 1.0.0 RC | local execution pending
# Run in a fresh R session after installation. Optional backends are guarded.
library(agriCoDA)
d <- datasets::iris
print(dim(d))
print(table(d$Species))
x <- as.matrix(d[,1:4])
stopifnot(all(is.finite(x)&x>0))
print(coda_audit(x))
s <- coda_size_shape(x)
size_tab <- data.frame(Species=levels(d$Species),n=as.integer(table(d$Species)),geometric_mean_size_cm=as.numeric(tapply(s$size,d$Species,function(v)exp(mean(log(v))))))
print(size_tab)

p <- coda_pca(x)
print(p$variance_fraction)
print(p$part_loadings)
coda_biplot(p,group=d$Species)
centers <- t(vapply(levels(d$Species),function(k) as.numeric(coda_center(x[d$Species==k,,drop=FALSE])),numeric(4)))
colnames(centers)<-colnames(x);rownames(centers)<-levels(d$Species)
print(centers)
print(as.matrix(coda_dist(centers)))

fit <- coda_allometry(x)
print(fit$absolute_log_slopes)
print(fit$shape_slopes)
stopifnot(abs(sum(fit$absolute_log_slopes)-ncol(x))<1e-8)
for(k in levels(d$Species)) {
  xi <- x[d$Species==k,,drop=FALSE]
  cat("Species:",k,"\n")
  print(coda_allometry(xi)$absolute_log_slopes)
}

if(requireNamespace("robCompositions",quietly=TRUE)) {
  e <- new.env()
  utils::data("gemas",package="robCompositions",envir=e)
  if(!exists("gemas",envir=e,inherits=FALSE)) stop("Dataset not loaded; inspect installed documentation.")
  g <- as.data.frame(e$gemas)
  nm <- tolower(names(g)); idx <- match(c("sand","silt","clay"),nm)
  if(anyNA(idx)) stop("Inspect the actual dataset schema; no guessed columns.")
  gx <- as.matrix(g[,idx]); colnames(gx)<-c("sand","silt","clay")
  if(!is.numeric(gx)) stop("Inspect non-numeric texture fields.")
  print(coda_audit(gx))
  keep <- apply(gx,1,function(v)all(is.finite(v)&v>0))
  print(c(total=nrow(gx),retained=sum(keep),excluded=sum(!keep)))
  if(sum(keep)<3) stop("Insufficient positive complete rows.")
  gg <- gx[keep,,drop=FALSE]
  ed <- coda_eda(gg,total=100); print(ed$center);print(ed$variation)
  gp <- coda_pca(gg); print(gp$variance_fraction)
  coda_ternary(gg,main="GEMAS: positive complete subset")
  coda_biplot(gp)
} else message("SKIP: robCompositions unavailable; no GEMAS result produced.")

op <- par(mfrow=c(1,2),mar=c(5,4,3,1))
boxplot(s$size~d$Species,ylab="Geometric size (cm)",xlab="Species",main="Size")
stripchart(s$size~d$Species,vertical=TRUE,method="jitter",add=TRUE,pch=16,col=adjustcolor("black",.4))
plot(p$scores[,1],p$scores[,2],col=as.integer(d$Species),pch=19,xlab="Shape PC1",ylab="Shape PC2",main="Relative shape")
legend("topright",levels(d$Species),col=seq_along(levels(d$Species)),pch=19,cex=.7)
par(op)
path <- tempfile(fileext=".html")
coda_report(list(Question="Cross-sectional botanical size and shape",Size=size_tab,Shape_centers=centers,PCA_variation=p$variance_fraction,Allometry=fit$absolute_log_slopes,Limits="Descriptive, not longitudinal or causal."),path,title="Iris size and shape",include_session=TRUE)
print(path)
