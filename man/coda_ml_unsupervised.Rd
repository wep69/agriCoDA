\name{coda_ml_unsupervised}
\alias{coda_ml_unsupervised}
\title{Exploratory compositional PCA and clustering}
\description{Exploratory compositional PCA and clustering.}
\usage{
coda_ml_unsupervised(x,
  k=3L,
  ncomp=NULL,
  filter=list(),
  delta=NULL,
  mechanism=NULL,
  method="ward",
  seed=123L)
}
\arguments{
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{k}{Number of folds or clusters, depending on function.}
  \item{ncomp}{Number of PCA components; NULL retains positive numerical rank.}
  \item{filter}{Named list of min_prevalence, min_mean and/or max_parts; learned in each training fold.}
  \item{delta}{Optional fixed positive replacement fraction on unit closure. Required with explicit mechanism if using logratios on zeros.}
  \item{mechanism}{Explicit zero mechanism: rounded or sampling. Structural zeros are not supported by replacement.}
  \item{method}{Method from the stated choices; unsupervised clustering accepts ward, kmeans, pam, complete or average.}
  \item{seed}{Integer seed, or NULL to use current RNG state.}
}
\value{A list containing PCA, cluster and recipe.}
\details{Exploratory whole-data fit using positive prepared parts. Does not evaluate predictive performance or cluster stability automatically.}
\examples{
\donttest{
# coda_ml_unsupervised-01: Explore Ward clusters and PCA
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_ml_unsupervised(x,k=3))
})
}

\donttest{
# coda_ml_unsupervised-02: Use a K-means representation with selected parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_ml_unsupervised(x4,k=2,filter=list(max_parts=3),method="kmeans"))
})
}

\donttest{
# coda_ml_unsupervised-03: Process rounded zeros explicitly before unsupervised learning
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_ml_unsupervised(xz,k=3,delta=.005,mechanism="rounded"))
})
}
}
