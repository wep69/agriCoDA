\name{coda_outliers}
\alias{coda_outliers}
\title{Exploratory compositional outlier flags}
\description{Exploratory compositional outlier flags.}
\usage{
coda_outliers(x, probability = 0.975, shrinkage = 0,
  method = c("classical","mcd"))
}
\arguments{
  \item{x}{Positive compositions.}
  \item{probability}{Chi-square reference probability strictly between zero and one.}
  \item{shrinkage}{Fixed covariance shrinkage for classical method only.}
  \item{method}{Classical or optional MASS MCD.}
}
\value{Squared distances, flags, cutoff, degrees of freedom and interpretation.}
\details{Exploratory in-sample flags, not calibrated hypothesis tests. MCD requires optional MASS. No observations removed.}
\examples{
# coda_outliers-01: Flag unusual relative profiles without deleting them
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(which(coda_outliers(x)$flag))
})

# coda_outliers-02: Evaluate a deliberately unusual synthetic profile
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  a <- rbind(x, c(A = 1000, B = 1, C = 1))
  print(which(coda_outliers(a, probability = .99)$flag))
})

\donttest{
# coda_outliers-03: Use optional MCD location and scatter
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("MASS", quietly = TRUE)) print(which(coda_outliers(x,
    method = "mcd")$flag)) else message("Optional dependency unavailable: MASS")
})
}
}
