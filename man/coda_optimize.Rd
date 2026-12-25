\name{coda_optimize}
\alias{coda_optimize}
\title{Optimize a mixture over a finite candidate set}
\description{Optimize a mixture over a finite candidate set.}
\usage{
coda_optimize(object, candidates, direction = c("max", "min"))
}
\arguments{
  \item{object}{Fitted object of the corresponding class.}
  \item{candidates}{Matrix of feasible mixture proportions to evaluate.}
  \item{direction}{Maximize or minimize fitted response.}
}
\value{Selected composition, value, ties and all candidate values.}
\details{Evaluates fitted response on supplied feasible candidates. No continuous global optimality guarantee or uncertainty adjustment.}
\examples{
# coda_optimize-01: Maximize predicted response on a finite lattice
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_mixture_regression(mix, mix_y)
  print(coda_optimize(f, mix, "max"))
})

# coda_optimize-02: Minimize predicted response
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_mixture_regression(mix, mix_y)
  print(coda_optimize(f, mix, "min"))
})

# coda_optimize-03: Maximize under a compositional bound
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_mixture_regression(mix, mix_y)
  a <- coda_mixture_design(colnames(mix), degree = 10, upper = c(.5, 1, 1))
  print(coda_optimize(f, a, "max"))
})
}
