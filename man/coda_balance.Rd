\name{coda_balance}
\alias{coda_balance}
\title{Compute a logratio balance}
\description{Compute a logratio balance.}
\usage{
coda_balance(x, numerator, denominator)
}
\arguments{
  \item{x}{Strictly positive numeric input.}
  \item{numerator}{Nonempty character vector of numerator parts.}
  \item{denominator}{Nonempty character vector of disjoint denominator parts.}
}
\value{Numeric vector of balances, one per observation.}
\details{Uses sqrt(r*s/(r+s)) times the difference of mean log parts of the two groups. A single balance does not itself define a full basis.}
\examples{
# coda_balance-01: Compare A against B
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_balance(x,"A","B")))
})

# coda_balance-02: Contrast two fractions against the third
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_balance(x,c("A","B"),"C")))
})

# coda_balance-03: Compare two disjoint groups of two parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_balance(x4,c("A","B"),c("C","D"))))
})
}
