# Fold-local training and frozen prediction. No use of validation rows during fitting.
coda_grouped_cv <- function(n,group=NULL,k=5L,seed=123L) {
  n<-.mv_integer(n,2L,.Machine$integer.max,"n"); g<-if(is.null(group)) as.character(seq_len(n)) else .unc_labels(group,n,"group")
  u<-unique(g); k<-.mv_integer(k,2L,length(u),"k")
  .mv_seed(seed,{
    u<-sample(u); sizes<-tabulate(match(g,u),nbins=length(u)); u<-u[order(-sizes,method="radix")]; sizes<-tabulate(match(g,u),nbins=length(u))
    assignment<-integer(length(u)); load<-numeric(k)
    for(i in seq_along(u)){j<-which.min(load); assignment[i]<-j; load[j]<-load[j]+sizes[i]}
    f<-assignment[match(g,u)]; lapply(seq_len(k),function(j) list(train=which(f!=j),test=which(f==j)))
  })
}
.ml_folds <- function(folds,n,group=NULL) {
  if(!is.list(folds)||length(folds)<2L) stop("At least two folds required.",call.=FALSE)
  valid<-function(v) is.numeric(v)&&length(v)>0&&all(is.finite(v)&v==floor(v)&v>=1&v<=n)&&!anyDuplicated(v)
  g<-if(is.null(group)) NULL else .unc_labels(group,n,"group")
  for(f in folds) {
    if(!is.list(f)||!valid(f$train)||!valid(f$test)||length(intersect(f$train,f$test))||!setequal(c(f$train,f$test),seq_len(n))) stop("Each fold must partition all rows into disjoint train/test sets.",call.=FALSE)
    if(!is.null(g)&&length(intersect(g[f$train],g[f$test]))) stop("Group leakage detected in supplied folds.",call.=FALSE)
  }
  if(!identical(sort(as.integer(unlist(lapply(folds,`[[`,"test")))),seq_len(n))) stop("Test folds must cover each row exactly once.",call.=FALSE)
  folds
}
.ml_recipe <- function(a,method,transform,power,denominator,filter,delta,mechanism) {
  if(!is.list(filter)||length(setdiff(names(filter),c("min_prevalence","min_mean","max_parts")))|| (length(filter)&&is.null(names(filter)))||anyDuplicated(names(filter))) stop("filter must be a named list of screening thresholds.",call.=FALSE)
  sel<-do.call(coda_select_parts,c(list(x=a,delta=delta,mechanism=mechanism),filter)); p<-a[,sel$parts,drop=FALSE]
  if(!is.null(delta)) p<-.ml_positive(p,delta,mechanism) else p<-coda_close(p)
  direct<-method%in%c("logcontrast","balance")
  if(direct && transform!="ilr") stop("Direct logcontrast/balance use positive parts; leave transform='ilr'.",call.=FALSE)
  if(direct) {p<-.check_parts(p,positive=TRUE); tr<-NULL; z<-p}
  else {tr<-switch(transform,ilr=coda_transform(p,"ilr"),clr=coda_transform(p,"clr"),alr=coda_transform(p,"alr",denominator=denominator),alpha=coda_transform(p,"alpha",power=power),chipower=coda_transform(p,"chipower",power=power)); z<-tr$coordinates}
  list(original_parts=colnames(a),parts=sel$parts,selection=sel,delta=delta,mechanism=mechanism,transform=tr,features=z)
}
.ml_apply <- function(recipe,a) {
  a<-.same_parts(.ml_raw(a),recipe$original_parts); p<-a[,recipe$parts,drop=FALSE]
  p<-if(is.null(recipe$delta)) coda_close(p) else .ml_positive(p,recipe$delta,recipe$mechanism)
  if(is.null(recipe$transform)) .check_parts(p,positive=TRUE) else coda_transform_apply(recipe$transform,p)
}
.ml_params <- function(params,allowed) {
  if(!is.list(params)||(length(params)&&is.null(names(params)))||anyDuplicated(names(params))||length(setdiff(names(params),allowed))) stop("Unsupported or unnamed model parameters.",call.=FALSE)
}
.ml_get <- function(params,key,default) if(is.null(params[[key]])) default else params[[key]]
.ml_ridge <- function(z,y,family,lambda) {
  .scalar_number(lambda,"lambda",0,strict=TRUE)
  # No coordinate scaling: isotropic ridge is rotation invariant on orthonormal ILR.
  X<-cbind(1,z); n<-nrow(X); p<-ncol(X)
  if(family=="gaussian") {
    center<-colMeans(z); C<-sweep(z,2L,center,"-"); yc<-y-mean(y)
    # SVD solves ridge without a D by D inverse.
    s<-svd(C); b<-drop(s$v%*%((s$d/(s$d^2+n*lambda))*drop(crossprod(s$u,yc)))); coef<-c(mean(y)-sum(center*b),b)
  } else {
    softplus<-function(x) pmax(x,0)+log1p(exp(-abs(x)))
    fn<-function(b){eta<-drop(X%*%b); mean(softplus(eta)-y*eta)+lambda*sum(b[-1]^2)/2}
    gr<-function(b) drop(crossprod(X,stats::plogis(drop(X%*%b))-y))/n+lambda*c(0,b[-1])
    fit<-stats::optim(c(stats::qlogis(mean(y)),rep(0,p-1L)),fn,gr,method="BFGS",control=list(maxit=2000,reltol=1e-10))
    if(fit$convergence!=0||max(abs(gr(fit$par)))>1e-4) stop("Binary ridge optimization failed to converge.",call.=FALSE)
    coef<-fit$par
  }
  names(coef)<-c("(Intercept)",colnames(z)); coef
}
coda_ml <- function(x,y,method=c("ridge","logcontrast","balance","random_forest","xgboost","svm"),family=c("gaussian","binomial"),transform=c("ilr","clr","alr","alpha","chipower"),power=0.5,denominator=NULL,filter=list(),delta=NULL,mechanism=NULL,params=list(),seed=123L) {
  method<-match.arg(method); family<-match.arg(family); transform<-match.arg(transform); a<-.ml_raw(x); y<-.ml_y(y,nrow(a),family)
  if(nrow(a)<3L) stop("At least three training rows required.",call.=FALSE)
  if(method%in%c("logcontrast","balance")&&family!="gaussian") stop("Direct sparse logcontrast and balance learning currently support Gaussian responses only.",call.=FALSE)
  if(!is.null(mechanism)&&is.null(delta)) stop("Supply delta when specifying a zero mechanism.",call.=FALSE)
  if(!is.null(delta)) { .scalar_number(delta,"delta",0,1,strict=TRUE); if(is.null(mechanism)) stop("Specify zero mechanism.",call.=FALSE); mechanism<-match.arg(mechanism,c("rounded","sampling")) }
  recipe<-.ml_recipe(a,method,transform,power,denominator,filter,delta,mechanism); z<-recipe$features; recipe$features<-NULL
  backend<-.mv_seed(seed,{
    switch(method,
      ridge={.ml_params(params,"lambda"); .ml_ridge(z,y,family,.ml_get(params,"lambda",.1))},
      logcontrast={.ml_params(params,c("lambda","alpha","tol","maxit")); do.call(coda_logcontrast_penalized,c(list(x=z,y=y),params))},
      balance={.ml_params(params,c("max_size","complexity","allowed_numerator","allowed_denominator","max_candidates")); do.call(coda_balance_learning,c(list(x=z,y=y),params))},
      random_forest={.mv_require("ranger"); .ml_params(params,c("num.trees","mtry","min.node.size","max.depth")); args<-list(x=as.data.frame(z),y=if(family=="binomial") factor(y,levels=c(0,1)) else y,probability=family=="binomial",num.threads=1L,write.forest=TRUE); do.call(ranger::ranger,c(args,params))},
      xgboost={.mv_require("xgboost"); .ml_params(params,c("nrounds","max_depth","eta","min_child_weight","subsample","colsample_bytree","lambda","alpha")); nrounds<-.mv_integer(.ml_get(params,"nrounds",100L),1L,.Machine$integer.max,"nrounds"); params$nrounds<-NULL; args<-utils::modifyList(list(objective=if(family=="binomial") "binary:logistic" else "reg:squarederror",nthread=1L,max_depth=3L,eta=.1),params); xgboost::xgb.train(params=args,data=xgboost::xgb.DMatrix(z,label=y),nrounds=nrounds,verbose=0)},
      svm={.mv_require("e1071"); .ml_params(params,c("cost","gamma","epsilon","kernel")); do.call(e1071::svm,c(list(x=z,y=if(family=="binomial") factor(y,levels=c(0,1)) else y,probability=family=="binomial",scale=FALSE),params))})
  })
  structure(list(method=method,family=family,recipe=recipe,backend=backend,params=params,n=nrow(a),seed=seed),class="agri_coda_ml")
}
predict.agri_coda_ml <- function(object,newdata,...) {
  z<-.ml_apply(object$recipe,newdata); method<-object$method; binary<-object$family=="binomial"
  p<-switch(method,ridge={v<-drop(cbind(1,z)%*%object$backend); if(binary) stats::plogis(v) else v},logcontrast=stats::predict(object$backend,z),balance=stats::predict(object$backend,z),random_forest={v<-stats::predict(object$backend,data=as.data.frame(z),num.threads=1L)$predictions; if(binary) v[,"1"] else v},xgboost=stats::predict(object$backend,xgboost::xgb.DMatrix(z)),svm={v<-stats::predict(object$backend,z,probability=binary); if(binary) attr(v,"probabilities")[,"1"] else v})
  p<-as.numeric(p); if(length(p)!=nrow(z)||any(!is.finite(p))||(binary&&any(p<0|p>1))) stop("Invalid predictions from model.",call.=FALSE); p
}
coda_random_forest <- function(x,y,...) coda_ml(x,y,method="random_forest",...)
coda_xgboost <- function(x,y,...) coda_ml(x,y,method="xgboost",...)
coda_svm <- function(x,y,...) coda_ml(x,y,method="svm",...)
.ml_loss <- function(y,p,family) {
  if(length(y)!=length(p)||any(!is.finite(p))) stop("Invalid prediction vector.",call.=FALSE)
  if(family=="gaussian") (y-p)^2 else {p<-pmin(1-1e-15,pmax(1e-15,p)); -(y*log(p)+(1-y)*log1p(-p))}
}
.ml_metrics <- function(y,p,family) {
  if(family=="gaussian") c(rmse=sqrt(mean((y-p)^2)),mae=mean(abs(y-p)),r2=if(sum((y-mean(y))^2)>0) 1-sum((y-p)^2)/sum((y-mean(y))^2) else NA_real_) else {
    pos<-sum(y==1); neg<-sum(y==0); c(logloss=mean(.ml_loss(y,p,family)),brier=mean((y-p)^2),accuracy=mean((p>=.5)==y),auc=if(pos&&neg) (sum(rank(p)[y==1])-pos*(pos+1)/2)/(pos*neg) else NA_real_)
  }
}
.ml_candidates <- function(candidates) {
  if(!is.list(candidates)||!length(candidates)||is.null(names(candidates))) stop("candidates must be a named list of coda_ml arguments.",call.=FALSE)
  .check_names(names(candidates),"Candidate names")
  allowed<-setdiff(names(formals(coda_ml)),c("x","y","family","seed"))
  for(a in candidates) if(!is.list(a)||(length(a)&&is.null(names(a)))||anyDuplicated(names(a))||length(setdiff(names(a),allowed))) stop("Each candidate must contain only named coda_ml configuration arguments.",call.=FALSE)
  candidates
}
.ml_fit_candidate <- function(a,y,config,family,seed) do.call(coda_ml,c(list(x=a,y=y,family=family,seed=seed),config))
.ml_cv_eval <- function(a,y,folds,candidates,family,seed) {
  rows<-list(); records<-list(); p<-matrix(NA_real_,nrow(a),length(candidates),dimnames=list(NULL,names(candidates)))
  for(j in seq_along(candidates)) for(i in seq_along(folds)) {
    f<-folds[[i]]; w<-character(); ans<-tryCatch(withCallingHandlers({m<-.ml_fit_candidate(a[f$train,,drop=FALSE],y[f$train],candidates[[j]],family,seed); list(pred=stats::predict(m,a[f$test,,drop=FALSE]),parts=m$recipe$parts)},warning=function(e){w<<-c(w,conditionMessage(e)); invokeRestart("muffleWarning")}),error=function(e)e)
    err<-if(inherits(ans,"error")) conditionMessage(ans) else NA_character_; if(is.na(err)) p[f$test,j]<-ans$pred
    rows[[length(rows)+1L]]<-data.frame(candidate=names(candidates)[j],fold=i,error=err,warnings=paste(w,collapse="; "),loss=if(is.na(err)) mean(.ml_loss(y[f$test],ans$pred,family)) else NA_real_)
    records[[length(records)+1L]]<-list(candidate=names(candidates)[j],fold=i,parts=if(is.na(err)) ans$parts else NULL,train=f$train,test=f$test)
  }
  loss<-vapply(seq_len(ncol(p)),function(j) if(anyNA(p[,j])) Inf else mean(.ml_loss(y,p[,j],family)),numeric(1))
  list(ranking=data.frame(candidate=names(candidates),loss=loss),fold_status=do.call(rbind,rows),preprocessing=records,predictions=p)
}
coda_nested_cv <- function(x,y,candidates,family=c("gaussian","binomial"),group=NULL,outer_k=5L,inner_k=4L,outer_folds=NULL,seed=123L,refit=TRUE) {
  a<-.ml_raw(x); family<-match.arg(family); y<-.ml_y(y,nrow(a),family); candidates<-.ml_candidates(candidates); .ml_flag(refit,"refit")
  g<-if(is.null(group)) NULL else .unc_labels(group,nrow(a),"group")
  .mv_seed(seed,{
    next_seed<-function() sample.int(.Machine$integer.max,1L)
    if(is.null(outer_folds)) outer_folds<-coda_grouped_cv(nrow(a),g,outer_k,next_seed()); outer_folds<-.ml_folds(outer_folds,nrow(a),g)
    pred<-rep(NA_real_,nrow(a)); history<-vector("list",length(outer_folds)); models<-vector("list",length(outer_folds)); chosen<-character(length(outer_folds))
    for(i in seq_along(outer_folds)) {
      f<-outer_folds[[i]]; train<-a[f$train,,drop=FALSE]; yt<-y[f$train]; gt<-if(is.null(g)) NULL else g[f$train]
      inner<-coda_grouped_cv(nrow(train),gt,inner_k,next_seed()); ev<-.ml_cv_eval(train,yt,inner,candidates,family,next_seed()); j<-which.min(ev$ranking$loss)
      if(!is.finite(ev$ranking$loss[j])) stop("No candidate completed every inner fold in outer fold ",i,": ",paste(unique(stats::na.omit(ev$fold_status$error)),collapse="; "),call.=FALSE)
      chosen[i]<-names(candidates)[j]; model<-.ml_fit_candidate(train,yt,candidates[[j]],family,next_seed()); pred[f$test]<-stats::predict(model,a[f$test,,drop=FALSE]); models[[i]]<-model
      history[[i]]<-list(inner=inner,evaluation=ev,outer_train=f$train,outer_test=f$test,chosen=chosen[i],selected_parts=model$recipe$parts)
    }
    final<-NULL; final_cv<-NULL; final_choice<-NULL
    if(refit) {final_cv<-.ml_cv_eval(a,y,coda_grouped_cv(nrow(a),g,inner_k,next_seed()),candidates,family,next_seed()); j<-which.min(final_cv$ranking$loss); if(!is.finite(final_cv$ranking$loss[j])) stop("No complete candidate in final training CV.",call.=FALSE); final_choice<-names(candidates)[j]; final<-.ml_fit_candidate(a,y,candidates[[j]],family,next_seed())}
    structure(list(predictions=data.frame(row=seq_len(nrow(a)),observed=y,predicted=pred),metrics=.ml_metrics(y,pred,family),outer_folds=outer_folds,history=history,outer_models=models,chosen=chosen,final_model=final,final_cv=final_cv,final_choice=final_choice,group=g,family=family,interpretation="Pooled out-of-fold metrics evaluate selection procedure, not final refit; row-weighted, no CI."),class="agri_coda_nested_cv")
  })
}
# Held-out, coordinate-aware perturbations; not causal attribution.
coda_feature_importance <- function(object,x,y,B=30L,seed=123L) {
  if(!inherits(object,"agri_coda_ml")) stop("Expected coda_ml model.",call.=FALSE)
  a<-.same_parts(.check_parts(x,positive=TRUE),object$recipe$original_parts); a<-coda_close(a); y<-.ml_y(y,nrow(a),object$family); B<-.mv_integer(B,2L,.Machine$integer.max,"B")
  base<-mean(.ml_loss(y,stats::predict(object,a),object$family)); parts<-object$recipe$parts; d<-ncol(a); l<-log(a)
  .mv_seed(seed,{
    draws<-matrix(NA_real_,B,length(parts),dimnames=list(NULL,parts))
    for(j in seq_along(parts)) {
      # Shuffle a single pivot direction within the full composition, preserving other logratio directions.
      v<-rep(-1/sqrt(d*(d-1)),d); v[match(parts[j],colnames(a))]<-sqrt((d-1)/d); z<-drop(l%*%v)
      for(b in seq_len(B)) {p<-.log_close(l+outer(z[sample.int(length(z))]-z,v)); draws[b,j]<-mean(.ml_loss(y,stats::predict(object,p),object$family))-base}
    }
    list(table=data.frame(part=parts,mean_loss_increase=colMeans(draws),sd=apply(draws,2,stats::sd)),draws=draws,baseline_loss=base,interpretation="Held-out pivot permutation, descriptive; assumes row exchangeability; not independent part effects or causal attribution.")
  })
}
coda_model_explain <- function(object,x,part,factors=c(.5,1,2)) {
  if(!inherits(object,"agri_coda_ml")) stop("Expected coda_ml model.",call.=FALSE)
  a<-.same_parts(.check_parts(x,positive=TRUE),object$recipe$original_parts); a<-coda_close(a)
  if(!is.character(part)||length(part)!=1L||is.na(part)||!part%in%object$recipe$parts) stop("part must be selected by model.",call.=FALSE)
  if(!is.numeric(factors)||!length(factors)||any(!is.finite(factors)|factors<=0)) stop("factors must be positive.",call.=FALSE)
  base<-stats::predict(object,a); out<-lapply(factors,function(f){p<-a; p[,part]<-p[,part]*f; p<-coda_close(p); v<-stats::predict(object,p); data.frame(row=seq_len(nrow(a)),part=part,factor=f,prediction=v,change=v-base)})
  list(table=do.call(rbind,out),interpretation="Relative perturbation with closure; observational model scenario, not causal or feasible intervention claim.")
}
coda_ml_unsupervised <- function(x,k=3L,ncomp=NULL,filter=list(),delta=NULL,mechanism=NULL,method="ward",seed=123L) {
  a<-.ml_raw(x); recipe<-.ml_recipe(a,"balance","ilr",.5,NULL,filter,delta,mechanism); p<-recipe$features; recipe$features<-NULL
  list(pca=coda_pca(p,ncomp=ncomp),cluster=coda_cluster(p,k=k,method=method,seed=seed),recipe=recipe,interpretation="Exploratory full-data fit; cluster stability or independent validation needed.")
}
