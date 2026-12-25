# Specify and validate an agricultural experimental design

Specify and validate an agricultural experimental design.

## Usage

``` r
coda_design(data, type = c("DIC", "DBC", "DQL", "factorial", "splitplot", "repeated"),
  treatment, unit, block = NULL, row = NULL, column = NULL, wholeplot = NULL, time = NULL)
```

## Arguments

- data:

  Complete ordinary metadata data frame aligned by row position. No
  implicit joins or deletion.

- type:

  Design type or prediction scale, depending on method.

- treatment:

  Treatment column name(s) in scientific main/sub order where
  applicable.

- unit:

  Column identifying experimental units; unique except for repeated
  observations.

- block:

  Block column, where required or supported.

- row:

  Latin-square row column.

- column:

  Latin-square column column.

- wholeplot:

  Globally unique wholeplot identifier column.

- time:

  Integer time-index column.

## Value

agri_coda_design containing metadata, validated factors and explicit
formulas.

## Details

DIC requires replication; DBC and DQL require complete layouts; blocked
factorial requires complete cells once per block. Splitplot requires
globally unique wholeplot identifiers with a complete subplot factorial.
Repeated design requires integer time indices, constant treatment within
unit and replicated units per treatment. Layout checks do not prove
randomization.

## Examples

``` r
# coda_design-01: Declare independent experimental units
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_design(d,"DIC","trt","id")$rhs)
})
#> ~trt
#> <environment: 0x00000214a3217578>

# coda_design-02: Declare a randomized complete block design
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_design(d,"DBC","trt","id",block="block")$rhs)
})
#> ~block + trt
#> <environment: 0x00000214a28748f8>

# coda_design-03: Declare a complete factorial design
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_design(dfact,"factorial",c("a","b"),"id",block="block")$rhs)
})
#> ~block + a * b
#> <environment: 0x00000214a1254968>
```
