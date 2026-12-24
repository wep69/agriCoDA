\name{coda_omics_filter}
\alias{coda_omics_filter}
\title{Filter omics parts without losing raw totals}
\description{Filter omics parts without losing raw totals.}
\usage{
coda_omics_filter(object,
  min_prevalence=0.1,
  min_mean=0,
  max_parts=NULL,
  delta=NULL,
  mechanism=NULL)
}
\arguments{
  \item{object}{Fitted agriCoDA model or omics object appropriate to the function.}
  \item{min_prevalence}{Minimum fraction of rows in which a part is positive (0 to 1). All-zero parts are excluded.}
  \item{min_mean}{Minimum arithmetic mean relative abundance in the original closed composition (0 to 1).}
  \item{max_parts}{Optional maximum retained parts, ranked by CLR variance within the prevalence-filtered training data.}
  \item{delta}{Optional fixed positive replacement fraction on unit closure. Required with explicit mechanism if using logratios on zeros.}
  \item{mechanism}{Explicit zero mechanism: rounded or sampling. Structural zeros are not supported by replacement.}
}
\value{Filtered raw data, original and retained totals, metadata and selection record.}
\details{Errors if a row loses all mass; never silently drops a row. Fit filtering within training folds for prediction.}
\examples{
\donttest{
# coda_omics_filter-01: Screen intensity profiles by abundance
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_omics_filter(coda_omics(x4,type="intensity"),min_mean=.1))
})
}

\donttest{
# coda_omics_filter-02: Screen counts by prevalence and maximum size
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_omics_filter(coda_omics(counts),min_prevalence=.9,max_parts=2))
})
}

\donttest{
# coda_omics_filter-03: Declare sampling-zero replacement when filtering
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  a<-counts; a[1:5,1]<-0; print(coda_omics_filter(coda_omics(a),delta=.001,mechanism="sampling"))
})
}
}
