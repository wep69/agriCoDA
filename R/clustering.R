.mv_cluster_fit <- function(z,k,method,nstart) {
  if(nrow(unique(as.data.frame(z)))<k) stop("Fewer distinct observations than clusters.",call.=FALSE)
  if(method %in% c("ward","complete","average")) {
    fit <- stats::hclust(stats::dist(z),method=if(method=="ward") "ward.D2" else method)
    g <- stats::cutree(fit,k)
  } else if(method=="kmeans") {
    fit <- stats::kmeans(z,centers=k,nstart=nstart,iter.max=100L); g <- fit$cluster
    if(!is.null(fit$ifault) && fit$ifault!=0L) stop("k-means did not converge.",call.=FALSE)
  } else {
    .mv_require("cluster"); fit <- cluster::pam(z,k=k,metric="euclidean"); g <- fit$clustering
  }
  list(cluster=as.integer(g),backend=fit)
}
.mv_cluster_centers <- function(z,g,k) {
  cen <- do.call(rbind,lapply(seq_len(k),function(j) colMeans(z[g==j,,drop=FALSE])))
  dimnames(cen) <- list(as.character(seq_len(k)),colnames(z)); cen
}
.mv_silhouette <- function(z,g) {
  d <- as.matrix(stats::dist(z)); labs <- sort(unique(g))
  vapply(seq_along(g),function(i){
    a <- which(g==g[i] & seq_along(g)!=i)
    if(!length(a)) return(0)
    within <- mean(d[i,a]); between <- min(vapply(labs[labs!=g[i]],function(j) mean(d[i,g==j]),numeric(1)))
    if(max(within,between)==0) 0 else (between-within)/max(within,between)
  },numeric(1))
}
coda_cluster <- function(x,k=2L,method=c("ward","kmeans","pam","complete","average"),basis=NULL,nstart=25L,seed=NULL,silhouette=TRUE) {
  method <- match.arg(method); m <- .mv_input(x,basis,min_n=3L)
  k <- .mv_integer(k,2,nrow(m$z)-1L,"k"); nstart <- .mv_integer(nstart,1,.Machine$integer.max,"nstart")
  f <- .mv_seed(seed,.mv_cluster_fit(m$z,k,method,nstart)); g <- f$cluster
  cen <- .mv_cluster_centers(m$z,g,k)
  structure(list(cluster=g,centers=coda_inverse(m$tr,cen),coordinate_centers=cen,
    silhouette=if(isTRUE(silhouette)) .mv_silhouette(m$z,g) else NULL,
    k=k,method=method,transform=m$tr,backend=f$backend,nstart=nstart,seed=seed),class="agri_coda_cluster")
}
plot.agri_coda_cluster <- function(x,...) {
  if(!inherits(x$backend,"hclust")) stop("Dendrogram is available only for hierarchical clustering.",call.=FALSE)
  graphics::plot(x$backend,...); invisible(x)
}
.mv_stability <- function(object,B,fraction,replace,seed) {
  if(!inherits(object,"agri_coda_cluster")) stop("Expected a coda_cluster object.",call.=FALSE)
  z <- object$transform$coordinates; n <- nrow(z); k <- object$k
  B <- .mv_integer(B,1,.Machine$integer.max,"B")
  if(!is.numeric(fraction)||length(fraction)!=1L||!is.finite(fraction)||fraction<=0||fraction>1) stop("fraction must be in (0,1].",call.=FALSE)
  size <- floor(n*fraction); if(size<=k) stop("Resample size must exceed k.",call.=FALSE)
  # Compare memberships only on distinct sampled observations, avoiding multiplicity bias.
  # Bootstrap duplicates are identical in coordinate space; ambiguous assignments cause a failed replicate.
  .mv_seed(seed,{
    jaccard <- matrix(NA_real_,B,k,dimnames=list(NULL,paste0("cluster",seq_len(k))))
    status <- rep("ok",B)
    for(b in seq_len(B)) {
      idx <- sample.int(n,size,replace=replace)
      attempt <- tryCatch(.mv_cluster_fit(z[idx,,drop=FALSE],k,object$method,object$nstart),error=function(e)e)
      if(inherits(attempt,"error")) {status[b]<-conditionMessage(attempt); next}
      split_g <- split(attempt$cluster,idx)
      if(any(vapply(split_g,function(v) length(unique(v))!=1L,logical(1)))) {status[b]<-"Ambiguous assignment of duplicate observation"; next}
      ids <- as.integer(names(split_g)); gg <- vapply(split_g,function(v) v[1],integer(1)); ref <- object$cluster[ids]
      for(j in seq_len(k)) if(any(ref==j)) {
        a <- ref==j
        jaccard[b,j] <- max(vapply(seq_len(k),function(l){bb<-gg==l; sum(a&bb)/sum(a|bb)},numeric(1)))
      }
    }
    tab <- data.frame(cluster=seq_len(k),mean_jaccard=colMeans(jaccard,na.rm=TRUE),
      valid=colSums(is.finite(jaccard)),q025=apply(jaccard,2,function(v) if(any(is.finite(v))) stats::quantile(v,.025,na.rm=TRUE,names=FALSE) else NA_real_),
      q975=apply(jaccard,2,function(v) if(any(is.finite(v))) stats::quantile(v,.975,na.rm=TRUE,names=FALSE) else NA_real_))
    tab$mean_jaccard[tab$valid==0] <- NA_real_
    list(summary=tab,jaccard=jaccard,status=status,successful=sum(status=="ok"),B=B,seed=seed,
      scheme=if(replace) "iid bootstrap in-bag" else "iid subsampling",interpretation="Descriptive resampling stability, not confidence intervals or external validation.")
  })
}
coda_cluster_stability <- function(object,B=100L,fraction=0.8,seed=NULL) .mv_stability(object,B,fraction,FALSE,seed)
coda_cluster_bootstrap <- function(object,B=100L,seed=NULL) .mv_stability(object,B,1,TRUE,seed)
coda_mixture <- function(x,G=1:3,basis=NULL,modelNames=c("EII","VII"),seed=NULL) {
  .mv_require("mclust"); m <- .mv_input(x,basis,min_n=4L)
  if(!length(G)||anyDuplicated(G)) stop("G must contain distinct candidate component counts.",call.=FALSE)
  G <- vapply(G,.mv_integer,integer(1),low=1,high=nrow(m$z)-1L,label="G")
  # One-dimensional covariance model names differ in mclust.
  if(ncol(m$z)==1L) {
    if(!missing(modelNames)) {if(!all(modelNames %in% c("E","V"))) stop("Use E or V for a two-part composition.",call.=FALSE)} else modelNames <- c("E","V")
  }
  # Mclust evaluates its BIC call in the caller; bind the optional function locally.
  mclustBIC <- mclust::mclustBIC
  fit <- .mv_seed(seed,mclust::Mclust(if(ncol(m$z)==1L) as.numeric(m$z) else m$z,G=G,modelNames=modelNames,verbose=FALSE))
  if(is.null(fit) || is.null(fit$classification) || !is.finite(fit$loglik)) stop("No finite mixture fit.",call.=FALSE)
  structure(list(transform=m$tr,backend=fit,cluster=fit$classification,posterior=fit$z,
    uncertainty=fit$uncertainty,G=fit$G,BIC=fit$bic,seed=seed),class="agri_coda_mixture")
}
predict.agri_coda_mixture <- function(object,newdata,...){
  z <- coda_transform_apply(object$transform,newdata)
  stats::predict(object$backend,newdata=if(ncol(z)==1L) as.numeric(z) else z,...)
}
