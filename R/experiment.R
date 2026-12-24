# Designs are explicit: no guessing the experimental unit or error stratum.
coda_design <- function(data,type=c("DIC","DBC","DQL","factorial","splitplot","repeated"), treatment, unit, block=NULL,row=NULL,column=NULL,wholeplot=NULL,time=NULL) {
  type<-match.arg(type); if(!is.data.frame(data)||nrow(data)<3L) stop("data must contain experimental metadata.",call.=FALSE)
  dat<-.reg_data(data,nrow(data)); required<-c(treatment,unit,block,row,column,wholeplot,time)
  if(!is.character(required)||anyDuplicated(required)||!all(required%in%names(dat))||any(make.names(required)!=required)) stop("Design columns must be distinct syntactic names in data.",call.=FALSE)
  if(any(lengths(list(block,row,column,wholeplot,time))>1L)) stop("Optional design identifiers must name single columns.",call.=FALSE)
  if(length(unit)!=1L||length(treatment)<1L) stop("Explicit unit and treatment columns required.",call.=FALSE)
  if(type!="factorial"&&type!="splitplot"&&length(treatment)!=1L) stop("This design requires one treatment column.",call.=FALSE)
  if(type%in%c("factorial","splitplot")&&length(treatment)<2L) stop("At least two treatment factors required.",call.=FALSE)
  for(nm in c(treatment,unit,block,row,column,wholeplot)) {dat[[nm]]<-factor(dat[[nm]]); if(anyNA(dat[[nm]])) stop("Missing design labels.",call.=FALSE)}
  if(any(vapply(dat[treatment],nlevels,integer(1))<2L)) stop("Each treatment factor needs at least two levels.",call.=FALSE)
  if(type!="repeated"&&anyDuplicated(dat[[unit]])) stop("One observation per experimental unit required for this design; use repeated or aggregate explicitly.",call.=FALSE)
  if(type=="DBC") {
    if(length(block)!=1L||nlevels(dat[[block]])<2L||any(table(dat[[block]],dat[[treatment]])!=1L)) stop("DBC requires complete blocks, one unit per treatment per block.",call.=FALSE)
  }
  if(type=="DQL") {
    if(length(row)!=1L||length(column)!=1L) stop("DQL requires row and column.",call.=FALSE)
    a<-dat[[row]]; b<-dat[[column]]; g<-dat[[treatment]]; k<-nlevels(g)
    if(k<3L||nlevels(a)!=k||nlevels(b)!=k||any(table(a,b)!=1L)||any(table(a,g)!=1L)||any(table(b,g)!=1L)) stop("Invalid Latin square.",call.=FALSE)
  }
  if(type=="factorial") {
    tab<-do.call(table,unname(dat[treatment])); if(any(tab==0L)) stop("All factorial cells must be present.",call.=FALSE)
    if(!is.null(block)&&any(do.call(table,unname(dat[c(block,treatment)]))!=1L)) stop("Blocked factorial requires one complete factorial per block.",call.=FALSE)
  }
  random<-NULL; correlation<-NULL
  if(type=="splitplot") {
    if(length(treatment)!=2L||length(block)!=1L||length(wholeplot)!=1L) stop("Splitplot requires main and sub treatment, block and globally unique wholeplot labels.",call.=FALSE)
    wp<-split(seq_len(nrow(dat)),dat[[wholeplot]])
    if(any(vapply(wp,function(i) length(unique(dat[[block]][i]))!=1L||length(unique(dat[[treatment[1]]][i]))!=1L||any(table(dat[[treatment[2]]][i])!=1L),logical(1)))) stop("Each wholeplot must belong to one block/main treatment and contain every sub treatment once.",call.=FALSE)
    first<-vapply(wp,`[`,integer(1),1L)
    if(nlevels(dat[[block]])<2L||any(table(dat[[block]][first],dat[[treatment[1]]][first])!=1L)) stop("Require one wholeplot per main treatment per block.",call.=FALSE)
    random<-stats::as.formula(paste("~1|",block,"/",wholeplot))
  }
  if(type=="repeated") {
    if(length(time)!=1L||!is.numeric(dat[[time]])||any(dat[[time]]!=floor(dat[[time]]))||anyDuplicated(dat[c(unit,time)])) stop("Repeated design requires unique unit/time pairs and integer time indices for AR1.",call.=FALSE)
    if(any(table(dat[[unit]])<2L)||any(vapply(split(dat[[treatment]],dat[[unit]]),function(v) length(unique(v))!=1L,logical(1)))) stop("Each unit needs repeated observations and constant treatment.",call.=FALSE)
    if(!is.null(block)) stop("Blocked repeated designs require an explicit coda_mixed model; not auto-routed.",call.=FALSE)
    if(any(table(vapply(split(as.character(dat[[treatment]]),dat[[unit]]),`[`,character(1),1L))<2L)) stop("Require at least two independent units per treatment.",call.=FALSE)
    random<-stats::as.formula(paste("~1|",unit)); correlation<-stats::as.formula(paste("~",time,"|",unit))
  }
  if(type=="DIC"&&any(vapply(dat[treatment],function(g) any(table(g)<2L),logical(1)))) stop("DIC requires replicated treatments.",call.=FALSE)
  allowed<-switch(type,DIC=character(),DBC="block",DQL=c("row","column"),factorial="block",splitplot=c("block","wholeplot"),repeated="time")
  extra<-c(block=!is.null(block),row=!is.null(row),column=!is.null(column),wholeplot=!is.null(wholeplot),time=!is.null(time))
  if(any(extra[setdiff(names(extra),allowed)])) stop("Unexpected design columns for this design type.",call.=FALSE)
  rhs<-stats::as.formula(paste("~",paste(c(if(type%in%c("DBC","factorial")) block,if(type=="DQL") c(row,column),paste(treatment,collapse="*"),if(type=="repeated") paste(treatment,time,sep="*")),collapse="+")))
  if(type=="repeated") rhs<-stats::as.formula(paste("~",treatment,"*",time))
  structure(list(data=dat,type=type,treatment=treatment,unit=unit,block=block,row=row,column=column,wholeplot=wholeplot,time=time,rhs=rhs,random=random,correlation=correlation),class="agri_coda_design")
}
# Independent fits in each ILR coordinate, NOT joint multivariate likelihood.
coda_mixed <- function(y,data,rhs,random,correlation=NULL,basis=NULL,total=1,method=c("REML","ML")) {
  .mv_require("nlme"); .check_total(total); method<-match.arg(method); m<-.mv_input(y,basis,min_n=4L)
  dat<-.reg_data(data,nrow(m$z)); rhs<-.reg_rhs(rhs,dat)
  if(!inherits(random,"formula")||length(random)!=2L||!all(all.vars(random)%in%names(dat))) stop("random must be a one-sided nlme grouping formula using metadata columns.",call.=FALSE)
  if(!is.null(correlation)&&(!inherits(correlation,"formula")||!all(all.vars(correlation)%in%names(dat)))) stop("correlation must be an AR1 formula using metadata columns.",call.=FALSE)
  if(".ac_y"%in%names(dat)) stop("Reserved response column.",call.=FALSE)
  mm<-stats::model.matrix(rhs,dat); if(qr(mm)$rank<ncol(mm)) stop("Rank deficient fixed-effects design.",call.=FALSE)
  fits<-lapply(seq_len(ncol(m$z)),function(j){
    dat$.ac_y<-m$z[,j]; cr<-if(is.null(correlation)) NULL else nlme::corAR1(form=correlation)
    nlme::lme(fixed=.reg_formula(rhs,".ac_y"),data=dat,random=random,correlation=cr,method=method,na.action=stats::na.fail)
  }); names(fits)<-colnames(m$z)
  structure(list(backend=fits,transform=m$tr,total=total,data=data,y=m$z,rhs=rhs,random=random,correlation=correlation,kind="coordinate_mixed",method=method,assumptions="Separate Gaussian ILR mixed models; ignores cross-coordinate covariance; basis-dependent variance components and tests; no joint multivariate inference."),class="agri_coda_mixed")
}
predict.agri_coda_mixed <- function(object,newdata,type=c("center","ilr"),...) {
  type<-match.arg(type); dat<-.reg_data(newdata,nrow(newdata))
  z<-do.call(cbind,lapply(object$backend,function(f) as.numeric(stats::predict(f,newdata=dat,level=0))))
  colnames(z)<-colnames(object$transform$basis); if(any(!is.finite(z))) stop("Nonfinite fixed-effect predictions.",call.=FALSE)
  if(type=="ilr") z else coda_ilr_inv(z,object$transform$basis,object$total)
}
coda_experiment <- function(y,design,basis=NULL,total=1) {
  if(!inherits(design,"agri_coda_design")) stop("Create an explicit coda_design first.",call.=FALSE)
  fit<-if(is.null(design$random)) coda_logistic_regression(y,design$data,design$rhs,basis,total) else coda_mixed(y,design$data,design$rhs,design$random,design$correlation,basis,total)
  fit$design<-design; fit
}
coda_manova <- function(object,test=c("Pillai","Wilks","Hotelling-Lawley","Roy")) {
  test<-match.arg(test); if(!inherits(object,"agri_coda_response")||object$kind!="logistic_normal") stop("Joint MANOVA requires an independent-unit logistic-normal linear model.",call.=FALSE)
  if(ncol(object$y)==1L) return(list(table=stats::anova(object$backend),test="univariate F",type="sequential (I)"))
  list(table=stats::anova(object$backend,test=test),test=test,type="sequential (I); order dependent for unbalanced designs")
}
coda_anova <- function(object,test=c("Pillai","Wilks","Hotelling-Lawley","Roy")) {
  test<-match.arg(test)
  if(inherits(object,"agri_coda_reg")) {
    if(object$kind=="glm") return(list(table=stats::anova(object$backend,test=if(object$backend$family$family%in%c("gaussian","Gamma","quasipoisson","quasibinomial")) "F" else "Chisq"),type="sequential deviance"))
    return(list(table=stats::anova(object$backend),type="sequential (I)"))
  }
  if(inherits(object,"agri_coda_mixed")) {
    tables<-lapply(object$backend,function(f) stats::anova(f,type="marginal"))
    # Holm adjustment across all fixed non-intercept terms and coordinates.
    pv<-unlist(lapply(tables,function(t) t[rownames(t)!="(Intercept)","p-value"]),use.names=FALSE)
    adj<-stats::p.adjust(pv,"holm"); k<-0L
    tables<-lapply(tables,function(t){ii<-which(rownames(t)!="(Intercept)"); t$p_holm<-NA_real_; t$p_holm[ii]<-adj[k+seq_along(ii)]; k<<-k+length(ii); t})
    return(list(table=tables,type="coordinate-wise marginal approximate F; Holm across non-intercept terms; not joint MANOVA"))
  }
  coda_manova(object,test)
}
