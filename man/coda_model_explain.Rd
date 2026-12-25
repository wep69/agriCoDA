\name{coda_model_explain}
\alias{coda_model_explain}
\title{Relative multiplicative prediction scenarios}
\description{Relative multiplicative prediction scenarios.}
\usage{
coda_model_explain(object,
  x,
  part,
  factors=c(.5,1,2))
}
\arguments{
  \item{object}{Fitted agriCoDA model or omics object appropriate to the function.}
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{part}{Name of one retained part.}
  \item{factors}{Positive multiplicative perturbation factors.}
}
\value{A table of predictions and changes for each observation and factor.}
\details{Positive raw compositions only. Multiplies the chosen part and recloses; all other ratios among remaining parts stay unchanged. Not causal or a recommendation.}
\examples{
\donttest{
# coda_model_explain-01: Perturb a predictor relative to remaining parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_ml(x, y)
  print(coda_model_explain(f, x[1:3, ], "A"))
})
}
\donttest{
# coda_model_explain-02: Inspect changes in binary probabilities
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_ml(x, binary, family = "binomial")
  print(coda_model_explain(f, x[1:3, ], "B", factors = c(.5, 1, 1.5)))
})
}
\donttest{
# coda_model_explain-03: Explain sparse-model changes in a four-part profile
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_ml(x4, y, method = "logcontrast")
  print(coda_model_explain(f, x4[1:3, ], "D"))
})
}
}
