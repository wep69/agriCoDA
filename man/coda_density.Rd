\name{coda_density}
\alias{coda_density}
\title{Evaluate fitted compositional density}
\description{Evaluate fitted compositional density.}
\usage{
coda_density(object, x, log = FALSE)
}
\arguments{
  \item{object}{Fitted logistic-normal or Dirichlet distribution.}
  \item{x}{Positive compositions in fitted part order.}
  \item{log}{Logical; return log density when TRUE.}
}
\value{Numeric vector of densities or log densities.}
\details{Input is closed to one. Density is with respect to Lebesgue measure in first D-1 proportions; logistic-normal includes Jacobian 1/(sqrt(D) times product of proportions).}
\examples{
# coda_density-01: Evaluate logistic-normal log density
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_density(coda_logistic_normal(x),x,log=TRUE)))
})

# coda_density-02: Evaluate Dirichlet density
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_density(coda_dirichlet(gamma_x),gamma_x)))
})

# coda_density-03: Compare density at two candidate profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_logistic_normal(x); print(coda_density(f,rbind(c(A=1,B=1,C=1),c(A=8,B=1,C=1)),log=TRUE))
})
}
