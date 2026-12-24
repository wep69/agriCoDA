\name{coda_mixture_design}
\alias{coda_mixture_design}
\title{Simplex-lattice mixture candidate design}
\description{Simplex-lattice mixture candidate design.}
\usage{
coda_mixture_design(parts, degree = 2, lower = NULL, upper = NULL, max_points = 100000)
}
\arguments{
  \item{parts}{Unique names for 2 to 50 mixture components.}
  \item{degree}{Positive lattice degree; regression supports degree one or two.}
  \item{lower}{Optional lower proportion bounds, in part order.}
  \item{upper}{Optional upper proportion bounds, in part order.}
  \item{max_points}{Maximum number of unfiltered lattice points (at most one million).}
}
\value{Matrix of feasible candidate proportions.}
\details{Enumerates integer compositions of degree divided by degree and applies component bounds. Boundary zeros are allowed. Grid is not a randomized design or optimal design.}
\examples{
# coda_mixture_design-01: Construct a three-part quadratic lattice
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_mixture_design(c("A","B","C"),degree=2))
})

# coda_mixture_design-02: Construct a finer two-part gradient
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_mixture_design(c("A","B"),degree=5))
})

# coda_mixture_design-03: Apply a maximum proportion constraint
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_mixture_design(c("A","B","C"),degree=4,upper=c(.75,1,1)))
})
}
