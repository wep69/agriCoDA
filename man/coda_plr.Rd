\name{coda_plr}
\alias{coda_plr}
\title{Pairwise logratios}
\description{Pairwise logratios.}
\usage{
coda_plr(x)
}
\arguments{
  \item{x}{Strictly positive numeric input.}
}
\value{Matrix with D(D-1)/2 columns and a pairs attribute.}
\details{Computes all logratios for unordered part pairs with fixed orientation. Quadratic growth; redundant coordinates; no inversion in this release.}
\examples{
# coda_plr-01: Inspect pairwise ratios among three parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_plr(x)))
})

# coda_plr-02: Use one independent ratio in a two-part example
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_plr(two))
})

# coda_plr-03: Show redundancy as dimension increases
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(dim(coda_plr(x4)))
})
}
