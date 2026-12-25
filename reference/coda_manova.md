# Joint tests for multivariate linear models

Joint tests for multivariate linear models.

## Usage

``` r
coda_manova(object, test = c("Pillai", "Wilks", "Hotelling-Lawley", "Roy"))
```

## Arguments

- object:

  Fitted object of the class required by this function.

- test:

  Multivariate test statistic; Pillai by default.

## Value

List with sequential test table and test description.

## Details

Joint independent Gaussian ILR model only. Type I tests are order
dependent in nonorthogonal designs. Two-part responses use ordinary F.
Coordinate-wise mixed models are refused.

## Examples

``` r
# coda_manova-01: Use Pillai for a treatment model
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_manova(coda_logistic_regression(x,d,~trt),"Pillai")$table)
})
#> Analysis of Variance Table
#> 
#>             Df   Pillai approx F num Df den Df  Pr(>F)  
#> (Intercept)  1 0.120628   3.8409      2     56 0.02734 *
#> trt          2 0.092754   1.3860      4    114 0.24322  
#> Residuals   57                                          
#> ---
#> Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

# coda_manova-02: Use Wilks for a blocked treatment model
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_manova(coda_logistic_regression(x,d,~block+trt),"Wilks")$table)
})
#> Analysis of Variance Table
#> 
#>             Df   Wilks approx F num Df den Df  Pr(>F)  
#> (Intercept)  1 0.82859   3.8271      2     37 0.03085 *
#> block       19 0.48210   0.8573     38     74 0.69430  
#> trt          2 0.86975   1.3369      4     74 0.26430  
#> Residuals   38                                         
#> ---
#> Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

# coda_manova-03: Handle a two-part response as univariate F
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_manova(coda_logistic_regression(x[,1:2],d,~trt))$table)
})
#> Analysis of Variance Table
#> 
#> Response: .ac_y
#>           Df  Sum Sq Mean Sq F value  Pr(>F)  
#> trt        2  2.3085 1.15425  2.8448 0.06643 .
#> Residuals 57 23.1270 0.40574                  
#> ---
#> Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
```
