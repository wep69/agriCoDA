# Uncertainty summaries distinguish posterior probabilities from resampling frequencies.
.unc_draw_matrix <- function(draws) {
  if(!is.matrix(draws)||!is.numeric(draws)||is.complex(draws)||nrow(draws)<2L||ncol(draws)<1L||any(!is.finite(draws))) stop("Draws must be a finite numeric matrix, at least two rows.",call.=FALSE)
  if(is.null(colnames(draws))) colnames(draws)<-paste0("quantity",seq_len(ncol(draws)))
  .check_names(colnames(draws),"Draw names"); draws
}
coda_uncertainty <- function(draws,level=0.95) {
  .scalar_number(level,"level",0,1,strict=TRUE)
  if(inherits(draws,"agri_coda_bootstrap")) return(coda_bootstrap_ci(draws,level))
  if(inherits(draws,"agri_coda_bayes")) return(coda_posterior(draws,level)$summary)
  if(is.array(draws)&&length(dim(draws))==3L) {
    if(!is.numeric(draws)||any(!is.finite(draws))||any(dim(draws)<1L)) stop("Invalid prediction array.",call.=FALSE)
    dims<-dim(draws); rn<-dimnames(draws)[[2L]]; pn<-dimnames(draws)[[3L]]
    if(is.null(rn)) rn<-paste0("row",seq_len(dims[2L])); if(is.null(pn)) pn<-paste0("part",seq_len(dims[3L]))
    m<-matrix(draws,dims[1L],dims[2L]*dims[3L]); colnames(m)<-make.unique(as.vector(outer(rn,pn,paste,sep=":")))
  } else m<-draws
  m<-.unc_draw_matrix(m); a<-(1-level)/2
  tab<-t(vapply(seq_len(ncol(m)),function(j)c(mean=mean(m[,j]),sd=stats::sd(m[,j]),median=stats::median(m[,j]),stats::setNames(stats::quantile(m[,j],c(a,1-a),names=FALSE),c("lower","upper"))),numeric(5)))
  rownames(tab)<-colnames(m); tab
}
coda_uncertainty_propagate <- function(generator,statistic,B=1000L,seed=NULL,level=0.95) {
  if(!is.function(generator)||!is.function(statistic)) stop("Supply generator() and statistic(draw) callbacks.",call.=FALSE)
  B<-.mv_integer(B,2L,1e6,"B"); .scalar_number(level,"level",0,1,strict=TRUE)
  .mv_seed(seed,{
    v<-.unc_stat(statistic(generator())); draws<-matrix(NA_real_,B,length(v),dimnames=list(NULL,names(v))); draws[1L,]<-v
    for(i in seq.int(2L,B)) draws[i,]<-.unc_stat(statistic(generator()),names(v))
    list(draws=draws,summary=coda_uncertainty(draws,level),seed=seed,interpretation="Monte Carlo uncertainty conditional on the specified joint generator; no automatic probabilistic meaning assigned to input distributions.")
  })
}
coda_probability_relevance <- function(x,y,threshold,source=c("posterior","bootstrap","simulation"),iid=FALSE) {
  if(missing(source)) stop("Declare source explicitly: posterior, bootstrap or simulation.",call.=FALSE)
  source<-match.arg(source); .scalar_number(threshold,"threshold",0,Inf,strict=TRUE)
  if(!is.logical(iid)||length(iid)!=1L||is.na(iid)) stop("iid must be TRUE or FALSE.",call.=FALSE)
  # Rows are paired draws. For 3-D inputs, compare each corresponding observation.
  if(is.matrix(x)&&is.matrix(y)) {
    x<-.check_parts(x,TRUE); y<-.same_parts(.check_parts(y,TRUE),colnames(x)); if(nrow(x)!=nrow(y)||nrow(x)<2L||(!is.null(rownames(x))&&!is.null(rownames(y))&&!identical(rownames(x),rownames(y)))) stop("Supply aligned paired draws.",call.=FALSE)
    d<-matrix(sqrt(rowSums((coda_clr(x)-coda_clr(y))^2)),ncol=1L,dimnames=list(NULL,"comparison1"))
  } else {
    if(!is.array(x)||!is.array(y)||length(dim(x))!=3L||!identical(dim(x),dim(y))||dim(x)[1L]<2L||dim(x)[2L]<1L||dim(x)[3L]<2L||!identical(dimnames(x)[[3L]],dimnames(y)[[3L]])||!identical(dimnames(x)[[2L]],dimnames(y)[[2L]])||!identical(dimnames(x)[[1L]],dimnames(y)[[1L]])) stop("Supply paired draw x observation x part arrays with aligned dimensions/names.",call.=FALSE)
    d<-vapply(seq_len(dim(x)[2L]),function(j){a<-matrix(x[,j,],dim(x)[1L],dim(x)[3L],dimnames=list(NULL,dimnames(x)[[3L]])); b<-matrix(y[,j,],dim(y)[1L],dim(y)[3L],dimnames=list(NULL,dimnames(y)[[3L]])); sqrt(rowSums((coda_clr(a)-coda_clr(b))^2))},numeric(dim(x)[1L]))
    colnames(d)<-if(is.null(dimnames(x)[[2L]])) paste0("comparison",seq_len(ncol(d))) else dimnames(x)[[2L]]
  }
  pr<-colMeans(d>=threshold); tab<-data.frame(comparison=colnames(d),fraction_exceeds=as.numeric(pr),fraction_below=1-as.numeric(pr),median_distance=apply(d,2L,stats::median),mcse_iid=if(iid) sqrt(pr*(1-pr)/nrow(d)) else NA_real_,row.names=NULL)
  list(table=tab,distance_draws=d,threshold=threshold,source=source,interpretation=switch(source,posterior="Posterior probability conditional on model, data and prior; paired joint draws required.",bootstrap="Bootstrap exceedance frequency, not posterior probability or p-value.",simulation="Exceedance probability under supplied simulation distribution."),note="IID Monte Carlo SE is optional and only valid for independent draws; not for autocorrelated MCMC.")
}
coda_equivalence <- function(estimate,margin,se=NULL,df=Inf,alpha=0.05,covariance=NULL) {
  .scalar_number(margin,"margin",0,Inf,strict=TRUE); .scalar_number(alpha,"alpha",0,0.5,strict=TRUE)
  if(!is.numeric(estimate)||is.complex(estimate)||!length(estimate)||!is.null(dim(estimate))||any(!is.finite(estimate))) stop("estimate must be finite numeric vector.",call.=FALSE)
  if(!is.numeric(df)||is.complex(df)||length(df)!=1L||is.na(df)||df<=0) stop("df must be positive or Inf.",call.=FALSE)
  if(is.null(covariance)) {
    if(length(estimate)!=1L) stop("Scalar TOST requires a scalar estimate; provide covariance for a joint ILR test.",call.=FALSE)
    .scalar_number(se,"se",0,Inf,strict=TRUE); t1<-(estimate+margin)/se; t2<-(estimate-margin)/se
    cdf<-function(t,lower) if(is.infinite(df)) stats::pnorm(t,lower.tail=lower) else stats::pt(t,df,lower.tail=lower)
    crit<-if(is.infinite(df)) stats::qnorm(1-alpha) else stats::qt(1-alpha,df); p<-max(cdf(t1,FALSE),cdf(t2,TRUE)); ci<-estimate+c(-1,1)*crit*se
    return(list(method="scalar TOST",estimate=estimate,margin=margin,p=p,interval=ci,level=1-2*alpha,equivalent=p<alpha,alpha=alpha))
  }
  if(!is.null(se)) stop("Do not supply se with covariance.",call.=FALSE)
  q<-length(estimate); C<-.bayes_spd(covariance,q,"covariance"); if(df<q) stop("Insufficient degrees of freedom for joint confidence region.",call.=FALSE)
  if(!is.infinite(df)&&df!=floor(df)) stop("Joint finite df must be integer residual degrees of freedom.",call.=FALSE)
  radius2<-if(is.infinite(df)) stats::qchisq(1-alpha,q) else q*df/(df-q+1)*stats::qf(1-alpha,q,df-q+1)
  upper<-sqrt(sum(estimate^2))+sqrt(radius2*max(eigen(C,symmetric=TRUE,only.values=TRUE)$values))
  list(method="conservative joint ILR confidence-region containment",distance=sqrt(sum(estimate^2)),upper_bound=upper,margin=margin,level=1-alpha,equivalent=upper<margin,alpha=alpha,note="For estimated h*Sigma with Gaussian independent-unit regression use residual df; df=Inf assumes known covariance or asymptotic approximation. Sufficient but not necessary containment; no p-value.")
}
coda_sensitivity <- function(x,scenarios,analysis,data=NULL,baseline=NULL,seed=NULL) {
  a<-.coda_matrix(x); d<-.reg_data(data,nrow(a)); if(!is.list(scenarios)||length(scenarios)<2L||is.null(names(scenarios))||!is.function(analysis)) stop("Supply at least two named scenarios and analysis(x,data,spec).",call.=FALSE)
  .check_names(names(scenarios),"Scenario names"); if(is.null(baseline)) baseline<-names(scenarios)[1L]
  if(!is.character(baseline)||length(baseline)!=1L||!baseline%in%names(scenarios)) stop("Unknown baseline.",call.=FALSE)
  .mv_seed(seed,{
    status<-stats::setNames(rep("ok",length(scenarios)),names(scenarios)); warnings<-vector("list",length(scenarios)); names(warnings)<-names(scenarios)
    run<-function(i,nm=NULL){w<-character(); z<-tryCatch(withCallingHandlers(.unc_stat(analysis(a,d,scenarios[[i]]),nm),warning=function(e){w<<-c(w,conditionMessage(e)); invokeRestart("muffleWarning")}),error=function(e)e); warnings[[i]]<<-w; if(inherits(z,"error")){status[i]<<-conditionMessage(z); return(NULL)}; z}
    b<-match(baseline,names(scenarios)); v<-run(b); if(is.null(v)) stop("Baseline failed: ",status[b],call.=FALSE)
    tab<-matrix(NA_real_,length(scenarios),length(v),dimnames=list(names(scenarios),names(v))); tab[b,]<-v
    for(i in setdiff(seq_along(scenarios),b)){z<-run(i,names(v)); if(!is.null(z)) tab[i,]<-z}
    if(any(status!="ok")) warning("Some scenarios failed; inspect status.",call.=FALSE)
    if(any(lengths(warnings)>0)) warning("Warnings captured; inspect scenario warnings.",call.=FALSE)
    list(estimates=tab,change=sweep(tab,2L,v,"-"),baseline=baseline,scenarios=scenarios,status=status,warnings=warnings,seed=seed,interpretation="Descriptive scenario comparison; estimands, scales and data splits must be comparable. No pooling of p-values or selection by significance.")
  })
}
coda_multiverse <- function(x,scenarios,analysis,data=NULL,baseline=NULL,seed=NULL) coda_sensitivity(x,scenarios,analysis,data,baseline,seed)
coda_assumption_audit <- function(x,data=NULL,design=NULL,sensitivity=NULL) {
  a<-coda_audit(x); d<-.reg_data(data,a$n); issues<-character()
  if(sum(a$zeros)>0) issues<-c(issues,"Zeros observed: classify mechanisms; no automatic replacement.")
  if(sum(a$missing)+sum(a$nonfinite)>0) issues<-c(issues,"Missing/nonfinite components: specify mechanism and handling.")
  if(sum(a$negatives)>0) issues<-c(issues,"Negative components: not valid ordinary compositions.")
  if(length(a$zero_rows)>0) issues<-c(issues,"All-zero rows have no composition.")
  if(a$n<=a$D-1L) issues<-c(issues,"High dimension relative to sample size: joint covariance may be singular.")
  if(is.null(design)) issues<-c(issues,"No experimental design supplied; independence is not established.") else {
    if(!inherits(design,"agri_coda_design")||nrow(design$data)!=a$n||(!is.null(data)&&!identical(as.data.frame(data),design$data))) stop("Supply a valid aligned design and matching metadata (or omit data).",call.=FALSE)
    if(!is.null(design$random)||!is.null(design$block)) issues<-c(issues,"Dependent/blocked structure: justify resampling and modeling units; no automatic row bootstrap.")
  }
  if(!is.null(sensitivity)&&(!is.list(sensitivity)||is.null(sensitivity$status)||is.null(sensitivity$estimates))) stop("Invalid sensitivity result.",call.=FALSE)
  if(!is.null(sensitivity)&&any(sensitivity$status!="ok")) issues<-c(issues,"Sensitivity scenarios failed: inspect status.")
  list(data_audit=a,metadata_columns=names(d),design=if(is.null(design)) NULL else design$type,issues=issues,sensitivity=sensitivity,checks_pending=c("Scientific definition of parts and total","Zero/missing mechanisms","Experimental unit and dependence","Model assumptions, calibration and external validation","Prior and preprocessing sensitivity"),note="Audit flags are screening only, not certification or an automatic choice of method.")
}
