\name{coda_design}
\alias{coda_design}
\title{Specify and validate an agricultural experimental design}
\description{Specify and validate an agricultural experimental design.}
\usage{
coda_design(data, type = c("DIC", "DBC", "DQL", "factorial", "splitplot", "repeated"),
  treatment, unit, block = NULL, row = NULL, column = NULL, wholeplot = NULL, time = NULL)
}
\arguments{
  \item{data}{Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion.}
  \item{type}{Design type or prediction scale, depending on method.}
  \item{treatment}{Treatment column name(s) in scientific main/sub order where applicable.}
  \item{unit}{Column identifying experimental units; unique except for repeated observations.}
  \item{block}{Block column, where required or supported.}
  \item{row}{Latin-square row column.}
  \item{column}{Latin-square column column.}
  \item{wholeplot}{Globally unique wholeplot identifier column.}
  \item{time}{Integer time-index column.}
}
\value{agri_coda_design containing metadata, validated factors and explicit formulas.}
\details{DIC requires replication; DBC and DQL require complete layouts; blocked factorial requires complete cells once per block. Splitplot requires globally unique wholeplot identifiers with a complete subplot factorial. Repeated design requires integer time indices, constant treatment within unit and replicated units per treatment. Layout checks do not prove randomization.}
\examples{
# coda_design-01: Declare independent experimental units
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_design(d,"DIC","trt","id")$rhs)
})

# coda_design-02: Declare a randomized complete block design
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_design(d,"DBC","trt","id",block="block")$rhs)
})

# coda_design-03: Declare a complete factorial design
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_design(dfact,"factorial",c("a","b"),"id",block="block")$rhs)
})
}
