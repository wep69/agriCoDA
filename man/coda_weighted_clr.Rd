\name{coda_weighted_clr}
\alias{coda_weighted_clr}
\title{Weighted centered logratios}
\description{Weighted centered logratios.}
\usage{
coda_weighted_clr(x, weights)
}
\arguments{
  \item{x}{Positive compositions.}
  \item{weights}{Positive named weights in part order; normalized to sum D.}
}
\value{Weighted centered logratio matrix with weights attribute.}
\details{Subtracts weighted mean log abundance. For weighted Euclidean distance multiply columns by square roots of weights. Equal weights recover CLR.}
\examples{
# coda_weighted_clr-01: Emphasize B in the geometry
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_weighted_clr(x,w)))
})

# coda_weighted_clr-02: Use equal weights to recover ordinary CLR
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(max(abs(coda_weighted_clr(x,c(A=1,B=1,C=1))-coda_clr(x))))
})

# coda_weighted_clr-03: Check weighted centering for four parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  z<-coda_weighted_clr(x4,c(A=1,B=2,C=3,D=4)); print(range(z\%*\%attr(z,"weights")))
})
}
