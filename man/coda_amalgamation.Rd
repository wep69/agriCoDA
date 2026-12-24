\name{coda_amalgamation}
\alias{coda_amalgamation}
\title{Amalgamate composition parts by summation}
\description{Amalgamate composition parts by summation.}
\usage{
coda_amalgamation(x,
  groups,
  total=1)
}
\arguments{
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{groups}{Named list of nonempty disjoint groups partitioning all parts exactly once.}
  \item{total}{Positive closure total.}
}
\value{A closed matrix of group sums.}
\details{Amalgamation sums amounts, not geometric means. The groups must cover all parts. Distances need not preserve Aitchison geometry.}
\examples{
\donttest{
# coda_amalgamation-01: Combine soil fractions into a named group
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_amalgamation(x,list(AB=c("A","B"),C="C"))))
})
}

\donttest{
# coda_amalgamation-02: Combine two disjoint groups in four parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_amalgamation(x4,list(AB=c("A","B"),CD=c("C","D")),total=100)))
})
}

\donttest{
# coda_amalgamation-03: Retain zeros when aggregating parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_amalgamation(xz,list(A="A",BC=c("B","C")))))
})
}
}
