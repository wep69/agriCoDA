\name{coda_residuals}
\alias{coda_residuals}
\title{Extract model residuals}
\description{Extract model residuals.}
\usage{
coda_residuals(object)
}
\arguments{
  \item{object}{Fitted object of the class required by this function.}
}
\value{Numeric vector or matrix of model residuals.}
\details{Raw ILR residuals for joint Gaussian model, normalized coordinate residuals for nlme, backend default for scalar lm/glm. Dirichlet/count residuals not standardized here.}
\examples{
# coda_residuals-01: Inspect scalar regression residuals
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(head(coda_residuals(coda_lm(x, y))))
})

# coda_residuals-02: Inspect joint ILR residuals
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(head(coda_residuals(coda_logistic_regression(x, d, ~trt))))
})

\donttest{
# coda_residuals-03: Inspect normalized mixed-model residuals
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("nlme", quietly = TRUE)) print(head(coda_residuals(coda_mixed(xb, d, ~trt,
    ~ 1 | block)))) else message("Optional dependency unavailable: nlme")
})
}
}
