\name{coda_svm}
\alias{coda_svm}
\title{Optional compositional support vector machine}
\description{Optional compositional support vector machine.}
\usage{
coda_svm(x,
  y,
  ...)
}
\arguments{
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{...}{Arguments passed to coda_ml for wrappers; predict methods use no additional arguments.}
}
\value{An agri_coda_ml model.}
\details{Wrapper using e1071; scale=FALSE. Binary probabilities are backend estimates, not externally calibrated.}
\examples{
\donttest{
# coda_svm-01: Fit continuous nonlinear prediction
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("e1071", quietly = TRUE)) {
    f <- coda_svm(x, y)
    print(head(predict(f, x)))
  } else {
    message("Optional dependency unavailable: e1071")
  }
})
}
\donttest{
# coda_svm-02: Fit binary probability prediction
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("e1071", quietly = TRUE)) {
    f <- coda_svm(x, binary, family = "binomial")
    print(head(predict(f, x)))
  } else {
    message("Optional dependency unavailable: e1071")
  }
})
}
\donttest{
# coda_svm-03: Compare a linear kernel in CLR coordinates
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("e1071", quietly = TRUE)) {
    f <- coda_svm(x4, y, transform = "clr", params = list(kernel = "linear"))
    print(head(predict(f, x4)))
  } else {
    message("Optional dependency unavailable: e1071")
  }
})
}
}
