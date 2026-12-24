# Joint Gaussian ILR models. MNIW conjugacy and one-level random-intercept Gibbs.
.bayes_spd <- function(a,k,label) {
  if(!is.matrix(a)||!is.numeric(a)||is.complex(a)||!identical(dim(a),c(k,k))||any(!is.finite(a))||!isSymmetric(unname(a),tol=1e-10)) stop(label," must be a symmetric positive-definite matrix of required dimension.",call.=FALSE)
  tryCatch(chol(a),error=function(e)stop(label," must be positive definite.",call.=FALSE)); unname(a)
}
.bayes_input <- function(y,data,rhs,basis,total) {
  .check_total(total); m<-.mv_input(y,basis,min_n=2L); dat<-.reg_data(data,nrow(m$z)); rhs<-.reg_rhs(rhs,dat)
  mf<-stats::model.frame(rhs,dat,na.action=stats::na.fail); tt<-stats::terms(mf); X<-if(!length(attr(tt,"term.labels"))&&attr(tt,"intercept")==1L) matrix(1,nrow(m$z),1L,dimnames=list(rownames(dat),"(Intercept)")) else stats::model.matrix(tt,mf)
  if(nrow(X)!=nrow(m$z)||!ncol(X)||any(!is.finite(X))||qr(X)$rank!=ncol(X)) stop("Require finite, full-column-rank design.",call.=FALSE)
  xl<-lapply(mf[vapply(mf,is.factor,logical(1))],levels)
  # model.matrix converts character predictors to factors; freeze those levels too.
  ch<-mf[vapply(mf,is.character,logical(1))]; if(length(ch)) xl<-c(xl,lapply(ch,function(v) levels(factor(v))))
  list(X=X,Z=m$z,transform=m$tr,total=total,data=dat,rhs=rhs,terms=tt,xlevels=xl,contrasts=attr(X,"contrasts"))
}
.bayes_prior <- function(prior,p,q,mixed=FALSE) {
  if(!is.list(prior)||(length(prior)>0L&&is.null(names(prior)))||anyDuplicated(names(prior))||anyNA(names(prior))) stop("prior must be a named list.",call.=FALSE)
  allowed<-c("M0","V0","S0","nu0",if(mixed)c("T0","eta0"))
  if(any(!names(prior)%in%allowed)) stop("Unknown prior entries.",call.=FALSE)
  def<-list(M0=matrix(0,p,q),V0=diag(10,p),S0=diag(q),nu0=q+2L)
  if(mixed) def<-c(def,list(T0=diag(q),eta0=q+2L))
  for(nm in names(prior)) def[[nm]]<-prior[[nm]]
  if(!is.matrix(def$M0)||!is.numeric(def$M0)||is.complex(def$M0)||!identical(dim(def$M0),c(p,q))||any(!is.finite(def$M0))) stop("M0 must be finite p by q matrix.",call.=FALSE)
  def$V0<-.bayes_spd(def$V0,p,"V0"); def$S0<-.bayes_spd(def$S0,q,"S0"); def$nu0<-.mv_integer(def$nu0,q+2L,.Machine$integer.max,"nu0")
  if(mixed){def$T0<-.bayes_spd(def$T0,q,"T0"); def$eta0<-.mv_integer(def$eta0,q+2L,.Machine$integer.max,"eta0")}
  def
}
.bayes_iw <- function(S,nu) {q<-nrow(S); W<-matrix(stats::rWishart(1L,nu,chol2inv(chol(S)))[,,1L],q,q); chol2inv(chol(W))}
.bayes_mn <- function(M,V,S) M+t(chol(V))%*%matrix(stats::rnorm(length(M)),nrow(M),ncol(M))%*%chol(S)
.bayes_post <- function(X,Z,pr,Vn=NULL) {
  P<-chol2inv(chol(pr$V0)); if(is.null(Vn)) Vn<-chol2inv(chol(P+crossprod(X)))
  M<-Vn%*%(P%*%pr$M0+crossprod(X,Z)); E<-Z-X%*%M; d<-M-pr$M0
  S<-pr$S0+crossprod(E)+crossprod(d,P%*%d)
  list(M=M,V=Vn,S=(S+t(S))/2,nu=pr$nu0+nrow(X))
}
.bayes_arrays <- function(draws,chains,p,q,X,Z,mixed=FALSE) {
  if(as.double(draws)*chains*(p*q+q*q*(1+mixed))>5e7) stop("Requested posterior exceeds 50 million stored numbers; reduce dimensions or draws.",call.=FALSE)
  list(B=array(NA_real_,c(draws,chains,p,q),dimnames=list(NULL,NULL,colnames(X),colnames(Z))),Sigma=array(NA_real_,c(draws,chains,q,q),dimnames=list(NULL,NULL,colnames(Z),colnames(Z))),Psi=if(mixed) array(NA_real_,c(draws,chains,q,q),dimnames=list(NULL,NULL,colnames(Z),colnames(Z))) else NULL)
}
coda_bayes_regression <- function(y,data=NULL,rhs=~1,basis=NULL,total=1,prior=list(),draws=1000L,chains=4L,seed=NULL) {
  a<-.bayes_input(y,data,rhs,basis,total); X<-a$X; Z<-a$Z; p<-ncol(X); q<-ncol(Z)
  draws<-.mv_integer(draws,2L,1e6,"draws"); chains<-.mv_integer(chains,1L,100L,"chains"); pr<-.bayes_prior(prior,p,q); post<-.bayes_post(X,Z,pr)
  arr<-.bayes_arrays(draws,chains,p,q,X,Z)
  arr<-.mv_seed(seed,{for(j in seq_len(chains)) for(i in seq_len(draws)){S<-.bayes_iw(post$S,post$nu); arr$Sigma[i,j,,]<-S; arr$B[i,j,,]<-.bayes_mn(post$M,post$V,S)}; arr})
  structure(c(a,list(draws=arr,prior=pr,posterior=post,method="independent_conjugate",seed=seed,chains=chains,iterations=draws,warmup=0L)),class="agri_coda_bayes")
}
coda_bayes <- function(y,basis=NULL,total=1,prior=list(),draws=1000L,chains=4L,seed=NULL) {
  coda_bayes_regression(y,basis=basis,total=total,prior=prior,draws=draws,chains=chains,seed=seed)
}
coda_bayes_mixed <- function(y,data,group,rhs=~1,basis=NULL,total=1,prior=list(),draws=1000L,chains=4L,warmup=1000L,seed=NULL) {
  a<-.bayes_input(y,data,rhs,basis,total); X<-a$X; Z<-a$Z; p<-ncol(X); q<-ncol(Z); n<-nrow(Z)
  if(!is.character(group)||length(group)!=1L||is.na(group)||!group%in%names(data)||group%in%all.vars(rhs)) stop("group must name one grouping column not used as a fixed effect.",call.=FALSE)
  g<-factor(.unc_labels(data[[group]],n,"group")); ids<-as.integer(g); sets<-split(seq_len(n),g); G<-length(sets)
  if(G<3L||any(lengths(sets)<2L)) stop("Require at least three independent groups with at least two observations each.",call.=FALSE)
  draws<-.mv_integer(draws,2L,1e6,"draws"); chains<-.mv_integer(chains,2L,100L,"chains"); warmup<-.mv_integer(warmup,1L,1e6,"warmup")
  pr<-.bayes_prior(prior,p,q,TRUE); P<-chol2inv(chol(pr$V0)); Vn<-chol2inv(chol(P+crossprod(X)))
  arr<-.bayes_arrays(draws,chains,p,q,X,Z,TRUE)
  arr<-.mv_seed(seed,{
    for(j in seq_len(chains)) {
      S<-.bayes_iw(pr$S0,pr$nu0); T<-.bayes_iw(pr$T0,pr$eta0); B<-.bayes_mn(pr$M0,pr$V0,S); U<-matrix(0,G,q)
      for(i in seq_len(draws+warmup)) {
        Si<-chol2inv(chol(S)); Ti<-chol2inv(chol(T)); E<-Z-X%*%B
        for(k in seq_len(G)) {ind<-sets[[k]]; C<-chol2inv(chol(Ti+length(ind)*Si)); mu<-C%*%Si%*%colSums(E[ind,,drop=FALSE]); U[k,]<-as.vector(mu+t(chol(C))%*%stats::rnorm(q))}
        # Draw (Sigma,B) jointly conditional on U, then Psi conditional on U.
        post<-.bayes_post(X,Z-U[ids,,drop=FALSE],pr,Vn); S<-.bayes_iw(post$S,post$nu); B<-.bayes_mn(post$M,post$V,S)
        T<-.bayes_iw(pr$T0+crossprod(U),pr$eta0+G)
        if(i>warmup){h<-i-warmup; arr$B[h,j,,]<-B; arr$Sigma[h,j,,]<-S; arr$Psi[h,j,,]<-T}
      }
    }; arr
  })
  structure(c(a,list(draws=arr,prior=pr,group=group,method="gibbs_random_intercept",seed=seed,chains=chains,iterations=draws,warmup=warmup)),class="agri_coda_bayes")
}
.bayes_check <- function(object) {if(!inherits(object,"agri_coda_bayes")) stop("Supply a Bayesian agriCoDA fit.",call.=FALSE); object}
.bayes_params <- function(object) {
  object<-.bayes_check(object); a<-object$draws; p<-dim(a$B)[3L]; q<-dim(a$B)[4L]; n<-object$iterations*object$chains
  b<-matrix(a$B,n,p*q); colnames(b)<-as.vector(outer(colnames(object$X),colnames(object$Z),function(x,y)paste0("B[",x,",",y,"]")))
  covs<-function(x,label){ij<-which(lower.tri(matrix(0,q,q),diag=TRUE),arr.ind=TRUE); m<-vapply(seq_len(nrow(ij)),function(i) as.vector(x[,,ij[i,1],ij[i,2]]),numeric(n)); colnames(m)<-paste0(label,"[",ij[,1],",",ij[,2],"]"); m}
  cbind(b,covs(a$Sigma,"Sigma"),if(!is.null(a$Psi)) covs(a$Psi,"Psi"))
}
coda_posterior <- function(object,level=0.95,keep_draws=FALSE) {
  .scalar_number(level,"level",0,1,strict=TRUE); m<-.bayes_params(object); a<-(1-level)/2
  tab<-t(vapply(seq_len(ncol(m)),function(j)c(mean=mean(m[,j]),sd=stats::sd(m[,j]),median=stats::median(m[,j]),stats::setNames(stats::quantile(m[,j],c(a,1-a),names=FALSE),c("lower","upper"))),numeric(5)))
  rownames(tab)<-colnames(m); list(summary=tab,draws=if(keep_draws)m else NULL,chain=rep(seq_len(object$chains),each=object$iterations),iteration=rep(seq_len(object$iterations),object$chains),level=level,method=object$method)
}
.bayes_newX <- function(object,newdata) {
  if(is.null(newdata)) return(object$X)
  if(!is.data.frame(newdata)||nrow(newdata)<1L) stop("newdata must be a nonempty data frame.",call.=FALSE)
  mf<-stats::model.frame(object$terms,.reg_data(newdata,nrow(newdata)),na.action=stats::na.fail,xlev=object$xlevels)
  X<-if(!length(attr(object$terms,"term.labels"))&&attr(object$terms,"intercept")==1L) matrix(1,nrow(newdata),1L,dimnames=list(rownames(newdata),"(Intercept)")) else stats::model.matrix(object$terms,mf,contrasts.arg=object$contrasts)
  if(nrow(X)!=nrow(newdata)||!identical(colnames(X),colnames(object$X))||any(!is.finite(X))) stop("Prediction design differs from fit.",call.=FALSE); X
}
coda_posterior_predict <- function(object,newdata=NULL,type=c("center","predictive","ilr_center"),new_group=NULL,seed=NULL) {
  object<-.bayes_check(object); type<-match.arg(type); X<-.bayes_newX(object,newdata); n<-nrow(X); q<-ncol(object$Z); p<-ncol(X); D<-q+1L; a<-object$draws; N<-object$chains*object$iterations; mixed<-!is.null(a$Psi)
  if(as.double(N)*n*D>5e7) stop("Prediction exceeds 50 million stored numbers.",call.=FALSE)
  if(!is.null(new_group)&&(!mixed||type!="predictive")) stop("new_group only applies to mixed predictive draws.",call.=FALSE)
  if(mixed&&type=="predictive"&&is.null(new_group)) stop("Specify new_group labels explicitly for unseen groups; repeated labels share an intercept.",call.=FALSE)
  if(!is.null(new_group)) {g<-factor(.unc_labels(new_group,n,"new_group")); gi<-as.integer(g); G<-nlevels(g)}
  parts<-if(type=="ilr_center") colnames(object$Z) else object$transform$parts
  out<-array(NA_real_,c(N,n,length(parts)),dimnames=list(NULL,rownames(X),parts)); k<-0L
  .mv_seed(seed,{for(j in seq_len(object$chains)) for(i in seq_len(object$iterations)) {
    k<-k+1L; z<-X%*%matrix(a$B[i,j,,],p,q); colnames(z)<-colnames(object$Z)
    if(type=="predictive") {z<-z+matrix(stats::rnorm(n*q),n,q)%*%chol(matrix(a$Sigma[i,j,,],q,q)); if(mixed){u<-matrix(stats::rnorm(G*q),G,q)%*%chol(matrix(a$Psi[i,j,,],q,q)); z<-z+u[gi,,drop=FALSE]}}
    out[k,,]<-if(type=="ilr_center") z else coda_ilr_inv(z,object$transform$basis,object$total)
  }; out})
}
coda_bayes_diagnostics <- function(object) {
  object<-.bayes_check(object); if(object$method=="independent_conjugate") return(list(method=object$method,draws=object$iterations*object$chains,note="Independent direct draws; MCMC convergence diagnostics not applicable. Monte Carlo error still exists."))
  .mv_require("posterior"); m<-.bayes_params(object); tab<-t(vapply(seq_len(ncol(m)),function(j){v<-matrix(m[,j],object$iterations,object$chains); c(rhat=posterior::rhat(v),ess_bulk=posterior::ess_bulk(v),ess_tail=posterior::ess_tail(v),mcse_mean=posterior::mcse_mean(v))},numeric(4)))
  rownames(tab)<-colnames(m); list(table=tab,flag=!is.finite(tab[,1])|tab[,1]>1.01|!is.finite(tab[,2])|tab[,2]<400|!is.finite(tab[,3])|tab[,3]<400,note="Screening thresholds, not proof of convergence; inspect chains, prior and predictive checks. Random effects are integrated in prediction, not stored for diagnostics.")
}
coda_prior_sensitivity <- function(y,data=NULL,rhs=~1,priors,group=NULL,basis=NULL,total=1,draws=1000L,chains=4L,warmup=1000L,seed=NULL,level=0.95) {
  if(!is.list(priors)||length(priors)<2L||is.null(names(priors))) stop("Supply at least two named prior lists.",call.=FALSE); .check_names(names(priors),"Prior scenario names")
  .mv_seed(seed,{fits<-lapply(priors,function(pr) if(is.null(group)) coda_bayes_regression(y,data,rhs,basis,total,pr,draws,chains) else coda_bayes_mixed(y,data,group,rhs,basis,total,pr,draws,chains,warmup)); list(fits=fits,summaries=lapply(fits,coda_posterior,level=level),seed=seed,note="Compare scientifically plausible priors; not model averaging or a selection rule.")})
}
