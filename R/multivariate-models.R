.mv_response <- function(y,n) {
  if(!is.numeric(y)||is.complex(y)||!is.null(dim(y))||length(y)!=n||any(!is.finite(y))||stats::var(y)<=0)
    stop("y must be a finite nonconstant numeric vector aligned with rows.",call.=FALSE)
  y
}
.mv_group <- function(group,n,min_size=1L) {
  if(length(group)!=n||anyNA(group)||!is.null(dim(group))) stop("group must match rows without missing values.",call.=FALSE)
  g <- factor(group)
  if(nlevels(g)<2L||any(table(g)<min_size)) stop("Insufficient groups or group replication.",call.=FALSE)
  g
}
coda_pls <- function(x,y,ncomp=2L,basis=NULL) {
  .mv_require("pls"); m <- .mv_input(x,basis,min_n=3L); y <- .mv_response(y,nrow(m$z))
  k <- .mv_integer(ncomp,1,.mv_rank(m$z),"ncomp")
  # Matrix predictor is stored in model data; do not scale ILR columns.
  dat <- data.frame(response=y); dat$coordinates <- I(m$z)
  fit <- pls::plsr(response ~ coordinates,data=dat,ncomp=k,scale=FALSE,validation="none",method="simpls")
  beta <- as.numeric(stats::coef(fit,ncomp=k,intercept=FALSE))
  if(length(beta)!=ncol(m$z)||any(!is.finite(beta))) stop("Nonfinite PLS coefficients; reduce ncomp.",call.=FALSE)
  part_beta <- as.numeric(m$tr$basis %*% beta); names(part_beta) <- m$tr$parts
  structure(list(transform=m$tr,backend=fit,ncomp=k,part_coefficients=part_beta,
    fitted=as.numeric(stats::predict(fit,newdata=m$z,ncomp=k)),
    validation="none; use independent or grouped validation and fit preprocessing within folds"),class="agri_coda_pls")
}
predict.agri_coda_pls <- function(object,newdata,...){
  z <- coda_transform_apply(object$transform,newdata)
  as.numeric(stats::predict(object$backend,newdata=z,ncomp=object$ncomp))
}
coda_discriminant <- function(x,group,method=c("lda","qda"),basis=NULL,prior=NULL) {
  .mv_require("MASS"); method <- match.arg(method); m <- .mv_input(x,basis,min_n=4L)
  g <- .mv_group(group,nrow(m$z),2L); p <- ncol(m$z)
  within <- m$z - do.call(rbind,lapply(as.character(g),function(j) colMeans(m$z[g==j,,drop=FALSE])))
  if(method=="lda" && .mv_rank(within)<p) stop("Pooled within-group covariance is rank deficient; LDA unavailable.",call.=FALSE)
  if(method=="qda" && any(vapply(levels(g),function(j) .mv_rank(m$z[g==j,,drop=FALSE])<p,logical(1)))) stop("QDA requires full within-group rank in each group.",call.=FALSE)
  if(!is.null(prior)) {
    if(!is.numeric(prior)||length(prior)!=nlevels(g)||any(!is.finite(prior))||any(prior<=0)||abs(sum(prior)-1)>1e-8) stop("prior must be positive probabilities summing to one in factor-level order.",call.=FALSE)
    if(!is.null(names(prior))&&!identical(names(prior),levels(g))) stop("Named prior must follow factor levels.",call.=FALSE)
  } else prior <- as.numeric(prop.table(table(g)))
  fit <- if(method=="lda") MASS::lda(m$z,g,prior=prior) else MASS::qda(m$z,g,prior=prior)
  structure(list(transform=m$tr,backend=fit,method=method,levels=levels(g),prior=prior,
    validation="apparent fit only; independent or grouped validation required"),class="agri_coda_discriminant")
}
predict.agri_coda_discriminant <- function(object,newdata,...){
  stats::predict(object$backend,newdata=coda_transform_apply(object$transform,newdata),...)
}
# Permutation schedule for independent units or a user-supplied restricted matrix.
.mv_permutations <- function(permutations,n,seed) {
  if(is.matrix(permutations)) {
    if(!is.numeric(permutations)||ncol(permutations)!=n||nrow(permutations)<1L||any(!is.finite(permutations))||
      !all(apply(permutations,1L,function(v) identical(as.numeric(sort(v)),as.numeric(seq_len(n))))))
      stop("Each permutation row must contain all observation indices exactly once.",call.=FALSE)
    return(permutations)
  }
  B <- .mv_integer(permutations,1,.Machine$integer.max,"permutations")
  .mv_seed(seed,t(replicate(B,sample.int(n))))
}
# Attach the supplied-matrix control expected by recent 'permute' releases.
.mv_supplied_matrix <- function(pm) {
  attr(pm, "control") <- structure(list(
    within = structure(list(type = "supplied matrix"), class = "Within"),
    nperm = nrow(pm)), class = "how")
  pm
}
coda_permanova <- function(x,group,permutations=999L,basis=NULL,seed=NULL,block=NULL) {
  .mv_require("vegan"); m <- .mv_input(x,basis,min_n=4L); n <- nrow(m$z); g <- .mv_group(group,n,2L)
  if(!is.null(block)) {
    if(length(block)!=n||anyNA(block)) stop("block must match rows.",call.=FALSE)
    b <- factor(block)
    if(nlevels(b)<2L||any(table(b,g)!=1L)) stop("Automatic blocked inference is restricted to complete randomized blocks with one observation per treatment in each block.",call.=FALSE)
    if(is.matrix(permutations)) {
      pm <- .mv_permutations(permutations,n,seed)
      if(!all(apply(pm,1L,function(v) all(b[v]==b)))) stop("Permutations must stay within blocks.",call.=FALSE)
    } else {
      B <- .mv_integer(permutations,1,.Machine$integer.max,"permutations")
      pm <- .mv_seed(seed,t(replicate(B,{v<-seq_len(n); for(ii in split(seq_len(n),b)) v[ii]<-sample(ii,length(ii)); v})))
    }
    dat <- data.frame(block=b,group=g); d <- stats::dist(m$z)
    fit <- vegan::adonis2(d ~ block + group,data=dat,permutations=.mv_supplied_matrix(pm),by="margin")
    # Block term is not tested meaningfully under within-block permutations; suppress it.
    result <- fit[rownames(fit) %in% c("group","Residual","Total"),,drop=FALSE]
    design <- "complete randomized blocks; marginal treatment test; within-block permutation"
  } else {
    pm <- .mv_permutations(permutations,n,seed); dat <- data.frame(group=g); d <- stats::dist(m$z)
    fit <- vegan::adonis2(d ~ group,data=dat,permutations=.mv_supplied_matrix(pm),by=NULL)
    result <- fit; design <- if(is.matrix(permutations)) "user permutation matrix; verify exchangeability" else "independent exchangeable units"
  }
  list(table=result,design=design,permutations=pm,transform=m$tr,seed=seed,
    warning="PERMANOVA may reflect differences in dispersion; examine coda_dispersion. Not valid for arbitrary repeated/split-plot designs.")
}
coda_dispersion <- function(x,group,permutations=999L,basis=NULL,seed=NULL,type=c("median","centroid"),bias_adjust=TRUE) {
  .mv_require("vegan"); type <- match.arg(type); m <- .mv_input(x,basis,min_n=4L)
  g <- .mv_group(group,nrow(m$z),2L); pm <- .mv_permutations(permutations,nrow(m$z),seed)
  fit <- vegan::betadisper(stats::dist(m$z),g,type=type,bias.adjust=bias_adjust)
  tst <- vegan::permutest(fit,permutations=.mv_supplied_matrix(pm))
  list(table=tst$tab,distances=fit$distances,group=g,backend=fit,test=tst,permutations=pm,
    design="Independent units unless a scientifically valid residual-permutation matrix is supplied; no automatic block adjustment.")
}
coda_proportionality <- function(x,method=c("rho","variation")) {
  method <- match.arg(method); m <- .mv_input(x)
  v <- coda_variation(m$a)
  if(method=="variation") return(v)
  # Symmetric rho based explicitly on CLR coordinates (reference-dependent).
  s <- stats::cov(coda_clr(m$a)); den <- outer(diag(s),diag(s),"+")
  out <- matrix(NA_real_,nrow(s),ncol(s),dimnames=dimnames(s)); ok <- den>0
  out[ok] <- pmax(-1,pmin(1,2*s[ok]/den[ok])); out
}
coda_heatmap <- function(x,method=c("variation","rho","clr"),cluster=TRUE,...) {
  method <- match.arg(method)
  m <- if(method=="clr") coda_clr(x) else coda_proportionality(x,method)
  if(any(!is.finite(m))) stop("Heatmap has undefined entries; inspect constant parts first.",call.=FALSE)
  # When clustering a CLR heatmap, rows cluster by Aitchison distances; columns by CLR profiles.
  # For symmetric matrices show the same ordering on both axes, via a single dendrogram.
  if(method!="clr") {
    ord <- if(isTRUE(cluster)) stats::hclust(stats::dist(m))$order else seq_len(nrow(m))
    mat <- m[ord,ord,drop=FALSE]
    graphics::image(seq_len(ncol(mat)),seq_len(nrow(mat)),t(mat[nrow(mat):1,,drop=FALSE]),axes=FALSE,xlab="",ylab="",main=method,...)
    graphics::axis(1,seq_len(ncol(mat)),colnames(mat),las=2); graphics::axis(2,seq_len(nrow(mat)),rev(rownames(mat)),las=2)
    return(invisible(list(matrix=m,order=ord)))
  }
  if(nrow(m)<2L) stop("At least two rows required for CLR heatmap.",call.=FALSE)
  stats::heatmap(m,Rowv=if(isTRUE(cluster)) NULL else NA,Colv=if(isTRUE(cluster)) NULL else NA,scale="none",...)
  invisible(m)
}
