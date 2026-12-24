\name{coda_pca}
\alias{coda_pca}
\alias{predict.agri_coda_pca}
\title{Principal component analysis in Aitchison geometry}
\description{Principal component analysis in Aitchison geometry.}
\usage{
coda_pca(x, ncomp = NULL, basis = NULL)
\method{predict}{agri_coda_pca}(object, newdata, ...)
}
\arguments{
  \item{newdata}{New positive compositions with matching part names and order.}
  \item{...}{Additional backend arguments, where supported.}
  \item{object}{Fitted object.}
  \item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{ncomp}{Number of retained components; NULL selects the positive numerical rank where supported.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
}
\value{A fitted agri_coda_pca object with scores, ILR rotation, CLR part loadings, eigenvalues, variance fractions and fitted transform.}
\details{Covariance PCA of unscaled ILR coordinates. Eigenvalues and fitted subspaces are invariant to orthonormal basis changes, up to numerical precision and tied axes. The sign of an axis is arbitrary. Predict on new compositions with predict(object, newdata).}
\examples{
# coda_pca-01: Summarize compositional variability in soil
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_pca(x)$variance_fraction)
})

# coda_pca-02: Retain one axis in a four-part profile
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_pca(x4,ncomp=1)$scores))
})

# coda_pca-03: Project held-out samples using frozen axes
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_pca(x[1:40,]); print(head(predict(f,x[41:60,])))
})
}
