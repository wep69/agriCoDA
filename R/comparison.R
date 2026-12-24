.align_coords <- function(reference, candidate) {
  a <- .coord_matrix(reference); b <- .coord_matrix(candidate)
  if(nrow(a)!=nrow(b) || nrow(a)<3L || !identical(rownames(a),rownames(b))) stop("At least three matched observations in identical row order are required.",call.=FALSE)
  list(a=a,b=b)
}
coda_procrustes <- function(reference, candidate) {
  ab <- .align_coords(reference,candidate)
  a <- scale(ab$a,center=TRUE,scale=FALSE); b <- scale(ab$b,center=TRUE,scale=FALSE)
  na <- sqrt(sum(a^2)); nb <- sqrt(sum(b^2))
  if(!is.finite(na) || !is.finite(nb) || min(na,nb)<=0) stop("Nonconstant finite geometry required.",call.=FALSE)
  # Orthogonal Procrustes with zero-padding for different dimensions.
  k <- max(ncol(a),ncol(b)); a <- cbind(a/na,matrix(0,nrow(a),k-ncol(a))); b <- cbind(b/nb,matrix(0,nrow(b),k-ncol(b)))
  s <- svd(crossprod(b,a)); r <- s$u %*% t(s$v); rho <- min(1,max(0,sum(s$d)))
  list(correlation=rho, residual=1-rho^2, rotation=r, fitted=b %*% r*rho, reference=a)
}
coda_isometry <- function(reference, candidate) {
  ab <- .align_coords(reference,candidate)
  a <- as.numeric(stats::dist(ab$a)); b <- as.numeric(stats::dist(ab$b))
  if(!all(is.finite(c(a,b))) || sum(a^2)<=0 || sum(b^2)<=0) stop("Nonconstant finite distances required.",call.=FALSE)
  s <- sum(a*b)/sum(b^2)
  list(scale=s, stress=sqrt(sum((a-s*b)^2)/sum(a^2)), unscaled_error=sqrt(sum((a-b)^2)/sum(a^2)),
       max_absolute_error=max(abs(a-b)), distance_correlation=if(stats::sd(a)>0 && stats::sd(b)>0) stats::cor(a,b) else NA_real_,
       procrustes=coda_procrustes(ab$a,ab$b)$correlation)
}
coda_select_alr <- function(x) {
  a <- .check_parts(x,positive=TRUE); ref <- coda_ilr(a)
  tbl <- do.call(rbind,lapply(colnames(a),function(p) {
    m <- coda_isometry(ref,coda_alr(a,p)); data.frame(denominator=p,stress=m$stress,procrustes=m$procrustes,log_variance=stats::var(log(coda_close(a)[,p])))
  }))
  tbl <- tbl[order(tbl$stress,-tbl$procrustes,tbl$log_variance,tbl$denominator),,drop=FALSE]; rownames(tbl)<-NULL
  list(best=tbl$denominator[1], ranking=tbl, criterion="minimum rescaled distance stress; Procrustes and denominator log-variance break ties")
}
coda_transform_benchmark <- function(x, methods=c("ilr","clr","alr","alpha","chipower"), powers=c(0.25,0.5,1), weights=NULL, reference=NULL, denominator=NULL) {
  a <- .check_parts(x); .check_names(methods,"methods")
  if(!all(methods %in% c("ilr","clr","alr","plr","alpha","chipower","weighted_ilr","weighted_clr"))) stop("Unknown method.",call.=FALSE)
  if(is.null(reference)) {if(any(a==0)) stop("Zeros require an explicitly positive reference composition for geometry comparison.",call.=FALSE); reference <- a}
  ref <- .same_parts(.check_parts(reference,positive=TRUE),colnames(a)); rz <- coda_ilr(ref)
  if(nrow(ref)!=nrow(a) || !identical(rownames(ref),rownames(a))) stop("Reference must match observations.",call.=FALSE)
  if(!is.numeric(powers)||is.complex(powers)||!length(powers)||any(!is.finite(powers))||anyDuplicated(powers)) stop("powers must be distinct finite numbers.",call.=FALSE)
  if("alr" %in% methods && is.null(denominator) && all(a>0)) denominator <- coda_select_alr(a)$best
  specs <- list(); rows <- list()
  for(m in methods) for(p in if(m %in% c("alpha","chipower")) powers else NA_real_) {
    id <- if(is.na(p)) m else paste0(m,":",format(p,digits=16,trim=TRUE))
    attempt <- tryCatch({tr <- coda_transform(a,m,denominator=if(m=="alr") denominator else NULL,power=if(is.na(p)) NULL else p,weights=if(m %in% c("weighted_ilr","weighted_clr")) weights else NULL)
      z <- tr$coordinates
      if(m=="weighted_clr") z <- sweep(z,2L,sqrt(tr$weights),"*")
      met <- coda_isometry(rz,z); specs[[id]] <- tr
      data.frame(id=id,method=m,power=p,stress=met$stress,unscaled_error=met$unscaled_error,procrustes=met$procrustes,status="ok",message="")
    },error=function(e) data.frame(id=id,method=m,power=p,stress=NA_real_,unscaled_error=NA_real_,procrustes=NA_real_,status="error",message=conditionMessage(e)))
    rows[[length(rows)+1L]] <- attempt
  }
  tab <- do.call(rbind,rows); tab <- tab[order(tab$stress,na.last=TRUE),,drop=FALSE]; rownames(tab)<-NULL
  list(ranking=tab, transforms=specs, reference=if(any(a==0)) "user supplied positive reference; sensitivity required" else "positive Aitchison reference", criterion="descriptive in-sample geometry, not predictive validation")
}
