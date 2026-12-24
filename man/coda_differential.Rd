\name{coda_differential}
\alias{coda_differential}
\title{Two-group relative differential logratio tests}
\description{Two-group relative differential logratio tests.}
\usage{
coda_differential(x,
  group,
  reference,
  parts=NULL,
  delta=NULL,
  mechanism=NULL,
  adjust="BH",
  level=0.95)
}
\arguments{
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{group}{Row-aligned independent group identifiers; NULL means individual rows for resampling. For differential analysis, two group labels.}
  \item{reference}{Prespecified character vector of reference parts, disjoint from targets.}
  \item{parts}{Optional prespecified target parts, excluding reference parts.}
  \item{delta}{Optional fixed positive replacement fraction on unit closure. Required with explicit mechanism if using logratios on zeros.}
  \item{mechanism}{Explicit zero mechanism: rounded or sampling. Structural zeros are not supported by replacement.}
  \item{adjust}{Multiplicity adjustment accepted by stats::p.adjust.}
  \item{level}{Marginal confidence level strictly between zero and one.}
}
\value{Table with logratio differences, ratios of geometric ratios, marginal intervals, p-values, adjusted p-values and status.}
\details{Welch tests comparing the second factor level to the first. Prespecify stable reference and targets independently of outcomes. Independent rows only; no absolute abundance claim. Not ANCOM-BC or ALDEx2.}
\examples{
\donttest{
# coda_differential-01: Compare independent groups relative to C
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_differential(x,g2,reference="C")$table)
})
}

\donttest{
# coda_differential-02: Use a multi-part reference with four-component input
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_differential(x4,g2,reference=c("C","D"),adjust="holm")$table)
})
}

\donttest{
# coda_differential-03: Use explicitly rounded-zero input
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_differential(xz,g2,reference="C",delta=.005,mechanism="rounded")$table)
})
}
}
