# Plot spatial compositional predictions

Plot spatial compositional predictions.

## Usage

``` r
coda_map(prediction, part, values = NULL, ...)
```

## Arguments

- prediction:

  Spatial prediction list returned by predict.

- part:

  Name of the part to display.

- values:

  Optional numeric values per site to display instead of center.

- ...:

  Additional graphics or prediction arguments.

## Value

Invisibly, plotted values.

## Details

Point map in projected coordinates. Optional values allow plotting
uncertainty summaries for the selected part. No interpolation to raster
or CRS conversion.

## Examples

``` r
# coda_map-01: Plot the predicted relative share of A
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_kriging(xt,xy,range=5); coda_map(predict(f,newxy),part="A")
})


# coda_map-02: Plot a plug-in variance factor instead of a share
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_kriging(xt,xy,range=5); p<-predict(f,newxy); coda_map(p,part="A",values=p$variance_factor)
})


# coda_map-03: Plot percent-scale predictions of C
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_kriging(xt,xy,range=5,total=100); coda_map(predict(f,newxy),part="C")
})
```
