# Predict using a fitted compositional model

Predict using a fitted compositional model.

## Usage

``` r
coda_predict(object, newdata, ...)
```

## Arguments

- object:

  Fitted object of the class required by this function.

- newdata:

  New positive compositions or metadata, depending on fitted class.

- ...:

  Arguments for the fitted predict method.

## Value

Prediction on the scale supported by the fitted class.

## Details

Scalar models receive new compositions and optional ordinary covariates
through data. Composition-response models receive new metadata.
Logistic-normal and coordinate-wise mixed models return centers by
default; Dirichlet and multinomial return means.

## Examples

``` r
# coda_predict-01: Predict new scalar responses
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_predict(coda_lm(x,y),x[1:4,]))
})
#>        1        2        3        4 
#> 5.207933 5.383388 5.404384 5.637023 

# coda_predict-02: Predict adjusted composition centers
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_predict(coda_logistic_regression(x,d,~dose),data.frame(dose=c(.2,.8))))
})
#>           A         B         C
#> 1 0.4113326 0.2682450 0.3204224
#> 2 0.3621950 0.2944547 0.3433503

# coda_predict-03: Predict probabilities from binary GLM
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_predict(coda_glm(x,binary),x[1:4,]))
})
#>         1         2         3         4 
#> 0.4802001 0.5231095 0.4854623 0.5093298 
```
