\name{coda_close}
\alias{coda_close}
\title{Close a composition}
\description{Close a composition.}
\usage{
coda_close(x, total = 1)
}
\arguments{
  \item{x}{Nonnegative finite numeric input or compositional object.}
  \item{total}{Positive closure constant.}
}
\value{Matrix with rows summing to total, up to floating point rounding.}
\details{Rows are scaled by their maxima before normalization. All-zero rows and unrepresentable underflow are rejected.}
\examples{
# coda_close-01: Close raw masses to percentages
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_close(x, 100)))
})

# coda_close-02: Convert two-part amounts to fractions
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_close(two))
})

# coda_close-03: Check scale invariance of closure
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  stopifnot(isTRUE(all.equal(coda_close(x), coda_close(x * seq_len(nrow(x))))))
})
}
