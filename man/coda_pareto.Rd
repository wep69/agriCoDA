\name{coda_pareto}
\alias{coda_pareto}
\title{Finite-candidate Pareto nondominance}
\description{Finite-candidate Pareto nondominance.}
\usage{
coda_pareto(objectives, directions)
}
\arguments{
  \item{objectives}{Finite numeric matrix of objective values; rows are candidates.}
  \item{directions}{Character vector of max/min directions, one per objective.}
}
\value{Indices, logical flags and nondominated objective matrix.}
\details{Retains candidates not weakly dominated with at least one strict improvement; ties retained. Quadratic search, maximum 10000 candidates.}
\examples{
# coda_pareto-01: Maximize yield while minimizing cost
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_pareto(cbind(yield=mix_y,cost=drop(mix\%*\%c(6,3,1))),c("max","min")))
})

# coda_pareto-02: Maximize two competing synthetic goals
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_pareto(cbind(mix[,1],mix[,2]),c("max","max")))
})

# coda_pareto-03: Retain ties when minimizing two objectives
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_pareto(rbind(c(1,2),c(1,2),c(2,3),c(2,1)),c("min","min")))
})
}
