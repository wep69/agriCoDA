\name{coda_subcomposition}
\alias{coda_subcomposition}
\title{Extract a subcomposition}
\description{Extract a subcomposition.}
\usage{
coda_subcomposition(x, parts, total = 1)
}
\arguments{
  \item{x}{Nonnegative finite numeric input or compositional object.}
  \item{parts}{At least two distinct observed part names, in desired order.}
  \item{total}{Positive closure constant.}
}
\value{Closed numeric matrix of selected parts.}
\details{Subcomposition uses selected parts only. All-zero selected rows are rejected.}
\examples{
# coda_subcomposition-01: Focus on two soil fractions and reclose
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_subcomposition(x,c("A","C"),100)))
})

# coda_subcomposition-02: Choose three parts of a four-part profile
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_subcomposition(x4,c("A","B","D"))))
})

# coda_subcomposition-03: Check the retained ratio before and after closure
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  s <- coda_subcomposition(x,c("A","B")); print(max(abs(log(s[,1]/s[,2])-log(x[,1]/x[,2]))))
})
}
