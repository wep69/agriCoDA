# Aitchison effect size between compositions

Aitchison effect size between compositions.

## Usage

``` r
coda_effect_size(x, y)
```

## Arguments

- x:

  Positive named composition rows, except where the fitted function
  explicitly allows zeros.

- y:

  Response aligned to rows: numeric scalar for lm/glm, positive
  compositions for logistic-normal/Dirichlet, integer count matrix for
  multinomial; for effect sizes the comparison composition.

## Value

List with distances, CLR differences, centered relative changes and
unit-closed perturbations.

## Details

Aligned strictly positive compositions. Distance is a magnitude, not a
signed or causal effect. Relative change is centered by geometric mean;
it is not raw partwise fold change.

## Examples

``` r
# coda_effect_size-01: Compare two treatment centers
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_effect_size(coda_center(x[d$trt=="a",]),coda_center(x[d$trt=="b",])))
})
#> $distance
#> [1] 0.09915299
#> 
#> $clr_difference
#>               A           B          C
#> [1,] 0.03574067 -0.08077988 0.04503922
#> 
#> $ratio_of_ratios
#>             A         B        C
#> [1,] 1.036387 0.9223967 1.046069
#> 
#> $perturbation
#>              A        B         C
#> [1,] 0.3449044 0.306969 0.3481265
#> 
#> $interpretation
#> [1] "Aitchison distance and centered relative changes, not causal effects."
#> 

# coda_effect_size-02: Compare paired positive profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_effect_size(x[1:3,],x[4:6,])$distance)
})
#> [1] 0.4973197 1.1297742 1.0859065

# coda_effect_size-03: Check zero distance for proportional amounts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_effect_size(x,2*x)$distance)
})
#>  [1] 2.775558e-17 9.231598e-17 2.435542e-16 1.570092e-16 0.000000e+00
#>  [6] 1.570092e-16 1.110223e-16 1.110223e-16 1.359740e-16 2.775558e-17
#> [11] 1.241267e-16 4.163336e-17 0.000000e+00 8.355535e-17 1.241267e-16
#> [16] 1.688306e-16 1.110223e-16 1.110223e-16 0.000000e+00 1.110223e-16
#> [21] 1.110223e-16 7.850462e-17 2.220446e-16 2.237726e-16 6.546139e-17
#> [26] 1.118863e-16 1.665335e-16 1.118863e-16 9.412374e-17 1.144392e-16
#> [31] 1.241267e-16 1.359740e-16 5.551115e-17 1.110223e-16 1.755417e-16
#> [36] 5.721958e-17 5.551115e-17 7.972182e-17 0.000000e+00 5.551115e-17
#> [41] 1.110223e-16 1.173986e-16 2.482534e-16 6.206335e-17 5.551115e-17
#> [46] 1.594436e-16 1.241267e-16 5.551115e-17 1.185719e-16 1.241267e-16
#> [51] 1.144392e-16 5.551115e-17 1.387779e-16 2.482534e-16 7.850462e-17
#> [56] 1.241267e-16 6.206335e-17 1.777224e-16 7.850462e-17 6.938894e-17
```
