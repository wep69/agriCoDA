# agriCoDA 1.0.0 RC | local execution pending
# Run in a fresh R session after installation. Optional backends are guarded.
library(agriCoDA)
f <- read.csv(system.file("extdata","reference_030.csv",package="agriCoDA"))
x <- as.matrix(f[c("A","B","C","D")])
print(coda_audit(x))
print(coda_variation(x))
print(coda_total_variation(x))

set.seed(260818)
df <- coda_dirichlet(x)
ln <- coda_logistic_normal(x, shrinkage=.05)
print(df$alpha)
print(ln$mean)
print(head(coda_density(df,x,log=TRUE)))
print(head(coda_density(ln,x,log=TRUE)))
sim <- coda_simulate(ln,n=100,total=1)
stopifnot(all(abs(rowSums(sim)-1)<1e-10))

p <- coda_pca(x,ncomp=2)
print(p$variance_fraction)
print(p$part_loadings)
coda_biplot(p)
full <- coda_pca(x)
q <- coda_pcoa(x)
print(all.equal(as.matrix(dist(full$scores)),as.matrix(coda_dist(x)),check.attributes=FALSE))
print(all.equal(as.matrix(dist(q$points)),as.matrix(coda_dist(x)),check.attributes=FALSE))

print(coda_outliers(x)$flag)
if(requireNamespace("MASS",quietly=TRUE)) {
  rp <- coda_robust_pca(x,ncomp=2,seed=260818)
  print(rp$variance_fraction)
} else message("SKIP: MASS unavailable")
if(requireNamespace("elasticnet",quietly=TRUE)) {
  sp <- coda_sparse_pca(x,ncomp=2,nonzero=2)
  print(sp)
} else message("SKIP: elasticnet unavailable")

cl <- coda_cluster(x,k=2,method="ward")
plot(cl)
print(cl$silhouette)
print(coda_cluster_stability(cl,B=20,seed=42)$summary)
print(coda_cluster_bootstrap(cl,B=20,seed=42)$summary)
if(requireNamespace("mclust",quietly=TRUE)) {
  gm <- coda_mixture(x,G=1:2,seed=42)
  print(gm)
} else message("SKIP: mclust unavailable")

set.seed(260818)
V <- coda_basis(c("A","B","C"))
g <- factor(rep(c("Control","Treatment"),each=30))
z <- matrix(rnorm(120,sd=.5),60,2,dimnames=list(NULL,colnames(V)))
z[,1] <- z[,1]+.7*(g=="Treatment")
xx <- coda_ilr_inv(z,V)
y <- z[,1] + rnorm(60,sd=.4)
if(requireNamespace("vegan",quietly=TRUE)) {
  print(coda_permanova(xx,g,permutations=99,seed=11))
  print(coda_dispersion(xx,g,permutations=99,seed=11))
} else message("SKIP: vegan unavailable")
if(requireNamespace("pls",quietly=TRUE)) print(coda_pls(xx,y,ncomp=1))
if(requireNamespace("MASS",quietly=TRUE)) print(coda_discriminant(xx,g,method="lda"))

print(coda_proportionality(xx,method="variation"))
coda_heatmap(xx,method="rho")
