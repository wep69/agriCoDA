\name{coda_mixture_regression}
\alias{coda_mixture_regression}
\alias{predict.agri_coda_mixture_reg}
\title{Scheffe linear and quadratic mixture regression}
\description{Scheffe linear and quadratic mixture regression.}
\usage{
coda_mixture_regression(x, y, degree = 2)
\method{predict}{agri_coda_mixture_reg}(object, newdata, ...)
}
\arguments{
  \item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{y}{Finite continuous response vector aligned to the rows.}
  \item{degree}{Positive lattice degree; regression supports degree one or two.}
  \item{object}{Fitted object of the corresponding class.}
  \item{newdata}{New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate.}
  \item{...}{Additional graphics or prediction arguments.}
}
\value{Fitted regression with coefficients, residuals and predict method.}
\details{No intercept; linear parts and optional pairwise products. Requires proportions summing to one and full rank. Saturated designs have no residual variance estimate.}
\examples{
# coda_mixture_regression-01: Fit a linear Scheffe response
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_mixture_regression(mix,drop(mix\%*\%c(2,3,4)),degree=1)$coefficients)
})

# coda_mixture_regression-02: Estimate pairwise mixing interaction
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_mixture_regression(mix,mix_y,degree=2)$coefficients)
})

# coda_mixture_regression-03: Predict candidate formulations on a finer lattice
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_mixture_regression(mix,mix_y,degree=2);
    print(head(predict(f,coda_mixture_design(colnames(mix),degree=10))))
})
}
