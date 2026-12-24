\name{coda_cluster}
\alias{coda_cluster}
\alias{plot.agri_coda_cluster}
\title{Clustering in Aitchison geometry}
\description{Clustering in Aitchison geometry.}
\usage{
coda_cluster(x, k = 2L, method = c("ward", "kmeans", "pam",
  "complete", "average"), basis = NULL, nstart = 25L,
  seed = NULL, silhouette = TRUE)
\method{plot}{agri_coda_cluster}(x, ...)
}
\arguments{
  \item{...}{Additional arguments for dendrogram plot.}
  \item{x}{Positive numeric matrix, data frame or compositional object; for plot, a fitted cluster object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{k}{Number of clusters, at least two and less than the sample size.}
  \item{method}{Ward.D2, k-means, PAM, complete or average linkage. PAM requires cluster.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
  \item{nstart}{Number of random k-means starts.}
  \item{seed}{Optional integer seed; a supplied seed preserves the caller RNG state.}
  \item{silhouette}{Logical; compute individual silhouette widths (quadratic memory).}
}
\value{An agri_coda_cluster object with labels, Aitchison centers, optional silhouette, transform and backend.}
\details{All distances are Euclidean on unscaled ILR. Reported centers are Aitchison means even for PAM; medoids remain in the backend. plot(object) draws a dendrogram for hierarchical fits.}
\examples{
\donttest{
# coda_cluster-01: Group by Ward minimum variance
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_cluster(x,k=3,method="ward")$cluster)
})
}

\donttest{
# coda_cluster-02: Use K-means with reproducible starts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_cluster(x,k=3,method="kmeans",seed=12)$centers)
})
}

\donttest{
# coda_cluster-03: Use complete linkage for four-part profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_cluster(x4,k=2,method="complete")$silhouette)
})
}
}
