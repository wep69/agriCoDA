\name{coda_procrustes}
\alias{coda_procrustes}
\title{Symmetric Procrustes geometry comparison}
\description{Symmetric Procrustes geometry comparison.}
\usage{
coda_procrustes(reference, candidate)
}
\arguments{
  \item{reference}{Finite coordinate matrix with at least three rows.}
  \item{candidate}{Matched coordinate matrix with identical row order and names.}
}
\value{List with Procrustes correlation, squared residual, rotation and normalized fitted configurations.}
\details{Centers configurations, normalizes Frobenius norms, zero-pads unequal dimensions and uses SVD. Descriptive; no permutation inference.}
\examples{
# coda_procrustes-01: Compare equivalent CLR and ILR configurations
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_procrustes(coda_clr(x),coda_ilr(x)))
})

# coda_procrustes-02: Assess uniform scale change
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_procrustes(coda_ilr(x),2*coda_ilr(x)))
})

# coda_procrustes-03: Compare ALR geometry with ILR
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_procrustes(coda_ilr(x),coda_alr(x,"C")))
})
}
