\name{coda_changepoint}
\alias{coda_changepoint}
\title{Descriptive compositional mean-change scan}
\description{Descriptive compositional mean-change scan.}
\usage{
coda_changepoint(x, min_size = 5)
}
\arguments{
  \item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{min_size}{Minimum segment size for change scan.}
}
\value{Selected index, time and score table.}
\details{Maximizes weighted squared distance between segment ILR means. No significance test; serial dependence can create large scores.}
\examples{
# coda_changepoint-01: Search for a descriptive change in a stationary series
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  ts1 <- coda_ts(xt, 1:32); print(coda_changepoint(ts1))
})

# coda_changepoint-02: Inspect a synthetic step change
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  a<-xt; a[17:32,1]<-a[17:32,1]*4; print(coda_changepoint(coda_ts(a,1:32)))
})

# coda_changepoint-03: Enforce longer segments in a change search
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  ts1 <- coda_ts(xt, 1:32); print(coda_changepoint(ts1,min_size=10))
})
}
