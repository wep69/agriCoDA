\name{coda_select_alr}
\alias{coda_select_alr}
\title{Rank candidate ALR denominators}
\description{Rank candidate ALR denominators.}
\usage{
coda_select_alr(x)
}
\arguments{
  \item{x}{Strictly positive compositions with at least three rows and nonconstant geometry.}
}
\value{Best denominator and ranking.}
\details{Minimizes rescaled distance stress against ordinary Aitchison geometry; ties use Procrustes and denominator log variance. In-sample descriptive selection only.}
\examples{
# coda_select_alr-01: Rank references for soil profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_select_alr(x)$ranking)
})

# coda_select_alr-02: Rank references for four-component profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_select_alr(x4)$ranking)
})

# coda_select_alr-03: Assess stability under row rescaling
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_select_alr(x*seq_len(nrow(x)))$ranking)
})
}
