library(agriCoDA)
close_enough <- function(a,b,tol=1e-6) stopifnot(isTRUE(all.equal(as.numeric(a),as.numeric(b),tolerance=tol)))
set.seed(6060)
fixture <- read.csv(system.file("extdata","reference_060.csv",package="agriCoDA"))
expected <- read.csv(system.file("extdata","reference_060_expected.csv",package="agriCoDA"))
x <- as.matrix(fixture[,1:5]); y <- fixture$y
m <- coda_elasticnet(x,y,lambda=.08,alpha=.5,tol=1e-8)
close_enough(c(m$intercept,m$coefficients),unlist(expected),1e-5)
stopifnot(abs(sum(m$coefficients))<1e-8,m$converged,m$proximal_residual<=1e-8)
close_enough(predict(m,x*seq_len(nrow(x))),predict(m,x))
# Check ridge against the analytical normal-equation solution in ILR.
r <- coda_ml(x,y,params=list(lambda=.15))
z <- coda_ilr(x); zc <- scale(z,scale=FALSE); yc <- y-mean(y)
coef <- solve(crossprod(zc)+nrow(x)*.15*diag(ncol(zc)),crossprod(zc,yc))
close_enough(predict(r,x),mean(y)+zc%*%coef)
# Amalgamation retains closure and exact partition semantics.
a <- coda_amalgamation(x,list(AB=c("A","B"),CDE=c("C","D","E")))
close_enough(rowSums(a),rep(1,nrow(x))); close_enough(a[,1],rowSums(x[,1:2]))
stopifnot(inherits(try(coda_amalgamation(x,list(A="A",B="B")),silent=TRUE),"try-error"))
b <- coda_balance_learning(x,y,max_size=3,complexity=.03)
stopifnot(length(intersect(b$balance$numerator,b$balance$denominator))==0L,length(predict(b,x))==nrow(x))
close_enough(predict(b,x*seq_len(nrow(x))),predict(b,x))
bs <- coda_select_balances(x,y,list(ab=list(numerator="A",denominator="B"),cd=list(numerator="C",denominator="D")),k=4)
stopifnot(bs$ranking$candidate[1]=="ab")
st <- coda_stability_selection(x,y,lambda=.1,B=5,seed=4)
stopifnot(st$n_success==5,all(st$table$frequency>=0&st$table$frequency<=1))
# Each farm appears in exactly one test fold. Raw part rare is observed only at farm 1.
g <- rep(1:12,each=4); raw <- cbind(x,rare=ifelse(g==1,0.3,0))
folds <- coda_grouped_cv(nrow(raw),g,k=3,seed=17)
stopifnot(all(vapply(folds,function(f)length(intersect(g[f$train],g[f$test]))==0L,logical(1))))
stopifnot(identical(sort(unlist(lapply(folds,`[[`,"test"))),seq_len(nrow(raw))))
configs <- list(r1=list(method="ridge",delta=.001,mechanism="sampling",params=list(lambda=.1)),r2=list(method="ridge",delta=.001,mechanism="sampling",params=list(lambda=.5)))
cv <- coda_nested_cv(raw,y,configs,group=g,outer_folds=folds,inner_k=2,refit=TRUE,seed=19)
stopifnot(all(is.finite(cv$predictions$predicted)),is.finite(cv$metrics["rmse"]),length(predict(cv$final_model,raw))==nrow(raw))
j <- which(vapply(folds,function(f)1%in%g[f$test],logical(1)))
stopifnot(length(j)==1L,!"rare"%in%cv$history[[j]]$selected_parts)
for(h in cv$history) for(rec in h$evaluation$preprocessing) {
  gt <- g[h$outer_train]
  stopifnot(length(intersect(gt[rec$train],gt[rec$test]))==0L)
  if(!1%in%gt[rec$train]) stopifnot(!"rare"%in%rec$parts)
}
# Deliberate leakage in caller-supplied folds is rejected.
bad <- coda_grouped_cv(nrow(raw),k=3,seed=2)
stopifnot(inherits(try(coda_nested_cv(raw,y,configs,group=g,outer_folds=bad,inner_k=2),silent=TRUE),"try-error"))
# No implicit zero replacement; filter/transform are frozen and input order strict.
stopifnot(inherits(try(coda_ml(raw,y),silent=TRUE),"try-error"))
stopifnot(inherits(try(coda_ml(raw,y,delta=.001),silent=TRUE),"try-error"))
stopifnot(inherits(try(predict(r,x[,5:1]),silent=TRUE),"try-error"))
cp <- coda_ml(raw,y,transform="chipower",power=.5)
close_enough(predict(cp,raw[1:3,,drop=FALSE]),predict(cp,raw)[1:3])
# Binary ridge probabilities.
yb <- as.numeric(y>median(y)); binary <- coda_ml(x,yb,family="binomial")
p <- predict(binary,x); stopifnot(all(p>=0&p<=1),length(p)==length(yb))
# Relative perturbation and held-out permutation importance.
rtrain <- coda_ml(x[1:30,],y[1:30]); imp <- coda_feature_importance(rtrain,x[31:48,],y[31:48],B=3)
stopifnot(nrow(imp$table)==5,all(is.finite(imp$draws)))
ex <- coda_model_explain(rtrain,x[31:48,],"A",factors=c(.5,1,2))
close_enough(ex$table$change[ex$table$factor==1],rep(0,18))
# Omics: counts retain observed totals and differential inference is relative.
counts <- round(1000*x)+1; om <- coda_omics(counts,metadata=data.frame(farm=g))
omf <- coda_omics_filter(om,max_parts=3)
close_enough(omf$original_total,rowSums(counts)); stopifnot(all(omf$retained_total<=omf$original_total),ncol(omf$raw)==3)
da <- coda_differential(x,rep(c("g1","g2"),each=24),reference="E")
stopifnot(nrow(da$table)==4,all(is.finite(da$table$p_adjusted)))
ref <- log(x[,"A"]/x[,"E"]); close_enough(da$table$logratio_difference[1],mean(ref[25:48])-mean(ref[1:24]))
net <- coda_network(x,threshold=.2); stopifnot(nrow(net$nodes)==5,all(abs(net$edges$weight)>=.2))
uns <- coda_ml_unsupervised(x,k=2); stopifnot(length(uns$cluster$cluster)==nrow(x))
bmk <- coda_highdim_benchmark(x,y,list(ridge=list(a=list(method="ridge"))),group=g,outer_k=3,inner_k=2)
stopifnot(all(bmk$table$status=="ok"))
# Optional engines: regression and binary predictions. Missing packages are skipped explicitly.
for (engine in c("ranger","xgboost","e1071")) {
  if (!requireNamespace(engine,quietly=TRUE)) {message("Skip optional ",engine); next}
  method <- switch(engine,ranger="random_forest",xgboost="xgboost",e1071="svm")
  params <- switch(engine,ranger=list(num.trees=20),xgboost=list(nrounds=5),e1071=list(cost=1))
  for(family in c("gaussian","binomial")) {
    f <- coda_ml(x,if(family=="gaussian") y else yb,method=method,family=family,params=params)
    p <- predict(f,x[1:4,,drop=FALSE]); stopifnot(length(p)==4,all(is.finite(p)))
    if(family=="binomial") stopifnot(all(p>=0&p<=1))
  }
}
cat("agriCoDA learning tests completed.\n")
