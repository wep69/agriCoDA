\name{coda_manova}
\alias{coda_manova}
\title{Joint tests for multivariate linear models}
\description{Joint tests for multivariate linear models.}
\usage{
coda_manova(object, test = c("Pillai", "Wilks", "Hotelling-Lawley", "Roy"))
}
\arguments{
  \item{object}{Fitted object of the class required by this function.}
  \item{test}{Multivariate test statistic; Pillai by default.}
}
\value{List with sequential test table and test description.}
\details{Joint independent Gaussian ILR model only. Type I tests are order dependent in nonorthogonal designs. Two-part responses use ordinary F. Coordinate-wise mixed models are refused.}
\examples{
# coda_manova-01: Use Pillai for a treatment model
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_manova(coda_logistic_regression(x,d,~trt),"Pillai")$table)
})

# coda_manova-02: Use Wilks for a blocked treatment model
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_manova(coda_logistic_regression(x,d,~block+trt),"Wilks")$table)
})

# coda_manova-03: Handle a two-part response as univariate F
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_manova(coda_logistic_regression(x[,1:2],d,~trt))$table)
})
}
