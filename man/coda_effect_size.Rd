\name{coda_effect_size}
\alias{coda_effect_size}
\title{Aitchison effect size between compositions}
\description{Aitchison effect size between compositions.}
\usage{
coda_effect_size(x, y)
}
\arguments{
  \item{x}{Positive named composition rows, except where the fitted function explicitly allows zeros.}
  \item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
}
\value{List with distances, CLR differences, centered relative changes and unit-closed perturbations.}
\details{Aligned strictly positive compositions. Distance is a magnitude, not a signed or causal effect. Relative change is centered by geometric mean; it is not raw partwise fold change.}
\examples{
# coda_effect_size-01: Compare two treatment centers
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_effect_size(coda_center(x[d$trt=="a",]),coda_center(x[d$trt=="b",])))
})

# coda_effect_size-02: Compare paired positive profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_effect_size(x[1:3,],x[4:6,])$distance)
})

# coda_effect_size-03: Check zero distance for proportional amounts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_effect_size(x,2*x)$distance)
})
}
