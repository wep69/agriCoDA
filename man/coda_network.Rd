\name{coda_network}
\alias{coda_network}
\title{Descriptive compositional association network}
\description{Descriptive compositional association network.}
\usage{
coda_network(x,
  method=c("rho","variation"),
  threshold=0.8,
  max_parts=1000L)
}
\arguments{
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{method}{Method from the stated choices; unsupervised clustering accepts ward, kmeans, pam, complete or average.}
  \item{threshold}{Selection frequency cutoff, network absolute rho minimum or logratio variance maximum, as appropriate.}
  \item{max_parts}{Optional maximum retained parts, ranked by CLR variance within the prevalence-filtered training data.}
}
\value{Node and edge tables and full association matrix.}
\details{Dense pairwise rho or logratio variance; rho depends on the CLR reference. Thresholding is descriptive, not statistical or causal network inference.}
\examples{
\donttest{
# coda_network-01: Inspect CLR proportionality associations
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_network(x4,"rho",threshold=.5)$edges)
})
}

\donttest{
# coda_network-02: Use small logratio variance as an edge criterion
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_network(x4,"variation",threshold=1)$edges)
})
}

\donttest{
# coda_network-03: Find an exact ratio association in constructed data
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  a<-cbind(A=x[,1],B=2*x[,1],C=x[,3]); print(coda_network(a,"variation",threshold=.01)$edges)
})
}
}
