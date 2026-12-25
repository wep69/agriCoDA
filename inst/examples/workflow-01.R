# Independent tutorial workflow; executed during validation.
library(agriCoDA)
soil <- read.csv(system.file("extdata","soil_texture_example.csv",package="agriCoDA"))
parts <- c("sand","silt","clay")
x <- as.matrix(soil[parts]); rownames(x) <- soil$site
obj <- coda_data(soil,parts=parts,total=100,units="%")
audit <- coda_audit(obj);print(audit)
ed <- coda_eda(x,total=100);print(ed$center);print(ed$variation)
z <- coda_ilr(x);stopifnot(all(abs(rowSums(coda_ilr_inv(z,total=100))-100)<1e-10))
p <- coda_pca(x,ncomp=2);print(p$variance_fraction)
coda_ternary(x,main="Synthetic texture samples")
coda_biplot(p)
cl <- coda_cluster(x,k=2,method="ward");print(cl$centers)
raw <- x;raw[1,"clay"] <- 0
zs <- coda_zero_sensitivity(raw,c(.001,.01,.03),"rounded");print(zs$summary)
path <- tempfile(fileext=".html")
coda_report(list(Question="Relative texture, descriptive synthetic example",Audit=audit,Center=ed$center,Variation=ed$variation,PCA=p$variance_fraction,Cluster_centers=cl$centers,Zero_sensitivity=zs$summary),path,title="Soil texture workflow")
print(path)
