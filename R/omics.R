# Explicit cross-sectional relative omics workflows. Raw totals are never interpreted as absolute biological abundance.
coda_omics <- function(x,metadata=NULL,type=c("counts","intensity")) {
  type<-match.arg(type); a<-.ml_raw(x)
  if(type=="counts"&&any(a!=floor(a))) stop("Counts must be nonnegative integers.",call.=FALSE)
  if(!is.null(metadata)&&(!is.data.frame(metadata)||nrow(metadata)!=nrow(a))) stop("metadata must be a data frame aligned to rows.",call.=FALSE)
  totals<-rowSums(a); if(any(!is.finite(totals))) stop("Raw totals overflow.",call.=FALSE)
  structure(list(raw=a,metadata=metadata,type=type,original_total=totals,parts=colnames(a),prevalence=colMeans(a>0),interpretation="Raw totals are observed counts/intensity, not necessarily absolute abundance."),class="agri_coda_omics")
}
coda_omics_filter <- function(object,min_prevalence=0.1,min_mean=0,max_parts=NULL,delta=NULL,mechanism=NULL) {
  if(!inherits(object,"agri_coda_omics")) stop("Expected coda_omics object.",call.=FALSE)
  sel<-coda_select_parts(object$raw,min_prevalence,min_mean,max_parts,delta,mechanism)
  a<-object$raw[,sel$parts,drop=FALSE]; .check_parts(a)
  list(raw=a,metadata=object$metadata,type=object$type,original_total=object$original_total,retained_total=rowSums(a),selection=sel,interpretation="Descriptive full-data filter unless fit on training rows only; no rows dropped.")
}
coda_differential <- function(x,group,reference,parts=NULL,delta=NULL,mechanism=NULL,adjust="BH",level=0.95) {
  a<-if(inherits(x,"agri_coda_omics")) x$raw else .ml_raw(x); .scalar_number(level,"level",0,1,strict=TRUE)
  if(!is.character(adjust)||length(adjust)!=1L||!adjust%in%stats::p.adjust.methods) stop("Invalid adjustment method.",call.=FALSE)
  g<-factor(.unc_labels(group,nrow(a),"group")); if(nlevels(g)!=2L||any(table(g)<2L)) stop("Requires two independent groups with at least two rows each.",call.=FALSE)
  if(!is.character(reference)||!length(reference)||anyNA(reference)||anyDuplicated(reference)||!all(reference%in%colnames(a))) stop("Prespecify a nonempty reference set.",call.=FALSE)
  if(is.null(parts)) parts<-setdiff(colnames(a),reference)
  if(!is.character(parts)||!length(parts)||anyNA(parts)||anyDuplicated(parts)||!all(parts%in%colnames(a))||length(intersect(parts,reference))) stop("Target parts must be observed and disjoint from reference.",call.=FALSE)
  a<-.ml_positive(a,delta,mechanism); l<-log(a); z<-sweep(l[,parts,drop=FALSE],1,rowMeans(l[,reference,drop=FALSE]),"-")
  out<-lapply(parts,function(p){v<-z[,p]; a0<-v[g==levels(g)[1]]; a1<-v[g==levels(g)[2]]; eff<-mean(a1)-mean(a0)
    # Explicitly retain untestable constant or nearly constant ratios.
    test<-tryCatch(stats::t.test(a1,a0,conf.level=level,var.equal=FALSE),error=function(e)e)
    data.frame(part=p,logratio_difference=eff,ratio_of_geometric_ratios=exp(eff),lower=if(inherits(test,"error")) NA_real_ else test$conf.int[1],upper=if(inherits(test,"error")) NA_real_ else test$conf.int[2],p=if(inherits(test,"error")) NA_real_ else test$p.value,status=if(inherits(test,"error")) conditionMessage(test) else "ok")})
  tab<-do.call(rbind,out); tab$p_adjusted<-stats::p.adjust(tab$p,method=adjust,n=length(parts))
  list(table=tab,reference=reference,comparison=paste(levels(g)[2],"minus",levels(g)[1]),level=level,adjust=adjust,delta=delta,mechanism=mechanism,interpretation="Independent two-group Welch tests on log(part/geometric mean of fixed reference); marginal intervals; relative not absolute abundance; prespecify target/reference and preprocessing independently of outcome; not ANCOM-BC or ALDEx2.")
}
coda_network <- function(x,method=c("rho","variation"),threshold=0.8,max_parts=1000L) {
  method<-match.arg(method); a<-.check_parts(x,positive=TRUE); max_parts<-.mv_integer(max_parts,2L,.Machine$integer.max,"max_parts")
  if(ncol(a)>max_parts) stop("Dense network exceeds part budget; screen or use dedicated sparse methods.",call.=FALSE)
  .scalar_number(threshold,"threshold",0,if(method=="rho") 1 else Inf)
  m<-coda_proportionality(a,method); keep<-upper.tri(m)&is.finite(m)&(if(method=="rho") abs(m)>=threshold else m<=threshold); ij<-which(keep,arr.ind=TRUE)
  list(nodes=data.frame(part=colnames(a)),edges=data.frame(from=rownames(m)[ij[,1]],to=colnames(m)[ij[,2]],weight=m[ij]),matrix=m,method=method,threshold=threshold,interpretation="Descriptive association network, no significance or causal edges; CLR rho depends on reference composition.")
}
coda_highdim_benchmark <- function(x,y,strategies,family=c("gaussian","binomial"),group=NULL,outer_k=5L,inner_k=4L,seed=123L) {
  a<-.ml_raw(x); family<-match.arg(family); y<-.ml_y(y,nrow(a),family)
  if(!is.list(strategies)||!length(strategies)||is.null(names(strategies))) stop("Supply a named list of candidate grids, one per strategy.",call.=FALSE)
  .check_names(names(strategies),"Strategy names"); folds<-coda_grouped_cv(nrow(a),group,outer_k,seed)
  results<-lapply(strategies,function(candidates) tryCatch(coda_nested_cv(a,y,candidates,family,group,outer_k,inner_k,outer_folds=folds,seed=seed,refit=FALSE),error=function(e)e))
  rows<-lapply(seq_along(results),function(i){r<-results[[i]]; if(inherits(r,"error")) data.frame(strategy=names(results)[i],metric=NA_character_,value=NA_real_,status=conditionMessage(r)) else data.frame(strategy=names(results)[i],metric=names(r$metrics),value=unname(r$metrics),status="ok")})
  list(table=do.call(rbind,rows),results=results,folds=folds,interpretation="Shared outer folds; comparison descriptive, no independent test of a winner chosen after comparing outer performance.")
}
