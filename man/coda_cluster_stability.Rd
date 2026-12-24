\name{coda_cluster_stability}
\alias{coda_cluster_stability}
\title{Subsampling stability of clusters}
\description{Subsampling stability of clusters.}
\usage{
coda_cluster_stability(object, B = 100L, fraction = 0.8, seed = NULL)
}
\arguments{
  \item{object}{Fitted object returned by the indicated fitting function.}
  \item{B}{Number of independent resampling replicates.}
  \item{fraction}{Fraction of rows sampled without replacement.}
  \item{seed}{Optional integer seed; a supplied seed preserves the caller RNG state.}
}
\value{Clusterwise mean Jaccard overlap, empirical quantiles, valid counts, replicate matrix and failure reasons.}
\details{IID subsampling of rows, matching each original cluster to its best resampled cluster on common observations. Matching is not one-to-one. Quantiles are descriptive, not confidence intervals. Not appropriate for dependent units without redesigned sampling.}
\examples{
\donttest{
# coda_cluster_stability-01: Assess Ward labels under subsampling
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_cluster_stability(coda_cluster(x,k=3),B=20,seed=12))
})
}

\donttest{
# coda_cluster_stability-02: Assess stability of K-means assignments
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_cluster_stability(coda_cluster(x,method="kmeans",seed=12),B=20,seed=12))
})
}

\donttest{
# coda_cluster_stability-03: Use a smaller sampling fraction to probe sensitivity
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_cluster_stability(coda_cluster(x4,k=3),B=20,fraction=.6,seed=12))
})
}
}
