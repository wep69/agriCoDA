# Explicit resampling units. Callbacks receive data and original indices.
.unc_stat <- function(v, names_expected=NULL) {
  if(!is.numeric(v)||is.complex(v)||!is.null(dim(v))||!length(v)||any(!is.finite(v)))
    stop("Statistic must return a finite numeric vector.",call.=FALSE)
  if(is.null(names(v))) names(v)<-paste0("stat",seq_along(v))
  .check_names(names(v),"Statistic names")
  if(!is.null(names_expected)&&!identical(names(v),names_expected)) stop("Statistic names/length changed.",call.=FALSE)
  v
}
.unc_default <- function(x,data,index) colMeans(coda_ilr(x))
.unc_labels <- function(x,n,label) {
  if(length(x)!=n||anyNA(x)||!is.atomic(x)||any(!nzchar(as.character(x)))) stop(label," must identify every row.",call.=FALSE)
  as.character(x)
}
.unc_index <- function(rows,group=NULL) data.frame(source=rows,group=if(is.null(group)) seq_along(rows) else group)
.unc_run <- function(observed,generate,B,seed,min_success,kind,keep_indices=FALSE) {
  B<-.mv_integer(B,2L,.Machine$integer.max,"B"); .scalar_number(min_success,"min_success",0,1)
  if(min_success<=0||!is.logical(keep_indices)||length(keep_indices)!=1L||is.na(keep_indices)) stop("Invalid success threshold or index flag.",call.=FALSE)
  observed<-.unc_stat(observed); p<-length(observed)
  .mv_seed(seed,{
    draws<-matrix(NA_real_,B,p,dimnames=list(NULL,names(observed))); status<-rep("ok",B); warnings<-vector("list",B); indices<-if(keep_indices) vector("list",B) else NULL
    for(i in seq_len(B)) {
      w<-character(); ans<-tryCatch(withCallingHandlers(generate(),warning=function(e){w<<-c(w,conditionMessage(e)); invokeRestart("muffleWarning")}),error=function(e)e)
      if(!inherits(ans,"error")) {
        v<-tryCatch(.unc_stat(ans$value,names(observed)),error=function(e)e)
        if(inherits(v,"error")) ans<-v else {draws[i,]<-v; if(keep_indices) indices[[i]]<-ans$index}
      }
      if(inherits(ans,"error")) status[i]<-conditionMessage(ans)
      warnings[[i]]<-w
    }
    ok<-status=="ok"; if(sum(ok)<2L||mean(ok)<min_success) stop("Insufficient valid replicates: ",sum(ok),"/",B,"; first failure: ",status[which(!ok)[1L]],call.=FALSE)
    if(any(!ok)) warning("Some replicates failed; intervals conditional on successful fits.",call.=FALSE)
    if(any(lengths(warnings)>0)) warning("Warnings captured in resampling result; inspect them.",call.=FALSE)
    structure(list(estimate=observed,draws=draws,status=status,warnings=warnings,successful=sum(ok),B=B,seed=seed,method=kind,indices=indices,interpretation="Resampling distribution, not a Bayesian posterior. Callback defines the estimand and must refit all learned steps."),class="agri_coda_bootstrap")
  })
}
.unc_resample <- function(x,data,statistic,B,seed,min_success,keep_indices,sampler,original,kind) {
  if(!is.function(statistic)) stop("statistic must be a function(x, data, index).",call.=FALSE)
  a<-.check_parts(x); d<-.reg_data(data,nrow(a))
  .unc_run(statistic(a,d,original),function(){ix<-sampler(); list(value=statistic(a[ix$source,,drop=FALSE],d[ix$source,,drop=FALSE],ix),index=ix)},B,seed,min_success,kind,keep_indices)
}
coda_bootstrap <- function(x,statistic=.unc_default,data=NULL,B=999L,strata=NULL,seed=NULL,min_success=1,keep_indices=FALSE) {
  n<-nrow(.check_parts(x)); if(n<2L) stop("At least two rows required.",call.=FALSE)
  s<-if(is.null(strata)) rep("all",n) else .unc_labels(strata,n,"strata")
  sets<-split(seq_len(n),s); if(any(lengths(sets)<2L)) stop("At least two independent rows per stratum required.",call.=FALSE)
  sampler<-function(){i<-unlist(lapply(sets,function(v)v[sample.int(length(v),length(v),replace=TRUE)]),use.names=FALSE); .unc_index(i)}
  .unc_resample(x,data,statistic,B,seed,min_success,keep_indices,sampler,.unc_index(seq_len(n)),"iid or stratified row bootstrap")
}
coda_clustered_bootstrap <- function(x,cluster,statistic=.unc_default,data=NULL,B=999L,strata=NULL,seed=NULL,min_success=1,keep_indices=FALSE) {
  n<-nrow(.check_parts(x)); g<-.unc_labels(cluster,n,"cluster"); s<-if(is.null(strata)) rep("all",n) else .unc_labels(strata,n,"strata")
  members<-split(seq_len(n),g); group_strata<-vapply(members,function(i){v<-unique(s[i]); if(length(v)!=1L) stop("A cluster cannot cross strata.",call.=FALSE); v},character(1))
  sets<-split(seq_along(members),group_strata); if(any(lengths(sets)<2L)) stop("At least two independent clusters per stratum required.",call.=FALSE)
  sampler<-function(){j<-unlist(lapply(sets,function(v)v[sample.int(length(v),length(v),replace=TRUE)]),use.names=FALSE); blocks<-members[j]; .unc_index(unlist(blocks,use.names=FALSE),rep(seq_along(j),lengths(blocks)))}
  .unc_resample(x,data,statistic,B,seed,min_success,keep_indices,sampler,.unc_index(seq_len(n),match(g,names(members))),"whole-cluster bootstrap; copied clusters receive new index$group IDs")
}
coda_block_bootstrap <- function(x,block_length,statistic=.unc_default,data=NULL,B=999L,seed=NULL,min_success=1,keep_indices=FALSE) {
  n<-nrow(.check_parts(x)); l<-.mv_integer(block_length,1L,max(1L,n-1L),"block_length"); if(n<3L) stop("At least three ordered rows required.",call.=FALSE)
  sampler<-function(){starts<-sample.int(n,ceiling(n/l),replace=TRUE); rows<-unlist(lapply(starts,function(j)(j-1L+seq_len(l)-1L)%%n+1L),use.names=FALSE)[seq_len(n)]; .unc_index(rows,rep(seq_along(starts),each=l)[seq_len(n)])}
  .unc_resample(x,data,statistic,B,seed,min_success,keep_indices,sampler,.unc_index(seq_len(n)),"circular moving-block bootstrap for a single stationary ordered series")
}
coda_parametric_bootstrap <- function(object,x=NULL,statistic=.unc_default,B=999L,seed=NULL,min_success=1) {
  if(!is.function(statistic)) stop("statistic must be a function(x, data, index).",call.=FALSE)
  if(inherits(object,"agri_coda_distribution")) {
    a<-.same_parts(.check_parts(x,TRUE),object$parts); n<-nrow(a); if(n!=object$n) stop("x must be the original observations used for fitting.",call.=FALSE)
    a<-coda_close(a); d<-.reg_data(NULL,n); sim<-function() coda_simulate(object,n)
  } else {
    object<-.reg_joint(object); if(!is.null(x)) stop("x is recovered from the joint regression object; omit x.",call.=FALSE)
    a<-coda_ilr_inv(object$y,object$transform$basis,object$total); n<-nrow(a); d<-.reg_data(object$data,n); mu<-object$backend$x%*%object$coefficients; q<-ncol(mu)
    sim<-function(){z<-mu+matrix(stats::rnorm(n*q),n,q)%*%chol(object$sigma); colnames(z)<-colnames(object$transform$basis); coda_ilr_inv(z,object$transform$basis,object$total)}
  }
  ix<-.unc_index(seq_len(n)); .unc_run(statistic(a,d,ix),function() list(value=statistic(sim(),d,ix),index=ix),B,seed,min_success,"parametric bootstrap under fitted model; fixed covariates for regression")
}
coda_bootstrap_ci <- function(object,level=0.95,method=c("percentile","basic","normal")) {
  if(!inherits(object,"agri_coda_bootstrap")) stop("Supply a bootstrap result.",call.=FALSE)
  .scalar_number(level,"level",0,1,strict=TRUE); method<-match.arg(method); d<-object$draws[object$status=="ok",,drop=FALSE]; a<-(1-level)/2
  qs<-vapply(seq_len(ncol(d)),function(j) stats::quantile(d[,j],c(a,1-a),names=FALSE),numeric(2)); se<-apply(d,2L,stats::sd); bias<-colMeans(d)-object$estimate
  ci<-switch(method,percentile=qs,basic=rbind(2*object$estimate-qs[2,],2*object$estimate-qs[1,]),normal=rbind(object$estimate-bias-stats::qnorm(1-a)*se,object$estimate-bias+stats::qnorm(1-a)*se))
  data.frame(statistic=names(object$estimate),estimate=as.numeric(object$estimate),bias=as.numeric(bias),se=as.numeric(se),lower=as.numeric(ci[1,]),upper=as.numeric(ci[2,]),level=level,method=method,successful=object$successful,row.names=NULL)
}
