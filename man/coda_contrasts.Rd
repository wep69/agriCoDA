\name{coda_contrasts}
\alias{coda_contrasts}
\title{Joint compositional contrasts}
\description{Joint compositional contrasts.}
\usage{
coda_contrasts(object, contrasts = NULL, adjust = "holm", level = 0.95)
}
\arguments{
  \item{object}{Fitted object of the class required by this function.}
  \item{contrasts}{Numeric contrast matrix with named columns matching groups and zero-sum rows, or NULL for all pairs.}
  \item{adjust}{Method passed to p.adjust for global contrast tests.}
  \item{level}{Pointwise confidence level between zero and one.}
}
\value{List with global F tests, adjusted p-values, Aitchison distances, CLR differences, perturbation compositions and pointwise ILR intervals.}
\details{Uses rank-one multivariate general linear hypotheses (Hotelling-type F). Independent Gaussian errors and full covariance assumed. Pairwise contrasts default; custom named zero-sum rows accepted. Multiplicity adjustment applies to global p-values, not intervals.}
\examples{
# coda_contrasts-01: Compare all treatment pairs with Holm adjustment
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  m <- coda_emmeans(coda_logistic_regression(x, d, ~trt), d, d$trt)
  print(coda_contrasts(m)$table)
})

# coda_contrasts-02: Test a planned treatment versus average of others
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  m <- coda_emmeans(coda_logistic_regression(x, d, ~ block + trt), d, d$trt)
  L <- matrix(c(1, -.5, -.5), 1, dimnames = list("planned", rownames(m$L)))
  print(coda_contrasts(m, L)$table)
})

# coda_contrasts-03: Compare raw and multiplicity-adjusted contrasts
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  m <- coda_emmeans(coda_logistic_regression(x, d, ~trt), d, d$trt)
  print(coda_contrasts(m, adjust = "BH")$table)
})
}
