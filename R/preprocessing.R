# Explicit, inspectable preprocessing; no implicit zero classification.
.scalar_number <- function(x, label, lower = -Inf, upper = Inf, strict = FALSE) {
  if (!is.numeric(x) || is.complex(x) || length(x) != 1L || !is.finite(x) ||
      (if (strict) x <= lower || x >= upper else x < lower || x > upper))
    stop(label, " is outside its allowed finite scalar range.", call. = FALSE)
  invisible(x)
}
.total_of <- function(x) if (inherits(x, c("agri_coda_data", "agri_coda_preprocess"))) x$total else 1
.raw_of <- function(x) if (inherits(x, c("agri_coda_data", "agri_coda_preprocess"))) x$raw else .coda_matrix(x)
.preprocess_result <- function(x, p, method, settings, mask, total) {
  structure(list(raw = .raw_of(x), input = .coda_matrix(x), composition = p,
                 parts = colnames(p), total = total, method = method, settings = settings,
                 changed = which(mask, arr.ind = TRUE), original_total = if (inherits(x, c("agri_coda_data", "agri_coda_preprocess"))) x$original_total else rowSums(.coda_matrix(x)),
                 metadata = if (inherits(x, c("agri_coda_data", "agri_coda_preprocess"))) x$metadata else NULL,
                 prior = if (inherits(x, "agri_coda_preprocess")) x else NULL), class = "agri_coda_preprocess")
}
.replace_fractions <- function(a, fractions) {
  p <- coda_close(a); mask <- a == 0
  for (i in seq_len(nrow(a))) {
    if (!any(mask[i,])) next
    f <- fractions[i, mask[i,]]
    if (any(!is.finite(f)) || any(f <= 0) || sum(f) >= 1) stop("Replacement fractions must be positive and sum to less than one within each row.", call. = FALSE)
    p[i, !mask[i,]] <- p[i, !mask[i,]] * (1 - sum(f))
    p[i, mask[i,]] <- f
  }
  p
}
coda_zero_replace <- function(x, delta, mechanism, total = .total_of(x)) {
  mechanism <- match.arg(mechanism, c("rounded", "sampling"))
  .scalar_number(delta, "delta", 0, 1, strict = TRUE); .check_total(total)
  a <- .check_parts(x)
  p <- .replace_fractions(a, matrix(delta, nrow(a), ncol(a)))
  .preprocess_result(x, coda_close(p, total), "multiplicative", list(delta = delta, mechanism = mechanism), a == 0, total)
}
coda_zero_censored <- function(x, detection_limit, known_total, fraction = 0.65, total = .total_of(x)) {
  a <- .check_parts(x); .check_total(total)
  .scalar_number(fraction, "fraction", 0, 1, strict = TRUE)
  if (is.numeric(detection_limit) && is.null(dim(detection_limit))) {
    if (!identical(names(detection_limit), colnames(a))) stop("Detection limits must have matching part names and order.", call. = FALSE)
    detection_limit <- matrix(rep(detection_limit, each = nrow(a)), nrow(a), dimnames = dimnames(a))
  }
  if (!is.matrix(detection_limit) || !is.numeric(detection_limit) || is.complex(detection_limit) ||
      !identical(dim(detection_limit), dim(a)) || !identical(dimnames(detection_limit), dimnames(a)) ||
      any(!is.finite(detection_limit)) || any(detection_limit < 0) || any(detection_limit[a == 0] <= 0))
    stop("Supply finite detection limits in the observed unit, positive at every censored cell.", call. = FALSE)
  if (!is.numeric(known_total) || is.complex(known_total) || !length(known_total) %in% c(1L,nrow(a)) || any(!is.finite(known_total)) || any(known_total <= 0)) stop("known_total must be a positive scalar or one value per row.", call. = FALSE)
  if (inherits(x, c("agri_coda_data", "agri_coda_preprocess"))) stop("For censoring supply raw values in the detection-limit unit, not a closed/preprocessed object.", call. = FALSE)
  known_total <- rep_len(known_total, nrow(a))
  # The observed subtotal is permitted to fall short of the known total.
  if (any(rowSums(a) > known_total * (1 + 1e-8))) stop("Observed subtotal exceeds known_total.", call. = FALSE)
  p <- .replace_fractions(a, sweep(fraction * detection_limit, 1L, known_total, "/"))
  .preprocess_result(x, coda_close(p, total), "censored_multiplicative", list(detection_limit = detection_limit, known_total = known_total, fraction = fraction, scale = "observed ratios preserved; observed amounts may change"), a == 0, total)
}
coda_impute <- function(x, reference, total = .total_of(x)) {
  a <- .coda_matrix(x); .check_total(total)
  if (any(is.nan(a)) || any(is.infinite(a)) || any(a <= 0, na.rm = TRUE) || any(rowSums(!is.na(a)) == 0)) stop("Only NA with positive observed parts and at least one observed part per row are supported.", call. = FALSE)
  ref <- .same_parts(.check_parts(reference, positive = TRUE), colnames(a))
  if (nrow(ref) != 1L) stop("reference must be a single positive composition (e.g. training center).", call. = FALSE)
  lr <- log(ref[1,]); filled <- log(a)
  for (i in seq_len(nrow(a))) {
    miss <- is.na(a[i,]); obs <- !miss
    if (any(miss)) filled[i,miss] <- lr[miss] + mean(filled[i,obs] - lr[obs])
  }
  .preprocess_result(x, .log_close(filled, total), "reference_logratio", list(reference = coda_close(ref), uncertainty = "none; deterministic sensitivity baseline"), is.na(a), total)
}
coda_zero_sensitivity <- function(x, deltas, mechanism) {
  if (!is.numeric(deltas) || is.complex(deltas) || length(deltas) < 2L || any(!is.finite(deltas)) || anyDuplicated(deltas)) stop("Supply at least two distinct finite deltas.", call. = FALSE)
  fits <- lapply(deltas, function(d) coda_zero_replace(x, d, mechanism))
  z0 <- coda_clr(fits[[1L]])
  rows <- lapply(seq_along(fits), function(i) {
    shift <- sqrt(rowSums((coda_clr(fits[[i]]) - z0)^2))
    data.frame(delta = deltas[i], mean_shift = mean(shift), max_shift = max(shift), total_variation = if (nrow(z0)>1) coda_total_variation(fits[[i]]) else NA_real_)
  })
  list(baseline_delta = deltas[1], summary = do.call(rbind, rows), results = fits)
}
