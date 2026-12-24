\name{coda_total_variation}
\alias{coda_total_variation}
\title{Total compositional variation}
\description{Total compositional variation.}
\usage{
coda_total_variation(x)
}
\arguments{
  \item{x}{Strictly positive numeric input with at least two observations.}
}
\value{Scalar total sample variation.}
\details{Equals the trace of the CLR covariance and the sum of the variation matrix divided by twice the number of parts.}
\examples{
# coda_total_variation-01: Quantify overall relative dispersion
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_total_variation(x))
})

# coda_total_variation-02: Compare two treatment groups on the same parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(sapply(split(seq_len(nrow(x)), d$trt), function(i) coda_total_variation(x[i, ])))
})

# coda_total_variation-03: Verify equivalence to trace of CLR covariance
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(c(total=coda_total_variation(x4), trace=sum(diag(cov(coda_clr(x4))))))
})
}
