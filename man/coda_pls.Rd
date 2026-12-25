\name{coda_pls}
\alias{coda_pls}
\alias{predict.agri_coda_pls}
\title{Partial least squares with compositional predictors}
\description{Partial least squares with compositional predictors.}
\usage{
coda_pls(x, y, ncomp = 2L, basis = NULL)
\method{predict}{agri_coda_pls}(object, newdata, ...)
}
\arguments{
  \item{newdata}{New positive compositions with matching part names and order.}
  \item{...}{Additional backend arguments, where supported.}
  \item{object}{Fitted object.}
  \item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{y}{Finite nonconstant scalar response aligned with the composition rows.}
  \item{ncomp}{Number of retained components; NULL selects the positive numerical rank where supported.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
}
\value{An agri_coda_pls object with fitted transform, model, fitted responses and zero-sum part coefficients.}
\details{Requires pls; SIMPLS with no coordinate scaling. The fitted values are apparent performance only. Component selection and preprocessing must be performed within training folds. Predict on new compositions with predict.}
\examples{
\donttest{
# coda_pls-01: Fit one supervised latent component
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("pls", quietly = TRUE)) print(coda_pls(x, y,
    ncomp = 1)) else message("Optional dependency unavailable: pls")
})
}
\donttest{
# coda_pls-02: Fit two components in four-part data
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("pls", quietly = TRUE)) print(coda_pls(x4, y,
    ncomp = 2)) else message("Optional dependency unavailable: pls")
})
}
\donttest{
# coda_pls-03: Predict held-out continuous responses
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("pls", quietly = TRUE)) {
    f <- coda_pls(x[1:40, ], y[1:40], ncomp = 1)
    print(predict(f, x[41:60, ]))
  } else {
    message("Optional dependency unavailable: pls")
  }
})
}
}
