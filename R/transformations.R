.coord_matrix <- function(z) {
  if (is.numeric(z) && is.null(dim(z))) z <- matrix(z, nrow = 1L, dimnames = list(NULL, names(z)))
  if (!is.matrix(z) || !is.numeric(z) || is.complex(z) || nrow(z) < 1L || ncol(z) < 1L || any(!is.finite(z)))
    stop("Coordinates must be a nonempty finite numeric matrix or vector.", call. = FALSE)
  z
}
coda_alr <- function(x, denominator) {
  a <- log(.check_parts(x, positive = TRUE))
  if (!is.character(denominator) || length(denominator) != 1L || is.na(denominator) || !denominator %in% colnames(a))
    stop("denominator must name exactly one part.", call. = FALSE)
  z <- sweep(a[, setdiff(colnames(a), denominator), drop = FALSE], 1L, a[, denominator], "-")
  attr(z, "parts") <- colnames(a)
  attr(z, "denominator") <- denominator
  z
}
coda_alr_inv <- function(z, denominator = attr(z, "denominator"), parts = attr(z, "parts"), total = 1) {
  z <- .coord_matrix(z)
  .check_names(parts, "parts")
  if (is.null(parts) || length(parts) != ncol(z) + 1L || !is.character(denominator) ||
      length(denominator) != 1L || is.na(denominator) || !denominator %in% parts ||
      !identical(colnames(z), setdiff(parts, denominator))) stop("ALR coordinates, parts and denominator must match.", call. = FALSE)
  a <- matrix(0, nrow(z), length(parts), dimnames = list(rownames(z), parts))
  a[, setdiff(parts, denominator)] <- z
  .log_close(a, total)
}
coda_ilr <- function(x, basis = NULL) {
  a <- .check_parts(x, positive = TRUE)
  if (is.null(basis)) basis <- coda_basis(colnames(a))
  basis <- .check_basis(basis, colnames(a))
  z <- coda_clr(a) %*% basis
  attr(z, "basis") <- basis
  z
}
coda_ilr_inv <- function(z, basis = attr(z, "basis"), total = 1) {
  z <- .coord_matrix(z)
  basis <- .check_basis(basis)
  if (ncol(z) != ncol(basis) || !identical(colnames(z), colnames(basis)))
    stop("ILR coordinates and basis columns must match.", call. = FALSE)
  .log_close(z %*% t(basis), total)
}
coda_plr <- function(x) {
  a <- log(.check_parts(x, positive = TRUE))
  idx <- utils::combn(ncol(a), 2L)
  z <- a[, idx[1L, ], drop = FALSE] - a[, idx[2L, ], drop = FALSE]
  colnames(z) <- make.unique(paste0(colnames(a)[idx[1L, ]], "/", colnames(a)[idx[2L, ]]))
  attr(z, "pairs") <- rbind(numerator = colnames(a)[idx[1L, ]], denominator = colnames(a)[idx[2L, ]])
  z
}
coda_transform <- function(x, method = c("ilr", "clr", "alr", "plr", "alpha", "chipower", "weighted_ilr", "weighted_clr"), basis = NULL, denominator = NULL, power = NULL, weights = NULL) {
  method <- match.arg(method); total <- .total_of(x)
  if (!method %in% c("ilr","alpha") && !is.null(basis)) stop("basis is only used for ILR or alpha.", call. = FALSE)
  if (method != "alr" && !is.null(denominator)) stop("denominator is only used for ALR.", call. = FALSE)
  if (!method %in% c("alpha","chipower") && !is.null(power)) stop("power is only used for alpha or ChiPower.", call. = FALSE)
  if (!method %in% c("weighted_ilr","weighted_clr") && !is.null(weights)) stop("weights require a weighted method.", call. = FALSE)
  if (method == "chipower") return(coda_chipower(x, if(is.null(power)) 0.5 else power))
  if (method == "alpha" && is.null(power)) power <- 1
  a <- .check_parts(x, positive = method != "alpha")
  z <- switch(method, ilr = coda_ilr(a, basis), clr = coda_clr(a), alr = coda_alr(a, denominator), plr = coda_plr(a),
    alpha = coda_alpha(a,power,basis), weighted_ilr = coda_weighted_ilr(a,weights), weighted_clr = coda_weighted_clr(a,weights))
  structure(list(method=method,coordinates=z,parts=colnames(a),basis=attr(z,"basis"),denominator=denominator,total=total,
                 power=power,weights=attr(z,"weights"),weighted_basis=attr(z,"weighted_basis")),class="agri_coda_transform")
}
coda_transform_apply <- function(object, newdata) {
  if (!inherits(object, "agri_coda_transform")) stop("Expected a fitted transformation.", call. = FALSE)
  if (object$method == "chipower") return(coda_chipower_apply(object,newdata))
  a <- .same_parts(.check_parts(newdata, positive = object$method != "alpha"), object$parts)
  switch(object$method, ilr=coda_ilr(a,object$basis), clr=coda_clr(a), alr=coda_alr(a,object$denominator), plr=coda_plr(a),
    alpha=coda_alpha(a,object$power,object$basis), weighted_clr=coda_weighted_clr(a,object$weights),
    weighted_ilr=sweep(coda_weighted_clr(a,object$weights),2L,sqrt(object$weights),"*") %*% object$weighted_basis)
}
coda_inverse <- function(object, z = object$coordinates, total = object$total) {
  if (!inherits(object,"agri_coda_transform")) stop("Expected a fitted transformation.",call.=FALSE)
  if (object$method == "plr") stop("PLR inversion is not implemented.",call.=FALSE)
  z <- .coord_matrix(z)
  if (!identical(colnames(z),colnames(object$coordinates))) stop("Coordinate names and order must match the fitted transformation.",call.=FALSE)
  switch(object$method, ilr=coda_ilr_inv(z,object$basis,total),clr=coda_clr_inv(z,total),
    alr=coda_alr_inv(z,object$denominator,object$parts,total), alpha=coda_alpha_inv(z,object$power,object$basis,total),
    weighted_ilr=coda_weighted_ilr_inv(z,object$weights,object$weighted_basis,total),
    weighted_clr={if(any(abs(z %*% object$weights)>1e-8*pmax(1,rowSums(abs(z))))) stop("Weighted CLR coordinates must have weighted mean zero.",call.=FALSE); .log_close(z,total)},
    chipower={p <- sweep((sweep(z,2L,object$translation,"-")*object$power+1)/sqrt(length(object$parts)),2L,sqrt(object$masses),"*");
      if(any(p < -1e-12) || any(abs(rowSums(p)-1)>1e-8)) stop("Coordinates outside ChiPower inverse domain.",call.=FALSE);
      p[p<0] <- 0; coda_close(.power_profile(p,1/object$power),total)})
}
