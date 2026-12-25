# Descriptive stability of selected logcontrast parts

Descriptive stability of selected logcontrast parts.

## Usage

``` r
coda_stability_selection(x,
  y,
  lambda=0.1,
  alpha=1,
  B=100L,
  fraction=0.5,
  group=NULL,
  threshold=0.8,
  coefficient_tol=1e-6,
  seed=123L)
```

## Arguments

- x:

  Numeric matrix or data frame, rows as samples and named columns as
  parts. Supply raw finite nonnegative observations to learning
  workflows; direct logratio methods require positive data.

- y:

  Aligned numeric outcome vector. Binary training outcomes must be coded
  0/1 and contain both classes; otherwise continuous.

- lambda:

  Strictly positive regularization parameter, on the mean-loss scale.

- alpha:

  Elastic-net mixing parameter between zero (ridge) and one (LASSO).

- B:

  Number of repeated resamples or permutations (at least two).

- fraction:

  Fraction of independent units drawn without replacement, strictly
  between zero and one.

- group:

  Row-aligned independent group identifiers; NULL means individual rows
  for resampling. For differential analysis, two group labels.

- threshold:

  Selection frequency cutoff, network absolute rho minimum or logratio
  variance maximum, as appropriate.

- coefficient_tol:

  Positive absolute coefficient tolerance used to count selections.

- seed:

  Integer seed, or NULL to use current RNG state.

## Value

A table of frequencies, coefficient draws, success count and errors.

## Details

Subsamples independent groups without replacement. Frequencies are
descriptive, conditional on chosen lambda and alpha; no formal
error-control claim.

## Examples

