\name{coda_mixed}
\alias{coda_mixed}
\alias{predict.agri_coda_mixed}
\title{Coordinate-wise Gaussian mixed models}
\description{Coordinate-wise Gaussian mixed models.}
\usage{
coda_mixed(y, data, rhs, random, correlation = NULL, basis = NULL, total = 1,
  method = c("REML", "ML"))
\method{predict}{agri_coda_mixed}(object, newdata, type = c("center", "ilr"), ...)
}
\arguments{
  \item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{data}{Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion.}
  \item{rhs}{Explicit one-sided formula using columns of data; no dot or offsets.}
  \item{random}{One-sided nlme random-effects formula with grouping.}
  \item{correlation}{Optional AR1 formula using time and grouping columns.}
  \item{basis}{Named orthonormal ILR basis, or NULL for default Helmert basis.}
  \item{total}{Positive closure total for returned compositions.}
  \item{method}{ML or REML for mixed models.}
  \item{object}{Fitted object of the class required by this function.}
  \item{newdata}{New positive compositions or metadata, depending on fitted class.}
  \item{type}{Design type or prediction scale, depending on method.}
  \item{...}{Arguments for the fitted predict method.}
}
\value{agri_coda_mixed with one nlme lme backend per ILR coordinate.}
\details{Separate fits do not model cross-coordinate residual or random-effect covariance. Estimates and tests may depend on basis. No joint MANOVA or global contrasts. Correlation is an optional AR1 formula; prediction uses fixed effects only. Inspect convergence and grouping.}
\examples{
\donttest{
# coda_mixed-01: Fit block random intercepts by ILR coordinate
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("nlme", quietly = TRUE)) print(coda_mixed(xb, d, ~trt,
    ~ 1 | block)) else message("Optional dependency unavailable: nlme")
})
}
\donttest{
# coda_mixed-02: Fit a dose response with random blocks using ML
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("nlme", quietly = TRUE)) print(coda_mixed(xb, d, ~dose, ~ 1 | block,
    method = "ML")) else message("Optional dependency unavailable: nlme")
})
}
\donttest{
# coda_mixed-03: Fit repeated observations with AR1 errors
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("nlme", quietly = TRUE)) print(coda_mixed(xr, dr, ~ trt * time, ~ 1 | unit,
    correlation = ~ time | unit)) else message("Optional dependency unavailable: nlme")
})
}
}
