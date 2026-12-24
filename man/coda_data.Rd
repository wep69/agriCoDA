\name{coda_data}
\alias{coda_data}
\title{Construct a compositional data object}
\description{Construct a compositional data object.}
\usage{
coda_data(data, parts = NULL, units = NULL, total = 1)
}
\arguments{
  \item{data}{Numeric matrix, named numeric vector or data frame.}
  \item{parts}{Character vector of selected part columns; other columns are retained as metadata.}
  \item{units}{Optional common physical unit; no conversion is performed.}
  \item{total}{Positive closure constant.}
}
\value{An S3 agri_coda_data list containing original measurements, original totals, closed composition, part names, metadata and audit information.}
\details{Preserves the measured scale before closure. Nonnegative finite values and at least two parts are required. Missing values and all-zero rows are rejected. Zeros are retained, not imputed. Units and scientific relevance of ratios must be established by the user.}
\examples{
# coda_data-01: Preserve soil sample identifiers and original masses
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_data(data.frame(id=1:nrow(x), x), colnames(x), units="g", total=100))
})

# coda_data-02: Represent a two-part allocation
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_data(two, units="g"))
})

# coda_data-03: Retain observed rounded zeros without replacing them
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_data(xz)$raw[1:3, ])
})
}
