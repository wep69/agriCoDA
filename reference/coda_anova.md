# Analysis of variance or deviance for compositional models

Analysis of variance or deviance for compositional models.

## Usage

``` r
coda_anova(object, test = c("Pillai", "Wilks", "Hotelling-Lawley", "Roy"))
```

## Arguments

- object:

  Fitted object of the class required by this function.

- test:

  Multivariate test statistic; Pillai by default.

## Value

List with test table or coordinate-specific tables.

## Details

Fixed independent models use sequential tests; coordinate-wise mixed
models use approximate marginal F with Holm adjustment across
non-intercept terms and coordinates. No joint mixed inference.

## Examples

``` r
# coda_anova-01: Analyze continuous yield
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_anova(coda_lm(x,y))$table)
})
#> Analysis of Variance Table
#> 
#> Response: .ac_y
#>           Df Sum Sq Mean Sq  F value Pr(>F)    
#> .ac_z1     1 62.806  62.806 205.7545 <2e-16 ***
#> .ac_z2     1  0.339   0.339   1.1097 0.2966    
#> Residuals 57 17.399   0.305                    
#> ---
#> Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

# coda_anova-02: Analyze binary response deviance
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_anova(coda_glm(x,binary))$table)
})
#> Analysis of Deviance Table
#> 
#> Model: binomial, link: logit
#> 
#> Response: .ac_y
#> 
#> Terms added sequentially (first to last)
#> 
#> 
#>        Df Deviance Resid. Df Resid. Dev Pr(>Chi)
#> NULL                      59     83.178         
#> .ac_z1  1  0.04186        58     83.136   0.8379
#> .ac_z2  1  0.47760        57     82.658   0.4895

# coda_anova-03: Analyze joint compositional response
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_anova(coda_logistic_regression(x,d,~trt))$table)
})
#> Analysis of Variance Table
#> 
#>             Df   Pillai approx F num Df den Df  Pr(>F)  
#> (Intercept)  1 0.120628   3.8409      2     56 0.02734 *
#> trt          2 0.092754   1.3860      4    114 0.24322  
#> Residuals   57                                          
#> ---
#> Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
```
