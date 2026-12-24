\name{coda_heatmap}
\alias{coda_heatmap}
\title{Heatmap of compositional variation or coordinates}
\description{Heatmap of compositional variation or coordinates.}
\usage{
coda_heatmap(x, method = c("variation", "rho", "clr"),
  cluster = TRUE, ...)
}
\arguments{
  \item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{method}{Variation matrix, CLR-based rho or CLR data.}
  \item{cluster}{Logical; reorder by hierarchical clustering of matrix profiles.}
  \item{...}{Additional arguments passed to the graphics or backend method.}
}
\value{Invisibly, the plotted matrix or matrix and ordering.}
\details{No automatic scaling. Symmetric matrices share one row and column order. Undefined rho entries are rejected. Matrix-profile clustering is descriptive, not a test of association.}
\examples{
# coda_heatmap-01: Display logratio variation
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  coda_heatmap(x,method="variation")
})

# coda_heatmap-02: Display CLR proportionality without reordering
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  coda_heatmap(x4,method="rho",cluster=FALSE)
})

# coda_heatmap-03: Inspect CLR covariance
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  coda_heatmap(x4,method="clr")
})
}
