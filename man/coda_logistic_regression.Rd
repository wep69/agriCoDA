\name{coda_logistic_regression}
\alias{coda_logistic_regression}
\alias{predict.agri_coda_response}
\title{Joint logistic-normal linear regression}
\description{Joint logistic-normal linear regression.}
\usage{
coda_logistic_regression(y, data, rhs = ~1, basis = NULL, total = 1)
\method{predict}{agri_coda_response}(object, newdata, type = NULL, ...)
}
\arguments{
  \item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{data}{Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion.}
  \item{rhs}{Explicit one-sided formula using columns of data; no dot or offsets.}
  \item{basis}{Named orthonormal ILR basis, or NULL for default Helmert basis.}
  \item{total}{Positive closure total for returned compositions.}
  \item{object}{Fitted object of the class required by this function.}
  \item{newdata}{New positive compositions or metadata, depending on fitted class.}
  \item{type}{Design type or prediction scale, depending on method.}
  \item{...}{Arguments for the fitted predict method.}
}
\value{agri_coda_response with lm/mlm backend, ILR coefficients, residual covariance and frozen transform.}
\details{Assumes independent Gaussian ILR errors with common covariance. Requires full rank and nonsingular residual covariance. Inverse mean in ILR gives the compositional center, not the arithmetic mean. Two parts reduce to ordinary linear regression.}
\examples{
# coda_logistic_regression-01: Model compositional response by treatment
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_logistic_regression(x,d,~trt)$coefficients)
})

# coda_logistic_regression-02: Estimate a continuous dose association
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_logistic_regression(x,d,~dose)$coefficients)
})

# coda_logistic_regression-03: Adjust treatment for blocks and report percentages
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_logistic_regression(x,d,~block+trt,total=100); print(head(predict(f,d)))
})
}
