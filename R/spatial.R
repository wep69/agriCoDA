# Separable multivariate spatial GP in ILR coordinates. Coordinates are projected.
.ext_num <- function(x,label,lower=-Inf,strict=FALSE) {
  if(!is.numeric(x)||is.complex(x)||length(x)!=1L||!is.finite(x)||(if(strict) x<=lower else x<lower)) stop(label," is invalid.",call.=FALSE)
  invisible(x)
}
.ext_int <- function(x,label,lower=1) { .ext_num(x,label,lower); if(x!=floor(x)||x>.Machine$integer.max) stop(label," must be an integer.",call.=FALSE); as.integer(x) }
.ext_coords <- function(x,n=NULL) {
  x <- .coord_matrix(as.matrix(x)); if(ncol(x)!=2L||(!is.null(n)&&nrow(x)!=n)) stop("Supply matching two-column projected coordinates.",call.=FALSE); x
}
.ext_dist <- function(a,b) sqrt(outer(a[,1],b[,1],"-")^2+outer(a[,2],b[,2],"-")^2)
.ext_psd_root <- function(a) {
  e<-eigen((a+t(a))/2,symmetric=TRUE); if(min(e$values)< -1e-8*max(1,max(abs(e$values)))) stop("Covariance is not positive semidefinite.",call.=FALSE)
  sweep(e$vectors,2,sqrt(pmax(e$values,0)),"*")
}
.ext_basis <- function(x,basis) if(is.null(basis)) coda_basis(colnames(x)) else .check_basis(basis,colnames(x))
coda_variogram <- function(x, coords, breaks, basis = NULL) {
  a<-.check_parts(x,TRUE); coords<-.ext_coords(coords,nrow(a)); z<-coda_ilr(a,basis)
  if(nrow(a)<2L)stop("At least two sites required.");if(!is.numeric(breaks)||length(breaks)<2L||any(!is.finite(breaks))||breaks[1]<0||any(diff(breaks)<=0)) stop("breaks must be increasing nonnegative distances.")
  ij<-which(upper.tri(matrix(FALSE,nrow(a),nrow(a))),arr.ind=TRUE)
  h<-sqrt(rowSums((coords[ij[,1],,drop=FALSE]-coords[ij[,2],,drop=FALSE])^2)); dz<-z[ij[,1],,drop=FALSE]-z[ij[,2],,drop=FALSE]
  bin<-cut(h,breaks,include.lowest=TRUE); q<-ncol(z); out<-array(NA_real_,c(q,q,length(breaks)-1L),dimnames=list(colnames(z),colnames(z),levels(bin)))
  tab<-data.frame(bin=levels(bin),n=0L,distance=NA_real_,trace=NA_real_)
  for(k in seq_len(nrow(tab))) { i<-which(as.integer(bin)==k); tab$n[k]<-length(i); if(length(i)) {out[,,k]<-crossprod(dz[i,,drop=FALSE])/(2*length(i));tab$distance[k]<-mean(h[i]);tab$trace[k]<-sum(diag(matrix(out[,,k],q,q))) } }
  list(table=tab,cross_variogram=out,basis=attr(z,"basis"),distance="Euclidean projected units")
}
coda_kriging <- function(x, coords, range, nugget = 0.05, shrinkage = 0, basis = NULL, total = 1) {
  a<-.check_parts(x,TRUE); coords<-.ext_coords(coords,nrow(a)); .ext_num(range,"range",0,TRUE);.ext_num(nugget,"nugget",0);.ext_num(shrinkage,"shrinkage",0);if(shrinkage>1)stop("shrinkage must be <= 1.");.check_total(total)
  if(anyDuplicated(as.data.frame(coords)))stop("Duplicate sites require explicit aggregation or a replicate model.")
  basis<-.ext_basis(a,basis); z<-coda_ilr(a,basis); n<-nrow(z);q<-ncol(z);if(n<2L)stop("At least two sites required.")
  K<-exp(-.ext_dist(coords,coords)/range)+diag(nugget,n); Ki<-chol2inv(chol(K)); one<-rep(1,n); u<-drop(Ki%*%one); den<-sum(u)
  mu<-matrix(crossprod(u,z)/den,1,q,dimnames=list(NULL,colnames(basis))); e<-sweep(z,2,mu[1,],"-")
  S<-crossprod(e,Ki%*%e)/(n-1); S<-(1-shrinkage)*S+shrinkage*diag(mean(diag(S)),q); chol(S)
  structure(list(coords=coords,basis=basis,total=total,z=z,range=range,nugget=nugget,shrinkage=shrinkage,Ki=Ki,u=u,den=den,mean=mu,Sigma=S,method="separable exponential ordinary kriging; plug-in covariance"),class="agri_coda_spatial")
}
coda_cokriging <- function(x, coords, range, nugget = 0.05, shrinkage = 0, basis = NULL, total = 1) {
  # Collocated separable covariance: joint BLUP coincides with common-weight ordinary kriging.
  fit<-coda_kriging(x,coords,range,nugget,shrinkage,basis,total);fit$method<-"collocated separable cokriging (common weights)";fit
}
predict.agri_coda_spatial <- function(object, newdata, target = c("latent", "observation"), joint = FALSE, ...) {
  target<-match.arg(target); b<-.ext_coords(newdata); m<-nrow(b); C<-exp(-.ext_dist(object$coords,b)/object$range); W<-object$Ki%*%C; r<-1-colSums(W); W<-W+outer(object$u,r)/object$den
  z<-t(W)%*%object$z;colnames(z)<-colnames(object$basis)
  v<-1+(if(target=="observation") object$nugget else 0)
  v<-v-colSums(C*(object$Ki%*%C))+r^2/object$den
  if(min(v)< -1e-8)stop("Negative kriging variance.");v<-pmax(v,0)
  Q<-NULL;if(joint){ Q<-exp(-.ext_dist(b,b)/object$range); if(target=="observation")diag(Q)<-diag(Q)+object$nugget; Q<-Q-crossprod(C,object$Ki%*%C)+tcrossprod(r)/object$den;Q<-(Q+t(Q))/2 }
  list(center=coda_ilr_inv(z,object$basis,object$total),ilr=z,variance_factor=v,Sigma=object$Sigma,site_covariance=Q,weights=W,coords=b,target=target,uncertainty="conditional on fitted covariance parameters; includes unknown constant mean correction")
}
coda_spatial_simulate <- function(object, newdata, B = 100, target = c("latent", "observation"), seed = NULL) {
  if(!inherits(object,"agri_coda_spatial"))stop("Expected spatial fit.");B<-.ext_int(B,"B"); target<-match.arg(target); if(!is.null(seed))set.seed(seed)
  p<-predict(object,newdata,target=target,joint=TRUE); A<-.ext_psd_root(p$site_covariance); S<-chol(object$Sigma); m<-nrow(p$ilr);q<-ncol(p$ilr)
  out<-array(NA_real_,c(B,m,q+1L),dimnames=list(NULL,NULL,rownames(object$basis)))
  for(i in seq_len(B)){z<-p$ilr+A%*%matrix(stats::rnorm(m*q),m,q)%*%S;colnames(z)<-colnames(object$basis);out[i,,]<-coda_ilr_inv(z,object$basis,object$total)}
  out
}
coda_spatial_cv <- function(x, coords, group, range, nugget = 0.05, shrinkage = 0, basis = NULL, total = 1) {
  a<-.check_parts(x,TRUE); coords<-.ext_coords(coords,nrow(a));if(length(group)!=nrow(a)||anyNA(group)||length(unique(group))<2L)stop("Supply at least two complete spatial groups.")
  group<-as.character(group);pred<-a*NA_real_; err<-rep(NA_real_,nrow(a)); basis<-.ext_basis(a,basis)
  for(g in unique(group)){test<-which(group==g);train<-which(group!=g); fit<-coda_kriging(a[train,,drop=FALSE],coords[train,,drop=FALSE],range,nugget,shrinkage,basis,total); p<-predict(fit,coords[test,,drop=FALSE]);pred[test,]<-p$center;err[test]<-sqrt(rowSums((coda_ilr(a[test,,drop=FALSE],basis)-p$ilr)^2))}
  list(predictions=pred,error=err,rmse=sqrt(mean(err^2)),group=group,by_group=stats::aggregate(err^2,list(group=group),function(v)sqrt(mean(v))),note="Fixed covariance settings; tune only within training if needed.")
}
coda_map <- function(prediction, part, values = NULL, ...) {
  if(is.null(prediction$coords)||is.null(prediction$center)||!part%in%colnames(prediction$center))stop("Supply spatial prediction and part name.")
  v<-if(is.null(values))prediction$center[,part] else values; if(!is.numeric(v)||length(v)!=nrow(prediction$coords)||any(!is.finite(v)))stop("Invalid map values.")
  pal<-grDevices::hcl.colors(64,"Viridis");r<-range(v);idx<-if(diff(r)==0)rep(32,length(v)) else 1+floor(63*(v-r[1])/diff(r)); graphics::plot(prediction$coords,col=pal[idx],pch=19,asp=1,xlab="Projected x",ylab="Projected y",main=part,...);graphics::legend("topright",legend=format(r,digits=4),col=pal[c(1,64)],pch=19,bty="n");invisible(v)
}
