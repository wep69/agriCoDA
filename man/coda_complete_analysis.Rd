\name{coda_complete_analysis}
\alias{coda_complete_analysis}
\title{Hellinger analysis of complete compositions}
\description{Hellinger analysis of complete compositions.}
\usage{
coda_complete_analysis(x, complete = FALSE)
}
\arguments{
  \item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{complete}{TRUE explicitly declares exhaustive mutually exclusive parts.}
}
\value{Arithmetic mean, Hellinger distance and PCA of square-root proportions.}
\details{Requires explicit declaration of mutually exclusive exhaustive parts. Square-root proportions permit zeros; Hellinger distance is Euclidean distance between square roots divided by sqrt(2). Not subcomposition-invariant.}
\examples{
# coda_complete_analysis-01: Analyze exhaustive positive soil fractions in Hellinger geometry
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_complete_analysis(x,complete=TRUE)$arithmetic_center)
})

# coda_complete_analysis-02: Allow boundary fractions in a declared complete whole
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_complete_analysis(xz,complete=TRUE)$hellinger_dist)
})

# coda_complete_analysis-03: Examine two mutually exclusive allocation classes
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_complete_analysis(two,complete=TRUE)$variance_fraction)
})
}
