\name{coda_predict}
\alias{coda_predict}
\title{Predict using a fitted compositional model}
\description{Predict using a fitted compositional model.}
\usage{
coda_predict(object, newdata, ...)
}
\arguments{
  \item{object}{Fitted object of the class required by this function.}
  \item{newdata}{New positive compositions or metadata, depending on fitted class.}
  \item{...}{Arguments for the fitted predict method.}
}
\value{Prediction on the scale supported by the fitted class.}
\details{Scalar models receive new compositions and optional ordinary covariates through data. Composition-response models receive new metadata. Logistic-normal and coordinate-wise mixed models return centers by default; Dirichlet and multinomial return means.}
\examples{
# coda_predict-01: Predict new scalar responses
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_predict(coda_lm(x,y),x[1:4,]))
})

# coda_predict-02: Predict adjusted composition centers
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_predict(coda_logistic_regression(x,d,~dose),data.frame(dose=c(.2,.8))))
})

# coda_predict-03: Predict probabilities from binary GLM
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_predict(coda_glm(x,binary),x[1:4,]))
})
}
