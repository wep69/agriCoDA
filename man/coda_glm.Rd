\name{coda_glm}
\alias{coda_glm}
\title{Generalized log-contrast regression}
\description{Generalized log-contrast regression.}
\usage{
coda_glm(x, y, family = stats::binomial(), data = NULL, rhs = ~1, basis = NULL)
}
\arguments{
  \item{x}{Positive named composition rows, except where the fitted function explicitly allows zeros.}
  \item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{family}{R family object for a supported scalar response.}
  \item{data}{Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion.}
  \item{rhs}{Explicit one-sided formula using columns of data; no dot or offsets.}
  \item{basis}{Named orthonormal ILR basis, or NULL for default Helmert basis.}
}
\value{Fitted agri_coda_reg with glm backend and coefficients on the link scale.}
\details{Independent scalar responses; binary, Poisson, Gaussian, Gamma and quasi families. Binary response is 0/1; no grouped trials, offsets or weights. Check separation and overdispersion.}
\examples{
# coda_glm-01: Model binary disease occurrence
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_glm(x,binary)$part_coefficients)
})

# coda_glm-02: Model counts with a Poisson link
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_glm(x,counts[,1],family=poisson())$part_coefficients)
})

# coda_glm-03: Model positive mass with Gamma log link
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_glm(x,exp(y/3),family=Gamma(link="log"))$part_coefficients)
})
}
