\name{coda_ts}
\alias{coda_ts}
\title{Regular compositional time series}
\description{Regular compositional time series.}
\usage{
coda_ts(x, time, basis = NULL, total = 1)
}
\arguments{
  \item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{time}{Strictly increasing regularly spaced numeric times or Date/POSIX times.}
  \item{basis}{Named orthonormal ILR basis or NULL for default Helmert.}
  \item{total}{Positive closure total.}
}
\value{Series object containing ILR, time and basis.}
\details{Requires strictly increasing equally spaced observations. Does not fill missing dates; numeric time, Date or POSIX time supported.}
\examples{
# coda_ts-01: Represent regularly spaced daily allocations
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_ts(xt,1:32)$step)
})

# coda_ts-02: Represent weekly indices with a fixed step
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_ts(xt,seq(0,by=7,length.out=32),total=100)$step)
})

# coda_ts-03: Represent a series in a custom balance basis
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_ts(xt,1:32,basis=coda_sbp(sbp))$z))
})
}
