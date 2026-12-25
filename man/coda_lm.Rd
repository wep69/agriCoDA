\name{coda_lm}
\alias{coda_lm}
\alias{predict.agri_coda_reg}
\title{Linear log-contrast regression}
\description{Linear log-contrast regression.}
\usage{
coda_lm(x, y, data = NULL, rhs = ~1, basis = NULL)
\method{predict}{agri_coda_reg}(object, newdata, data = NULL, type = c("response",
  "link"), ...)
}
\arguments{
  \item{x}{Positive named composition rows, except where the fitted function explicitly allows zeros.}
  \item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{data}{Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion.}
  \item{rhs}{Explicit one-sided formula using columns of data; no dot or offsets.}
  \item{basis}{Named orthonormal ILR basis, or NULL for default Helmert basis.}
  \item{object}{Fitted object of the class required by this function.}
  \item{newdata}{New positive compositions or metadata, depending on fitted class.}
  \item{type}{Design type or prediction scale, depending on method.}
  \item{...}{Arguments for the fitted predict method.}
}
\value{Fitted S3 agri_coda_reg with an lm backend, frozen ILR transform, zero-sum part coefficients and covariance.}
\details{Fits independent Gaussian errors with a complete unscaled ILR block and additive ordinary covariates. No imputation or variable selection.}
\examples{
# coda_lm-01: Predict yield from relative soil profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_lm(x,y)$part_coefficients)
})

# coda_lm-02: Adjust for a measured dose
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_lm(x,y,d,~dose)$part_coefficients)
})

# coda_lm-03: Check basis-invariant coefficients
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_lm(x,y,basis=coda_sbp(sbp))$part_coefficients)
})
}
