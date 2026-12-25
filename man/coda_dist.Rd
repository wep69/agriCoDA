\name{coda_dist}
\alias{coda_dist}
\title{Aitchison distance}
\description{Aitchison distance.}
\usage{
coda_dist(x)
}
\arguments{
  \item{x}{Strictly positive numeric input or compositional object.}
}
\value{An object of class dist.}
\details{Euclidean distances in CLR coordinates equal Aitchison distances.}
\examples{
# coda_dist-01: Compare soil profiles in Aitchison geometry
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_dist(x[1:4, ]))
})

# coda_dist-02: Compare paired allocation profiles with two parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_dist(two))
})

# coda_dist-03: Check independence of row totals
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  stopifnot(isTRUE(all.equal(as.numeric(coda_dist(x)), as.numeric(coda_dist(x*2)))))
})
}
