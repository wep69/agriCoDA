\name{coda_clr_inv}
\alias{coda_clr_inv}
\title{Inverse centered logratio}
\description{Inverse centered logratio.}
\usage{
coda_clr_inv(z, total = 1, tol = 1e-8)
}
\arguments{
  \item{z}{Numeric CLR matrix or vector with zero-sum rows.}
  \item{total}{Positive closure constant.}
  \item{tol}{Relative tolerance for zero-sum constraint.}
}
\value{Positive closed matrix.}
\details{Uses a stabilized exponential normalization. Invalid coordinates and unrepresentable numerical ranges are rejected.}
\examples{
# coda_clr_inv-01: Recover the original proportions
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_clr_inv(coda_clr(x))))
})

# coda_clr_inv-02: Reconstruct percentages from centered log coordinates
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_clr_inv(c(A=.4,B=.1,C=-.5), total=100))
})

# coda_clr_inv-03: Recover two-part data at a different closure
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_clr_inv(coda_clr(two), total=10))
})
}
