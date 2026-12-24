\name{coda_total_relative}
\alias{coda_total_relative}
\title{Separate total magnitude from relative composition}
\description{Separate total magnitude from relative composition.}
\usage{
coda_total_relative(x, measured_total = NULL, total = 1)
}
\arguments{
  \item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{measured_total}{Optional positive measured total for each observation.}
  \item{total}{Positive closure total.}
}
\value{Composition, observed sum, total, log total, reconstructed amounts and provenance.}
\details{Measured total is optional. Sum of supplied parts is not automatically a physical absolute total. Absolute reconstructed quantities require a total corresponding to the same measured whole.}
\examples{
# coda_total_relative-01: Retain observed row totals and relative shares
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_total_relative(x)$absolute))
})

# coda_total_relative-02: Use an independently measured physical total
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_total_relative(x,measured_total=rep(100,nrow(x)))$absolute))
})

# coda_total_relative-03: Contrast equal shares at different absolute mass
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_total_relative(rbind(c(A=2,B=3,C=5),c(A=4,B=6,C=10))))
})
}
