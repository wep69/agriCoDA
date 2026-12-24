\name{coda_alr}
\alias{coda_alr}
\title{Additive logratio coordinates}
\description{Additive logratio coordinates.}
\usage{
coda_alr(x, denominator)
}
\arguments{
  \item{x}{Strictly positive numeric input.}
  \item{denominator}{Name of reference part.}
}
\value{Numeric matrix with denominator and part-order attributes.}
\details{Log ratios of each nonreference part to the denominator. Not generally isometric.}
\examples{
# coda_alr-01: Use C as an explicit reference
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_alr(x,"C")))
})

# coda_alr-02: Choose A to demonstrate reference dependence
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_alr(x,"A")))
})

# coda_alr-03: Encode a two-part composition
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_alr(two,"B"))
})
}
