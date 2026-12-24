\name{coda_eda}
\alias{coda_eda}
\title{Exploratory compositional summaries}
\description{Exploratory compositional summaries.}
\usage{
coda_eda(x, total = 1)
}
\arguments{
  \item{x}{Positive numeric input with at least two observations.}
  \item{total}{Closure constant for reported center.}
}
\value{S3 agri_coda_eda list with audit, center, variation matrix, total variation, ILR coordinates and distances.}
\details{Provides descriptive statistics only. Distance matrix uses quadratic memory in sample size.}
\examples{
# coda_eda-01: Summarize soil fractions
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_eda(x,total=100)$center)
})

# coda_eda-02: Examine dispersion of a two-part allocation
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_eda(two)$variation)
})

# coda_eda-03: Compare four-part total variability
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_eda(x4)$total_variation)
})
}
