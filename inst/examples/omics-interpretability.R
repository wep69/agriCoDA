# agriCoDA 1.0.0 | executed during validation (R 4.6.2, Windows 11)
# Run in a fresh R session after installation. Optional backends are guarded.
library(agriCoDA)
f <- read.csv(system.file("extdata","reference_060.csv",package="agriCoDA"))
x <- as.matrix(f[c("A","B","C","D","E")]); y <- f$y
n <- nrow(x)
counts <- round(1000*x)+1
metadata <- data.frame(sample=seq_len(n),group=factor(rep(c("control","treated"),each=n/2)))
om <- coda_omics(counts,metadata=metadata,type="counts")
print(om$original_total)
of <- coda_omics_filter(om,min_prevalence=.1,max_parts=3)
print(of$retained_total)
print(of$raw[1:3,,drop=FALSE])
stopifnot(all(of$retained_total<=of$original_total))

da <- coda_differential(counts,metadata$group,reference="E",adjust="BH")
print(da$table)
da2 <- coda_differential(counts,metadata$group,reference=c("D","E"),adjust="BH")
print(da2$table)

print(coda_proportionality(x,method="rho"))
coda_heatmap(x,method="rho")
net <- coda_network(x,method="rho",threshold=.6)
print(net$nodes)
print(net$edges)
net2 <- coda_network(x,method="variation",threshold=.5)
print(net2$edges)

train <- seq_len(floor(n*.65)); test <- setdiff(seq_len(n),train)
fit <- coda_ml(x[train,,drop=FALSE],y[train],method="ridge")
imp <- coda_feature_importance(fit,x[test,,drop=FALSE],y[test],B=10,seed=42)
print(imp$table)
ex <- coda_model_explain(fit,x[test,,drop=FALSE],"A",factors=c(.5,1,2))
print(head(ex$table))
stopifnot(all(abs(ex$table$change[ex$table$factor==1])<1e-8))

g <- rep(seq_len(n/4),each=4)
bench <- coda_highdim_benchmark(x,y,list(ridge=list(a=list(method="ridge",params=list(lambda=.1))), sparse=list(b=list(method="logcontrast",params=list(lambda=.08,alpha=.5)))),group=g,outer_k=3,inner_k=2)
print(bench$table)
