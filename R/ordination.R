# Multivariate layer: a fixed, unscaled Euclidean ILR representation.
.mv_integer <- function(x, low, high, label) {
  if (!is.numeric(x) || is.complex(x) || length(x)!=1L || !is.finite(x) || x!=floor(x) || x<low || x>high)
    stop(label, " must be an integer between ", low, " and ", high, ".", call.=FALSE)
  as.integer(x)
}
.mv_seed <- function(seed, expr) {
  if (is.null(seed)) return(force(expr))
  seed <- .mv_integer(seed, 0, .Machine$integer.max, "seed")
  had <- exists(".Random.seed", envir=.GlobalEnv, inherits=FALSE)
  if (had) old <- get(".Random.seed", envir=.GlobalEnv, inherits=FALSE)
  on.exit(if(had) assign(".Random.seed",old,envir=.GlobalEnv) else if(exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)) rm(".Random.seed",envir=.GlobalEnv), add=TRUE)
  set.seed(seed); force(expr)
}
.mv_require <- function(pkg) {
  if (!requireNamespace(pkg, quietly=TRUE)) stop("Optional backend '",pkg,"' is required. Install it with install.packages().",call.=FALSE)
}
.mv_input <- function(x, basis=NULL, min_n=2L) {
  a <- .check_parts(x,positive=TRUE)
  if(nrow(a)<min_n) stop("Insufficient observations.",call.=FALSE)
  tr <- coda_transform(x,"ilr",basis=basis)
  list(a=a,z=tr$coordinates,tr=tr)
}
.mv_rank <- function(z) {
  s <- svd(scale(z,center=TRUE,scale=FALSE),nu=0,nv=0)$d
  if (!length(s) || max(s)==0) return(0L)
  sum(s > max(dim(z))*.Machine$double.eps*max(s))
}
.mv_pc <- function(m, center, loadings, eigenvalues, method, backend=NULL) {
  loadings <- as.matrix(loadings)
  rownames(loadings) <- colnames(m$z); colnames(loadings) <- paste0("PC",seq_len(ncol(loadings)))
  names(center) <- colnames(m$z)
  scores <- sweep(m$z,2L,center,"-") %*% loadings
  part_loadings <- m$tr$basis %*% loadings
  structure(list(method=method, transform=m$tr, center=center, rotation=loadings,
    scores=scores, part_loadings=part_loadings, eigenvalues=eigenvalues,
    backend=backend),class="agri_coda_pca")
}
coda_pca <- function(x, ncomp=NULL, basis=NULL) {
  m <- .mv_input(x,basis); r <- .mv_rank(m$z)
  if(r==0L) stop("PCA needs nonconstant data.",call.=FALSE)
  k <- if(is.null(ncomp)) r else .mv_integer(ncomp,1,r,"ncomp")
  fit <- stats::prcomp(m$z,center=TRUE,scale.=FALSE,rank.=k)
  obj <- .mv_pc(m,fit$center,fit$rotation,fit$sdev[seq_len(k)]^2,"classical",fit)
  obj$variance_fraction <- obj$eigenvalues/sum(fit$sdev^2)
  obj$total_variance <- sum(fit$sdev^2); obj
}
predict.agri_coda_pca <- function(object,newdata,...){
  z <- coda_transform_apply(object$transform,newdata)
  sweep(z,2L,object$center,"-") %*% object$rotation
}
coda_robust_pca <- function(x,ncomp=2L,basis=NULL,alpha=0.75,seed=NULL) {
  .mv_require("MASS"); m <- .mv_input(x,basis,min_n=3L); p <- ncol(m$z)
  k <- .mv_integer(ncomp,1,p,"ncomp")
  if (!is.numeric(alpha)||length(alpha)!=1L||!is.finite(alpha)||alpha<0.5||alpha>=1) stop("alpha must be in [0.5,1).",call.=FALSE)
  h <- floor(alpha*nrow(m$z))
  if(h < floor((nrow(m$z)+p+1)/2) || h <= p || h >= nrow(m$z) || .mv_rank(m$z)<p) stop("MCD requires full rank, h > p, h < n and h >= floor((n+p+1)/2).",call.=FALSE)
  fit <- .mv_seed(seed,MASS::cov.rob(m$z,method="mcd",quantile.used=h))
  e <- eigen(fit$cov,symmetric=TRUE)
  if(min(e$values)<=max(e$values)*1e-12) stop("Singular MCD covariance; robust PCA not identifiable.",call.=FALSE)
  obj <- .mv_pc(m,fit$center,e$vectors[,seq_len(k),drop=FALSE],e$values[seq_len(k)],"MCD",fit)
  obj$variance_fraction <- obj$eigenvalues/sum(e$values); obj$seed <- seed; obj
}
coda_sparse_pca <- function(x,ncomp=2L,nonzero=2L,basis=NULL) {
  .mv_require("elasticnet"); m <- .mv_input(x,basis); p <- ncol(m$z)
  k <- .mv_integer(ncomp,1,.mv_rank(m$z),"ncomp")
  if(length(nonzero)==1L) nonzero <- rep(nonzero,k)
  if(length(nonzero)!=k) stop("nonzero must have length one or ncomp.",call.=FALSE)
  nonzero <- vapply(nonzero,.mv_integer,integer(1),low=1L,high=p,label="nonzero")
  cen <- colMeans(m$z); z <- sweep(m$z,2L,cen,"-")
  fit <- elasticnet::spca(z,K=k,para=nonzero,type="predictor",sparse="varnum",use.corr=FALSE)
  if(any(!is.finite(fit$loadings))) stop("Nonfinite sparse loadings.",call.=FALSE)
  obj <- .mv_pc(m,cen,fit$loadings,NULL,"sparse ILR",fit)
  obj$backend_pev <- fit$pev; obj$basis_dependent <- TRUE; obj$nonzero <- colSums(abs(obj$rotation)>1e-10); obj
}
coda_pcoa <- function(x,ncomp=NULL,basis=NULL) {
  m <- .mv_input(x,basis); n <- nrow(m$z); r <- .mv_rank(m$z)
  if(r==0L) stop("PCoA needs nonconstant data.",call.=FALSE)
  # Classical PCoA on Euclidean ILR distances; no correction is needed.
  k <- if(is.null(ncomp)) r else .mv_integer(ncomp,1,r,"ncomp")
  d <- stats::dist(m$z); fit <- stats::cmdscale(d,k=k,eig=TRUE)
  points <- matrix(fit$points,nrow=n,dimnames=list(rownames(m$z),NULL))
  colnames(points) <- paste0("Axis",seq_len(ncol(points)))
  structure(list(points=points,eigenvalues=fit$eig, distance=d,
    variance_fraction=fit$eig[seq_len(ncol(points))]/sum(fit$eig[seq_len(r)]),
    transform=m$tr,method="classical Aitchison PCoA"),class="agri_coda_pcoa")
}
coda_biplot <- function(object,axes=c(1L,2L),scaling=0.5,group=NULL,labels=TRUE) {
  if(!inherits(object,"agri_coda_pca") || object$method!="classical") stop("A classical coda_pca fit is required.",call.=FALSE)
  if(length(axes)!=2L || anyDuplicated(axes)) stop("Choose two distinct axes.",call.=FALSE)
  axes <- vapply(axes,.mv_integer,integer(1),low=1,high=ncol(object$scores),label="axes")
  if(!is.numeric(scaling)||length(scaling)!=1L||!is.finite(scaling)||scaling<0||scaling>1) stop("scaling must be in [0,1].",call.=FALSE)
  d <- sqrt(object$eigenvalues[axes]*(nrow(object$scores)-1))
  u <- sweep(object$scores[,axes,drop=FALSE],2L,d^(1-scaling),"/")
  v <- sweep(object$part_loadings[,axes,drop=FALSE],2L,d^(1-scaling),"*")
  g <- if(is.null(group)) rep(1L,nrow(u)) else as.integer(factor(group))
  if(length(g)!=nrow(u)||anyNA(g)) stop("group must match rows without missing values.",call.=FALSE)
  graphics::plot(u,xlim=range(c(u[,1],v[,1],0)),ylim=range(c(u[,2],v[,2],0)),asp=1,
    pch=19,col=g,xlab=colnames(u)[1],ylab=colnames(u)[2],main="CLR covariance biplot")
  graphics::abline(h=0,v=0,col="grey80"); graphics::arrows(0,0,v[,1],v[,2],length=0.08,col="steelblue")
  if(isTRUE(labels)) graphics::text(v,labels=rownames(v),pos=3,col="steelblue")
  invisible(list(scores=u,parts=v,axes=axes,scaling=scaling))
}
