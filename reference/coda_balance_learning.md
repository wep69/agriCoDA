# Greedy learning of an interpretable balance

Greedy learning of an interpretable balance.

## Usage

``` r
coda_balance_learning(x,
  y,
  max_size=min(4L,ncol(.coda_matrix(x))),
  complexity=0,
  allowed_numerator=NULL,
  allowed_denominator=NULL,
  max_candidates=50000L)
# S3 method for class 'agri_coda_balance_learning'
predict(object, newdata, ...)
```

## Arguments

- x:

  Numeric matrix or data frame, rows as samples and named columns as
  parts. Supply raw finite nonnegative observations to learning
  workflows; direct logratio methods require positive data.

- y:

  Aligned numeric outcome vector. Binary training outcomes must be coded
  0/1 and contain both classes; otherwise continuous.

- max_size:

  Maximum number of parts in a learned balance.

- complexity:

  Nonnegative penalty per included part in the balance objective, in
  squared outcome units.

- allowed_numerator:

  Optional set of parts permitted in the numerator.

- allowed_denominator:

  Optional set of parts permitted in the denominator.

- max_candidates:

  Maximum candidate budget; exceeding it raises an error.

- object:

  Fitted agriCoDA model or omics object appropriate to the function.

- newdata:

  New raw observations with the original part names and order.

- ...:

  Arguments passed to coda_ml for wrappers; predict methods use no
  additional arguments.

## Value

A balance-learning object with selected groups, coefficients and greedy
path.

## Details

Gaussian response only. Starts with ordered pairs and greedily adds one
part per step. Objective uses training MSE plus complexity penalty. Use
nested CV to tune size or complexity. Not a global search or
selbal/codacore implementation.

## Examples

``` r
# \donttest{
# coda_balance_learning-01: Learn a simple pair of components
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_balance_learning(x, y, max_size = 2)$balance)
})
#> $numerator
#> [1] "A"
#> 
#> $denominator
#> [1] "B"
#> 
# }
# \donttest{
# coda_balance_learning-02: Allow a three-part ratio with complexity penalty
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_balance_learning(x4, y, max_size = 3, complexity = .02)$path)
})
#> [[1]]
#> [[1]]$balance
#> [[1]]$balance$numerator
#> [1] "A"
#> 
#> [[1]]$balance$denominator
#> [1] "B"
#> 
#> 
#> [[1]]$mse
#> [1] 0.2956293
#> 
#> [[1]]$objective
#> [1] 0.3356293
#> 
#> [[1]]$size
#> [1] 2
#> 
#> 
#> [[2]]
#> [[2]]$balance
#> [[2]]$balance$numerator
#> [1] "A"
#> 
#> [[2]]$balance$denominator
#> [1] "B" "D"
#> 
#> 
#> [[2]]$mse
#> [1] 0.4613398
#> 
#> [[2]]$objective
#> [1] 0.5213398
#> 
#> [[2]]$size
#> [1] 3
#> 
#> 
# }
# \donttest{
# coda_balance_learning-03: Constrain scientific numerator and denominator sets
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_balance_learning(x4, y, max_size = 3, allowed_numerator = c("A", "C"),
    allowed_denominator = c("B", "D"))$balance)
})
#> $numerator
#> [1] "A"
#> 
#> $denominator
#> [1] "B"
#> 
# }
```
