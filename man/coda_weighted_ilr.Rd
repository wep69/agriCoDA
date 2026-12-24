\name{coda_weighted_ilr}
\alias{coda_weighted_ilr}
\title{Weighted isometric logratio coordinates}
\description{Weighted isometric logratio coordinates.}
\usage{
coda_weighted_ilr(x, weights)
}
\arguments{
  \item{x}{Positive compositions.}
  \item{weights}{Positive named part weights in part order.}
}
\value{Coordinates with normalized weights and weighted_basis attributes.}
\details{Orthonormal coordinates for the weighted metric with weights summing to D; distinct from observation weights.}
\examples{
# coda_weighted_ilr-01: Use a declared unequal weighting
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_weighted_ilr(x,w)))
})

# coda_weighted_ilr-02: Compare equal-weight distances to ordinary Aitchison distances
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(max(abs(as.matrix(dist(coda_weighted_ilr(x,c(A=1,B=1,C=1))))-as.matrix(coda_dist(x)))))
})

# coda_weighted_ilr-03: Represent four parts in three weighted coordinates
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(dim(coda_weighted_ilr(x4,c(A=1,B=2,C=3,D=4))))
})
}
