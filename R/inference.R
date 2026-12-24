# Explicit reference grids avoid guessing factor weights or averaging scales.
.reg_joint <- function(object) {
  if(!inherits(object,"agri_coda_response")||object$kind!="logistic_normal") stop("Requires a joint logistic-normal linear model with independent units.",call.=FALSE)
  object
}
.reg_grid <- function(object,grid,weights=NULL) {
  object<-.reg_joint(object); if(!is.data.frame(grid)||nrow(grid)<1L) stop("grid must be a nonempty data frame.",call.=FALSE)
  X<-.reg_design_matrix(object,.reg_data(grid,nrow(grid)))
  if(is.null(weights)) weights<-rep(1/nrow(X),nrow(X))
  if(!is.numeric(weights)||length(weights)!=nrow(X)||any(!is.finite(weights))||any(weights<0)||sum(weights)<=0) stop("Invalid nonnegative grid weights.",call.=FALSE)
  as.vector(crossprod(weights/sum(weights),X))
}
.reg_uncertainty <- function(object,L,level) {
  if(!is.numeric(level)||length(level)!=1L||!is.finite(level)||level<=0||level>=1) stop("level must lie strictly between zero and one.",call.=FALSE)
  L<-matrix(L,nrow=1L); if(ncol(L)!=nrow(object$coefficients)||any(!is.finite(L))) stop("Invalid contrast.",call.=FALSE)
  X<-object$backend$x; df<-object$backend$df.residual; q<-ncol(object$y)
  # QR-based covariance of coefficients, in original column order.
  Q<-qr(X); R<-qr.R(Q); v<-as.vector(L[,Q$pivot,drop=FALSE]); h<-sum(backsolve(R,v,transpose=TRUE)^2)
  z<-L%*%object$coefficients; cov<-h*object$sigma; se<-sqrt(diag(cov)); crit<-stats::qt((1+level)/2,df)
  list(estimate=z,covariance=cov,h=h,df=df,q=q,interval=cbind(estimate=as.vector(z),lower=as.vector(z)-crit*se,upper=as.vector(z)+crit*se))
}
coda_emmeans <- function(object,grid,group=NULL,weights=NULL,level=0.95) {
  object<-.reg_joint(object); if(!is.data.frame(grid)||nrow(grid)<1L) stop("grid must be a nonempty data frame.",call.=FALSE)
  if(is.null(group)) group<-rep("all",nrow(grid)); if(length(group)!=nrow(grid)||anyNA(group)) stop("group must identify each reference grid row.",call.=FALSE)
  if(!is.null(weights)&&length(weights)!=nrow(grid)) stop("weights must match grid rows.",call.=FALSE)
  sets<-split(seq_len(nrow(grid)),as.character(group)); L<-do.call(rbind,lapply(sets,function(i) .reg_grid(object,grid[i,,drop=FALSE],if(is.null(weights)) NULL else weights[i])))
  z<-L%*%object$coefficients; centers<-coda_ilr_inv(z,object$transform$basis,object$total)
  uncertainty<-lapply(seq_len(nrow(L)),function(i) .reg_uncertainty(object,L[i,],level)); names(uncertainty)<-rownames(L)
  structure(list(centers=centers,ilr=z,L=L,uncertainty=uncertainty,grid=grid,group=group,weights=weights,level=level,model=object,estimand="Weighted mean of linear predictors in ILR; inverse is a compositional center; intervals are pointwise ILR intervals."),class="agri_coda_emmeans")
}
coda_contrasts <- function(object,contrasts=NULL,adjust="holm",level=0.95) {
  if(!inherits(object,"agri_coda_emmeans")) stop("Supply coda_emmeans result.",call.=FALSE)
  fit<-object$model; g<-rownames(object$L); k<-length(g)
  if(is.null(contrasts)) {
    if(k<2L) stop("At least two means required.",call.=FALSE)
    ij<-utils::combn(k,2L); contrasts<-matrix(0,ncol(ij),k,dimnames=list(paste(g[ij[1,]],g[ij[2,]],sep=" - "),g)); for(i in seq_len(nrow(contrasts))) contrasts[i,ij[,i]]<-c(1,-1)
  }
  if(!is.matrix(contrasts)||!is.numeric(contrasts)||!identical(colnames(contrasts),g)||any(!is.finite(contrasts))||any(abs(rowSums(contrasts))>1e-8)||any(rowSums(abs(contrasts))==0)) stop("Provide a named numeric contrast matrix with columns matching groups and nonzero zero-sum rows.",call.=FALSE)
  if(is.null(rownames(contrasts))) rownames(contrasts)<-paste0("contrast",seq_len(nrow(contrasts)))
  L<-contrasts%*%object$L; u<-lapply(seq_len(nrow(L)),function(i) .reg_uncertainty(fit,L[i,],level))
  tab<-do.call(rbind,lapply(u,function(a){
    if(a$h<=.Machine$double.eps) stop("Contrast has no estimable variation in the supplied grid.",call.=FALSE)
    z<-as.vector(a$estimate); t2<-sum(z*solve(a$covariance,z)); df2<-a$df-a$q+1; F<-t2*df2/(a$q*a$df)
    c(distance=sqrt(sum(z^2)),T2=t2,F=F,df1=a$q,df2=df2,p=stats::pf(F,a$q,df2,lower.tail=FALSE))
  })); rownames(tab)<-rownames(contrasts); tab<-as.data.frame(tab); tab$p_adjusted<-stats::p.adjust(tab$p,method=adjust)
  z<-L%*%fit$coefficients; clr<-z%*%t(fit$transform$basis)
  list(table=tab,ilr=z,clr_difference=clr,perturbation=coda_clr_inv(clr,total=fit$total),uncertainty=u,adjust=adjust,level=level,interpretation="Global Hotelling-type tests under independent Gaussian ILR errors. Perturbation is a relative contrast, not an arithmetic difference. Pointwise ILR intervals are not simultaneous.")
}
coda_effect_size <- function(x,y) {
  a<-.check_parts(x,TRUE); b<-.same_parts(.check_parts(y,TRUE),colnames(a)); if(nrow(a)!=nrow(b)||(!is.null(rownames(a))&&!is.null(rownames(b))&&!identical(rownames(a),rownames(b)))) stop("x and y must have aligned rows.",call.=FALSE)
  d<-coda_clr(a)-coda_clr(b); list(distance=sqrt(rowSums(d^2)),clr_difference=d,ratio_of_ratios=exp(d),perturbation=coda_clr_inv(d,total=1),interpretation="Aitchison distance and centered relative changes, not causal effects.")
}
coda_relevance <- function(x,y,threshold) {
  if(!is.numeric(threshold)||length(threshold)!=1L||!is.finite(threshold)||threshold<=0) stop("Specify a positive scientifically justified Aitchison distance threshold.",call.=FALSE)
  a<-coda_effect_size(x,y); list(distance=a$distance,threshold=threshold,exceeds=a$distance>=threshold,interpretation="Point estimate comparison only; not equivalence testing or probability of relevance.")
}
coda_residuals <- function(object) {
  if(inherits(object,"agri_coda_reg")) return(stats::residuals(object$backend))
  if(inherits(object,"agri_coda_mixed")) return(do.call(cbind,lapply(object$backend,stats::residuals,type="normalized")))
  if(inherits(object,"agri_coda_response")&&object$kind=="logistic_normal") {e<-matrix(stats::residuals(object$backend),ncol=ncol(object$y)); colnames(e)<-colnames(object$y); return(e)}
  stop("Residual extraction for count/Dirichlet backends is not standardized; inspect backend.",call.=FALSE)
}
coda_model_diagnostics <- function(object) {
  e<-coda_residuals(object); e<-as.matrix(e); n<-nrow(e)
  sw<-apply(e,2L,function(v) if(n>=3L&&n<=5000L&&stats::sd(v)>0) stats::shapiro.test(v)$p.value else NA_real_)
  result<-list(residuals=e,shapiro_p=sw,shapiro_holm=stats::p.adjust(sw,"holm"),note="Exploratory marginal normality checks; not proof of joint normality, independence, or homoscedasticity.")
  if(inherits(object,"agri_coda_response")) {
    result$leverage<-rowSums(qr.Q(qr(object$backend$x))^2); result$residual_covariance<-object$sigma
    result$mahalanobis<-rowSums((e%*%solve(object$sigma))*e)
  } else if(inherits(object,"agri_coda_reg")) {result$leverage<-stats::hatvalues(object$backend); result$cooks_distance<-stats::cooks.distance(object$backend); if(object$kind=="glm") {result$shapiro_p<-result$shapiro_holm<-NULL; result$pearson_dispersion<-sum(stats::residuals(object$backend,type="pearson")^2)/object$backend$df.residual; result$note<-"GLM diagnostics: inspect family-specific residuals, separation, dispersion and dependence."}}
  result
}
coda_model_compare <- function(reduced,full,test=c("Pillai","Wilks","Hotelling-Lawley","Roy")) {
  test<-match.arg(test); a<-.reg_joint(reduced); b<-.reg_joint(full)
  if(!identical(a$y,b$y)||!identical(a$transform$basis,b$transform$basis)||!identical(a$data,b$data)) stop("Models must use identical aligned response, basis and metadata.",call.=FALSE)
  X<-a$backend$x; Y<-b$backend$x; if(ncol(X)>=ncol(Y)||qr(cbind(Y,X))$rank!=qr(Y)$rank) stop("Reduced design must be strictly nested in full design.",call.=FALSE)
  list(table=if(ncol(a$y)==1L) stats::anova(a$backend,b$backend) else stats::anova(a$backend,b$backend,test=test),test=test,interpretation="Nested fixed-effects models; same observations and ILR basis.")
}
