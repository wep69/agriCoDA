\name{coda_center}
\alias{coda_center}
\title{Aitchison center}
\description{Aitchison center.}
\usage{
coda_center(x, total = 1)
}
\arguments{
  \item{x}{Strictly positive numeric input or compositional object.}
  \item{total}{Positive closure constant.}
}
\value{Named numeric vector.}
\details{Closed componentwise geometric means, not arithmetic mean proportions.}
\examples{
# coda_center-01: Summarize a set of soil profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_center(x, total=100))
})

# coda_center-02: Compare treatment-specific relative centers
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(lapply(split(seq_len(nrow(x)), d$trt), function(i) coda_center(x[i, ])))
})

# coda_center-03: Contrast center with arithmetic proportions
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(rbind(geometric=coda_center(x4), arithmetic=colMeans(coda_close(x4))))
})
}
