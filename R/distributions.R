# Models for interior unit-simplex compositions. Density measure: first D-1 proportions.
coda_logistic_normal <- function(x, shrinkage=0) {
  .scalar_number(shrinkage,"shrinkage",0,1); a <- .check_parts(x,positive=TRUE); z <- coda_ilr(a); n <- nrow(z); k <- ncol(z)
  if(n<2L) stop("At least two observations required.",call.=FALSE)
  mu <- colMeans(z); e <- sweep(z,2L,mu,"-"); S <- crossprod(e)/n
  S <- (1-shrinkage)*S+shrinkage*mean(diag(S))*diag(k)
  R <- tryCatch(chol(S),error=function(e) stop("Singular covariance: specify positive shrinkage or more data.",call.=FALSE))
  structure(list(family="logistic_normal",parts=colnames(a),mean=mu,covariance=S,chol=R,basis=attr(z,"basis"),shrinkage=shrinkage,n=n),class="agri_coda_distribution")
}
coda_dirichlet <- function(x, maxit=1000L) {
  .scalar_number(maxit,"maxit",1,.Machine$integer.max); if(maxit!=floor(maxit)) stop("maxit must be integer.",call.=FALSE)
  a <- coda_close(.check_parts(x,positive=TRUE)); n <- nrow(a); d <- ncol(a)
  if(n<2L || max(apply(a,2L,stats::sd))<1e-12) stop("Nonconstant replicated data required.",call.=FALSE)
  l <- colMeans(log(a)); m <- colMeans(a); v <- apply(a,2L,stats::var)
  t0 <- (1-sum(m^2))/sum(v)-1; start <- log(pmax(m*max(t0,1),1e-4))
  fn <- function(t) {b<-exp(t); -n*(lgamma(sum(b))-sum(lgamma(b))+sum((b-1)*l))}
  gr <- function(t) {b<-exp(t); -n*b*(digamma(sum(b))-digamma(b)+l)}
  opt <- stats::optim(pmin(pmax(start,-19),19),fn,gr,method="L-BFGS-B",lower=rep(-20,d),upper=rep(20,d),control=list(maxit=as.integer(maxit),factr=1e5,pgtol=1e-7))
  if(opt$convergence!=0L || !is.finite(opt$value) || any(abs(opt$par)>19.999) || max(abs(gr(opt$par)))/n > 1e-4) stop("Dirichlet optimization failed, hit numerical bounds or has a large score.",call.=FALSE)
  b<-stats::setNames(exp(opt$par),colnames(a)); structure(list(family="dirichlet",parts=colnames(a),alpha=b,mean=b/sum(b),logLik=-opt$value,n=n,convergence=opt$convergence),class="agri_coda_distribution")
}
coda_density <- function(object,x,log=FALSE) {
  if(!inherits(object,"agri_coda_distribution") || !is.logical(log)||length(log)!=1L||is.na(log)) stop("Invalid distribution or log flag.",call.=FALSE)
  a <- coda_close(.same_parts(.check_parts(x,positive=TRUE),object$parts)); d<-ncol(a)
  if(object$family=="dirichlet") {
    b<-object$alpha; ll<-lgamma(sum(b))-sum(lgamma(b))+as.vector(base::log(a)%*%(b-1))
  } else if(object$family=="logistic_normal") {
    e <- sweep(coda_ilr(a,object$basis),2L,object$mean,"-"); u<-forwardsolve(t(object$chol),t(e))
    ll<- -(d-1)*base::log(2*pi)/2-sum(base::log(diag(object$chol)))-colSums(u^2)/2-rowSums(base::log(a))-base::log(d)/2
  } else stop("Unknown distribution.",call.=FALSE)
  if(log) ll else exp(ll)
}
coda_simulate <- function(object,n=100L,total=1) {
  .scalar_number(n,"n",1,.Machine$integer.max); if(n!=floor(n)) stop("n must be integer.",call.=FALSE); .check_total(total)
  if(!inherits(object,"agri_coda_distribution")) stop("Expected fitted distribution.",call.=FALSE)
  d<-length(object$parts)
  if(object$family=="dirichlet") {
    a<-matrix(stats::rgamma(n*d,shape=rep(object$alpha,each=n)),n,d,dimnames=list(NULL,object$parts)); if(any(a<=0)) stop("Gamma draws underflowed; no silent replacement.",call.=FALSE); coda_close(a,total)
  } else if(object$family=="logistic_normal") {
    z<-sweep(matrix(stats::rnorm(n*(d-1)),n,d-1)%*%object$chol,2L,object$mean,"+"); colnames(z)<-colnames(object$basis); coda_ilr_inv(z,object$basis,total)
  } else stop("Unknown distribution.",call.=FALSE)
}
coda_outliers <- function(x, probability=0.975, shrinkage=0, method=c("classical","mcd")) {
  .scalar_number(probability,"probability",0,1,strict=TRUE); method<-match.arg(method); .scalar_number(shrinkage,"shrinkage",0,1)
  z<-coda_ilr(x); k<-ncol(z)
  if(method=="classical") {fit<-coda_logistic_normal(x,shrinkage); mu<-fit$mean; S<-fit$covariance} else {
    if(shrinkage!=0) stop("Shrinkage not implemented for MCD.",call.=FALSE)
    if(!requireNamespace("MASS",quietly=TRUE)) stop("Install optional package MASS for MCD.",call.=FALSE)
    if(nrow(z)<=2*k+1) stop("MCD requires more than 2*(D-1)+1 observations in this API.",call.=FALSE)
    fit<-MASS::cov.rob(z,method="mcd"); mu<-fit$center; S<-fit$cov
  }
  ds<-stats::mahalanobis(z,mu,S); cutoff<-stats::qchisq(probability,k)
  list(distance_squared=ds,flag=ds>cutoff,cutoff=cutoff,df=k,method=method,interpretation="Exploratory chi-square reference only; estimated covariance and small samples affect calibration. No rows deleted.")
}
