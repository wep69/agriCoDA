\name{coda_select_balances}
\alias{coda_select_balances}
\title{Rank prespecified balances using selection CV}
\description{Rank prespecified balances using selection CV.}
\usage{
coda_select_balances(x,
  y,
  candidates,
  folds=NULL,
  k=5L,
  group=NULL,
  complexity=0,
  penalties=NULL,
  seed=123L)
}
\arguments{
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{candidates}{Named list of prespecified balances (numerator and denominator character vectors), or named model configurations for nested CV, as appropriate.}
  \item{folds}{Optional exhaustive, disjoint test-fold partition, each with train and test indices.}
  \item{k}{Number of folds or clusters, depending on function.}
  \item{group}{Row-aligned independent group identifiers; NULL means individual rows for resampling. For differential analysis, two group labels.}
  \item{complexity}{Nonnegative penalty per included part in the balance objective, in squared outcome units.}
  \item{penalties}{Nonnegative additive costs aligned to prespecified candidates, in squared outcome units.}
  \item{seed}{Integer seed, or NULL to use current RNG state.}
}
\value{A balance-learning object with ranking, chosen balance, fitted line and folds.}
\details{Gaussian response only. Objective is pooled CV MSE plus complexity times size plus prespecified penalty. Candidate CV is for selection, not independent performance. Candidates must be prespecified before seeing outcomes.}
\examples{
\donttest{
# coda_select_balances-01: Compare prespecified ratios using independent folds
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_select_balances(x,y,balances,k=3)$ranking)
})
}

\donttest{
# coda_select_balances-02: Preserve complete groups during selection
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_select_balances(x,y,balances,k=3,group=d$block)$ranking)
})
}

\donttest{
# coda_select_balances-03: Penalize larger balances and a prespecified scientific constraint
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_select_balances(x,y,balances,k=3,complexity=.1,penalties=c(0,.1,.2))$ranking)
})
}
}
