# Power closure, evaluated in log space to avoid overflow.
.power_profile <- function(a, power) {
  .scalar_number(power, "power")
  a <- .check_parts(a, positive = power <= 0)
  l <- log(a) * power
  if (any(is.nan(l)) || any(l == Inf)) stop("Power outside numerical range.", call. = FALSE)
  e <- exp(sweep(l, 1L, apply(l, 1L, max), "-"))
  p <- sweep(e, 1L, rowSums(e), "/")
  if (any(a > 0 & p == 0)) stop("Power profile underflows.", call. = FALSE)
  p
}
coda_alpha <- function(x, alpha = 1, basis = NULL) {
  .scalar_number(alpha, "alpha")
  a <- .check_parts(x, positive = alpha <= 0)
  if (is.null(basis)) basis <- coda_basis(colnames(a))
  basis <- .check_basis(basis, colnames(a))
  if (alpha == 0) return(coda_ilr(a, basis))
  if (abs(alpha) < 1e-7 && all(a > 0)) {
    # expm1 expansion avoids subtraction of nearly equal probabilities.
    l <- coda_clr(a); e <- expm1(alpha*l); m <- rowMeans(e)
    z <- sweep(sweep(e,1L,m,"-"),1L,1+m,"/") / alpha
  } else z <- (ncol(a)*.power_profile(a, alpha)-1)/alpha
  out <- z %*% basis; attr(out,"basis") <- basis; out
}
coda_alpha_inv <- function(z, alpha, basis, total = 1) {
  .scalar_number(alpha, "alpha"); .check_total(total)
  if (alpha == 0) return(coda_ilr_inv(z,basis,total))
  z <- .coord_matrix(z); basis <- .check_basis(basis)
  if (!identical(colnames(z), colnames(basis))) stop("Coordinate names must match basis.", call. = FALSE)
  u <- z %*% t(basis); q <- alpha*u
  if (any(q < -1 - 1e-12) || (alpha < 0 && any(q <= -1))) stop("Coordinates outside inverse alpha domain.", call. = FALSE)
  q[q < -1] <- -1
  l <- log1p(q)/alpha
  if (any(l == Inf) || any(is.nan(l))) stop("Inverse alpha outside numerical range.", call. = FALSE)
  e <- exp(sweep(l,1L,apply(l,1L,max),"-"))
  if (any(is.finite(l) & e == 0)) stop("Inverse alpha underflows.", call. = FALSE)
  coda_close(e,total)
}
.chi_raw <- function(p, power, masses) (sqrt(ncol(p))*sweep(p,2L,sqrt(masses),"/")-1)/power
coda_chipower <- function(x, power = 0.5) {
  .scalar_number(power,"power",0,Inf,strict=TRUE)
  if (power < 1e-7) stop("For numerical accuracy use power >= 1e-7, or CLR for positive data.", call. = FALSE)
  p <- .power_profile(x,power); masses <- colMeans(p)
  if (any(masses <= 0)) stop("Every training part must be observed at least once.", call. = FALSE)
  z <- .chi_raw(p,power,masses); translation <- colMeans(z)
  structure(list(method="chipower", coordinates=sweep(z,2L,translation,"+"), parts=colnames(p),
                 power=power,masses=masses,translation=translation,total=.total_of(x)),class="agri_coda_transform")
}
coda_chipower_apply <- function(object, newdata) {
  if (!inherits(object,"agri_coda_transform") || !identical(object$method,"chipower")) stop("Expected fitted ChiPower.", call. = FALSE)
  a <- .same_parts(.check_parts(newdata),object$parts)
  sweep(.chi_raw(.power_profile(a,object$power),object$power,object$masses),2L,object$translation,"+")
}
