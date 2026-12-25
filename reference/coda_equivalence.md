# Scalar and joint ILR equivalence

Scalar and joint ILR equivalence with explicit assumptions and
reproducibility metadata.

## Usage

``` r
coda_equivalence(estimate, margin, se = NULL, df = Inf, alpha = 0.05, covariance = NULL)
```

## Arguments

- estimate:

  Scalar effect or vector of ILR contrast estimates.

- margin:

  Positive pre-specified equivalence margin.

- se:

  Positive scalar standard error for TOST.

- df:

  Residual degrees of freedom or Inf for normal/known covariance
  approximation.

- alpha:

  Test significance in (0,0.5).

- covariance:

  Symmetric positive-definite covariance of joint contrast estimate,
  mutually exclusive with se.

## Details

Scalar TOST tests equivalence in (-margin, margin). Joint ILR procedure
uses a conservative upper bound for norm over a confidence ellipsoid.
For finite df the covariance is h times the independent Gaussian
regression residual covariance; df must be residual degrees of freedom.
Infinite df uses a known/asymptotic covariance. Failure to establish
equivalence does not demonstrate difference.

## Value

List with equivalence decision, margin, interval or upper bound and
method.

## Examples

``` r
# \donttest{
# coda_equivalence-01: Demonstrate scalar TOST with finite degrees of freedom
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_equivalence(.1,.3,se=.05,df=30))
})
#> $method
#> [1] "scalar TOST"
#> 
#> $estimate
#> [1] 0.1
#> 
#> $margin
#> [1] 0.3
#> 
#> $p
#> [1] 0.0001909228
#> 
#> $interval
#> [1] 0.01513696 0.18486304
#> 
#> $level
#> [1] 0.9
#> 
#> $equivalent
#> [1] TRUE
#> 
#> $alpha
#> [1] 0.05
#> 
# }

# \donttest{
# coda_equivalence-02: Show a nonsignificant result need not imply equivalence
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_equivalence(.1,.3,se=.2,df=30))
})
#> $method
#> [1] "scalar TOST"
#> 
#> $estimate
#> [1] 0.1
#> 
#> $margin
#> [1] 0.3
#> 
#> $p
#> [1] 0.1626543
#> 
#> $interval
#> [1] -0.2394522  0.4394522
#> 
#> $level
#> [1] 0.9
#> 
#> $equivalent
#> [1] FALSE
#> 
#> $alpha
#> [1] 0.05
#> 
# }

# \donttest{
# coda_equivalence-03: Use a joint ILR covariance for a compositional contrast
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_equivalence(c(.08,.04),.5,covariance=diag(c(.001,.002)),df=50))
})
#> $method
#> [1] "conservative joint ILR confidence-region containment"
#> 
#> $distance
#> [1] 0.08944272
#> 
#> $upper_bound
#> [1] 0.2034886
#> 
#> $margin
#> [1] 0.5
#> 
#> $level
#> [1] 0.95
#> 
#> $equivalent
#> [1] TRUE
#> 
#> $alpha
#> [1] 0.05
#> 
#> $note
#> [1] "For estimated h*Sigma with Gaussian independent-unit regression use residual df; df=Inf assumes known covariance or asymptotic approximation. Sufficient but not necessary containment; no p-value."
#> 
# }
```
