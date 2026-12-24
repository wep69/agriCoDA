\name{coda_select_parts}
\alias{coda_select_parts}
\title{Training-only part screening}
\description{Training-only part screening.}
\usage{
coda_select_parts(x,
  min_prevalence=0,
  min_mean=0,
  max_parts=NULL,
  delta=NULL,
  mechanism=NULL)
}
\arguments{
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{min_prevalence}{Minimum fraction of rows in which a part is positive (0 to 1). All-zero parts are excluded.}
  \item{min_mean}{Minimum arithmetic mean relative abundance in the original closed composition (0 to 1).}
  \item{max_parts}{Optional maximum retained parts, ranked by CLR variance within the prevalence-filtered training data.}
  \item{delta}{Optional fixed positive replacement fraction on unit closure. Required with explicit mechanism if using logratios on zeros.}
  \item{mechanism}{Explicit zero mechanism: rounded or sampling. Structural zeros are not supported by replacement.}
}
\value{A list with retained names, selection table and criteria.}
\details{Prevalence and mean relative abundance are measured before subcomposition. Optional ranking uses CLR variance after explicit zero treatment. No supervised inference.}
\examples{
\donttest{
# coda_select_parts-01: Screen low-prevalence components
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_select_parts(xz,min_prevalence=.98)$table)
})
}

\donttest{
# coda_select_parts-02: Rank four-part profiles and retain three
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_select_parts(x4,max_parts=3)$table)
})
}

\donttest{
# coda_select_parts-03: Apply relative abundance screening
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_select_parts(x4,min_mean=.1)$table)
})
}
}
