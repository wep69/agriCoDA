\name{coda_experiment}
\alias{coda_experiment}
\title{Fit a model respecting the specified experimental design}
\description{Fit a model respecting the specified experimental design.}
\usage{
coda_experiment(y, design, basis = NULL, total = 1)
}
\arguments{
  \item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{design}{Validated agri_coda_design object.}
  \item{basis}{Named orthonormal ILR basis, or NULL for default Helmert basis.}
  \item{total}{Positive closure total for returned compositions.}
}
\value{Joint agri_coda_response for fixed designs or agri_coda_mixed for splitplot and repeated.}
\details{Fixed-effects designs fit Gaussian ILR errors jointly; mixed designs fit coordinate-wise. No silent simplification of strata.}
\examples{
# coda_experiment-01: Fit a completely randomized experiment
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_experiment(x,coda_design(d,"DIC","trt","id")))
})

# coda_experiment-02: Adjust treatment for complete blocks
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_experiment(x,coda_design(d,"DBC","trt","id",block="block")))
})

# coda_experiment-03: Estimate factorial main effects and interaction
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_experiment(x,coda_design(dfact,"factorial",c("a","b"),"id",block="block")))
})
}
