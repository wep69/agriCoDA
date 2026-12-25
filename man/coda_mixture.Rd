\name{coda_mixture}
\alias{coda_mixture}
\alias{predict.agri_coda_mixture}
\title{Logistic-normal mixture clustering}
\description{Logistic-normal mixture clustering.}
\usage{
coda_mixture(x, G = 1:3, basis = NULL,
  modelNames = c("EII", "VII"), seed = NULL)
\method{predict}{agri_coda_mixture}(object, newdata, ...)
}
\arguments{
  \item{newdata}{New positive compositions with matching part names and order.}
  \item{...}{Additional backend arguments, where supported.}
  \item{object}{Fitted object.}
  \item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{G}{Candidate numbers of mixture components.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
  \item{modelNames}{Covariance models supported by mclust; default spherical models, or E and V for one ILR dimension.}
  \item{seed}{Optional integer seed; a supplied seed preserves the caller RNG state.}
}
\value{An agri_coda_mixture object with labels, posterior membership, uncertainty, BIC, transform and backend.}
\details{Requires mclust. Gaussian mixtures in ILR imply logistic-normal mixtures on the simplex. BIC compares candidate models on the same coordinate data. Mixtures are not evidence of distinct biological populations. Singular fits may fail. Predict on new positive compositions using predict.}
\examples{
\donttest{
# coda_mixture-01: Compare one to three spherical Gaussian components in ILR
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("mclust", quietly = TRUE)) print(coda_mixture(x, G = 1:3,
    seed = 12)) else message("Optional dependency unavailable: mclust")
})
}
\donttest{
# coda_mixture-02: Fit a fixed two-component mixture
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("mclust", quietly = TRUE)) print(coda_mixture(x, G = 2, modelNames = "EII",
    seed = 12)) else message("Optional dependency unavailable: mclust")
})
}
\donttest{
# coda_mixture-03: Predict memberships for held-out profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("mclust", quietly = TRUE)) {
    f <- coda_mixture(x4[1:40, ], G = 2, seed = 12)
    print(predict(f, x4[41:60, ]))
  } else {
    message("Optional dependency unavailable: mclust")
  }
})
}
}
