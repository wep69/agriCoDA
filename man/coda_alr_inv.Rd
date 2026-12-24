\name{coda_alr_inv}
\alias{coda_alr_inv}
\title{Inverse additive logratio}
\description{Inverse additive logratio.}
\usage{
coda_alr_inv(z, denominator = attr(z, "denominator"),
  parts = attr(z, "parts"), total = 1)
}
\arguments{
  \item{z}{Named ALR coordinate matrix or named vector.}
  \item{denominator}{Reference part name, default from attributes.}
  \item{parts}{Original ordered part names, default from attributes.}
  \item{total}{Positive closure constant.}
}
\value{Closed positive numeric matrix.}
\details{Explicit reference and coordinate names prevent ambiguous inversions; provide metadata if attributes are lost.}
\examples{
# coda_alr_inv-01: Recover proportions from C-referenced coordinates
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_alr_inv(coda_alr(x,"C"))))
})

# coda_alr_inv-02: Recover percentages from an A-referenced representation
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_alr_inv(coda_alr(x,"A"), total=100)))
})

# coda_alr_inv-03: Decode a single supplied logratio
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_alr_inv(c(A=log(3/7)),"B",c("A","B")))
})
}
