# Exploratory model diagnostics

Exploratory model diagnostics.

## Usage

``` r
coda_model_diagnostics(object)
```

## Arguments

- object:

  Fitted object of the class required by this function.

## Value

List with residuals and applicable marginal tests, leverage, distance or
dispersion diagnostics.

## Details

Shapiro tests are marginal, adjusted by Holm; they do not establish
joint normality. GLM uses Pearson dispersion, not Shapiro tests.
Mixed-model covariance and convergence require backend inspection.

## Examples

``` r
# coda_model_diagnostics-01: Inspect scalar influence diagnostics
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_model_diagnostics(coda_lm(x,y))$cooks_distance)
})
#>            1            2            3            4            5            6 
#> 7.605677e-03 4.474353e-04 4.770463e-02 1.609777e-02 2.271780e-02 3.846110e-02 
#>            7            8            9           10           11           12 
#> 5.164778e-03 9.170141e-04 4.483049e-04 1.206069e-02 2.077331e-04 1.025471e-01 
#>           13           14           15           16           17           18 
#> 2.939645e-04 5.350990e-04 2.337402e-02 2.431305e-03 9.342043e-04 5.613170e-03 
#>           19           20           21           22           23           24 
#> 1.280635e-02 6.869362e-03 1.192604e-02 1.810866e-05 1.990783e-03 5.357817e-03 
#>           25           26           27           28           29           30 
#> 1.154984e-05 9.117500e-02 2.820358e-03 1.901772e-02 6.100141e-03 3.251305e-03 
#>           31           32           33           34           35           36 
#> 3.535685e-02 3.273954e-02 2.359895e-02 2.271151e-02 8.974662e-03 1.421070e-05 
#>           37           38           39           40           41           42 
#> 7.810846e-05 3.011314e-04 1.321639e-02 8.802176e-05 9.808353e-04 6.676770e-04 
#>           43           44           45           46           47           48 
#> 3.389866e-02 1.626389e-05 9.628329e-03 2.454908e-02 6.393861e-04 4.381027e-03 
#>           49           50           51           52           53           54 
#> 1.095425e-02 3.329898e-04 2.807750e-05 1.824394e-02 5.037738e-02 1.635784e-02 
#>           55           56           57           58           59           60 
#> 1.318125e-02 2.363808e-04 4.986504e-04 9.344728e-03 8.041851e-03 3.192686e-02 

# coda_model_diagnostics-02: Inspect binary model Pearson dispersion
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_model_diagnostics(coda_glm(x,binary))$pearson_dispersion)
})
#> [1] 1.052958

# coda_model_diagnostics-03: Inspect joint ILR residual covariance
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_model_diagnostics(coda_logistic_regression(x,d,~trt))$residual_covariance)
})
#>            ilr1       ilr2
#> ilr1 0.40573649 0.06534801
#> ilr2 0.06534801 0.42294527
```
