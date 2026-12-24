\name{coda_inverse}
\alias{coda_inverse}
\title{Invert a fitted transformation}
\description{Invert a fitted transformation.}
\usage{
coda_inverse(object, z = object$coordinates, total = object$total)
}
\arguments{
  \item{object}{Fitted agri_coda_transform object.}
  \item{z}{Coordinates with exactly matching names and order.}
  \item{total}{Positive closure constant, default from specification.}
}
\value{Closed composition matrix.}
\details{Supports CLR, ALR, ILR, weighted CLR and ILR, alpha and ChiPower. Rejects coordinates outside supported inverse domains. PLR inversion is intentionally unavailable.}
\examples{
# coda_inverse-01: Reconstruct ILR coordinates as percentages
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_inverse(coda_transform(x),total=100)))
})

# coda_inverse-02: Recover a positive alpha profile with observed zeros
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_inverse(coda_transform(xz,"alpha",power=.5))))
})

# coda_inverse-03: Recover a weighted geometry profile
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_inverse(coda_transform(x,"weighted_ilr",weights=w))))
})
}
