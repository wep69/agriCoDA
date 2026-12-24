\name{coda_allometry}
\alias{coda_allometry}
\alias{predict.agri_coda_allometry}
\title{Descriptive loglinear size-shape allometry}
\description{Descriptive loglinear size-shape allometry.}
\usage{
coda_allometry(x, basis = NULL, total = 1)
\method{predict}{agri_coda_allometry}(object, newdata, ...)
}
\arguments{
  \item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{basis}{Named orthonormal ILR basis or NULL for default Helmert.}
  \item{total}{Positive closure total.}
  \item{object}{Fitted object of the corresponding class.}
  \item{newdata}{New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate.}
  \item{...}{Additional graphics or prediction arguments.}
}
\value{Coefficients, residuals and shape slopes; predict returns relative shape.}
\details{Regresses ILR shape on log geometric mean size; log measurement slopes sum to D. No causal or errors-in-variables interpretation.}
\examples{
# coda_allometry-01: Model relative shape against geometric size
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_allometry(x); print(f$shape_slopes)
})

# coda_allometry-02: Analyze Iris morphology descriptively
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_allometry(as.matrix(datasets::iris[,1:4])); print(f$shape_slopes)
})

# coda_allometry-03: Predict shape at two hypothetical positive sizes
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_allometry(x4); print(predict(f,c(1,2)))
})
}
