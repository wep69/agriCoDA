# Inverse log-ratio closure using rowwise log-sum-exp stabilization.
.log_close <- function(x, total = 1) {
  .check_total(total)
  if (any(!is.finite(x))) stop("Nonfinite log coordinates.", call. = FALSE)
  shifted <- sweep(x, 1L, apply(x, 1L, max), "-")
  p <- exp(shifted)
  out <- sweep(p, 1L, rowSums(p), "/") * total
  if (any(!is.finite(out)) || any(out <= 0)) stop("Inverse transformation exceeds representable positive range.", call. = FALSE)
  out
}
coda_clr <- function(x) {
  lx <- log(.check_parts(x, positive = TRUE))
  sweep(lx, 1L, rowMeans(lx), "-")
}
coda_clr_inv <- function(z, total = 1, tol = 1e-8) {
  z <- .coda_matrix(z)
  if (!is.numeric(tol) || is.complex(tol) || length(tol) != 1L || !is.finite(tol) || tol <= 0) stop("tol must be positive.", call. = FALSE)
  if (any(!is.finite(z)) || any(abs(rowSums(z)) > tol * pmax(1, rowSums(abs(z)))))
    stop("CLR rows must be finite and sum to zero.", call. = FALSE)
  .log_close(z, total)
}
coda_dist <- function(x) stats::dist(coda_clr(x))
coda_center <- function(x, total = 1) {
  z <- coda_clr(x)
  out <- .log_close(matrix(colMeans(z), nrow = 1L,
                                     dimnames = list(NULL, colnames(z))), total)
  stats::setNames(as.numeric(out), colnames(z))
}
coda_variation <- function(x) {
  z <- coda_clr(x)
  if (nrow(z) < 2L) stop("Variation requires at least two observations.", call. = FALSE)
  s <- stats::cov(z)
  out <- outer(diag(s), diag(s), "+") - 2 * s
  # Floating point rounding may produce tiny negative variances.
  out[out < 0] <- 0
  diag(out) <- 0
  dimnames(out) <- list(colnames(z), colnames(z))
  out
}
coda_total_variation <- function(x) sum(coda_variation(x)) / (2 * ncol(.coda_matrix(x)))
coda_perturb <- function(x, y, total = 1) {
  a <- .check_parts(x, positive = TRUE)
  b <- .same_parts(.check_parts(y, positive = TRUE), colnames(a))
  if (nrow(b) > 1L && !identical(rownames(a), rownames(b)))
    stop("Multirow inputs must have matching row names (or both unnamed).", call. = FALSE)
  if (nrow(b) == 1L) b <- b[rep(1L, nrow(a)), , drop = FALSE]
  if (nrow(a) != nrow(b)) stop("y must have one row or the same number of rows as x.", call. = FALSE)
  rownames(b) <- rownames(a)
  .log_close(log(a) + log(b), total)
}
coda_power <- function(x, alpha, total = 1) {
  if (!is.numeric(alpha) || is.complex(alpha) || length(alpha) != 1L || !is.finite(alpha)) stop("alpha must be a finite scalar.", call. = FALSE)
  .log_close(alpha * coda_clr(x), total)
}
coda_subcomposition <- function(x, parts, total = 1) {
  a <- .check_parts(x)
  .check_names(parts, "parts")
  if (length(parts) < 2L || !all(parts %in% colnames(a)))
    stop("Select at least two observed parts.", call. = FALSE)
  coda_close(a[, parts, drop = FALSE], total)
}
