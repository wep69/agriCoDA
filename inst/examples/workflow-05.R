# Independent tutorial workflow; executed during validation.
library(agriCoDA)
g <- coda_mixture_design(c("Compost","Soil","Sand"),degree=4)
y <- drop(g%*%c(2,3,4))+8*g[,"Compost"]*g[,"Soil"]
m <- coda_mixture_regression(g,y,degree=2);print(m$coefficients)
stopifnot(max(abs(predict(m,g)-y))<1e-8)
cand <- coda_mixture_design(colnames(g),degree=30,lower=c(0,.1,.1),upper=c(.8,.9,.9))
best <- coda_optimize(m,cand,direction="max");print(best$composition);print(best$value)
response<-predict(m,cand);cost<-drop(cand%*%c(600,300,150))
front<-coda_pareto(cbind(Response=response,Cost=cost),c("max","min"));print(front$objectives)
plot(cost,response,pch=16,xlab="Hypothetical cost",ylab="Hypothetical response");points(cost[front$index],response[front$index],pch=1,cex=1.5)
