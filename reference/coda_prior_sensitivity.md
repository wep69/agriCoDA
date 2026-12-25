# Compare Bayesian prior specifications

Compare Bayesian prior specifications with explicit assumptions and
reproducibility metadata.

## Usage

``` r
coda_prior_sensitivity(y, data = NULL, rhs = ~1, priors, group = NULL, basis = NULL,
  total = 1, draws = 1000L, chains = 4L, warmup = 1000L,
  seed = NULL, level = 0.95)
```

## Arguments

- y:

  Positive compositional responses aligned with metadata; for relevance,
  paired draws matched to x.

- data:

  Complete aligned metadata data frame, or NULL when not needed.

- rhs:

  Explicit one-sided model formula referencing metadata columns.

- priors:

  Named list of at least two prior specifications.

- group:

  Name of one grouping column, or NULL for independent model.

- basis:

  Optional named orthonormal ILR basis.

- total:

  Positive closure total for predictions.

- draws:

  Retained draws per chain for Bayesian fits; numeric draw matrix/array
  or supported result for uncertainty summaries.

- chains:

  Number of chains or independent direct-draw batches.

- warmup:

  Discarded Gibbs iterations per chain.

- seed:

  Optional local integer random seed; previous RNG state restored.

- level:

  Marginal confidence or credible level strictly between zero and one.

## Details

Fits each named prior, with no automatic selection, averaging or
evidence ranking. For hierarchical fits inspect diagnostics for every
scenario. Errors stop the comparison.

## Value

List containing estimates, draws or scenario results and audit metadata.

## Examples

