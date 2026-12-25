\name{coda_xgboost}
\alias{coda_xgboost}
\title{Optional compositional gradient boosting}
\description{Optional compositional gradient boosting.}
\usage{
coda_xgboost(x,
  y,
  ...)
}
\arguments{
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{...}{Arguments passed to coda_ml for wrappers; predict methods use no additional arguments.}
}
\value{An agri_coda_ml model.}
\details{Wrapper using xgboost with explicit objective, single-thread training, fixed nrounds and no validation-set early stopping.}
\examples{
\donttest{
# coda_xgboost-01: Fit continuous boosting with fixed iterations
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("xgboost", quietly = TRUE)) {
    f <- coda_xgboost(x, y, params = list(nrounds = 20, max_depth = 2))
    print(head(predict(f, x)))
  } else {
    message("Optional dependency unavailable: xgboost")
  }
})
}
\donttest{
# coda_xgboost-02: Fit binary probabilities with logistic loss
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("xgboost", quietly = TRUE)) {
    f <- coda_xgboost(x, binary, family = "binomial", params = list(nrounds = 20))
    print(head(predict(f, x)))
  } else {
    message("Optional dependency unavailable: xgboost")
  }
})
}
\donttest{
# coda_xgboost-03: Predict boundary samples after learning power coordinates
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("xgboost", quietly = TRUE)) {
    f <- coda_xgboost(xz, y, transform = "alpha", params = list(nrounds = 20))
    print(head(predict(f, xz)))
  } else {
    message("Optional dependency unavailable: xgboost")
  }
})
}
}
