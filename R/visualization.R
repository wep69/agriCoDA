coda_ternary <- function(x, col = "#246B52", pch = 19, main = "Ternary composition", ...) {
  a <- coda_close(x)
  if (ncol(a) != 3L) stop("Ternary visualization requires exactly three parts.", call. = FALSE)
  h <- sqrt(3)/2
  xy <- cbind(x = a[, 2L] + a[, 3L]/2, y = h*a[, 3L])
  graphics::plot(NA_real_, NA_real_, xlim = c(-.12, 1.12), ylim = c(-.1, h+.1),
                 asp = 1, axes = FALSE, xlab = "", ylab = "", main = main)
  graphics::polygon(c(0, 1, .5), c(0, 0, h), border = "grey35")
  for (t in c(.2, .4, .6, .8)) {
    graphics::segments(t, 0, t/2, h*t, col = "grey85")
    graphics::segments(t, 0, (1+t)/2, h*(1-t), col = "grey85")
    graphics::segments(t/2, h*t, 1-t/2, h*t, col = "grey85")
  }
  graphics::text(c(0, 1, .5), c(-.045, -.045, h+.04), labels = colnames(a))
  graphics::points(xy[,1L], xy[,2L], col = col, pch = pch, ...)
  invisible(xy)
}
coda_eda <- function(x, total = 1) {
  a <- .check_parts(x, positive = TRUE)
  if (nrow(a) < 2L) stop("Exploratory variation requires at least two observations.", call. = FALSE)
  structure(list(audit = coda_audit(x), center = coda_center(a, total),
                 variation = coda_variation(a), total_variation = coda_total_variation(a),
                 coordinates = coda_ilr(a), distance = coda_dist(a)), class = "agri_coda_eda")
}
