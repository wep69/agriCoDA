\name{coda_logcontrast}
\alias{coda_logcontrast}
\title{Log-contrast regression}
\description{Log-contrast regression.}
\usage{
coda_logcontrast(x, y, data = NULL, rhs = ~1, basis = NULL)
}
\arguments{
  \item{x}{Positive named composition rows, except where the fitted function explicitly allows zeros.}
  \item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{data}{Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion.}
  \item{rhs}{Explicit one-sided formula using columns of data; no dot or offsets.}
  \item{basis}{Named orthonormal ILR basis, or NULL for default Helmert basis.}
}
\value{Same object as coda_lm.}
\details{Alias for ordinary linear log-contrast regression. Coefficients sum to zero and are invariant to common positive rescaling.}
\examples{
# coda_logcontrast-01: Estimate a zero-sum coefficient vector
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_logcontrast(x,y)$part_coefficients)
})

# coda_logcontrast-02: Include an ordinary covariate
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_logcontrast(x,y,d,~dose)$part_coefficients)
})

# coda_logcontrast-03: Predict a two-part allocation response
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_logcontrast(two,seq_len(nrow(two))+two[,1]); print(predict(f,two))
})
}
