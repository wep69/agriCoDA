\name{coda_power}
\alias{coda_power}
\title{Aitchison powering}
\description{Aitchison powering.}
\usage{
coda_power(x, alpha, total = 1)
}
\arguments{
  \item{x}{Strictly positive numeric input.}
  \item{alpha}{Finite real scalar exponent.}
  \item{total}{Positive closure constant.}
}
\value{Closed matrix of component powers.}
\details{Computed using scaled CLR coordinates, with stabilized inversion.}
\examples{
# coda_power-01: Shrink relative contrasts toward the center of the simplex
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_power(x,.5)))
})

# coda_power-02: Reverse relative contrasts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_power(x,-1)))
})

# coda_power-03: Check the zero-power identity composition
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_power(two,0))
})
}
