# Optimize a mixture over a finite candidate set

Optimize a mixture over a finite candidate set.

## Usage

``` r
coda_optimize(object, candidates, direction = c("max", "min"))
```

## Arguments

- object:

  Fitted object of the corresponding class.

- candidates:

  Matrix of feasible mixture proportions to evaluate.

- direction:

  Maximize or minimize fitted response.

## Value

Selected composition, value, ties and all candidate values.

## Details

Evaluates fitted response on supplied feasible candidates. No continuous
global optimality guarantee or uncertainty adjustment.

## Examples

``` r
# coda_optimize-01: Maximize predicted response on a finite lattice
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_mixture_regression(mix, mix_y)
  print(coda_optimize(f, mix, "max"))
})
#> $composition
#>        A   B C
#> [1,] 0.5 0.5 0
#> 
#> $value
#> [1] 4.5
#> 
#> $index
#> [1] 12
#> 
#> $all_values
#>  [1] 4.00 3.50 3.00 2.50 2.00 3.75 3.75 3.75 3.75 3.50 4.00 4.50 3.25 4.25 3.00
#> 
#> $ties
#> [1] 12
#> 
#> $note
#> [1] "Optimum over supplied candidates only; no continuous global optimality guarantee or uncertainty adjustment."
#> 

# coda_optimize-02: Minimize predicted response
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_mixture_regression(mix, mix_y)
  print(coda_optimize(f, mix, "min"))
})
#> $composition
#>      A B C
#> [1,] 1 0 0
#> 
#> $value
#> [1] 2
#> 
#> $index
#> [1] 5
#> 
#> $all_values
#>  [1] 4.00 3.50 3.00 2.50 2.00 3.75 3.75 3.75 3.75 3.50 4.00 4.50 3.25 4.25 3.00
#> 
#> $ties
#> [1] 5
#> 
#> $note
#> [1] "Optimum over supplied candidates only; no continuous global optimality guarantee or uncertainty adjustment."
#> 

# coda_optimize-03: Maximize under a compositional bound
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  f <- coda_mixture_regression(mix, mix_y)
  a <- coda_mixture_design(colnames(mix), degree = 10, upper = c(.5, 1, 1))
  print(coda_optimize(f, a, "max"))
})
#> $composition
#>        A   B C
#> [1,] 0.4 0.6 0
#> 
#> $value
#> [1] 4.52
#> 
#> $index
#> [1] 45
#> 
#> $all_values
#>  [1] 4.00 3.90 3.80 3.70 3.60 3.50 3.40 3.30 3.20 3.10 3.00 3.80 3.78 3.76 3.74
#> [16] 3.72 3.70 3.68 3.66 3.64 3.62 3.60 3.66 3.72 3.78 3.84 3.90 3.96 4.02 4.08
#> [31] 3.40 3.54 3.68 3.82 3.96 4.10 4.24 4.38 3.20 3.42 3.64 3.86 4.08 4.30 4.52
#> [46] 3.00 3.30 3.60 3.90 4.20 4.50
#> 
#> $ties
#> [1] 45
#> 
#> $note
#> [1] "Optimum over supplied candidates only; no continuous global optimality guarantee or uncertainty adjustment."
#> 
```
