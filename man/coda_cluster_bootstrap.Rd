\name{coda_cluster_bootstrap}
\alias{coda_cluster_bootstrap}
\title{Bootstrap stability of clusters}
\description{Bootstrap stability of clusters.}
\usage{
coda_cluster_bootstrap(object, B = 100L, seed = NULL)
}
\arguments{
  \item{object}{Fitted object returned by the indicated fitting function.}
  \item{B}{Number of independent resampling replicates.}
  \item{seed}{Optional integer seed; a supplied seed preserves the caller RNG state.}
}
\value{Clusterwise Jaccard summaries and individual replicate status.}
\details{IID in-bag row bootstrap, duplicates contribute to refitting but overlap uses unique sampled rows. Ambiguous duplicate assignment is a failed replicate. Not out-of-bag prediction or confidence intervals.}
\examples{
\donttest{
# coda_cluster_bootstrap-01: Assess Ward clusters using in-bag bootstrap
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_cluster_bootstrap(coda_cluster(x,k=3),B=20,seed=12))
})
}

\donttest{
# coda_cluster_bootstrap-02: Assess average-linkage clusters
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_cluster_bootstrap(coda_cluster(x,method="average"),B=20,seed=12))
})
}

\donttest{
# coda_cluster_bootstrap-03: Assess a two-cluster K-means solution
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_cluster_bootstrap(coda_cluster(x4,method="kmeans",seed=12),B=20,seed=12))
})
}
}
