\name{coda_logistic_normal}
\alias{coda_logistic_normal}
\title{Fit a logistic-normal composition distribution}
\description{Fit a logistic-normal composition distribution.}
\usage{
coda_logistic_normal(x, shrinkage = 0)
}
\arguments{
  \item{x}{Strictly positive compositions.}
  \item{shrinkage}{Fixed covariance shrinkage toward scalar identity in [0,1].}
}
\value{agri_coda_distribution object with fitted ILR mean and covariance.}
\details{Uses maximum-likelihood covariance divided by n, then optional shrinkage. Singular fits fail unless regularization makes the covariance positive definite.}
\examples{
# coda_logistic_normal-01: Fit positive soil composition distribution
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_logistic_normal(x))
})

# coda_logistic_normal-02: Fit a two-part distribution
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_logistic_normal(two))
})

# coda_logistic_normal-03: Use covariance shrinkage in four parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_logistic_normal(x4,shrinkage=.2))
})
}
