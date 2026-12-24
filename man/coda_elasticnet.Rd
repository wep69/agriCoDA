\name{coda_elasticnet}
\alias{coda_elasticnet}
\title{Constrained Gaussian elastic net}
\description{Constrained Gaussian elastic net.}
\usage{
coda_elasticnet(x,
  y,
  lambda=0.1,
  alpha=0.5,
  tol=1e-7,
  maxit=10000L)
}
\arguments{
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{lambda}{Strictly positive regularization parameter, on the mean-loss scale.}
  \item{alpha}{Elastic-net mixing parameter between zero (ridge) and one (LASSO).}
  \item{tol}{Positive proximal-gradient convergence tolerance.}
  \item{maxit}{Maximum optimization iterations.}
}
\value{A fitted penalized logcontrast object.}
\details{Wrapper for Gaussian constrained regression with configurable mixing parameter.}
\examples{
\donttest{
# coda_elasticnet-01: Combine L1 and L2 penalties
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_elasticnet(x4,y,lambda=.1,alpha=.5)$coefficients)
})
}

\donttest{
# coda_elasticnet-02: Use ridge limit without direct sparsity
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_elasticnet(x4,y,lambda=.1,alpha=0)$coefficients)
})
}

\donttest{
# coda_elasticnet-03: Check scale invariance of predictions
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_elasticnet(x,y,lambda=.1,alpha=.8); print(max(abs(predict(f,x)-predict(f,2*x))))
})
}
}
