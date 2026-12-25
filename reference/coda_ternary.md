# Plot a three-part composition

Plot a three-part composition.

## Usage

``` r
coda_ternary(x, col = "#246B52", pch = 19, main = "Ternary composition", ...)
```

## Arguments

- x:

  Nonnegative numeric input with exactly three parts.

- col:

  Point color(s).

- pch:

  Point symbol(s).

- main:

  Plot title.

- ...:

  Additional arguments passed to graphics::points.

## Value

Invisibly returns two-dimensional plotting coordinates.

## Details

First part is left vertex, second right vertex, third top vertex.
Boundary zeros are permitted. This is a barycentric plot, not an
Aitchison isometric map.

## Examples

``` r
# coda_ternary-01: Plot positive soil samples
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  coda_ternary(x, main="Soil profiles")
})


# coda_ternary-02: Display zero-containing boundary profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  coda_ternary(xz, main="Boundary observations")
})


# coda_ternary-03: Distinguish treatments visually
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  coda_ternary(x,col=as.integer(d$trt)+1,main="Treatment labels")
})
```