``` r
# \donttest{
# coda_prior_sensitivity-01: Contrast two intercept prior scales
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_prior_sensitivity(x, priors = list(wide = list(), tight = list(V0 = matrix(.5, 1, 1))),
    draws = 40, chains = 2, seed = 12)$summaries)
})
#> $wide
#> $wide$summary
#>                            mean         sd      median       lower     upper
#> B[(Intercept),ilr1]  0.21568900 0.08876248  0.21184938  0.05267046 0.3994212
#> B[(Intercept),ilr2] -0.02026228 0.08033794 -0.01211542 -0.14980138 0.1386776
#> Sigma[1,1]           0.44062387 0.08064654  0.42628653  0.32774507 0.5918104
#> Sigma[2,1]           0.07008575 0.05370951  0.06399366 -0.02792821 0.1809286
#> Sigma[2,2]           0.41937131 0.07815087  0.41267408  0.30343492 0.6154954
#> 
#> $wide$draws
#> NULL
#> 
#> $wide$chain
#>  [1] 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
#> [39] 1 1 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2
#> [77] 2 2 2 2
#> 
#> $wide$iteration
#>  [1]  1  2  3  4  5  6  7  8  9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25
#> [26] 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40  1  2  3  4  5  6  7  8  9 10
#> [51] 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35
#> [76] 36 37 38 39 40
#> 
#> $wide$level
#> [1] 0.95
#> 
#> $wide$method
#> [1] "independent_conjugate"
#> 
#> 
#> $tight
#> $tight$summary
#>                             mean         sd      median       lower     upper
#> B[(Intercept),ilr1]  0.229004664 0.08935905  0.22122527  0.07126161 0.4161013
#> B[(Intercept),ilr2] -0.002639085 0.07497532 -0.00801358 -0.12621993 0.1348762
#> Sigma[1,1]           0.425277328 0.07548308  0.42481683  0.28920671 0.5856109
#> Sigma[2,1]           0.059207453 0.05483603  0.06150303 -0.05024253 0.1544507
#> Sigma[2,2]           0.426361506 0.08096652  0.41804539  0.30291415 0.6221710
#> 
#> $tight$draws
#> NULL
#> 
#> $tight$chain
#>  [1] 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
#> [39] 1 1 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2
#> [77] 2 2 2 2
#> 
#> $tight$iteration
#>  [1]  1  2  3  4  5  6  7  8  9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25
#> [26] 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40  1  2  3  4  5  6  7  8  9 10
#> [51] 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35
#> [76] 36 37 38 39 40
#> 
#> $tight$level
#> [1] 0.95
#> 
#> $tight$method
#> [1] "independent_conjugate"
#> 
#> 
# }
# \donttest{
# coda_prior_sensitivity-02: Contrast prior scales for a slope model
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_prior_sensitivity(x, d, ~dose, priors = list(wide = list(V0 = diag(10, 2)),
    tight = list(V0 = diag(1, 2))), draws = 40, chains = 2, seed = 12)$summaries)
})
#> $wide
#> $wide$summary
#>                            mean         sd      median        lower     upper
#> B[(Intercept),ilr1]  0.32793773 0.15093817  0.32337139  0.056698853 0.6135201
#> B[dose,ilr1]        -0.22113616 0.26754005 -0.22224738 -0.847560148 0.2627000
#> B[(Intercept),ilr2]  0.05079535 0.13314619  0.04591794 -0.206333749 0.3087245
#> B[dose,ilr2]        -0.12608925 0.24524920 -0.12118397 -0.583551018 0.2855311
#> Sigma[1,1]           0.42918779 0.08226062  0.42202003  0.312995150 0.5857880
#> Sigma[2,1]           0.06799746 0.04731053  0.06230884 -0.006809049 0.1575933
#> Sigma[2,2]           0.40097651 0.06907530  0.38704441  0.280880526 0.5394245
#> 
#> $wide$draws
#> NULL
#> 
#> $wide$chain
#>  [1] 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
#> [39] 1 1 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2
#> [77] 2 2 2 2
#> 
#> $wide$iteration
#>  [1]  1  2  3  4  5  6  7  8  9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25
#> [26] 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40  1  2  3  4  5  6  7  8  9 10
#> [51] 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35
#> [76] 36 37 38 39 40
#> 
#> $wide$level
#> [1] 0.95
#> 
#> $wide$method
#> [1] "independent_conjugate"
#> 
#> 
#> $tight
#> $tight$summary
#>                            mean         sd      median       lower     upper
#> B[(Intercept),ilr1]  0.33384351 0.15255749  0.32553254  0.08662144 0.6372460
#> B[dose,ilr1]        -0.22313537 0.23832821 -0.19789896 -0.76659855 0.2120120
#> B[(Intercept),ilr2]  0.03055635 0.14992387  0.02622638 -0.22884133 0.3133191
#> B[dose,ilr2]        -0.08539429 0.25408240 -0.08473625 -0.59275533 0.4065647
#> Sigma[1,1]           0.42977296 0.08700642  0.40826392  0.30304593 0.6419601
#> Sigma[2,1]           0.05456247 0.05173665  0.05129418 -0.03703685 0.1600917
#> Sigma[2,2]           0.41179598 0.07419631  0.39778532  0.29898949 0.5673803
#> 
#> $tight$draws
#> NULL
#> 
#> $tight$chain
#>  [1] 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
#> [39] 1 1 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2
#> [77] 2 2 2 2
#> 
#> $tight$iteration
#>  [1]  1  2  3  4  5  6  7  8  9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25
#> [26] 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40  1  2  3  4  5  6  7  8  9 10
#> [51] 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35
#> [76] 36 37 38 39 40
#> 
#> $tight$level
#> [1] 0.95
#> 
#> $tight$method
#> [1] "independent_conjugate"
#> 
#> 
# }
# \donttest{
# coda_prior_sensitivity-03: Compare intercept prior scales in hierarchical regression
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_prior_sensitivity(xb, d, ~1, group = "block", priors = list(wide = list(),
    tight = list(V0 = matrix(.5, 1, 1))), draws = 40, chains = 2, warmup = 50, seed = 12)$summaries)
})
#> $wide
#> $wide$summary
#>                            mean         sd      median        lower     upper
#> B[(Intercept),ilr1]  0.22209378 0.12631344  0.21867961  0.005914142 0.4539914
#> B[(Intercept),ilr2] -0.06034496 0.12685740 -0.05940740 -0.262956553 0.2091062
#> Sigma[1,1]           0.49265728 0.10543562  0.48758342  0.317343999 0.6892818
#> Sigma[2,1]           0.08924428 0.07363071  0.08714757 -0.044301211 0.2310430
#> Sigma[2,2]           0.41611999 0.06927041  0.41266340  0.315454646 0.5574967
#> Psi[1,1]             0.27719703 0.15945987  0.24670097  0.087761781 0.6875432
#> Psi[2,1]             0.02876495 0.06199163  0.02162032 -0.085098737 0.1535284
#> Psi[2,2]             0.17523054 0.07167922  0.16054066  0.089900504 0.3392480
#> 
#> $wide$draws
#> NULL
#> 
#> $wide$chain
#>  [1] 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
#> [39] 1 1 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2
#> [77] 2 2 2 2
#> 
#> $wide$iteration
#>  [1]  1  2  3  4  5  6  7  8  9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25
#> [26] 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40  1  2  3  4  5  6  7  8  9 10
#> [51] 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35
#> [76] 36 37 38 39 40
#> 
#> $wide$level
#> [1] 0.95
#> 
#> $wide$method
#> [1] "gibbs_random_intercept"
#> 
#> 
#> $tight
#> $tight$summary
#>                            mean         sd       median       lower     upper
#> B[(Intercept),ilr1]  0.15177034 0.14130712  0.169940922 -0.12048683 0.3900884
#> B[(Intercept),ilr2] -0.01343823 0.12440311 -0.002183859 -0.25567374 0.1763068
#> Sigma[1,1]           0.46193508 0.10095255  0.456708427  0.31608464 0.6602633
#> Sigma[2,1]           0.12473180 0.06154220  0.111596542  0.03723712 0.2430138
#> Sigma[2,2]           0.43403214 0.08329237  0.415210889  0.32658778 0.6386977
#> Psi[1,1]             0.29133946 0.12263496  0.275877826  0.12876593 0.5841496
#> Psi[2,1]            -0.01827370 0.06464305 -0.021284507 -0.12785126 0.1138079
#> Psi[2,2]             0.17290511 0.07302968  0.153412892  0.07573107 0.3511602
#> 
#> $tight$draws
#> NULL
#> 
#> $tight$chain
#>  [1] 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1
#> [39] 1 1 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2
#> [77] 2 2 2 2
#> 
#> $tight$iteration
#>  [1]  1  2  3  4  5  6  7  8  9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25
#> [26] 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40  1  2  3  4  5  6  7  8  9 10
#> [51] 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35
#> [76] 36 37 38 39 40
#> 
#> $tight$level
#> [1] 0.95
#> 
#> $tight$method
#> [1] "gibbs_random_intercept"
#> 
#> 
# }
```
