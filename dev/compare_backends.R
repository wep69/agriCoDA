# Optional cross-package benchmark. Run after installing agriCoDA and compositions.
library(agriCoDA)
if (!requireNamespace("compositions", quietly = TRUE)) stop("Install compositions first.")
set.seed(20261128)
x <- matrix(exp(rnorm(100*6)), 100, 6, dimnames = list(NULL, paste0("p", 1:6)))
ref <- compositions::acomp(x)
a <- coda_clr(x); b <- as.matrix(compositions::clr(ref))
stopifnot(isTRUE(all.equal(a, b, tolerance = 1e-9, check.attributes = FALSE)))
# Compare distances, not individual coordinates: ILR basis signs/order may differ.
a <- as.matrix(stats::dist(coda_ilr(x)))
b <- as.matrix(stats::dist(as.matrix(compositions::ilr(ref))))
stopifnot(isTRUE(all.equal(a, b, tolerance = 1e-9, check.attributes = FALSE)))
cat("Cross-package comparison passed.\n")
if (requireNamespace("easyCODA",quietly=TRUE)) {
  a<-coda_chipower(x,.5)$coordinates
  b<-as.matrix(easyCODA::chiPower(x,power=.5))
  stopifnot(isTRUE(all.equal(a,b,tolerance=1e-8,check.attributes=FALSE)))
  cat("ChiPower comparison passed.\n")
} else message("easyCODA comparison skipped: optional dependency absent.")
