\name{coda_model_compare}
\alias{coda_model_compare}
\title{Compare nested compositional linear models}
\description{Compare nested compositional linear models.}
\usage{
coda_model_compare(reduced, full, test = c("Pillai", "Wilks", "Hotelling-Lawley", "Roy"))
}
\arguments{
  \item{reduced}{Reduced fitted logistic-normal linear model.}
  \item{full}{Full fitted logistic-normal linear model.}
  \item{test}{Multivariate test statistic; Pillai by default.}
}
\value{List with nested F or multivariate test.}
\details{Only joint Gaussian ILR fixed models with identical data, response and basis. Reduced design must be strictly nested. No cross-family AIC or REML comparison.}
\examples{
# coda_model_compare-01: Test addition of treatment to blocks
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  r <- coda_logistic_regression(x, d, ~block)
  f <- coda_logistic_regression(x, d, ~ block + trt)
  print(coda_model_compare(r, f)$table)
})

# coda_model_compare-02: Test a continuous predictor versus intercept
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  r <- coda_logistic_regression(x, d, ~1)
  f <- coda_logistic_regression(x, d, ~dose)
  print(coda_model_compare(r, f, "Wilks")$table)
})

# coda_model_compare-03: Test factorial interaction against additive effects
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  r <- coda_logistic_regression(x, dfact, ~ a + b)
  f <- coda_logistic_regression(x, dfact, ~ a * b)
  print(coda_model_compare(r, f)$table)
})
}
