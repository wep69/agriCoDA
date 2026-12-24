\name{coda_chipower}
\alias{coda_chipower}
\title{Fit a reusable ChiPower transformation}
\description{Fit a reusable ChiPower transformation.}
\usage{
coda_chipower(x, power = 0.5)
}
\arguments{
  \item{x}{Nonnegative composition matrix, each part observed in training.}
  \item{power}{Positive power at least 1e-7.}
}
\value{agri_coda_transform object with coordinates, column masses and translation.}
\details{Power closure, chi-square column scaling and CLR-limit translation. Freeze masses and translation for prediction. No guarantee of exact isometry at nonzero power.}
\examples{
# coda_chipower-01: Represent zeros without logratio replacement
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_chipower(xz,.5)$coordinates))
})

# coda_chipower-02: Compare a unit power representation
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_chipower(x,1)$coordinates))
})

# coda_chipower-03: Explore the logratio limiting behavior on positive data
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(max(abs(coda_chipower(x,1e-5)$coordinates-coda_clr(x))))
})
}
