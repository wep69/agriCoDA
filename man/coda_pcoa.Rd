\name{coda_pcoa}
\alias{coda_pcoa}
\title{Classical principal coordinates analysis}
\description{Classical principal coordinates analysis.}
\usage{
coda_pcoa(x, ncomp = NULL, basis = NULL)
}
\arguments{
  \item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{ncomp}{Number of retained components; NULL selects the positive numerical rank where supported.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
}
\value{An agri_coda_pcoa object with points, eigenvalues, distances and retained variance fractions.}
\details{Classical scaling of Aitchison distances. Requires quadratic memory in sample size. Positive rank limits the number of axes.}
\examples{
# coda_pcoa-01: Ordinate soil profiles from Aitchison distances
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_pcoa(x)$points))
})

# coda_pcoa-02: Retain two axes of four-part data
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_pcoa(x4,ncomp=2)$variance_fraction)
})

# coda_pcoa-03: Inspect the one-dimensional two-part geometry
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_pcoa(two,ncomp=1)$points))
})
}
