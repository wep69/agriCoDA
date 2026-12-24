library(agriCoDA)
near <- function(x,y,tol=1e-8) stopifnot(isTRUE(all.equal(x,y,tolerance=tol,check.attributes=FALSE)))
err <- function(x) stopifnot(inherits(try(force(x),silent=TRUE),"try-error"))
set.seed(123)
z <- rbind(matrix(rnorm(90,sd=.2),45,2)+matrix(rep(c(-2,-1),each=45),45),
           matrix(rnorm(90,sd=.2),45,2)+matrix(rep(c(2,1),each=45),45))
v <- coda_basis(c("A","B","C")); colnames(z)<-colnames(v); x<-coda_ilr_inv(z,v)
g<-rep(c("low","high"),each=45)
p<-coda_pca(x); near(sum(p$eigenvalues),coda_total_variation(x)); near(predict(p,x),p$scores)
near(p$scores%*%t(p$part_loadings),scale(coda_clr(x),center=TRUE,scale=FALSE))
near(as.matrix(dist(p$scores)),as.matrix(coda_dist(x)))
q<-coda_pcoa(x); near(as.matrix(dist(q$points)),as.matrix(coda_dist(x)))
rot<-matrix(c(cos(.7),sin(.7),-sin(.7),cos(.7)),2); vr<-v%*%rot; colnames(vr)<-colnames(v)
pr<-coda_pca(x,basis=vr); near(pr$eigenvalues,p$eigenvalues); near(as.matrix(dist(pr$scores)),as.matrix(dist(p$scores)))
err(coda_pca(x,ncomp=3)); err(coda_pca(rbind(x[1,],x[1,]))); err(coda_pca(rbind(x[1,],c(0,1,2))))
err(predict(p,x[,3:1]))
for(m in c("ward","kmeans","complete","average")) {
  before<-.Random.seed; c<-coda_cluster(x,2,m,seed=42); stopifnot(identical(before,.Random.seed));
  stopifnot(all(table(g,c$cluster)[table(g,c$cluster)>0]==45)); near(rowSums(c$centers),c(1,1)); stopifnot(all(c$silhouette>.5))
  c2<-coda_cluster(x,2,m,basis=vr,seed=42); near(outer(c$cluster,c$cluster,"=="),outer(c2$cluster,c2$cluster,"=="))
}
c<-coda_cluster(x,2,"ward"); st<-coda_cluster_stability(c,20,seed=11); bt<-coda_cluster_bootstrap(c,20,seed=12)
stopifnot(all(st$summary$mean_jaccard>.95),all(bt$summary$mean_jaccard>.95)); near(st$jaccard,coda_cluster_stability(c,20,seed=11)$jaccard)
two<-cbind(A=c(1,2,3,20,22,25),B=c(20,22,25,1,2,3)); near(rowSums(coda_cluster(two)$centers),c(1,1)); near(as.matrix(dist(coda_pcoa(two)$points)),as.matrix(coda_dist(two)))
rho<-coda_proportionality(x); near(rho,t(rho)); near(diag(rho),rep(1,3)); near(coda_proportionality(x,"variation"),coda_variation(x))
prop<-cbind(A=x[,1],B=2*x[,1],C=x[,3]); near(coda_proportionality(prop)[1,2],1)
# Frozen independent numerical fixture.
f<-read.csv(system.file("extdata","reference_030.csv",package="agriCoDA")); fx<-as.matrix(f[,c("A","B","C","D")]); ev<-coda_pca(fx)$eigenvalues
near(ev, f$eigenvalue[seq_along(ev)]); near(coda_proportionality(fx)[1,2],f$rho12[1]); near(coda_cluster(fx,k=2)$silhouette[1],f$silhouette1[1])
# Exercise plotting without requiring a display.
file<-tempfile(fileext=".pdf"); grDevices::pdf(file); b<-coda_biplot(p); near(b$scores%*%t(b$parts),scale(coda_clr(x),center=TRUE,scale=FALSE)); plot(c); coda_heatmap(x); grDevices::dev.off(); unlink(file)
if(requireNamespace("cluster",quietly=TRUE)) stopifnot(length(coda_cluster(x,method="pam")$cluster)==nrow(x))
if(requireNamespace("MASS",quietly=TRUE)) {
  rp<-coda_robust_pca(x,seed=42); near(predict(rp,x),rp$scores); stopifnot(all(rp$eigenvalues>0))
  for(m in c("lda","qda")) { d<-coda_discriminant(x,g,m); pp<-predict(d,x); stopifnot(mean(pp$class==g)>.95); near(rowSums(pp$posterior),rep(1,nrow(x))) }
}
if(requireNamespace("elasticnet",quietly=TRUE)) {s<-coda_sparse_pca(x,1,1); near(predict(s,x),s$scores); stopifnot(s$basis_dependent)}
if(requireNamespace("mclust",quietly=TRUE)) {m<-coda_mixture(x,1:2,seed=42); stopifnot(length(m$cluster)==nrow(x),m$G==2); pp<-predict(m,x); stopifnot(length(pp$classification)==nrow(x)); near(rowSums(as.matrix(m$posterior)),rep(1,nrow(x)))}
if(requireNamespace("pls",quietly=TRUE)) {y<-as.numeric(z%*%c(3,-2))+rnorm(nrow(z),sd=.1); l<-coda_pls(x,y,2); near(predict(l,x),l$fitted); near(sum(l$part_coefficients),0); stopifnot(cor(y,l$fitted)>.95)}
if(requireNamespace("vegan",quietly=TRUE)) {
  pe<-coda_permanova(x,g,49,seed=42); stopifnot(pe$table[1,"Pr(>F)"]<=.05)
  di<-coda_dispersion(x,g,19,seed=42); stopifnot(length(di$distances)==nrow(x))
  block<-rep(1:45,2); pe2<-coda_permanova(x,g,49,seed=42,block=block); stopifnot(all(apply(pe2$permutations,1,function(v) all(block[v]==block))),"group" %in% rownames(pe2$table)); err(coda_permanova(x,g,19,block=rep(1:30,3)))
}
cat("Multivariate regression and property tests passed (installed optional backends only).\n")
