\name{coda_size_shape}
\alias{coda_size_shape}
\title{Geometric mean size and logratio shape}
\description{Geometric mean size and logratio shape.}
\usage{
coda_size_shape(x, basis = NULL, total = 1)
}
\arguments{
  \item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{basis}{Named orthonormal ILR basis or NULL for default Helmert.}
  \item{total}{Positive closure total.}
}
\value{Size, log size, shape, ILR and basis.}
\details{Positive commensurable linear measurements. Geometric mean size and relative shape separated; not landmark-based shape analysis.}
\examples{
# coda_size_shape-01: Separate geometric size from relative morphology
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_size_shape(x)$size))
})

# coda_size_shape-02: Analyze real Iris linear measurements
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  a<-as.matrix(datasets::iris[,1:4]); print(head(coda_size_shape(a)$size))
})

# coda_size_shape-03: Check size changes while shape remains invariant
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  a<-coda_size_shape(x); b<-coda_size_shape(2*x); print(b$size/a$size)
})
}
