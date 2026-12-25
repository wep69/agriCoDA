\name{coda_random_forest}
\alias{coda_random_forest}
\title{Optional compositional random forest}
\description{Optional compositional random forest.}
\usage{
coda_random_forest(x,
  y,
  ...)
}
\arguments{
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{...}{Arguments passed to coda_ml for wrappers; predict methods use no additional arguments.}
}
\value{An agri_coda_ml model.}
\details{Wrapper using ranger, with single-thread training and probability forests for binary outcomes.}
\examples{
\donttest{
# coda_random_forest-01: Fit continuous forest with fixed training observations
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("ranger", quietly = TRUE)) {
    f <- coda_random_forest(x[1:40, ], y[1:40], params = list(num.trees = 100))
    print(predict(f, x[41:60, ]))
  } else {
    message("Optional dependency unavailable: ranger")
  }
})
}
\donttest{
# coda_random_forest-02: Fit binary probabilities
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("ranger", quietly = TRUE)) {
    f <- coda_random_forest(x, binary, family = "binomial", params = list(num.trees = 100))
    print(head(predict(f, x)))
  } else {
    message("Optional dependency unavailable: ranger")
  }
})
}
\donttest{
# coda_random_forest-03: Use declared zero-compatible alpha geometry
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("ranger", quietly = TRUE)) {
    f <- coda_random_forest(xz, y, transform = "alpha", params = list(num.trees = 100))
    print(head(predict(f, xz)))
  } else {
    message("Optional dependency unavailable: ranger")
  }
})
}
}
