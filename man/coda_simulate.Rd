\name{coda_simulate}
\alias{coda_simulate}
\title{Generate compositions from a fitted distribution}
\description{Generate compositions from a fitted distribution.}
\usage{
coda_simulate(object, n = 100L, total = 1)
}
\arguments{
  \item{object}{Fitted distribution.}
  \item{n}{Positive integer number of samples.}
  \item{total}{Closure constant.}
}
\value{Simulated composition matrix.}
\details{Uses current R RNG state; set.seed explicitly for reproducibility. Fails on unrepresentable values rather than adding pseudocounts.}
\examples{
# coda_simulate-01: Generate new logistic-normal soil profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_simulate(coda_logistic_normal(x),5))
})

# coda_simulate-02: Generate Dirichlet percentages
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_simulate(coda_dirichlet(gamma_x),5,total=100))
})

# coda_simulate-03: Check closure of simulated two-part profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(rowSums(coda_simulate(coda_logistic_normal(two),10)))
})
}
