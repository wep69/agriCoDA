\name{coda_zero_censored}
\alias{coda_zero_censored}
\title{Detection-limit multiplicative replacement}
\description{Detection-limit multiplicative replacement.}
\usage{
coda_zero_censored(x, detection_limit, known_total, fraction = 0.65,
  total = .total_of(x))
}
\arguments{
  \item{x}{Raw nonnegative measured values; zero marks left censoring.}
  \item{detection_limit}{Named vector or same-dimension named matrix of limits in the raw measurement unit. Positive at zeros.}
  \item{known_total}{Known positive total in raw unit, scalar or per row.}
  \item{fraction}{Strictly between zero and one.}
  \item{total}{Output closure constant.}
}
\value{Preprocessing object with censored positions and settings.}
\details{Assigns fraction times detection limit divided by known total, then rescales observed positive parts proportionally. Observed absolute amounts can change. Not censored likelihood or EM.}
\examples{
# coda_zero_censored-01: Use a known total and a single detection limit
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_zero_censored(c(A = 2, B = 0, C = 7), c(A = 0, B = 1, C = 0), 10)$composition)
})

# coda_zero_censored-02: Compare a lower replacement fraction
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_zero_censored(c(A = 2, B = 0, C = 7), c(A = 0, B = 1, C = 0), 10,
    fraction = .3)$composition)
})

# coda_zero_censored-03: Use row-specific limits and totals
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  a <- rbind(c(A = 2, B = 0, C = 7), c(A = 0, B = 5, C = 4))
  dl <- rbind(c(A = 0, B = 1, C = 0), c(A = 1, B = 0, C = 0))
  print(coda_zero_censored(a, dl, c(10, 10), total = 100)$composition)
})
}
