# Independent tutorial workflow; executed during validation.
library(agriCoDA)
f <- read.csv(system.file("extdata","reference_060.csv",package="agriCoDA"))
x <- as.matrix(f[c("A","B","C","D","E")]);y<-f$y
g <- rep(seq_len(nrow(x)/4),each=4)
folds <- coda_grouped_cv(nrow(x),g,k=3,seed=17)
stopifnot(all(vapply(folds,function(k)length(intersect(g[k$train],g[k$test]))==0L,logical(1))))
models <- list(ridge=list(method="ridge",params=list(lambda=.1)),elastic=list(method="logcontrast",params=list(lambda=.08,alpha=.5)),balance=list(method="balance",params=list(max_size=3,complexity=.02)))
cv <- coda_nested_cv(x,y,models,group=g,outer_folds=folds,inner_k=2,refit=TRUE,seed=19)
print(cv$metrics);print(cv$chosen);print(head(cv$predictions));print(cv$history[[1]]$selected_parts)
plot(cv$predictions$observed,cv$predictions$predicted,xlab="Synthetic observed response",ylab="Out-of-fold prediction",pch=19);abline(0,1,lty=2)
# A relative scenario on the final refit, not causal evidence.
if(inherits(cv$final_model,"agri_coda_ml")) {
  selected <- cv$final_model$recipe$parts[1]
  print(head(coda_model_explain(cv$final_model,x[1:4,,drop=FALSE],selected)$table))
}
