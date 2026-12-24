# Complete compositions, size/shape and mixture response surfaces.
coda_complete_analysis <- function(x, complete = FALSE) {
  if(!identical(complete,TRUE))stop("Explicitly confirm that parts are mutually exclusive and exhaustive.");p<-coda_close(x);if(nrow(p)<2)stop("At least two compositions required.");h<-sqrt(p); fit<-stats::prcomp(h,center=TRUE,scale.=FALSE);list(composition=p,arithmetic_center=colMeans(p),hellinger_dist=stats::dist(h)/sqrt(2),pca=fit,variance_fraction=if(sum(fit$sdev^2)>0)fit$sdev^2/sum(fit$sdev^2) else rep(NA_real_,length(fit$sdev)),note="Hellinger geometry on a declared complete composition; not Aitchison geometry or a subcomposition-invariant method.")
}
coda_total_relative <- function(x, measured_total = NULL, total = 1) {
  a<-if(inherits(x,"agri_coda_data"))x$raw else .check_parts(x);a<-.check_parts(a); observed<-rowSums(a);if(any(!is.finite(observed)))stop("Nonfinite totals.")
  if(is.null(measured_total)){m<-observed;source<-"sum of supplied parts; not necessarily physical absolute amount"}else{if(!is.numeric(measured_total)||length(measured_total)!=nrow(a)||any(!is.finite(measured_total)|measured_total<=0))stop("Supply one positive measured total per row.");m<-measured_total;source<-"user-supplied measured total; assumes composition describes that quantity"}
  p<-coda_close(a,total);list(composition=p,observed_sum=observed,measured_total=m,log_total=log(m),absolute=sweep(p/total,1,m,"*"),source=source)
}
coda_size_shape <- function(x, basis = NULL, total = 1) {
  a<-.check_parts(x,TRUE);basis<-.ext_basis(a,basis);l<-rowMeans(log(a));size<-exp(l);if(any(!is.finite(size)|size<=0))stop("Size outside numeric range.");list(size=size,log_size=l,shape=coda_close(a,total),ilr=coda_ilr(a,basis),basis=basis,total=total,note="Positive commensurable linear measurements; geometric mean size, relative shape (not landmark Procrustes).")
}
coda_allometry <- function(x, basis = NULL, total = 1) {
  s<-coda_size_shape(x,basis,total);if(length(s$log_size)<3L||stats::var(s$log_size)==0)stop("At least three varying sizes required.");X<-cbind(1,s$log_size);fit<-stats::lm.fit(X,s$ilr);B<-matrix(fit$coefficients,nrow=2,dimnames=list(c("intercept","log_size"),colnames(s$basis)));if(any(!is.finite(B)))stop("Rank deficient allometry.");b<-drop(s$basis%*%B[2,]);names(b)<-rownames(s$basis);structure(list(coefficients=B,shape_slopes=b,absolute_log_slopes=1+b,residuals=fit$residuals,basis=s$basis,total=total,note="Descriptive multivariate log-linear size-shape model; no measurement-error correction."),class="agri_coda_allometry")
}
predict.agri_coda_allometry <- function(object,newdata,...) {if(!is.numeric(newdata)||!length(newdata)||any(!is.finite(newdata)|newdata<=0))stop("Supply positive geometric mean sizes.");z<-cbind(1,log(newdata))%*%object$coefficients;colnames(z)<-colnames(object$basis);coda_ilr_inv(z,object$basis,object$total)}
coda_mixture_design <- function(parts, degree = 2, lower = NULL, upper = NULL, max_points = 100000) {
  .check_names(parts,"parts");d<-length(parts);if(d<2L||d>50L)stop("Supply 2 to 50 mixture parts.");degree<-.ext_int(degree,"degree");max_points<-.ext_int(max_points,"max_points");if(max_points>1000000L)stop("max_points cannot exceed one million.");if(lchoose(degree+d-1,d-1)>log(max_points)+1e-12)stop("Grid exceeds max_points.")
  bounds<-function(v,default){if(is.null(v))return(rep(default,d));if(!is.numeric(v)||length(v)!=d||(!is.null(names(v))&&!identical(names(v),parts))||any(!is.finite(v)|v<0|v>1))stop("Invalid mixture bounds.");v};lo<-bounds(lower,0);hi<-bounds(upper,1);if(any(lo>hi)||sum(lo)>1+1e-10||sum(hi)<1-1e-10)stop("Infeasible bounds.")
  rec<-function(k,m){if(k==1L)return(matrix(m,ncol=1));do.call(rbind,lapply(0:m,function(i)cbind(i,rec(k-1L,m-i))))};p<-rec(d,degree)/degree;colnames(p)<-parts;keep<-rowSums(sweep(p,2,lo,"-")< -1e-10)==0&rowSums(sweep(p,2,hi,"-")>1e-10)==0;p<-p[keep,,drop=FALSE];if(!nrow(p))stop("No feasible point at this grid resolution.");p
}
.ext_mix_parts <- function(x,parts=NULL){a<-.check_parts(x);if(any(abs(rowSums(a)-1)>1e-8))stop("Mixture predictors must already sum to one; no implicit closing.");if(!is.null(parts))a<-.same_parts(a,parts);a}
.ext_mix_X <- function(a,degree){X<-a;colnames(X)<-paste0("linear:",colnames(a));if(degree==2L){ij<-utils::combn(ncol(a),2);I<-a[,ij[1,],drop=FALSE]*a[,ij[2,],drop=FALSE];colnames(I)<-paste0("pair:",ij[1,],":",ij[2,]);X<-cbind(X,I)};X}
coda_mixture_regression <- function(x, y, degree = 2) {
  a<-.ext_mix_parts(x);degree<-.ext_int(degree,"degree");if(!degree%in%c(1L,2L))stop("Only linear or quadratic Scheffe models.");if(!is.numeric(y)||length(y)!=nrow(a)||any(!is.finite(y)))stop("Finite numeric response required.");X<-.ext_mix_X(a,degree);fit<-stats::lm.fit(X,y);if(fit$rank<ncol(X))stop("Mixture design is rank deficient.");df<-nrow(X)-ncol(X);SSE<-sum(fit$residuals^2);structure(list(coefficients=fit$coefficients,parts=colnames(a),degree=degree,residuals=fit$residuals,df=df,sigma=if(df>0)sqrt(SSE/df) else NA_real_,note="Scheffe polynomial without intercept; boundary zeros are admissible.",training=a),class="agri_coda_mixture_reg")
}
predict.agri_coda_mixture_reg <- function(object,newdata,...) drop(.ext_mix_X(.ext_mix_parts(newdata,object$parts),object$degree)%*%object$coefficients)
coda_optimize <- function(object, candidates, direction = c("max", "min")) {
  if(!inherits(object,"agri_coda_mixture_reg"))stop("Expected mixture regression fit.");direction<-match.arg(direction);a<-.ext_mix_parts(candidates,object$parts);v<-predict(object,a);i<-if(direction=="max")which.max(v) else which.min(v);list(composition=a[i,,drop=FALSE],value=v[i],index=i,all_values=v,ties=which(v==v[i]),note="Optimum over supplied candidates only; no continuous global optimality guarantee or uncertainty adjustment.")
}
coda_pareto <- function(objectives, directions) {
  a<-.coord_matrix(as.matrix(objectives));if(nrow(a)>10000L)stop("Quadratic Pareto search limited to 10000 candidates.");if(!is.character(directions)||length(directions)!=ncol(a)||anyNA(directions)||!all(directions%in%c("max","min")))stop("One max/min direction per objective.");z<-sweep(a,2,ifelse(directions=="max",1,-1),"*");keep<-rep(TRUE,nrow(z));for(i in seq_len(nrow(z))){d<-sweep(z,2,z[i,],"-");keep[i]<-!any(rowSums(d>=0)==ncol(z)&rowSums(d>0)>0)};list(index=which(keep),nondominated=keep,objectives=a[keep,,drop=FALSE],note="Finite candidate nondominance; ties retained; no inferential guarantee.")
}
