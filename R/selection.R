# Training-only feature screening, balance learning and constrained regression.
.ml_flag <- function(x,label) {
  if(!is.logical(x)||length(x)!=1L||is.na(x)) stop(label," must be TRUE or FALSE.",call.=FALSE)
  x
}
.ml_y <- function(y,n,family=c("gaussian","binomial")) {
  family<-match.arg(family)
  if(!is.numeric(y)||is.complex(y)||!is.null(dim(y))||length(y)!=n||any(!is.finite(y))) stop("y must be a finite numeric vector aligned to rows.",call.=FALSE)
  if(family=="binomial" && (!all(y%in%c(0,1)) || length(unique(y))!=2L)) stop("Binary training y requires both 0 and 1.",call.=FALSE)
  as.numeric(y)
}
.ml_raw <- function(x) {
  if(inherits(x,"agri_coda_preprocess")) stop("Supply raw data, not an externally preprocessed object; learn preprocessing in training folds.",call.=FALSE)
  .check_parts(if(inherits(x,"agri_coda_data")) x$raw else x)
}
coda_select_parts <- function(x, min_prevalence=0, min_mean=0, max_parts=NULL, delta=NULL, mechanism=NULL) {
  a<-.ml_raw(x); .scalar_number(min_prevalence,"min_prevalence",0,1); .scalar_number(min_mean,"min_mean",0,1)
  prevalence<-colMeans(a>0); abundance<-colMeans(coda_close(a)); keep<-prevalence>0 & prevalence>=min_prevalence & abundance>=min_mean
  parts<-colnames(a)[keep]; if(length(parts)<2L) stop("Filtering leaves fewer than two parts.",call.=FALSE)
  score<-stats::setNames(rep(NA_real_,ncol(a)),colnames(a))
  if(!is.null(max_parts)) {
    max_parts<-.mv_integer(max_parts,2L,ncol(a),"max_parts")
    if(nrow(a)<2L) stop("Variance screening requires at least two training rows.",call.=FALSE)
    p<-.ml_positive(a[,parts,drop=FALSE],delta,mechanism)
    score[parts]<-apply(coda_clr(p),2L,stats::var)
    ranked<-order(-score[parts],parts,method="radix")
    parts<-parts[sort(ranked[seq_len(min(max_parts,length(parts)))])]
  }
  list(parts=parts,original_parts=colnames(a),table=data.frame(part=colnames(a),prevalence=unname(prevalence),mean_relative=unname(abundance),clr_variance=unname(score),selected=colnames(a)%in%parts),criteria=list(min_prevalence=min_prevalence,min_mean=min_mean,max_parts=max_parts),reference="Training prevalence and original full-composition mean; optional CLR variance within retained parts.")
}
.ml_positive <- function(a,delta=NULL,mechanism=NULL) {
  a<-.check_parts(a)
  if(!is.null(mechanism)&&is.null(delta)) stop("Supply delta with the zero mechanism.",call.=FALSE)
  if(!is.null(delta)) { .scalar_number(delta,"delta",0,1,strict=TRUE); if(is.null(mechanism)) stop("Specify the zero mechanism explicitly.",call.=FALSE); mechanism<-match.arg(mechanism,c("rounded","sampling")) }
  if(any(a==0)) {
    if(is.null(delta)) stop("Zeros require explicit delta and rounded/sampling mechanism; structural zeros are unsupported.",call.=FALSE)
    a<-coda_zero_replace(a,delta,mechanism,total=1)$composition
  } else a<-coda_close(a)
  a
}
coda_amalgamation <- function(x,groups,total=1) {
  a<-.check_parts(x); .check_total(total)
  if(!is.list(groups)||length(groups)<2L||is.null(names(groups))) stop("groups must be a named list of at least two disjoint sets.",call.=FALSE)
  .check_names(names(groups),"Group names")
  if(any(!vapply(groups,function(g)is.character(g)&&length(g)>0&&!anyNA(g),logical(1)))) stop("Each group needs named parts.",call.=FALSE)
  p<-unlist(groups,use.names=FALSE)
  if(anyDuplicated(p)||!setequal(p,colnames(a))) stop("Groups must partition all supplied parts exactly once.",call.=FALSE)
  a<-coda_close(a); out<-do.call(cbind,lapply(groups,function(g) rowSums(a[,g,drop=FALSE])))
  dimnames(out)<-list(rownames(a),names(groups)); coda_close(out,total)
}
.ml_balance_groups <- function(b,parts) {
  if(!is.list(b)||!all(c("numerator","denominator")%in%names(b))) stop("Each balance must have numerator and denominator.",call.=FALSE)
  n<-b$numerator; d<-b$denominator
  if(!is.character(n)||!is.character(d)||!length(n)||!length(d)||anyNA(c(n,d))||anyDuplicated(c(n,d))||!all(c(n,d)%in%parts)) stop("Balance groups must be nonempty, disjoint and present.",call.=FALSE)
  list(numerator=n,denominator=d)
}
.ml_bscore <- function(lx,b) {
  r<-length(b$numerator); s<-length(b$denominator)
  sqrt(r*s/(r+s))*(rowMeans(lx[,b$numerator,drop=FALSE])-rowMeans(lx[,b$denominator,drop=FALSE]))
}
.ml_bfit <- function(lx,y,b) {
  z<-.ml_bscore(lx,b); cz<-z-mean(z); v<-sum(cz^2)
  slope<-if(v<=.Machine$double.eps) 0 else sum(cz*(y-mean(y)))/v
  intercept<-mean(y)-slope*mean(z); list(intercept=intercept,slope=slope,mse=mean((y-intercept-slope*z)^2))
}
coda_select_balances <- function(x,y,candidates,folds=NULL,k=5L,group=NULL,complexity=0,penalties=NULL,seed=123L) {
  a<-.check_parts(x,positive=TRUE); y<-.ml_y(y,nrow(a)); .scalar_number(complexity,"complexity",0)
  if(!is.list(candidates)||!length(candidates)||is.null(names(candidates))) stop("Supply a named list of prespecified balance candidates.",call.=FALSE)
  .check_names(names(candidates),"Candidate names"); candidates<-lapply(candidates,.ml_balance_groups,parts=colnames(a))
  if(is.null(penalties)) penalties<-rep(0,length(candidates))
  if(!is.numeric(penalties)||length(penalties)!=length(candidates)||any(!is.finite(penalties)|penalties<0)) stop("penalties must be nonnegative and aligned to candidates.",call.=FALSE)
  if(is.null(folds)) folds<-coda_grouped_cv(nrow(a),group,k,seed)
  folds<-.ml_folds(folds,nrow(a),group); lx<-log(a)
  out<-lapply(seq_along(candidates),function(j){b<-candidates[[j]]; pred<-rep(NA_real_,nrow(a))
    for(f in folds){m<-.ml_bfit(lx[f$train,,drop=FALSE],y[f$train],b); pred[f$test]<-m$intercept+m$slope*.ml_bscore(lx[f$test,,drop=FALSE],b)}
    size<-length(c(b$numerator,b$denominator)); mse<-mean((pred-y)^2); data.frame(candidate=names(candidates)[j],mse=mse,size=size,penalty=penalties[j],objective=mse+complexity*size+penalties[j])})
  tab<-do.call(rbind,out); tab<-tab[order(tab$objective,tab$size,tab$candidate),,drop=FALSE]; b<-candidates[[tab$candidate[1L]]]
  structure(list(balance=b,fit=.ml_bfit(lx,y,b),parts=colnames(a),ranking=tab,folds=folds,interpretation="Selection CV; not external performance; prespecify candidates independently of outcomes."),class="agri_coda_balance_learning")
}
coda_balance_learning <- function(x,y,max_size=min(4L,ncol(.coda_matrix(x))),complexity=0,allowed_numerator=NULL,allowed_denominator=NULL,max_candidates=50000L) {
  a<-.check_parts(x,positive=TRUE); y<-.ml_y(y,nrow(a)); lx<-log(a); parts<-colnames(a)
  max_size<-.mv_integer(max_size,2L,ncol(a),"max_size"); max_candidates<-.mv_integer(max_candidates,1L,.Machine$integer.max,"max_candidates"); .scalar_number(complexity,"complexity",0)
  if(is.null(allowed_numerator)) allowed_numerator<-parts
  if(is.null(allowed_denominator)) allowed_denominator<-parts
  .check_names(allowed_numerator,"Allowed numerator"); .check_names(allowed_denominator,"Allowed denominator")
  if(!all(c(allowed_numerator,allowed_denominator)%in%parts)||!length(allowed_numerator)||!length(allowed_denominator)) stop("Allowed sets must be nonempty subsets.",call.=FALSE)
  if(as.double(length(allowed_numerator))*length(allowed_denominator)>max_candidates) stop("Candidate budget exceeded; restrict allowed groups or screen parts inside training.",call.=FALSE)
  candidates<-list(); for(n in allowed_numerator) for(d in setdiff(allowed_denominator,n)) candidates[[length(candidates)+1L]]<-list(numerator=n,denominator=d)
  if(!length(candidates)) stop("No disjoint balance possible.",call.=FALSE)
  path<-list(); best<-NULL; budget<-0L
  for(size in seq.int(2L,max_size)) {
    if(!length(candidates)) break
    budget<-budget+length(candidates); if(budget>max_candidates) stop("Candidate budget exceeded.",call.=FALSE)
    loss<-vapply(candidates,function(b).ml_bfit(lx,y,b)$mse,numeric(1)); j<-which.min(loss); b<-candidates[[j]]; objective<-loss[j]+complexity*size
    path[[length(path)+1L]]<-list(balance=b,mse=loss[j],objective=objective,size=size)
    if(is.null(best)||objective<best$objective) best<-path[[length(path)]]
    remaining<-setdiff(parts,c(b$numerator,b$denominator)); candidates<-list()
    for(v in intersect(remaining,allowed_numerator)) candidates[[length(candidates)+1L]]<-list(numerator=c(b$numerator,v),denominator=b$denominator)
    for(v in intersect(remaining,allowed_denominator)) candidates[[length(candidates)+1L]]<-list(numerator=b$numerator,denominator=c(b$denominator,v))
  }
  structure(list(balance=best$balance,fit=.ml_bfit(lx,y,best$balance),parts=parts,path=path,candidates_evaluated=budget,interpretation="Greedy training loss; tune complexity/size in nested CV; not globally optimal."),class="agri_coda_balance_learning")
}
predict.agri_coda_balance_learning <- function(object,newdata,...) {
  a<-.same_parts(.check_parts(newdata,positive=TRUE),object$parts)
  object$fit$intercept+object$fit$slope*.ml_bscore(log(a),object$balance)
}
# Exact proximal operator (up to bisection error) for L1 + L2 with sum(b)=0.
.ml_prox <- function(v,tau,ridge) {
  if(tau==0) return((v-mean(v))/(1+ridge))
  soft<-function(u) sign(u)*pmax(abs(u)-tau,0)
  lo<-min(v)-tau; hi<-max(v)+tau
  for(i in seq_len(75L)) {mid<-lo+(hi-lo)/2; if(sum(soft(v-mid))>0) lo<-mid else hi<-mid}
  b<-soft(v-(lo+(hi-lo)/2))/(1+ridge)
  b
}
coda_logcontrast_penalized <- function(x,y,lambda=0.1,alpha=1,tol=1e-7,maxit=10000L) {
  a<-.check_parts(x,positive=TRUE); y<-.ml_y(y,nrow(a)); .scalar_number(lambda,"lambda",0,strict=TRUE); .scalar_number(alpha,"alpha",0,1); .scalar_number(tol,"tol",0,1,strict=TRUE)
  maxit<-.mv_integer(maxit,1L,.Machine$integer.max,"maxit")
  z<-coda_clr(a); center<-colMeans(z); X<-sweep(z,2L,center,"-"); yc<-y-mean(y); n<-nrow(X)
  L<-max(svd(X,nu=0,nv=0)$d)^2/n; if(!is.finite(L)) stop("Invalid design scale.",call.=FALSE)
  step<-1/max(L,1e-12); b<-rep(0,ncol(X)); v<-b; momentum<-1; converged<-FALSE
  prox<-function(u) .ml_prox(u-step*drop(crossprod(X,drop(X%*%u)-yc))/n,step*lambda*alpha,step*lambda*(1-alpha))
  for(iter in seq_len(maxit)) {
    next_b<-prox(v); residual<-max(abs(next_b-prox(next_b)))/step
    if(residual<=tol && abs(sum(next_b))<=tol*max(1,sum(abs(next_b)))) {b<-next_b; converged<-TRUE; break}
    tnext<-(1+sqrt(1+4*momentum^2))/2; v<-next_b+(momentum-1)/tnext*(next_b-b); b<-next_b; momentum<-tnext
  }
  if(!converged) stop("Constrained solver did not converge; increase maxit or lambda.",call.=FALSE)
  names(b)<-colnames(a); intercept<-mean(y)-sum(center*b)
  structure(list(coefficients=b,intercept=intercept,parts=colnames(a),lambda=lambda,alpha=alpha,iterations=iter,proximal_residual=residual,constraint=sum(b),objective=mean((y-intercept-drop(z%*%b))^2)/2+lambda*(alpha*sum(abs(b))+(1-alpha)*sum(b^2)/2),converged=converged),class="agri_coda_penalized")
}
coda_lasso <- function(x,y,lambda=0.1,tol=1e-7,maxit=10000L) coda_logcontrast_penalized(x,y,lambda,1,tol,maxit)
coda_elasticnet <- function(x,y,lambda=0.1,alpha=0.5,tol=1e-7,maxit=10000L) coda_logcontrast_penalized(x,y,lambda,alpha,tol,maxit)
predict.agri_coda_penalized <- function(object,newdata,...) {
  a<-.same_parts(.check_parts(newdata,positive=TRUE),object$parts); object$intercept+drop(coda_clr(a)%*%object$coefficients)
}
coda_stability_selection <- function(x,y,lambda=0.1,alpha=1,B=100L,fraction=0.5,group=NULL,threshold=0.8,coefficient_tol=1e-6,seed=123L) {
  a<-.check_parts(x,positive=TRUE); y<-.ml_y(y,nrow(a)); B<-.mv_integer(B,2L,.Machine$integer.max,"B")
  .scalar_number(fraction,"fraction",0,1,strict=TRUE); .scalar_number(threshold,"threshold",0,1); .scalar_number(coefficient_tol,"coefficient_tol",0,strict=TRUE)
  g<-if(is.null(group)) as.character(seq_len(nrow(a))) else .unc_labels(group,nrow(a),"group"); u<-unique(g); m<-floor(length(u)*fraction)
  if(m<2L) stop("Subsampling requires at least two independent groups.",call.=FALSE)
  .mv_seed(seed,{
    draws<-matrix(NA_real_,B,ncol(a),dimnames=list(NULL,colnames(a))); errors<-rep(NA_character_,B)
    for(i in seq_len(B)){idx<-which(g%in%sample(u,m)); fit<-tryCatch(coda_logcontrast_penalized(a[idx,,drop=FALSE],y[idx],lambda,alpha),error=function(e)e)
      if(inherits(fit,"error")) errors[i]<-conditionMessage(fit) else draws[i,]<-fit$coefficients}
    ok<-stats::complete.cases(draws); if(!any(ok)) stop("All subsample fits failed.",call.=FALSE)
    if(any(!ok)) warning("Some subsample fits failed; inspect errors.",call.=FALSE)
    freq<-colMeans(abs(draws[ok,,drop=FALSE])>coefficient_tol)
    list(table=data.frame(part=names(freq),frequency=unname(freq),selected=unname(freq)>=threshold),coefficients=draws,errors=errors,n_success=sum(ok),interpretation="Descriptive subsampling frequencies; no formal false-selection bound.")
  })
}
