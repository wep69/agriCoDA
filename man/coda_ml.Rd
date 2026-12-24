\name{coda_ml}
\alias{coda_ml}
\alias{predict.agri_coda_ml}
\title{Fit a frozen compositional learning workflow}
\description{Fit a frozen compositional learning workflow.}
\usage{
coda_ml(x,
  y,
  method=c("ridge","logcontrast","balance","random_forest","xgboost","svm"),
  family=c("gaussian","binomial"),
  transform=c("ilr","clr","alr","alpha","chipower"),
  power=0.5,
  denominator=NULL,
  filter=list(),
  delta=NULL,
  mechanism=NULL,
  params=list(),
  seed=123L)
\method{predict}{agri_coda_ml}(object, newdata, ...)
}
\arguments{
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{method}{Method from the stated choices; unsupervised clustering accepts ward, kmeans, pam, complete or average.}
  \item{family}{Gaussian continuous outcome or binomial binary outcome.}
  \item{transform}{Frozen feature representation: ILR, CLR, ALR, alpha or ChiPower. Direct balance/logcontrast require the default ILR label and operate on parts.}
  \item{power}{Power for alpha or ChiPower transformation.}
  \item{denominator}{Named ALR reference part, retained during training screening.}
  \item{filter}{Named list of min_prevalence, min_mean and/or max_parts; learned in each training fold.}
  \item{delta}{Optional fixed positive replacement fraction on unit closure. Required with explicit mechanism if using logratios on zeros.}
  \item{mechanism}{Explicit zero mechanism: rounded or sampling. Structural zeros are not supported by replacement.}
  \item{params}{Named backend hyperparameters; see Details and methods registry.}
  \item{seed}{Integer seed, or NULL to use current RNG state.}
  \item{object}{Fitted agriCoDA model or omics object appropriate to the function.}
  \item{newdata}{New raw observations with the original part names and order.}
  \item{...}{Arguments passed to coda_ml for wrappers; predict methods use no additional arguments.}
}
\value{An agri_coda_ml model with training recipe and fitted engine.}
\details{Ridge supports Gaussian and binary outcomes; direct logcontrast and balance are Gaussian only. Ranger, xgboost, e1071 optional. Parameters: ridge lambda; logcontrast lambda, alpha, tol, maxit; balance max_size, complexity, allowed_numerator, allowed_denominator, max_candidates; forest num.trees, mtry, min.node.size, max.depth; boosting nrounds, max_depth, eta, min_child_weight, subsample, colsample_bytree, lambda, alpha; SVM cost, gamma, epsilon, kernel. No external preprocessing or built-in tuning. Predict on original raw parts.}
\examples{
\donttest{
# coda_ml-01: Fit continuous ridge prediction
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_ml(x,y,method="ridge"); print(head(predict(f,x)))
})
}

\donttest{
# coda_ml-02: Fit binary ridge prediction
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_ml(x,binary,family="binomial"); print(head(predict(f,x)))
})
}

\donttest{
# coda_ml-03: Use a power transformation for boundary observations
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_ml(xz,y,transform="alpha",power=.5); print(head(predict(f,xz)))
})
}
}
