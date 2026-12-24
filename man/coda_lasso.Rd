\name{coda_lasso}
\alias{coda_lasso}
\title{Constrained Gaussian LASSO}
\description{Constrained Gaussian LASSO.}
\usage{
coda_lasso(x,
  y,
  lambda=0.1,
  tol=1e-7,
  maxit=10000L)
}
\arguments{
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{lambda}{Strictly positive regularization parameter, on the mean-loss scale.}
  \item{tol}{Positive proximal-gradient convergence tolerance.}
  \item{maxit}{Maximum optimization iterations.}
}
\value{A fitted penalized logcontrast object.}
\details{Wrapper with alpha=1. Penalizes original part coefficients, not ILR coordinates.}
\examples{
\donttest{
# coda_lasso-01: Fit sparse logcontrast to yield
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_lasso(x4,y,lambda=.1)$coefficients)
})
}

\donttest{
# coda_lasso-02: Compare stronger regularization for a sparse signature
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_lasso(x4,y,lambda=.5)$coefficients)
})
}

\donttest{
# coda_lasso-03: Predict held-out responses using fixed coefficients
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_lasso(x[1:40,],y[1:40],lambda=.1); print(predict(f,x[41:60,]))
})
}
}
