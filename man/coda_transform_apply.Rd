\name{coda_transform_apply}
\alias{coda_transform_apply}
\title{Apply a transformation to new data}
\description{Apply a transformation to new data.}
\usage{
coda_transform_apply(object, newdata)
}
\arguments{
  \item{object}{Fitted agri_coda_transform object.}
  \item{newdata}{Numeric input with identical part names and order; zeros allowed only for supported positive powers.}
}
\value{Numeric coordinate matrix.}
\details{Reuses all fitted parameters, including ChiPower masses and translation, and weighted bases; does not refit anything.}
\examples{
# coda_transform_apply-01: Apply frozen ILR to held-out profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  t <- coda_transform(x[1:40, ])
  print(head(coda_transform_apply(t, x[41:60, ])))
})

# coda_transform_apply-02: Keep a training ALR reference fixed
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  t <- coda_transform(x[1:40, ], "alr", denominator = "B")
  print(head(coda_transform_apply(t, x[41:60, ])))
})

# coda_transform_apply-03: Reuse training ChiPower masses on new observations
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  t <- coda_transform(x[1:40, ], "chipower", power = .5)
  print(head(coda_transform_apply(t, x[41:60, ])))
})
}
