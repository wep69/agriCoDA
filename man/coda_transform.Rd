\name{coda_transform}
\alias{coda_transform}
\title{Create a reusable transformation specification}
\description{Create a reusable transformation specification.}
\usage{
coda_transform(x, method = c("ilr", "clr", "alr", "plr", "alpha", "chipower",
    "weighted_ilr", "weighted_clr"),
  basis = NULL, denominator = NULL, power = NULL, weights = NULL)
}
\arguments{
  \item{x}{Numeric input or compositional object; zeros only for positive power alternatives.}
  \item{method}{Transformation name.}
  \item{basis}{Optional ILR or alpha basis.}
  \item{denominator}{Required ALR reference part; NULL otherwise.}
  \item{power}{Alpha or ChiPower parameter; NULL for other methods.}
  \item{weights}{Positive named weights for weighted methods; NULL otherwise.}
}
\value{S3 agri_coda_transform list containing coordinates, part order, basis or reference and closure constant.}
\details{Retain the specification and apply it unchanged to new data. Power, masses, translation, weights and bases are frozen where applicable.}
\examples{
# coda_transform-01: Freeze an ILR representation
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_transform(x,"ilr")$coordinates))
})

# coda_transform-02: Freeze an ALR denominator
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_transform(x,"alr",denominator="C")$coordinates))
})

# coda_transform-03: Fit a zero-compatible positive alpha transformation
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_transform(xz,"alpha",power=.5)$coordinates))
})
}
