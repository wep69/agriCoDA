# A Helmert basis: column k compares the first k parts against part k+1.
coda_basis <- function(parts) {
  .check_names(parts, "parts")
  d <- length(parts)
  if (d < 2L) stop("At least two parts are required.", call. = FALSE)
  v <- stats::contr.helmert(d)
  # Choose positive coefficients for the first k parts.
  v <- -sweep(v, 2L, sqrt(colSums(v^2)), "/")
  dimnames(v) <- list(parts, paste0("ilr", seq_len(d - 1L)))
  v
}
.check_basis <- function(basis, parts = rownames(basis), tol = 1e-8) {
  if (!is.matrix(basis) || !is.numeric(basis) || is.complex(basis) || any(!is.finite(basis)) ||
      nrow(basis) < 2L || ncol(basis) != nrow(basis) - 1L || is.null(parts) ||
      !identical(rownames(basis), parts)) stop("Basis must be a finite D by (D-1) matrix with matching named rows.", call. = FALSE)
  .check_names(parts, "Basis part names")
  if (max(abs(colSums(basis))) > tol || max(abs(crossprod(basis) - diag(ncol(basis)))) > tol)
    stop("Basis columns must be orthonormal and orthogonal to the all-ones vector.", call. = FALSE)
  if (is.null(colnames(basis))) colnames(basis) <- paste0("ilr", seq_len(ncol(basis)))
  .check_names(colnames(basis), "Basis coordinate names")
  basis
}
coda_balance <- function(x, numerator, denominator) {
  z <- log(.check_parts(x, positive = TRUE))
  .check_names(numerator, "numerator")
  .check_names(denominator, "denominator")
  if (!length(numerator) || !length(denominator) || length(intersect(numerator, denominator)) ||
      !all(c(numerator, denominator) %in% colnames(z))) stop("Balance groups must be nonempty, disjoint and observed.", call. = FALSE)
  r <- length(numerator); s <- length(denominator)
  sqrt(r*s/(r+s)) * (rowMeans(z[, numerator, drop = FALSE]) - rowMeans(z[, denominator, drop = FALSE]))
}
coda_sbp <- function(partition) {
  if (!is.matrix(partition) || !is.numeric(partition) || is.complex(partition) || is.null(rownames(partition)) ||
      any(!is.finite(partition)) || !all(partition %in% c(-1, 0, 1)))
    stop("partition must be a named numeric matrix of -1, 0 and 1.", call. = FALSE)
  v <- partition * 0
  for (k in seq_len(ncol(partition))) {
    plus <- partition[, k] == 1; minus <- partition[, k] == -1
    r <- sum(plus); s <- sum(minus)
    if (!r || !s) stop("Each partition needs both groups.", call. = FALSE)
    v[plus, k] <- sqrt(s/(r*(r+s)))
    v[minus, k] <- -sqrt(r/(s*(r+s)))
  }
  .check_basis(v)
}
