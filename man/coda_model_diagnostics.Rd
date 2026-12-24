\name{coda_model_diagnostics}
\alias{coda_model_diagnostics}
\title{Exploratory model diagnostics}
\description{Exploratory model diagnostics.}
\usage{
coda_model_diagnostics(object)
}
\arguments{
  \item{object}{Fitted object of the class required by this function.}
}
\value{List with residuals and applicable marginal tests, leverage, distance or dispersion diagnostics.}
\details{Shapiro tests are marginal, adjusted by Holm; they do not establish joint normality. GLM uses Pearson dispersion, not Shapiro tests. Mixed-model covariance and convergence require backend inspection.}
\examples{
# coda_model_diagnostics-01: Inspect scalar influence diagnostics
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_model_diagnostics(coda_lm(x,y))$cooks_distance)
})

# coda_model_diagnostics-02: Inspect binary model Pearson dispersion
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_model_diagnostics(coda_glm(x,binary))$pearson_dispersion)
})

# coda_model_diagnostics-03: Inspect joint ILR residual covariance
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_model_diagnostics(coda_logistic_regression(x,d,~trt))$residual_covariance)
})
}
