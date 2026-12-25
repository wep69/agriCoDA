\name{coda_dirichlet_regression}
\alias{coda_dirichlet_regression}
\title{Dirichlet regression}
\description{Dirichlet regression.}
\usage{
coda_dirichlet_regression(y, data, rhs = ~1, total = 1)
}
\arguments{
  \item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{data}{Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion.}
  \item{rhs}{Explicit one-sided formula using columns of data; no dot or offsets.}
  \item{total}{Positive closure total for returned compositions.}
}
\value{agri_coda_response with DirichletReg backend.}
\details{Strictly positive response, closed to one. Alternative mean/precision parametrization with constant precision. No automatic zero replacement, random effects, or dispersion formula. Inspect backend fit.}
\examples{
\donttest{
# coda_dirichlet_regression-01: Estimate a treatment-specific mean composition
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("DirichletReg", quietly = TRUE)) {
    f <- coda_dirichlet_regression(x, d, ~trt)
    print(head(predict(f, d)))
  } else {
    message("Optional dependency unavailable: DirichletReg")
  }
})
}
\donttest{
# coda_dirichlet_regression-02: Fit a continuous dose effect
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("DirichletReg", quietly = TRUE)) {
    f <- coda_dirichlet_regression(x, d, ~dose, total = 100)
    print(head(predict(f, d)))
  } else {
    message("Optional dependency unavailable: DirichletReg")
  }
})
}
\donttest{
# coda_dirichlet_regression-03: Fit an intercept-only reference distribution
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("DirichletReg", quietly = TRUE)) {
    f <- coda_dirichlet_regression(x, d, ~1)
    print(head(predict(f, d)))
  } else {
    message("Optional dependency unavailable: DirichletReg")
  }
})
}
}
