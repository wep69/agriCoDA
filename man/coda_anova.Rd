\name{coda_anova}
\alias{coda_anova}
\title{Analysis of variance or deviance for compositional models}
\description{Analysis of variance or deviance for compositional models.}
\usage{
coda_anova(object, test = c("Pillai", "Wilks", "Hotelling-Lawley", "Roy"))
}
\arguments{
  \item{object}{Fitted object of the class required by this function.}
  \item{test}{Multivariate test statistic; Pillai by default.}
}
\value{List with test table or coordinate-specific tables.}
\details{Fixed independent models use sequential tests; coordinate-wise mixed models use approximate marginal F with Holm adjustment across non-intercept terms and coordinates. No joint mixed inference.}
\examples{
# coda_anova-01: Analyze continuous yield
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_anova(coda_lm(x,y))$table)
})

# coda_anova-02: Analyze binary response deviance
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_anova(coda_glm(x,binary))$table)
})

# coda_anova-03: Analyze joint compositional response
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_anova(coda_logistic_regression(x,d,~trt))$table)
})
}
