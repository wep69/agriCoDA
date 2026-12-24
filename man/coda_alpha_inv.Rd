\name{coda_alpha_inv}
\alias{coda_alpha_inv}
\title{Inverse alpha transformation}
\description{Inverse alpha transformation.}
\usage{
coda_alpha_inv(z, alpha, basis, total = 1)
}
\arguments{
  \item{z}{Named coordinate matrix.}
  \item{alpha}{Power used in forward transform.}
  \item{basis}{Original named orthonormal basis.}
  \item{total}{Positive closure constant.}
}
\value{Composition matrix.}
\details{Rejects coordinates outside the inverse domain rather than projecting predictions onto the simplex. Tiny roundoff at boundary is tolerated.}
\examples{
# coda_alpha_inv-01: Invert a positive alpha transform of positive data
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  z <- coda_alpha(x,.5); print(head(coda_alpha_inv(z,.5,attr(z,"basis"))))
})

# coda_alpha_inv-02: Recover boundary observations
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  z <- coda_alpha(xz,.5); print(head(coda_alpha_inv(z,.5,attr(z,"basis"),100)))
})

# coda_alpha_inv-03: Invert the ILR limiting case
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  z <- coda_alpha(x,0); print(head(coda_alpha_inv(z,0,attr(z,"basis"))))
})
}
