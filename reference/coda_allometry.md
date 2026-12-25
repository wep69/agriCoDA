# Descriptive loglinear size-shape allometry

Descriptive loglinear size-shape allometry.

## Usage

``` r
coda_allometry(x, basis = NULL, total = 1)
# S3 method for class 'agri_coda_allometry'
predict(object, newdata, ...)
```

## Arguments

- x:

  Numeric matrix/data frame of named parts (rows are observations), or
  fitted series/block object where required. Positive parts for ILR;
  complete Hellinger and mixture methods admit zeros.

- basis:

  Named orthonormal ILR basis or NULL for default Helmert.

- total:

  Positive closure total.

- object:

  Fitted object of the corresponding class.

- newdata:

  New projected coordinates, aligned blocks, positive sizes or mixture
  proportions, as appropriate.

- ...:

  Additional graphics or prediction arguments.

## Value

Coefficients, residuals and shape slopes; predict returns relative
shape.

## Details

Regresses ILR shape on log geometric mean size; log measurement slopes
sum to D. No causal or errors-in-variables interpretation.

## Examples

``` r
# coda_allometry-01: Model relative shape against geometric size
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_allometry(x); print(f$shape_slopes)
})
#>            A            B            C 
#> -0.023522392  0.007073397  0.016448995 

# coda_allometry-02: Analyze Iris morphology descriptively
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_allometry(as.matrix(datasets::iris[,1:4])); print(f$shape_slopes)
})
#> Sepal.Length  Sepal.Width Petal.Length  Petal.Width 
#>   -0.6969914   -1.1294531    0.4291879    1.3972566 

# coda_allometry-03: Predict shape at two hypothetical positive sizes
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_allometry(x4); print(predict(f,c(1,2)))
})
#>              A         B         C         D
#> [1,] 0.3112438 0.2180743 0.2639340 0.2067480
#> [2,] 0.2395218 0.2522238 0.2299055 0.2783489
```