``` r
# \donttest{
# coda_stability_selection-01: Estimate selection frequencies from independent rows
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_stability_selection(x4,y,B=20,seed=12))
})
#> $table
#>   part frequency selected
#> 1    A      1.00     TRUE
#> 2    B      1.00     TRUE
#> 3    C      0.10    FALSE
#> 4    D      0.05    FALSE
#> 
#> $coefficients
#>               A          B           C           D
#>  [1,] 0.8828438 -0.8878979 0.005054145  0.00000000
#>  [2,] 0.8916273 -0.8916273 0.000000000  0.00000000
#>  [3,] 0.9111849 -0.9111849 0.000000000  0.00000000
#>  [4,] 0.8168806 -0.8168806 0.000000000  0.00000000
#>  [5,] 0.9217590 -0.9217590 0.000000000  0.00000000
#>  [6,] 0.9151620 -0.9151620 0.000000000  0.00000000
#>  [7,] 0.9637888 -0.8641649 0.000000000 -0.09962385
#>  [8,] 0.9332421 -0.9332421 0.000000000  0.00000000
#>  [9,] 0.7943991 -0.7943991 0.000000000  0.00000000
#> [10,] 0.8668142 -0.8792412 0.012427071  0.00000000
#> [11,] 0.8328765 -0.8328765 0.000000000  0.00000000
#> [12,] 0.8563497 -0.8563497 0.000000000  0.00000000
#> [13,] 0.9252303 -0.9252303 0.000000000  0.00000000
#> [14,] 0.7852608 -0.7852608 0.000000000  0.00000000
#> [15,] 0.9631577 -0.9631577 0.000000000  0.00000000
#> [16,] 0.9271387 -0.9271387 0.000000000  0.00000000
#> [17,] 0.7046077 -0.7046077 0.000000000  0.00000000
#> [18,] 0.8940021 -0.8940021 0.000000000  0.00000000
#> [19,] 0.8341750 -0.8341750 0.000000000  0.00000000
#> [20,] 0.9754485 -0.9754485 0.000000000  0.00000000
#> 
#> $errors
#>  [1] NA NA NA NA NA NA NA NA NA NA NA NA NA NA NA NA NA NA NA NA
#> 
#> $n_success
#> [1] 20
#> 
#> $interpretation
#> [1] "Descriptive subsampling frequencies; no formal false-selection bound."
#> 
# }

# \donttest{
# coda_stability_selection-02: Subsample independent groups
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_stability_selection(x4,y,B=20,group=d$block,seed=12))
})
#> $table
#>   part frequency selected
#> 1    A      1.00     TRUE
#> 2    B      1.00     TRUE
#> 3    C      0.25    FALSE
#> 4    D      0.05    FALSE
#> 
#> $coefficients
#>               A          B            C           D
#>  [1,] 0.8410872 -0.8410872 0.0000000000  0.00000000
#>  [2,] 0.9511929 -0.9511929 0.0000000000  0.00000000
#>  [3,] 0.8611808 -0.8710345 0.0098536745  0.00000000
#>  [4,] 0.8703880 -0.8703880 0.0000000000  0.00000000
#>  [5,] 0.8570965 -0.8570965 0.0000000000  0.00000000
#>  [6,] 0.8730670 -0.8734192 0.0003522433  0.00000000
#>  [7,] 0.9080864 -0.9080864 0.0000000000  0.00000000
#>  [8,] 0.7872806 -0.7872806 0.0000000000  0.00000000
#>  [9,] 0.9100675 -0.9100675 0.0000000000  0.00000000
#> [10,] 0.9057249 -0.9057249 0.0000000000  0.00000000
#> [11,] 0.9549171 -0.9128099 0.0000000000 -0.04210718
#> [12,] 0.7979442 -0.8066011 0.0086569225  0.00000000
#> [13,] 0.7790072 -0.7790072 0.0000000000  0.00000000
#> [14,] 0.9587233 -0.9626236 0.0039002748  0.00000000
#> [15,] 0.8073085 -0.9065043 0.0991958493  0.00000000
#> [16,] 0.8618740 -0.8618740 0.0000000000  0.00000000
#> [17,] 0.9837260 -0.9837260 0.0000000000  0.00000000
#> [18,] 0.8887873 -0.8887873 0.0000000000  0.00000000
#> [19,] 0.9700094 -0.9700094 0.0000000000  0.00000000
#> [20,] 0.8856006 -0.8856006 0.0000000000  0.00000000
#> 
#> $errors
#>  [1] NA NA NA NA NA NA NA NA NA NA NA NA NA NA NA NA NA NA NA NA
#> 
#> $n_success
#> [1] 20
#> 
#> $interpretation
#> [1] "Descriptive subsampling frequencies; no formal false-selection bound."
#> 
# }

# \donttest{
# coda_stability_selection-03: Compare a stronger regularization scenario
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_stability_selection(x4,y,lambda=.3,alpha=.5,B=20,seed=12))
})
#> $table
#>   part frequency selected
#> 1    A      1.00     TRUE
#> 2    B      1.00     TRUE
#> 3    C      0.00    FALSE
#> 4    D      0.15    FALSE
#> 
#> $coefficients
#>               A          B C           D
#>  [1,] 0.5479414 -0.5479414 0  0.00000000
#>  [2,] 0.5904957 -0.5904957 0  0.00000000
#>  [3,] 0.5849405 -0.5634751 0 -0.02146541
#>  [4,] 0.4590389 -0.4590389 0  0.00000000
#>  [5,] 0.6645335 -0.6645335 0  0.00000000
#>  [6,] 0.5609773 -0.5609773 0  0.00000000
#>  [7,] 0.6938230 -0.5958377 0 -0.09798535
#>  [8,] 0.6464746 -0.6464746 0  0.00000000
#>  [9,] 0.4576437 -0.4576437 0  0.00000000
#> [10,] 0.5474137 -0.5474137 0  0.00000000
#> [11,] 0.5203871 -0.5203871 0  0.00000000
#> [12,] 0.5567292 -0.5567292 0  0.00000000
#> [13,] 0.6596746 -0.6596746 0  0.00000000
#> [14,] 0.4026887 -0.4026887 0  0.00000000
#> [15,] 0.6287852 -0.5507888 0 -0.07799646
#> [16,] 0.6565518 -0.6565518 0  0.00000000
#> [17,] 0.3537073 -0.3537073 0  0.00000000
#> [18,] 0.5568552 -0.5568552 0  0.00000000
#> [19,] 0.5034358 -0.5034358 0  0.00000000
#> [20,] 0.6752060 -0.6752060 0  0.00000000
#> 
#> $errors
#>  [1] NA NA NA NA NA NA NA NA NA NA NA NA NA NA NA NA NA NA NA NA
#> 
#> $n_success
#> [1] 20
#> 
#> $interpretation
#> [1] "Descriptive subsampling frequencies; no formal false-selection bound."
#> 
# }
```
