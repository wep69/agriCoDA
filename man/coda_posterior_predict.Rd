\name{coda_posterior_predict}
\alias{coda_posterior_predict}
\title{Joint posterior predictions}
\description{Joint posterior predictions with explicit assumptions and reproducibility metadata.}
\usage{
coda_posterior_predict(object, newdata = NULL, type = c("center", "predictive",
  "ilr_center"),
  new_group = NULL, seed = NULL)
}
\arguments{
\item{object}{Compatible fitted model or bootstrap result, as described below.}
\item{newdata}{Prediction metadata; NULL uses training design matrix.}
\item{type}{Population compositional center, predictive composition, or ILR center.}
\item{new_group}{Labels for new groups, required for mixed predictive draws; matching labels share a simulated random intercept.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
}
\details{Returns draw x row x part array (or ILR coordinates for ilr_center). Center sets random intercept and residual to zero. Predictive includes residual noise and, for mixed models, new random intercepts shared by matching new_group labels. Existing group effects are not retained. Paired treatment contrasts should use the same posterior draws.}
\value{Numeric array with draws on first dimension; predictions share draw order.}
\examples{
\donttest{
# coda_posterior_predict-01: Return conditional centers on the simplex
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_bayes_regression(x, d, ~trt, draws = 40, chains = 2, seed = 12)
  print(dim(coda_posterior_predict(f, d[1:3, ], type = "center")))
})
}
\donttest{
# coda_posterior_predict-02: Include future residual variability
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_bayes(x, draws = 40, chains = 2, seed = 12)
  print(coda_uncertainty(coda_posterior_predict(f, type = "predictive", seed = 12)))
})
}
\donttest{
# coda_posterior_predict-03: Keep ILR centers for a linear contrast
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_bayes_regression(x, d, ~dose, draws = 40, chains = 2, seed = 12)
  print(dim(coda_posterior_predict(f, data.frame(dose = c(.2, .8)), type = "ilr_center")))
})
}
}
