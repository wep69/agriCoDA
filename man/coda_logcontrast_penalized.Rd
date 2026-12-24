\name{coda_logcontrast_penalized}
\alias{coda_logcontrast_penalized}
\alias{predict.agri_coda_penalized}
\title{Constrained Gaussian elastic-net logcontrast}
\description{Constrained Gaussian elastic-net logcontrast.}
\usage{
coda_logcontrast_penalized(x,
  y,
  lambda=0.1,
  alpha=1,
  tol=1e-7,
  maxit=10000L)
\method{predict}{agri_coda_penalized}(object, newdata, ...)
}
\arguments{
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{lambda}{Strictly positive regularization parameter, on the mean-loss scale.}
  \item{alpha}{Elastic-net mixing parameter between zero (ridge) and one (LASSO).}
  \item{tol}{Positive proximal-gradient convergence tolerance.}
  \item{maxit}{Maximum optimization iterations.}
  \item{object}{Fitted agriCoDA model or omics object appropriate to the function.}
  \item{newdata}{New raw observations with the original part names and order.}
  \item{...}{Arguments passed to coda_ml for wrappers; predict methods use no additional arguments.}
}
\value{A fitted penalized object with coefficients, intercept, objective and convergence residual.}
\details{Minimizes mean squared residual loss divided by two plus elastic-net penalty on original part coefficients subject to sum zero. Accelerated proximal gradient with bisection. No scaling by coordinate. Fails if convergence criterion is not met.}
\examples{
\donttest{
# coda_logcontrast_penalized-01: Inspect zero-sum LASSO estimates
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_logcontrast_penalized(x4,y,lambda=.1,alpha=1); print(sum(f$coefficients))
})
}

\donttest{
# coda_logcontrast_penalized-02: Inspect optimization residual under Elastic Net
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_logcontrast_penalized(x4,y,lambda=.2,alpha=.5); print(f$proximal_residual)
})
}

\donttest{
# coda_logcontrast_penalized-03: Compare ridge coefficients on four parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_logcontrast_penalized(x4,y,lambda=.2,alpha=0)$coefficients)
})
}
}
