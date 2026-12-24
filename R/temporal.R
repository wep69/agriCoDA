# Regularly sampled ILR trajectories and vector autoregression.
coda_ts <- function(x, time, basis = NULL, total = 1) {
  a<-.check_parts(x,TRUE); if(length(time)!=nrow(a)||length(time)<3L||!(is.numeric(time)||inherits(time,c("Date","POSIXt"))))stop("Supply at least three ordered numeric or date/time observations.")
  t<-as.numeric(time);if(any(!is.finite(t))||any(diff(t)<=0))stop("Time must be finite and strictly increasing.");step<-diff(t)[1];if(max(abs(diff(t)-step))>1e-7*max(1,step))stop("Regular sampling required; no interpolation performed.")
  .check_total(total);basis<-.ext_basis(a,basis);structure(list(x=coda_close(a,total),z=coda_ilr(a,basis),time=time,step=step,basis=basis,total=total),class="agri_coda_ts")
}
.ext_ts <- function(x){if(!inherits(x,"agri_coda_ts"))stop("Use coda_ts() first.");x}
coda_dynamic <- function(x, lag = 1, lambda = 0, shrinkage = 0) {
  x<-.ext_ts(x); lag<-.ext_int(lag,"lag");.ext_num(lambda,"lambda",0);.ext_num(shrinkage,"shrinkage",0);if(shrinkage>1)stop("shrinkage must be <= 1.")
  z<-x$z;n<-nrow(z);q<-ncol(z);if(n-lag<=1L)stop("Insufficient observations.");ii<-seq.int(lag+1L,n);X<-cbind(1,do.call(cbind,lapply(seq_len(lag),function(k)z[ii-k,,drop=FALSE])));Y<-z[ii,,drop=FALSE]
  if(lambda==0&&qr(X)$rank<ncol(X))stop("Singular VAR design; consider prespecified ridge.");B<-solve(crossprod(X)+diag(c(0,rep(lambda,ncol(X)-1L))),crossprod(X,Y));E<-Y-X%*%B
  S<-crossprod(E)/nrow(E);S<-(1-shrinkage)*S+shrinkage*diag(mean(diag(S)),q);chol(S)
  companion<-matrix(0,q*lag,q*lag);companion[seq_len(q),]<-t(B[-1,,drop=FALSE]);if(lag>1L)companion[(q+1):(q*lag),seq_len(q*(lag-1L))]<-diag(q*(lag-1L)); radius<-max(Mod(eigen(companion,only.values=TRUE)$values));if(radius>=1)warning("Estimated VAR is not stable; forecasts may diverge.")
  structure(list(series=x,lag=lag,lambda=lambda,shrinkage=shrinkage,coefficients=B,Sigma=S,residuals=E,spectral_radius=radius,stable=radius<1),class="agri_coda_dynamic")
}
coda_forecast <- function(object, h = 1, B = 0, level = 0.95, seed = NULL) {
  if(!inherits(object,"agri_coda_dynamic"))stop("Expected coda_dynamic fit.");h<-.ext_int(h,"h");B<-.ext_int(B,"B",0);.ext_num(level,"level",0,TRUE);if(level>=1)stop("level must be < 1.");if(!is.null(seed))set.seed(seed)
  s<-object$series;q<-ncol(s$z);k<-object$lag;C<-chol(object$Sigma)
  generate<-function(noise){history<-s$z;out<-matrix(0,h,q,dimnames=list(NULL,colnames(s$basis)));for(i in seq_len(h)){v<-c(1,unlist(lapply(seq_len(k),function(j)history[nrow(history)-j+1L,])));out[i,]<-drop(v%*%object$coefficients)+(if(noise)drop(stats::rnorm(q)%*%C) else 0);history<-rbind(history,out[i,])};out}
  z<-generate(FALSE);center<-coda_ilr_inv(z,s$basis,s$total);draws<-lo<-hi<-NULL
  if(B>0){draws<-array(NA_real_,c(B,h,q+1L),dimnames=list(NULL,NULL,rownames(s$basis)));for(i in seq_len(B))draws[i,,]<-coda_ilr_inv(generate(TRUE),s$basis,s$total);lo<-apply(draws,c(2,3),stats::quantile,probs=(1-level)/2);hi<-apply(draws,c(2,3),stats::quantile,probs=(1+level)/2)}
  list(center=center,ilr=z,draws=draws,lower=lo,upper=hi,level=level,time=utils::tail(s$time,1)+seq_len(h)*s$step,uncertainty="conditional Gaussian innovations only; marginal prediction intervals, not joint simplex bounds")
}
coda_temporal_cv <- function(x, initial, h = 1, step = 1, lag = 1, lambda = 0, shrinkage = 0) {
  x<-.ext_ts(x);initial<-.ext_int(initial,"initial",3);h<-.ext_int(h,"h");step<-.ext_int(step,"step");n<-nrow(x$z);if(initial+h>n)stop("No valid forecast origins.")
  res<-list();for(i in seq.int(initial,n-h,by=step)){tr<-coda_ts(x$x[seq_len(i),,drop=FALSE],x$time[seq_len(i)],x$basis,x$total);f<-coda_forecast(coda_dynamic(tr,lag,lambda,shrinkage),h);err<-sqrt(rowSums((x$z[i+seq_len(h),,drop=FALSE]-f$ilr)^2));res[[length(res)+1L]]<-data.frame(origin=i,horizon=seq_len(h),error=err)}
  tab<-do.call(rbind,res);list(errors=tab,rmse=stats::aggregate(error~horizon,tab,function(v)sqrt(mean(v^2))),note="Expanding window; fixed hyperparameters; no future data in fit.")
}
coda_changepoint <- function(x, min_size = 5) {
  x<-.ext_ts(x);min_size<-.ext_int(min_size,"min_size");z<-x$z;n<-nrow(z);if(2*min_size>n)stop("Series too short.");k<-seq.int(min_size,n-min_size);score<-vapply(k,function(i) i*(n-i)/n*sum((colMeans(z[seq_len(i),,drop=FALSE])-colMeans(z[(i+1):n,,drop=FALSE]))^2),numeric(1));j<-which.max(score);list(index=k[j],time=x$time[k[j]],score=data.frame(index=k,score=score),note="Descriptive single change in mean; no p-value or serial-dependence correction.")
}
coda_wavelet <- function(x, levels = NULL) {
  x<-.ext_ts(x);z<-x$z;n<-nrow(z);J<-floor(log2(n));if(n!=2^J)stop("Haar DWT requires a dyadic length; no automatic padding.");if(is.null(levels))levels<-J;levels<-.ext_int(levels,"levels");if(levels>J)stop("Too many levels.")
  details<-vector("list",levels);for(k in seq_len(levels)){i<-seq.int(1,nrow(z),by=2);a<-z[i,,drop=FALSE];b<-z[i+1L,,drop=FALSE];details[[k]]<-(a-b)/sqrt(2);z<-(a+b)/sqrt(2)}
  energy<-vapply(details,function(a)sum(a^2),numeric(1));list(details=details,approximation=z,energy=energy,approximation_energy=sum(z^2),total_energy=sum(x$z^2),basis=x$basis,step=x$step,note="Orthonormal Haar DWT; descriptive scale energy, no coherence or significance test.")
}
