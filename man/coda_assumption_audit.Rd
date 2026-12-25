\name{coda_assumption_audit}
\alias{coda_assumption_audit}
\title{Audit compositional assumptions}
\description{Audit compositional assumptions with explicit assumptions and reproducibility metadata.}
\usage{
coda_assumption_audit(x, data = NULL, design = NULL, sensitivity = NULL)
}
\arguments{
\item{x}{Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling.}
\item{data}{Complete aligned metadata data frame, or NULL when not needed.}
\item{design}{Optional validated coda_design object aligned with x.}
\item{sensitivity}{Optional sensitivity result.}
}
\details{Screens zeros, invalid values, sample dimension and experimental structure. Supply a coda_design object; if data also supplied it must match the validated design metadata. Cannot certify independence, model fit or causal interpretation.}
\value{List containing estimates, draws or scenario results and audit metadata.}
\examples{
\donttest{
# coda_assumption_audit-01: Identify zeros before transformation
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_assumption_audit(xz))
})
}
\donttest{
# coda_assumption_audit-02: Record complete-block design
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_assumption_audit(x, design = coda_design(d, "DBC", "trt", "id", block = "block")))
})
}
\donttest{
# coda_assumption_audit-03: Attach a sensitivity analysis to the audit
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  s <- coda_sensitivity(xz, list(a = .001, b = .01), function(x, data,
    spec) c(v = coda_total_variation(coda_zero_replace(x, spec, "rounded"))))
  print(coda_assumption_audit(xz, sensitivity = s))
})
}
}
