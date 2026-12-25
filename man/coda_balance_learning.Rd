\name{coda_balance_learning}
\alias{coda_balance_learning}
\alias{predict.agri_coda_balance_learning}
\title{Greedy learning of an interpretable balance}
\description{Greedy learning of an interpretable balance.}
\usage{
coda_balance_learning(x,
  y,
  max_size=min(4L,ncol(.coda_matrix(x))),
  complexity=0,
  allowed_numerator=NULL,
  allowed_denominator=NULL,
  max_candidates=50000L)
\method{predict}{agri_coda_balance_learning}(object, newdata, ...)
}
\arguments{
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{max_size}{Maximum number of parts in a learned balance.}
  \item{complexity}{Nonnegative penalty per included part in the balance objective, in squared outcome units.}
  \item{allowed_numerator}{Optional set of parts permitted in the numerator.}
  \item{allowed_denominator}{Optional set of parts permitted in the denominator.}
  \item{max_candidates}{Maximum candidate budget; exceeding it raises an error.}
  \item{object}{Fitted agriCoDA model or omics object appropriate to the function.}
  \item{newdata}{New raw observations with the original part names and order.}
  \item{...}{Arguments passed to coda_ml for wrappers; predict methods use no additional arguments.}
}
\value{A balance-learning object with selected groups, coefficients and greedy path.}
\details{Gaussian response only. Starts with ordered pairs and greedily adds one part per step. Objective uses training MSE plus complexity penalty. Use nested CV to tune size or complexity. Not a global search or selbal/codacore implementation.}
\examples{
\donttest{
# coda_balance_learning-01: Learn a simple pair of components
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_balance_learning(x, y, max_size = 2)$balance)
})
}
\donttest{
# coda_balance_learning-02: Allow a three-part ratio with complexity penalty
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_balance_learning(x4, y, max_size = 3, complexity = .02)$path)
})
}
\donttest{
# coda_balance_learning-03: Constrain scientific numerator and denominator sets
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_balance_learning(x4, y, max_size = 3, allowed_numerator = c("A", "C"),
    allowed_denominator = c("B", "D"))$balance)
})
}
}
