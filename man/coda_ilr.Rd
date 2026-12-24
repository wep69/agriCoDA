\name{coda_ilr}
\alias{coda_ilr}
\title{Isometric logratio coordinates}
\description{Isometric logratio coordinates.}
\usage{
coda_ilr(x, basis = NULL)
}
\arguments{
  \item{x}{Strictly positive numeric input.}
  \item{basis}{Optional named orthonormal contrast basis; defaults to coda_basis.}
}
\value{Coordinate matrix with basis attribute.}
\details{Projects CLR coordinates on an orthonormal basis of the zero-sum hyperplane.}
\examples{
# coda_ilr-01: Use the default orthonormal basis
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_ilr(x)))
})

# coda_ilr-02: Use a scientifically defined partition
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_ilr(x,coda_sbp(sbp))))
})

# coda_ilr-03: Verify preservation of Aitchison distances
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(max(abs(as.matrix(dist(coda_ilr(x4)))-as.matrix(coda_dist(x4)))))
})
}
