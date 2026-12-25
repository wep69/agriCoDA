# Expanding-window compositional validation

Expanding-window compositional validation.

## Usage

``` r
coda_temporal_cv(x, initial, h = 1, step = 1, lag = 1, lambda = 0, shrinkage = 0)
```

## Arguments

- x:

  Numeric matrix/data frame of named parts (rows are observations), or
  fitted series/block object where required. Positive parts for ILR;
  complete Hellinger and mixture methods admit zeros.

- initial:

  Initial training length.

- h:

  Forecast horizon in observation steps.

- step:

  Spacing between forecast origins, in rows.

- lag:

  Positive integer VAR order.

- lambda:

  Nonnegative ridge penalty on lag coefficients (unscaled sum of
  squares).

- shrinkage:

  Isotropic covariance shrinkage fraction between zero and one.

## Value

Aitchison errors by origin and horizon, horizon-specific RMSE.

## Details

Fixed model settings; refit at each origin using only earlier data.
Overlapping horizons are not independent.

## Examples

``` r
# coda_temporal_cv-01: Evaluate one-step prospective prediction
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  ts1 <- coda_ts(xt, 1:32); print(coda_temporal_cv(ts1,initial=20,h=1,lambda=1)$rmse)
})
#>   horizon    error
#> 1       1 0.931469

# coda_temporal_cv-02: Evaluate performance by multi-step horizon
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  ts1 <- coda_ts(xt, 1:32); print(coda_temporal_cv(ts1,initial=20,h=3,lambda=1)$rmse)
})
#>   horizon     error
#> 1       1 0.9634232
#> 2       2 1.0482489
#> 3       3 1.0374151

# coda_temporal_cv-03: Evaluate a second-order model using spaced origins
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  ts1 <- coda_ts(xt, 1:32); print(coda_temporal_cv(ts1,initial=20,h=2,step=2,lag=2,lambda=1)$rmse)
})
#>   horizon    error
#> 1       1 1.020775
#> 2       2 1.072899
```
