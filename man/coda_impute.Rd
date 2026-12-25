\name{coda_impute}
\alias{coda_impute}
\title{Reference logratio imputation of missing parts}
\description{Reference logratio imputation of missing parts.}
\usage{
coda_impute(x, reference, total = .total_of(x))
}
\arguments{
  \item{x}{Numeric matrix with NA, no zeros, at least one positive observed part per row.}
  \item{reference}{Single positive composition with identical part names and order; estimate using training data only.}
  \item{total}{Positive output closure constant.}
}
\value{Preprocessing object with imputed composition and missing positions.}
\details{Aligns reference logratios to geometric mean of observed parts. Preserves observed ratios. Deterministic baseline; does not represent imputation uncertainty or MNAR mechanism.}
\examples{
# coda_impute-01: Impute one missing part using a declared reference
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(head(coda_impute(xm, c(A = 2, B = 3, C = 5))$composition))
})

# coda_impute-02: Use a distinct reference to assess dependence on its ratios
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(head(coda_impute(xm, c(A = 4, B = 3, C = 3))$composition))
})

# coda_impute-03: Preserve observed ratios after imputing a four-part profile
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  a <- x4
  a[1, 4] <- NA
  p <- coda_impute(a, c(A = 2, B = 3, C = 4, D = 5))
  print(p$composition[1, 1] / p$composition[1, 2])
  print(a[1, 1] / a[1, 2])
})
}
