\name{coda_clr}
\alias{coda_clr}
\title{Centered logratio coordinates}
\description{Centered logratio coordinates.}
\usage{
coda_clr(x)
}
\arguments{
  \item{x}{Strictly positive finite numeric input or compositional object.}
}
\value{Matrix of CLR coordinates.}
\details{Subtracts each row mean of log parts. The coordinate sum is zero; the covariance is singular.}
\examples{
# coda_clr-01: Interpret relative deviations from a geometric mean
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_clr(c(A=50,B=30,C=20)))
})

# coda_clr-02: Check a two-part logratio representation
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_clr(two))
})

# coda_clr-03: Verify zero sum on a four-part profile
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(range(rowSums(coda_clr(x4))))
})
}
