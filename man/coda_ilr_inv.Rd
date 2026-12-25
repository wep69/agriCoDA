\name{coda_ilr_inv}
\alias{coda_ilr_inv}
\title{Inverse isometric logratio}
\description{Inverse isometric logratio.}
\usage{
coda_ilr_inv(z, basis = attr(z, "basis"), total = 1)
}
\arguments{
  \item{z}{Named ILR coordinate matrix or named vector.}
  \item{basis}{Basis from the original transformation; supplied explicitly if attributes are lost.}
  \item{total}{Positive closure constant.}
}
\value{Closed positive matrix with original part names.}
\details{Requires exact correspondence between coordinate names and basis columns.}
\examples{
# coda_ilr_inv-01: Recover soil percentages from default coordinates
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(head(coda_ilr_inv(coda_ilr(x), total = 100)))
})

# coda_ilr_inv-02: Decode custom balances
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  v <- coda_sbp(sbp)
  print(head(coda_ilr_inv(coda_ilr(x, v), v)))
})

# coda_ilr_inv-03: Decode zero coordinates as equal allocation
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  v <- coda_basis(colnames(x4))
  print(coda_ilr_inv(matrix(0, 1, 3, dimnames = list(NULL, colnames(v))), v))
})
}
