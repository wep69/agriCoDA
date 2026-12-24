# Numeric matrix with named columns; never coerce factors or characters.
.coda_matrix <- function(x) {
  if (inherits(x, c("agri_coda_data", "agri_coda_preprocess"))) x <- x$composition
  if (is.data.frame(x)) {
    if (!all(vapply(x, is.numeric, logical(1)))) stop("All parts must be numeric.", call. = FALSE)
    x <- as.matrix(x)
  }
  if (is.numeric(x) && is.null(dim(x))) {
    nm <- names(x)
    x <- matrix(x, nrow = 1L, dimnames = list(NULL, nm))
  }
  if (!is.matrix(x) || !is.numeric(x) || is.complex(x) || nrow(x) < 1L || ncol(x) < 2L)
    stop("Expected a nonempty numeric matrix with at least two parts.", call. = FALSE)
  storage.mode(x) <- "double"
  if (is.null(colnames(x))) colnames(x) <- paste0("part", seq_len(ncol(x)))
  .check_names(colnames(x), "Part names")
  x
}
.check_names <- function(x, label) {
  if (!is.character(x) || anyNA(x) || any(!nzchar(x)) || anyDuplicated(x))
    stop(label, " must be nonempty and unique.", call. = FALSE)
  invisible(x)
}
.check_total <- function(total) {
  if (!is.numeric(total) || is.complex(total) || length(total) != 1L || !is.finite(total) || total <= 0)
    stop("total must be a finite positive scalar.", call. = FALSE)
  invisible(total)
}
.check_parts <- function(x, positive = FALSE) {
  x <- .coda_matrix(x)
  if (any(!is.finite(x)) || any(x < 0)) stop("Parts must be finite and nonnegative; missing values need explicit treatment.", call. = FALSE)
  if (any(rowSums(x > 0) == 0L)) stop("All-zero rows are not compositions.", call. = FALSE)
  if (positive && any(x == 0)) stop("Logratio geometry requires positive parts. Audit and handle zeros explicitly.", call. = FALSE)
  x
}
.same_parts <- function(x, parts) {
  if (!identical(colnames(x), parts)) stop("Part names and order must match the fitted specification.", call. = FALSE)
  x
}
coda_close <- function(x, total = 1) {
  .check_total(total)
  x <- .check_parts(x)
  # Scale by row maxima first to avoid overflow of raw row sums.
  m <- apply(x, 1L, max)
  p <- sweep(x, 1L, m, "/")
  out <- sweep(p, 1L, rowSums(p), "/") * total
  if (any(!is.finite(out)) || any(x > 0 & out == 0))
    stop("Closure exceeds representable numeric range.", call. = FALSE)
  out
}
coda_data <- function(data, parts = NULL, units = NULL, total = 1) {
  if (inherits(data, "agri_coda_data")) stop("data is already a compositional object.", call. = FALSE)
  metadata <- NULL
  if (!is.null(parts)) {
    .check_names(parts, "parts")
    if (!(is.data.frame(data) || is.matrix(data)) || is.null(colnames(data)) ||
        anyDuplicated(colnames(data)) || !all(parts %in% colnames(data)))
      stop("parts must identify unique columns in data.", call. = FALSE)
    metadata <- data[, setdiff(colnames(data), parts), drop = FALSE]
    raw <- .check_parts(data[, parts, drop = FALSE])
  } else raw <- .check_parts(data)
  if (!is.null(units) && (!is.character(units) || length(units) != 1L || is.na(units) || !nzchar(units)))
    stop("units must describe a single common unit; harmonize units beforehand.", call. = FALSE)
  original_total <- rowSums(raw)
  if (any(!is.finite(original_total))) stop("Original totals exceed representable range.", call. = FALSE)
  structure(list(raw = raw, composition = coda_close(raw, total),
                 parts = colnames(raw), units = units, total = total,
                 original_total = original_total, metadata = metadata,
                 audit = list(operation = "closure", zeros_replaced = FALSE)),
            class = "agri_coda_data")
}
print.agri_coda_data <- function(x, ...) {
  cat("agriCoDA composition:", nrow(x$composition), "rows x", ncol(x$composition), "parts\n")
  cat("Closure:", x$total, "| Zeros:", sum(x$raw == 0), "\n")
  print(utils::head(x$composition), ...)
  invisible(x)
}
coda_audit <- function(x) {
  # Data objects retain the observed scale. Raw inputs are inspected without closing.
  a <- if (inherits(x, c("agri_coda_data", "agri_coda_preprocess"))) x$raw else .coda_matrix(x)
  finite <- is.finite(a)
  list(n = nrow(a), D = ncol(a), parts = colnames(a),
       missing = colSums(is.na(a)), nonfinite = colSums(!finite & !is.na(a)),
       negatives = colSums(a < 0 & finite, na.rm = TRUE),
       zeros = colSums(a == 0, na.rm = TRUE),
       zero_rows = which(rowSums(a == 0, na.rm = TRUE) == ncol(a)),
       totals = rowSums(a),
       logratio_ready = all(finite) && all(a > 0),
       current_logratio_ready = {b <- .coda_matrix(x); all(is.finite(b)) && all(b > 0)},
       preprocessing = if (inherits(x, "agri_coda_preprocess")) x$method else "none",
       zero_mechanism = "not inferred")
}
coda_zero_audit <- function(x) {
  a <- if (inherits(x, c("agri_coda_data", "agri_coda_preprocess"))) x$raw else .coda_matrix(x)
  zero <- !is.na(a) & a == 0
  list(by_part = colSums(zero), by_row = rowSums(zero),
       positions = which(zero, arr.ind = TRUE),
       mechanism = "unknown; require scientific classification", replacement = if (inherits(x, "agri_coda_preprocess")) x$method else "none")
}
