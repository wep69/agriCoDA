\name{coda_kriging}
\alias{coda_kriging}
\alias{predict.agri_coda_spatial}
\title{Separable compositional ordinary kriging}
\description{Separable compositional ordinary kriging.}
\usage{
coda_kriging(x, coords, range, nugget = 0.05, shrinkage = 0, basis = NULL, total = 1)
\method{predict}{agri_coda_spatial}(object, newdata, target = c("latent", "observation"),
  joint = FALSE, ...)
}
\arguments{
  \item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{coords}{Two-column matrix of projected coordinates in a common distance unit; rows aligned to x.}
  \item{range}{Positive exponential e-folding distance, in coordinate units.}
  \item{nugget}{Nonnegative independent nugget-to-spatial variance ratio.}
  \item{shrinkage}{Isotropic covariance shrinkage fraction between zero and one.}
  \item{basis}{Named orthonormal ILR basis or NULL for default Helmert.}
  \item{total}{Positive closure total.}
  \item{object}{Fitted object of the corresponding class.}
  \item{newdata}{New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate.}
  \item{target}{Latent field or independent new observation including nugget.}
  \item{joint}{Whether to compute full cross-site prediction covariance.}
  \item{...}{Additional graphics or prediction arguments.}
}
\value{Spatial fit; predict returns center, ILR, variance factor, covariance and weights.}
\details{Exponential correlation exp(-h/range) and independent nugget ratio; range and nugget fixed by the user. GLS constant mean and plug-in coordinate covariance, isotropic shrinkage optional. Prediction targets latent field or new observation. Projected coordinates only; no anisotropy or automatic variogram fitting.}
\examples{
# coda_kriging-01: Predict latent soil composition at new sites
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_kriging(xt, xy, range = 5)
  print(predict(f, newxy)$center)
})

# coda_kriging-02: Check exact interpolation without nugget
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_kriging(xt, xy, range = 5, nugget = 0)
  print(max(abs(predict(f, xy)$center - coda_close(xt))))
})

# coda_kriging-03: Predict new observations with nugget and joint covariance
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_kriging(xt, xy, range = 5, nugget = .1)
  print(predict(f, newxy, target = "observation", joint = TRUE)$variance_factor)
})
}
