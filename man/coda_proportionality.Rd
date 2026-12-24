\name{coda_proportionality}
\alias{coda_proportionality}
\title{Logratio variation or symmetric proportionality}
\description{Logratio variation or symmetric proportionality.}
\usage{
coda_proportionality(x, method = c("rho", "variation"))
}
\arguments{
  \item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{method}{CLR-based symmetric rho or variance of pairwise logratios.}
}
\value{Symmetric matrix named by parts; undefined rho entries are NA.}
\details{Rho is twice CLR covariance divided by sum of CLR variances. It is reference-dependent; variation of logratios is subcompositionally coherent. Neither implies biological interaction or causation.}
\examples{
# coda_proportionality-01: Inspect CLR rho
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_proportionality(x,"rho"))
})

# coda_proportionality-02: Inspect logratio variance instead
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_proportionality(x,"variation"))
})

# coda_proportionality-03: Check a pair with exact constant ratio
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  a<-cbind(A=x[,1],B=2*x[,1],C=x[,3]); print(coda_proportionality(a,"variation"))
})
}
