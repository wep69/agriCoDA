\name{coda_discriminant}
\alias{coda_discriminant}
\alias{predict.agri_coda_discriminant}
\title{Discriminant analysis of compositions}
\description{Discriminant analysis of compositions.}
\usage{
coda_discriminant(x, group, method = c("lda", "qda"),
  basis = NULL, prior = NULL)
\method{predict}{agri_coda_discriminant}(object, newdata, ...)
}
\arguments{
  \item{newdata}{New positive compositions with matching part names and order.}
  \item{...}{Additional backend arguments, where supported.}
  \item{object}{Fitted object.}
  \item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{group}{Group labels aligned with rows; missing labels are not permitted.}
  \item{method}{Linear or quadratic discriminant analysis.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
  \item{prior}{Positive class probabilities summing to one, in factor-level order; NULL uses observed frequencies.}
}
\value{An agri_coda_discriminant object with transform, backend and class metadata. predict returns backend classes and posterior probabilities.}
\details{Requires MASS. Full within-group covariance rank is mandatory (pooled for LDA; per class for QDA). No automatic regularization or model selection. Apparent classification is not validated prediction.}
\examples{
\donttest{
# coda_discriminant-01: Classify treatment labels with pooled covariance
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("MASS", quietly = TRUE)) print(coda_discriminant(x, d$trt,
    method = "lda")) else message("Optional dependency unavailable: MASS")
})
}
\donttest{
# coda_discriminant-02: Allow class-specific covariance matrices
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("MASS", quietly = TRUE)) print(coda_discriminant(x, d$trt,
    method = "qda")) else message("Optional dependency unavailable: MASS")
})
}
\donttest{
# coda_discriminant-03: Predict held-out class probabilities
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("MASS", quietly = TRUE)) {
    f <- coda_discriminant(x[1:45, ], d$trt[1:45])
    print(predict(f, x[46:60, ]))
  } else {
    message("Optional dependency unavailable: MASS")
  }
})
}
}
