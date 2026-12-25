\name{coda_sparse_pca}
\alias{coda_sparse_pca}
\title{Sparse PCA of ILR coordinates}
\description{Sparse PCA of ILR coordinates.}
\usage{
coda_sparse_pca(x, ncomp = 2L, nonzero = 2L, basis = NULL)
}
\arguments{
  \item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{ncomp}{Number of retained components; NULL selects the positive numerical rank where supported.}
  \item{nonzero}{Target number of nonzero loadings per ILR component, scalar or vector of length ncomp.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
}
\value{A fitted agri_coda_pca object with sparse ILR rotation, scores, actual nonzero counts and backend explained-variance summary.}
\details{Requires elasticnet. Sparsity is relative to the chosen ILR basis, not necessarily to original parts. Scores need not be orthogonal. No classical additive variance fractions are reported.}
\examples{
\donttest{
# coda_sparse_pca-01: Fit a single sparse balance-space component
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("elasticnet", quietly = TRUE)) print(coda_sparse_pca(x4, ncomp = 1,
    nonzero = 1)) else message("Optional dependency unavailable: elasticnet")
})
}
\donttest{
# coda_sparse_pca-02: Allow two active ILR coordinates
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("elasticnet", quietly = TRUE)) print(coda_sparse_pca(x4, ncomp = 1,
    nonzero = 2)) else message("Optional dependency unavailable: elasticnet")
})
}
\donttest{
# coda_sparse_pca-03: Compare basis-dependent sparsity
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("elasticnet", quietly = TRUE)) print(coda_sparse_pca(x, ncomp = 1,
    nonzero = 1, basis = coda_sbp(sbp))) else message("Optional dependency unavailable: elasticnet")
})
}
}
