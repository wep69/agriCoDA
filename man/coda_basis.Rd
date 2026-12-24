\name{coda_basis}
\alias{coda_basis}
\title{Construct an orthonormal Helmert basis}
\description{Construct an orthonormal Helmert basis.}
\usage{
coda_basis(parts)
}
\arguments{
  \item{parts}{Character vector of at least two unique part names.}
}
\value{Named D by (D-1) matrix.}
\details{Column k contrasts the first k parts positively against part k+1. Other orthonormal bases can be supplied to ILR.}
\examples{
# coda_basis-01: Construct a two-part orthonormal basis
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_basis(c("leaf","root")))
})

# coda_basis-02: Construct a three-part basis for soil
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_basis(colnames(x)))
})

# coda_basis-03: Verify orthonormality in four dimensions
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  v <- coda_basis(colnames(x4)); print(crossprod(v)); print(colSums(v))
})
}
