\name{coda_equivalence}
\alias{coda_equivalence}
\title{Scalar and joint ILR equivalence}
\description{Scalar and joint ILR equivalence with explicit assumptions and reproducibility metadata.}
\usage{
coda_equivalence(estimate, margin, se = NULL, df = Inf, alpha = 0.05, covariance = NULL)
}
\arguments{
\item{estimate}{Scalar effect or vector of ILR contrast estimates.}
\item{margin}{Positive pre-specified equivalence margin.}
\item{se}{Positive scalar standard error for TOST.}
\item{df}{Residual degrees of freedom or Inf for normal/known covariance approximation.}
\item{alpha}{Test significance in (0,0.5).}
\item{covariance}{Symmetric positive-definite covariance of joint contrast estimate, mutually exclusive with se.}
}
\details{Scalar TOST tests equivalence in (-margin, margin). Joint ILR procedure uses a conservative upper bound for norm over a confidence ellipsoid. For finite df the covariance is h times the independent Gaussian regression residual covariance; df must be residual degrees of freedom. Infinite df uses a known/asymptotic covariance. Failure to establish equivalence does not demonstrate difference.}
\value{List with equivalence decision, margin, interval or upper bound and method.}
\examples{
\donttest{
# coda_equivalence-01: Demonstrate scalar TOST with finite degrees of freedom
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_equivalence(.1,.3,se=.05,df=30))
})
}

\donttest{
# coda_equivalence-02: Show a nonsignificant result need not imply equivalence
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_equivalence(.1,.3,se=.2,df=30))
})
}

\donttest{
# coda_equivalence-03: Use a joint ILR covariance for a compositional contrast
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_equivalence(c(.08,.04),.5,covariance=diag(c(.001,.002)),df=50))
})
}
}
