\name{coda_multiblock}
\alias{coda_multiblock}
\title{Aligned compositional multiblock preprocessing}
\description{Aligned compositional multiblock preprocessing.}
\usage{
coda_multiblock(blocks, weighting = c("equal_inertia", "equal", "first_singular"),
  weights = NULL)
}
\arguments{
  \item{blocks}{Named list of at least two aligned positive compositional matrices.}
  \item{weighting}{Rule for scaling centered blocks.}
  \item{weights}{Optional positive named block multipliers, in block order.}
}
\value{Fitted block recipe and weighted coordinates.}
\details{Each block independently transformed to ILR and centered. Weights optionally equalize inertia or first singular value; numeric weights fixed by user. Assumes row correspondence when row names absent.}
\examples{
# coda_multiblock-01: Equalize total inertia between two simplexes
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_multiblock(blocks,weighting="equal_inertia")$weights)
})

# coda_multiblock-02: Use unscaled blocks
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_multiblock(blocks,weighting="equal")$weights)
})

# coda_multiblock-03: Use declared external weights
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_multiblock(blocks,weights=c(soil=1,plant=2))$weights)
})
}
