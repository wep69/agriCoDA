\name{coda_sbp}
\alias{coda_sbp}
\title{Construct a basis from a signed partition matrix}
\description{Construct a basis from a signed partition matrix.}
\usage{
coda_sbp(partition)
}
\arguments{
  \item{partition}{Numeric matrix with named rows and entries -1, 0 or 1; columns describe balance groups.}
}
\value{An orthonormal D by (D-1) basis matrix.}
\details{Checks group presence, orthogonality and centering. Rejects incompatible partitions. Does not infer a hierarchical tree.}
\examples{
# coda_sbp-01: Build a balance contrasting A and B against C
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_sbp(sbp))
})

# coda_sbp-02: Build an alternative first partition
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  p <- cbind(first = c(1, -1, -1), second = c(0, 1, -1))
  rownames(p) <- colnames(x)
  print(coda_sbp(p))
})

# coda_sbp-03: Verify a balanced four-part partition
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  p <- cbind(first = c(1, 1, -1, -1), second = c(1, -1, 0, 0), third = c(0, 0, 1, -1))
  rownames(p) <- colnames(x4)
  print(crossprod(coda_sbp(p)))
})
}
