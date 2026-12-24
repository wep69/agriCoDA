\name{coda_perturb}
\alias{coda_perturb}
\title{Aitchison perturbation}
\description{Aitchison perturbation.}
\usage{
coda_perturb(x, y, total = 1)
}
\arguments{
  \item{x}{Strictly positive numeric input.}
  \item{y}{Positive input with identical part names and order; one row or matching rows.}
  \item{total}{Positive closure constant.}
}
\value{Closed matrix of elementwise products.}
\details{Computed in log space. A single row of y may be applied to all rows of x; multirow inputs require matching row names.}
\examples{
# coda_perturb-01: Simulate a doubling of part A relative to the rest
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_perturb(x, c(A=2,B=1,C=1))))
})

# coda_perturb-02: Apply a common inverse perturbation
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_perturb(x, c(A=.5,B=1,C=1), total=100)))
})

# coda_perturb-03: Verify the neutral composition
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  stopifnot(isTRUE(all.equal(coda_perturb(x,c(A=1,B=1,C=1)),coda_close(x))))
})
}
