# Regression layer. No silent row deletion, closure of counts, or zero replacement.
.reg_data <- function(data,n) {
  if(is.null(data)) return(data.frame(row.names=seq_len(n)))
  if(!is.data.frame(data)||nrow(data)!=n||anyDuplicated(names(data))||anyNA(data)) stop("data must be a complete data frame aligned with observations.",call.=FALSE)
  if(any(vapply(data,function(a) is.numeric(a)&&any(!is.finite(a)),logical(1)))) stop("Nonfinite covariates.",call.=FALSE)
  data
}
.reg_rhs <- function(rhs,data) {
  if(!inherits(rhs,"formula")||length(rhs)!=2L||!all(all.vars(rhs)%in%names(data))|| "." %in% all.names(rhs)||"offset" %in% all.names(rhs)) stop("Supply an explicit one-sided formula using columns of data; dot and offsets are unsupported.",call.=FALSE)
  rhs
}
.reg_formula <- function(rhs,response) {
  stats::as.formula(call("~",as.name(response),rhs[[2L]]),env=environment(rhs))
}
.reg_check <- function(fit) {
  if(fit$rank!=ncol(stats::model.matrix(fit))||fit$df.residual<1L||any(!is.finite(stats::coef(fit)))) stop("Rank deficient or insufficient residual degrees of freedom.",call.=FALSE)
  invisible(fit)
}
.reg_coords <- function(z) { colnames(z)<-paste0(".ac_z",seq_len(ncol(z))); as.data.frame(z) }
.reg_add <- function(data,z) {
  zz <- .reg_coords(z)
  if(any(names(zz)%in%names(data))||".ac_y"%in%names(data)) stop("Reserved .ac_y or .ac_z* column names.",call.=FALSE)
  cbind(data,zz)
}
.reg_scalar <- function(x,y,data,rhs,basis,family=NULL) {
  m <- .mv_input(x,basis,min_n=3L); n <- nrow(m$z)
  if(!is.numeric(y)||is.complex(y)||!is.null(dim(y))||length(y)!=n||any(!is.finite(y))) stop("y must be a finite numeric vector aligned with x.",call.=FALSE)
  data <- .reg_data(data,n); rhs <- .reg_rhs(rhs,data); dat <- .reg_add(data,m$z); dat$.ac_y<-y
  f <- .reg_formula(rhs,".ac_y")
  for(nm in names(.reg_coords(m$z))) f[[3L]]<-call("+",f[[3L]],as.name(nm))
  if(is.null(family)) fit<-stats::lm(f,data=dat,na.action=stats::na.fail) else {
    if(!inherits(family,"family")||!family$family%in%c("gaussian","binomial","poisson","Gamma","quasipoisson","quasibinomial")) stop("Supply a supported R family object.",call.=FALSE)
    if(family$family%in%c("binomial","quasibinomial")&&any(!y%in%c(0,1))) stop("Binomial response must be binary 0/1; grouped trials not supported.",call.=FALSE)
    if(family$family%in%c("poisson","quasipoisson")&&any(y<0|y!=floor(y))) stop("Count response must be nonnegative integers.",call.=FALSE)
    fit<-stats::glm(f,data=dat,family=family,na.action=stats::na.fail)
    if(!isTRUE(fit$converged)||isTRUE(fit$boundary)) stop("GLM convergence/boundary failure.",call.=FALSE)
    if(family$family%in%c("binomial","quasibinomial")&&any(stats::fitted(fit)<1e-8|stats::fitted(fit)>1-1e-8)) warning("Extreme fitted probabilities; investigate separation.",call.=FALSE)
  }
  .reg_check(fit); idx<-names(.reg_coords(m$z)); beta<-as.vector(m$tr$basis%*%stats::coef(fit)[idx]); names(beta)<-m$tr$parts
  cov<-m$tr$basis%*%stats::vcov(fit)[idx,idx,drop=FALSE]%*%t(m$tr$basis)
  structure(list(backend=fit,transform=m$tr,part_coefficients=beta,part_vcov=cov,data=data,y=y,kind=if(is.null(family)) "lm" else "glm",assumptions="Independent units; additive ILR block; fixed basis; no automatic zero handling."),class="agri_coda_reg")
}
coda_lm <- function(x,y,data=NULL,rhs=~1,basis=NULL) .reg_scalar(x,y,data,rhs,basis)
coda_logcontrast <- function(x,y,data=NULL,rhs=~1,basis=NULL) coda_lm(x,y,data,rhs,basis)
coda_glm <- function(x,y,family=stats::binomial(),data=NULL,rhs=~1,basis=NULL) .reg_scalar(x,y,data,rhs,basis,family)
predict.agri_coda_reg <- function(object,newdata,data=NULL,type=c("response","link"),...) {
  type<-match.arg(type); z<-coda_transform_apply(object$transform,newdata); dat<-.reg_add(.reg_data(data,nrow(z)),z)
  if(object$kind=="lm") stats::predict(object$backend,newdata=dat,...) else stats::predict(object$backend,newdata=dat,type=type,...)
}
# Multivariate Gaussian regression: joint residual covariance, center on simplex.
coda_logistic_regression <- function(y,data,rhs=~1,basis=NULL,total=1) {
  .check_total(total); m<-.mv_input(y,basis,min_n=3L); dat<-.reg_data(data,nrow(m$z)); rhs<-.reg_rhs(rhs,dat)
  if(".ac_y"%in%names(dat)) stop("Reserved .ac_y name.",call.=FALSE)
  dat$.ac_y<-if(ncol(m$z)==1L) as.vector(m$z) else I(m$z)
  fit<-stats::lm(.reg_formula(rhs,".ac_y"),data=dat,na.action=stats::na.fail,x=TRUE,y=TRUE)
  .reg_check(fit); E<-matrix(stats::residuals(fit),ncol=ncol(m$z)); colnames(E)<-colnames(m$z)
  S<-crossprod(E)/fit$df.residual
  if(qr(S)$rank<ncol(S)||fit$df.residual<ncol(S)) stop("Joint residual covariance is singular; reduce dimension or increase replication.",call.=FALSE)
  B<-matrix(stats::coef(fit),nrow=ncol(fit$x),dimnames=list(colnames(fit$x),colnames(m$z)))
  structure(list(backend=fit,transform=m$tr,coefficients=B,sigma=S,total=total,data=data,y=m$z,kind="logistic_normal",assumptions="Independent homoscedastic Gaussian ILR errors; inverse mean is compositional center, not arithmetic expectation."),class="agri_coda_response")
}
.reg_design_matrix <- function(object,newdata) {
  f<-object$backend; tt<-stats::delete.response(stats::terms(f))
  mf<-stats::model.frame(tt,newdata,na.action=stats::na.fail,xlev=f$xlevels)
  mm<-stats::model.matrix(tt,mf,contrasts.arg=f$contrasts)
  if(!identical(colnames(mm),rownames(object$coefficients))||any(!is.finite(mm))) stop("Prediction design differs from fit.",call.=FALSE)
  mm
}
predict.agri_coda_response <- function(object,newdata,type=NULL,...) {
  if(is.null(type)) type<-if(object$kind=="logistic_normal") "center" else "mean"
  type<-match.arg(type,c("center","ilr","mean")); newdata<-.reg_data(newdata,nrow(newdata))
  if(object$kind=="logistic_normal") {
    if(type=="mean") stop("Arithmetic mean requires integration over the logistic-normal distribution; use center.",call.=FALSE)
    z<-.reg_design_matrix(object,newdata)%*%object$coefficients
    if(type=="ilr") return(z)
    return(coda_ilr_inv(z,object$transform$basis,object$total))
  }
  if(type!="mean") stop("Dirichlet/multinomial predictions are arithmetic means; specify type='mean'.",call.=FALSE)
  if(object$kind=="dirichlet") p<-stats::predict(object$backend,newdata=newdata,mu=TRUE,alpha=FALSE,phi=FALSE) else p<-stats::predict(object$backend,newdata=newdata,type="probs")
  D<-length(object$parts); n<-nrow(newdata)
  if(is.null(dim(p))) {
    if(object$kind=="multinomial"&&D==2L&&length(p)==n) p<-cbind(1-p,p) else p<-matrix(p,nrow=n,byrow=TRUE)
  }
  p<-as.matrix(p); if(nrow(p)!=n||ncol(p)!=D||any(!is.finite(p))||any(p<0)||any(abs(rowSums(p)-1)>1e-6)) stop("Unexpected backend prediction shape or probabilities.",call.=FALSE)
  if(!is.null(colnames(p))&&setequal(colnames(p),object$parts)) p<-p[,object$parts,drop=FALSE]
  colnames(p)<-object$parts; coda_close(p,object$total)
}
coda_dirichlet_regression <- function(y,data,rhs=~1,total=1) {
  .mv_require("DirichletReg"); .check_total(total); a<-coda_close(.check_parts(y,TRUE)); dat<-.reg_data(data,nrow(a)); rhs<-.reg_rhs(rhs,dat)
  if(".ac_y"%in%names(dat)||"|"%in%all.names(rhs)) stop("Reserved response name or unsupported precision formula.",call.=FALSE)
  dat$.ac_y<-DirichletReg::DR_data(a,trafo=FALSE)
  fit<-do.call(DirichletReg::DirichReg,list(formula=.reg_formula(rhs,".ac_y"),data=dat,model="alternative"))
  structure(list(backend=fit,parts=colnames(a),total=total,data=data,y=a,kind="dirichlet",assumptions="Independent positive proportions, Dirichlet likelihood; constant precision; inspect backend convergence."),class="agri_coda_response")
}
coda_multinomial <- function(y,data,rhs=~1,total=1,maxit=200L) {
  .mv_require("nnet"); .check_total(total); a<-.check_parts(y); if(any(a!=floor(a))||any(colSums(a)==0)) stop("Integer counts and every category observed are required.",call.=FALSE)
  dat<-.reg_data(data,nrow(a)); rhs<-.reg_rhs(rhs,dat); if(".ac_y"%in%names(dat)) stop("Reserved response name.",call.=FALSE)
  dat$.ac_y<-I(a); fit<-nnet::multinom(.reg_formula(rhs,".ac_y"),data=dat,trace=FALSE,Hess=TRUE,maxit=maxit,na.action=stats::na.fail)
  if(fit$convergence!=0L) stop("Multinomial optimization did not converge.",call.=FALSE)
  if(qr(fit$Hessian)$rank<nrow(fit$Hessian)) warning("Singular Hessian; inspect separation or design.",call.=FALSE)
  structure(list(backend=fit,parts=colnames(a),total=total,data=data,y=a,kind="multinomial",assumptions="Independent multinomial count vectors conditional on row totals; no overdispersion or structural zeros."),class="agri_coda_response")
}
coda_predict <- function(object,newdata,...){stats::predict(object,newdata=newdata,...)}
