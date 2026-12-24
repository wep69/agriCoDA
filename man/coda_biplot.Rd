\name{coda_biplot}
\alias{coda_biplot}
\title{Compositional covariance biplot}
\description{Compositional covariance biplot.}
\usage{
coda_biplot(object, axes = c(1L, 2L), scaling = 0.5,
  group = NULL, labels = TRUE)
}
\arguments{
  \item{object}{Fitted object returned by the indicated fitting function.}
  \item{axes}{Two distinct retained principal axes.}
  \item{scaling}{Singular value allocation to row scores in [0,1].}
  \item{group}{Group labels aligned with rows; missing labels are not permitted.}
  \item{labels}{Logical; draw part names.}
}
\value{Invisibly, the plotted scores and part vectors.}
\details{Classical PCA only. Row and part coordinates reconstruct the rank-two centered CLR matrix; differences between part vectors describe logratio contrasts. Equal aspect ratio, no arbitrary arrow magnification. Colors identify supplied groups in factor order.}
\examples{
# coda_biplot-01: Use symmetric scaling
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  coda_biplot(coda_pca(x),scaling=.5)
})

# coda_biplot-02: Emphasize row scores and display treatment labels
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  coda_biplot(coda_pca(x),scaling=1,group=d$trt,labels=FALSE)
})

# coda_biplot-03: Inspect a different pair of axes in four parts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  coda_biplot(coda_pca(x4),axes=c(2,3),scaling=0)
})
}
