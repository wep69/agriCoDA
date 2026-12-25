\name{coda_emmeans}
\alias{coda_emmeans}
\title{Adjusted compositional centers on an explicit reference grid}
\description{Adjusted compositional centers on an explicit reference grid.}
\usage{
coda_emmeans(object, grid, group = NULL, weights = NULL, level = 0.95)
}
\arguments{
  \item{object}{Fitted object of the class required by this function.}
  \item{grid}{Explicit metadata reference grid with valid factor levels.}
  \item{group}{Group labels for averaging grid rows, or NULL for a single center.}
  \item{weights}{Nonnegative weights per reference row, normalized within group.}
  \item{level}{Pointwise confidence level between zero and one.}
}
\value{agri_coda_emmeans with centers, ILR means, contrast design rows and covariance/pointwise ILR intervals.}
\details{Only for joint independent Gaussian ILR model. Grid and scientific weights must be supplied; equal weights within group by default. Inverse averaged linear predictor is not arithmetic mean. Intervals are coordinate-wise, not simultaneous simplex regions.}
\examples{
# coda_emmeans-01: Estimate centers for each treatment
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_logistic_regression(x, d, ~trt)
  print(coda_emmeans(f, d, d$trt)$centers)
})

# coda_emmeans-02: Average over blocks explicitly
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_logistic_regression(x, d, ~ block + trt)
  print(coda_emmeans(f, d, d$trt)$centers)
})

# coda_emmeans-03: Weight a dose reference grid
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_logistic_regression(x, d, ~dose)
  g <- data.frame(dose = c(.2, .8))
  print(coda_emmeans(f, g, weights = c(3, 1))$centers)
})
}
