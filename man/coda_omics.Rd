\name{coda_omics}
\alias{coda_omics}
\title{Store raw omics measurements and library totals}
\description{Store raw omics measurements and library totals.}
\usage{
coda_omics(x,
  metadata=NULL,
  type=c("counts","intensity"))
}
\arguments{
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{metadata}{Optional data frame aligned to samples; no automatic matching.}
  \item{type}{Counts (integer raw observations) or intensity.}
}
\value{An agri_coda_omics object with counts/intensity and metadata.}
\details{No normalization or zero replacement. Totals are observed measurement totals, not estimates of absolute biological abundance.}
\examples{
\donttest{
# coda_omics-01: Retain sequencing counts and metadata
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_omics(counts,metadata=d,type="counts"))
})
}

\donttest{
# coda_omics-02: Store continuous intensity profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_omics(x4,metadata=d,type="intensity"))
})
}

\donttest{
# coda_omics-03: Audit the impact of sampling zeros without replacement
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  a<-counts; a[1:5,1]<-0; print(coda_omics(a,type="counts"))
})
}
}
