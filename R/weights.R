# Convention: weights sum to D; equal weights recover ordinary Aitchison geometry.
.part_weights <- function(weights, parts) {
  if (!is.numeric(weights) || is.complex(weights) || !identical(names(weights),parts) || any(!is.finite(weights)) || any(weights <= 0)) stop("Weights must be positive, finite and named in part order.",call.=FALSE)
  w <- weights / max(weights); w <- w/sum(w)*length(w)
  if (any(w <= 0)) stop("Weights exceed representable range.",call.=FALSE)
  w
}
coda_weighted_clr <- function(x, weights) {
  a <- log(.check_parts(x,positive=TRUE)); w <- .part_weights(weights,colnames(a))
  z <- sweep(a,1L,as.vector(a %*% (w/sum(w))),"-")
  attr(z,"weights") <- w; z
}
.weighted_basis <- function(w) {
  v <- coda_basis(names(w)); s <- sqrt(w)
  q <- qr.Q(qr(cbind(s/sqrt(sum(w)),v)))[,-1L,drop=FALSE]
  dimnames(q) <- list(names(w),paste0("wilr",seq_len(length(w)-1L)))
  if (max(abs(crossprod(q)-diag(ncol(q)))) > 1e-8 || max(abs(crossprod(s,q))) > 1e-8) stop("Weighted basis numerical failure.",call.=FALSE)
  q
}
coda_weighted_ilr <- function(x, weights) {
  z <- coda_weighted_clr(x,weights); w <- attr(z,"weights"); q <- .weighted_basis(w)
  out <- sweep(z,2L,sqrt(w),"*") %*% q
  attr(out,"weights") <- w; attr(out,"weighted_basis") <- q; out
}
coda_weighted_ilr_inv <- function(z, weights = attr(z,"weights"), basis = attr(z,"weighted_basis"), total = 1) {
  z <- .coord_matrix(z); .check_total(total)
  if (!is.matrix(basis) || !is.numeric(basis) || is.complex(basis) || any(!is.finite(basis)) || nrow(basis)<2 || ncol(basis)!=nrow(basis)-1 || !identical(colnames(z),colnames(basis)) || is.null(rownames(basis))) stop("Invalid weighted basis or coordinates.",call.=FALSE)
  .check_names(rownames(basis),"parts"); w <- .part_weights(weights,rownames(basis))
  if (max(abs(crossprod(basis)-diag(ncol(basis))))>1e-8 || max(abs(crossprod(sqrt(w),basis)))>1e-8) stop("Basis is not orthonormal in the specified weighted representation.",call.=FALSE)
  .log_close(sweep(z %*% t(basis),2L,sqrt(w),"/"),total)
}
