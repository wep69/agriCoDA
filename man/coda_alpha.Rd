\name{coda_alpha}
\alias{coda_alpha}
\title{Alpha power transformation}
\description{Alpha power transformation.}
\usage{
coda_alpha(x, alpha = 1, basis = NULL)
}
\arguments{
  \item{x}{Nonnegative compositions for positive alpha; strictly positive otherwise.}
  \item{alpha}{Finite real power; zero is the ILR limit.}
  \item{basis}{Optional named orthonormal CLR basis.}
}
\value{Coordinate matrix with basis attribute.}
\details{Uses (D times closed powered composition minus one) divided by alpha, projected onto basis. Not generally Aitchison-isometric.}
\examples{
# coda_alpha-01: Apply a positive power to boundary data
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_alpha(xz,.5)))
})

# coda_alpha-02: Recover the ILR limit at alpha zero
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(max(abs(coda_alpha(x,0)-coda_ilr(x))))
})

# coda_alpha-03: Use a negative power on strictly positive input
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_alpha(x,-.5)))
})
}
