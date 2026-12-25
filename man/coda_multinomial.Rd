\name{coda_multinomial}
\alias{coda_multinomial}
\title{Multinomial regression for compositional counts}
\description{Multinomial regression for compositional counts.}
\usage{
coda_multinomial(y, data, rhs = ~1, total = 1, maxit = 200L)
}
\arguments{
  \item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{data}{Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion.}
  \item{rhs}{Explicit one-sided formula using columns of data; no dot or offsets.}
  \item{total}{Positive closure total for returned compositions.}
  \item{maxit}{Maximum multinomial optimization iterations.}
}
\value{agri_coda_response with nnet multinom backend.}
\details{Nonnegative integer counts with positive row totals; sampling zeros allowed. All categories observed in training. Conditional multinomial likelihood, not Dirichlet-multinomial or zero-inflated.}
\examples{
\donttest{
# coda_multinomial-01: Model original category counts by treatment
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("nnet", quietly = TRUE)) {
    f <- coda_multinomial(counts, d, ~trt)
    print(head(predict(f, d)))
  } else {
    message("Optional dependency unavailable: nnet")
  }
})
}
\donttest{
# coda_multinomial-02: Model category probabilities across doses
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("nnet", quietly = TRUE)) {
    f <- coda_multinomial(counts, d, ~dose, total = 100)
    print(head(predict(f, d)))
  } else {
    message("Optional dependency unavailable: nnet")
  }
})
}
\donttest{
# coda_multinomial-03: Retain sampling zeros in count responses
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("nnet", quietly = TRUE)) {
    a <- counts
    a[1:5, 1] <- 0
    f <- coda_multinomial(a, d, ~1)
    print(head(predict(f, d)))
  } else {
    message("Optional dependency unavailable: nnet")
  }
})
}
}
