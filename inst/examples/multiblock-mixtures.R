# agriCoDA 1.0.0 | executed during validation (R 4.6.2, Windows 11)
# Run in a fresh R session after installation. Optional backends are guarded.
library(agriCoDA)
set.seed(260818)
n <- 40
soil <- matrix(exp(rnorm(n*3)),n,3,dimnames=list(NULL,c("sand","silt","clay")))
plant <- matrix(exp(rnorm(n*3)),n,3,dimnames=list(NULL,c("leaf","stem","root")))
rownames(soil)<-rownames(plant)<-paste0("plot",seq_len(n))
blocks <- list(soil=soil,plant=plant)
b <- coda_multiblock(blocks,weighting="equal_inertia")
p <- coda_multiblock_pca(b,ncomp=2)
print(p$variance_fraction)
print(p$block_contribution)
print(head(predict(p,blocks)))
rv <- coda_joint_analysis(b)
print(rv$RV)
if(requireNamespace("pls",quietly=TRUE)) {
  y <- log(soil[,"sand"]/soil[,"clay"])+rnorm(n,sd=.3)
  fit <- coda_multiblock_pls(b,y,ncomp=1)
  print(head(predict(fit,blocks)))
}

land <- rbind(c(forest=.5,crop=.5,water=0),c(forest=.7,crop=.2,water=.1),c(forest=0,crop=.8,water=.2))
h <- coda_complete_analysis(land,complete=TRUE)
print(h$arithmetic_center)
print(h$hellinger_dist)

mass <- rbind(c(leaf=50,stem=30,root=20),c(leaf=100,stem=60,root=40))
tr <- coda_total_relative(mass)
print(tr)
stopifnot(as.numeric(coda_dist(mass))<1e-10)
shape <- coda_size_shape(mass)
print(shape$size)
print(shape$shape)

d <- datasets::iris
xx <- as.matrix(d[,1:4])
sh <- coda_size_shape(xx)
fit <- coda_allometry(xx)
print(fit$shape_slopes)
print(fit$absolute_log_slopes)
print(head(predict(fit,c(1,2))))

g <- coda_mixture_design(c("A","B","C"),degree=4)
print(g)
y <- drop(g%*%c(2,3,4))+8*g[,"A"]*g[,"B"]
m <- coda_mixture_regression(g,y,degree=2)
print(m$coefficients)
grid <- coda_mixture_design(colnames(g),degree=30)
best <- coda_optimize(m,grid,direction="max")
print(best$composition)
print(best$value)

pred <- predict(m,grid)
cost <- drop(grid%*%c(600,300,150))
front <- coda_pareto(cbind(Response=pred,Cost=cost),c("max","min"))
print(head(front$objectives))
plot(cost,pred,xlab="Hypothetical cost",ylab="Predicted response")
points(cost[front$index],pred[front$index],pch=19)
