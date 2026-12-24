\name{coda_relevance}
\alias{coda_relevance}
\title{Assess point-estimate agronomic relevance}
\description{Assess point-estimate agronomic relevance.}
\usage{
coda_relevance(x, y, threshold)
}
\arguments{
  \item{x}{Positive named composition rows, except where the fitted function explicitly allows zeros.}
  \item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{threshold}{Positive pre-specified Aitchison distance threshold.}
}
\value{List with distances, supplied threshold and indicators.}
\details{Threshold must be scientifically justified and specified before analysis. No uncertainty, equivalence claim or causal interpretation.}
\examples{
# coda_relevance-01: Compare treatment centers to a prespecified margin
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_relevance(coda_center(x[d$trt=="a",]),coda_center(x[d$trt=="b",]),.3))
})

# coda_relevance-02: Examine paired profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_relevance(x[1:3,],x[4:6,],.5))
})

# coda_relevance-03: Use proportional profiles as a negative control
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_relevance(x,2*x,.2))
})
}
