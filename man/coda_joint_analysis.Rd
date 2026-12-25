\name{coda_joint_analysis}
\alias{coda_joint_analysis}
\title{Descriptive multiblock RV association}
\description{Descriptive multiblock RV association.}
\usage{
coda_joint_analysis(x)
}
\arguments{
  \item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
}
\value{Symmetric RV matrix.}
\details{RV coefficient of centered block Gram matrices, no permutation inference or causal interpretation.}
\examples{
# coda_joint_analysis-01: Describe association of two aligned blocks
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_joint_analysis(coda_multiblock(blocks))$RV)
})

# coda_joint_analysis-02: Check identical blocks as a positive control
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_joint_analysis(coda_multiblock(list(one = x, two = x)))$RV)
})

# coda_joint_analysis-03: Compare a deliberately shuffled block alignment as a negative-control
# simulation
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_joint_analysis(coda_multiblock(list(one = x, two = x[sample(nrow(x)), ])))$RV)
})
}
