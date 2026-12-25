# Discriminant analysis of compositions

Discriminant analysis of compositions.

## Usage

``` r
coda_discriminant(x, group, method = c("lda", "qda"),
  basis = NULL, prior = NULL)
# S3 method for class 'agri_coda_discriminant'
predict(object, newdata, ...)
```

## Arguments

- newdata:

  New positive compositions with matching part names and order.

- ...:

  Additional backend arguments, where supported.

- object:

  Fitted object.

- x:

  Positive numeric matrix, data frame or compositional object. Rows are
  observations; named columns are parts. Zeros must be handled
  explicitly.

- group:

  Group labels aligned with rows; missing labels are not permitted.

- method:

  Linear or quadratic discriminant analysis.

- basis:

  Named orthonormal ILR basis, or NULL for the default Helmert basis.

- prior:

  Positive class probabilities summing to one, in factor-level order;
  NULL uses observed frequencies.

## Value

An agri_coda_discriminant object with transform, backend and class
metadata. predict returns backend classes and posterior probabilities.

## Details

Requires MASS. Full within-group covariance rank is mandatory (pooled
for LDA; per class for QDA). No automatic regularization or model
selection. Apparent classification is not validated prediction.

## Examples

``` r
# \donttest{
# coda_discriminant-01: Classify treatment labels with pooled covariance
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("MASS", quietly = TRUE)) print(coda_discriminant(x, d$trt,
    method = "lda")) else message("Optional dependency unavailable: MASS")
})
#> $transform
#> $method
#> [1] "ilr"
#> 
#> $coordinates
#>                ilr1        ilr2
#>  [1,]  0.0429685372  0.29423265
#>  [2,]  0.1074843557 -0.31335816
#>  [3,]  0.1598237344  0.20561938
#>  [4,]  0.2798246508 -0.14306135
#>  [5,]  0.0986725129  0.81638168
#>  [6,]  0.0048579437 -0.86917293
#>  [7,]  0.8030985750 -0.25515292
#>  [8,] -0.2408359185  0.35567466
#>  [9,]  0.5793243759  0.19101775
#> [10,]  0.0720703266 -0.13574699
#> [11,] -1.3762390378 -0.27529720
#> [12,]  0.9126624998  1.41034611
#> [13,]  0.2431437106 -0.80830557
#> [14,] -0.6452779877  0.04657280
#> [15,]  0.3670963537 -0.35617651
#> [16,] -0.6389714802 -0.09794942
#> [17,] -0.0006545569 -0.05139124
#> [18,]  0.1128704611  1.05611988
#> [19,]  0.6498449122  1.62887985
#> [20,]  0.1189581421 -0.26749088
#> [21,] -0.1069175026  0.74832500
#> [22,] -0.0086068536 -0.62031293
#> [23,] -1.8977651451 -0.51389183
#> [24,]  0.6594247267  1.29958253
#> [25,] -0.1890830932  0.05139687
#> [26,]  0.5645965187 -0.78298858
#> [27,] -0.5310211023 -0.55975835
#> [28,] -0.7662057004  0.06808997
#> [29,]  0.0258431965  0.19731642
#> [30,]  1.1718589595 -0.14296560
#> [31,]  0.2212044456 -0.34111087
#> [32,]  0.2552886463  0.59209189
#> [33,]  1.5524279095  0.21821262
#> [34,]  1.6188527246  1.15279931
#> [35,]  0.2096130877 -0.39351384
#> [36,] -0.3612549844 -0.54890237
#> [37,] -0.7235626683  0.10391599
#> [38,]  0.2400596667 -0.23129978
#> [39,]  0.4935579684 -0.52953802
#> [40,]  0.0586577796 -0.17532396
#> [41,] -0.2769629125  0.75836288
#> [42,]  0.6175551112  0.03628687
#> [43,] -0.2720587331 -1.48449198
#> [44,]  0.4775289770  0.54626015
#> [45,]  0.9348151487 -0.85709508
#> [46,]  0.3775238687 -0.73432045
#> [47,]  0.6787243399 -0.82080785
#> [48,]  0.9773157041  0.17514022
#> [49,]  0.4698664257 -0.60264126
#> [50,]  0.7398021318 -0.78901542
#> [51,]  0.1085461193 -0.38953680
#> [52,]  0.3488510511  1.06276154
#> [53,]  1.1266977613  0.07284961
#> [54,]  1.9004916755 -0.62245691
#> [55,] -0.0378348839  0.37764272
#> [56,]  1.0523231134  0.71489379
#> [57,]  0.0178368274 -0.28670312
#> [58,]  0.0666502031 -0.37521566
#> [59,] -0.2894725332  0.40796744
#> [60,]  0.4197350756  0.49289990
#> attr(,"basis")
#>         ilr1       ilr2
#> A  0.7071068  0.4082483
#> B -0.7071068  0.4082483
#> C  0.0000000 -0.8164966
#> 
#> $parts
#> [1] "A" "B" "C"
#> 
#> $basis
#>         ilr1       ilr2
#> A  0.7071068  0.4082483
#> B -0.7071068  0.4082483
#> C  0.0000000 -0.8164966
#> 
#> $denominator
#> NULL
#> 
#> $total
#> [1] 1
#> 
#> $power
#> NULL
#> 
#> $weights
#> NULL
#> 
#> $weighted_basis
#> NULL
#> 
#> attr(,"class")
#> [1] "agri_coda_transform"
#> 
#> $backend
#> Call:
#> lda(m$z, grouping = g, prior = prior)
#> 
#> Prior probabilities of groups:
#>         a         b         c 
#> 0.3333333 0.3333333 0.3333333 
#> 
#> Group means:
#>         ilr1         ilr2
#> a 0.13081169 -0.051695723
#> b 0.04841922  0.003465827
#> c 0.49955035  0.033562228
#> 
#> Coefficients of linear discriminants:
#>              LD1        LD2
#> ilr1  1.57954563  0.1805198
#> ilr2 -0.06945548 -1.5555985
#> 
#> Proportion of trace:
#>   LD1   LD2 
#> 0.982 0.018 
#> 
#> $method
#> [1] "lda"
#> 
#> $levels
#> [1] "a" "b" "c"
#> 
#> $prior
#> [1] 0.3333333 0.3333333 0.3333333
#> 
#> $validation
#> [1] "apparent fit only; independent or grouped validation required"
#> 
#> attr(,"class")
#> [1] "agri_coda_discriminant"
# }
# \donttest{
# coda_discriminant-02: Allow class-specific covariance matrices
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("MASS", quietly = TRUE)) print(coda_discriminant(x, d$trt,
    method = "qda")) else message("Optional dependency unavailable: MASS")
})
#> $transform
#> $method
#> [1] "ilr"
#> 
#> $coordinates
#>                ilr1        ilr2
#>  [1,]  0.0429685372  0.29423265
#>  [2,]  0.1074843557 -0.31335816
#>  [3,]  0.1598237344  0.20561938
#>  [4,]  0.2798246508 -0.14306135
#>  [5,]  0.0986725129  0.81638168
#>  [6,]  0.0048579437 -0.86917293
#>  [7,]  0.8030985750 -0.25515292
#>  [8,] -0.2408359185  0.35567466
#>  [9,]  0.5793243759  0.19101775
#> [10,]  0.0720703266 -0.13574699
#> [11,] -1.3762390378 -0.27529720
#> [12,]  0.9126624998  1.41034611
#> [13,]  0.2431437106 -0.80830557
#> [14,] -0.6452779877  0.04657280
#> [15,]  0.3670963537 -0.35617651
#> [16,] -0.6389714802 -0.09794942
#> [17,] -0.0006545569 -0.05139124
#> [18,]  0.1128704611  1.05611988
#> [19,]  0.6498449122  1.62887985
#> [20,]  0.1189581421 -0.26749088
#> [21,] -0.1069175026  0.74832500
#> [22,] -0.0086068536 -0.62031293
#> [23,] -1.8977651451 -0.51389183
#> [24,]  0.6594247267  1.29958253
#> [25,] -0.1890830932  0.05139687
#> [26,]  0.5645965187 -0.78298858
#> [27,] -0.5310211023 -0.55975835
#> [28,] -0.7662057004  0.06808997
#> [29,]  0.0258431965  0.19731642
#> [30,]  1.1718589595 -0.14296560
#> [31,]  0.2212044456 -0.34111087
#> [32,]  0.2552886463  0.59209189
#> [33,]  1.5524279095  0.21821262
#> [34,]  1.6188527246  1.15279931
#> [35,]  0.2096130877 -0.39351384
#> [36,] -0.3612549844 -0.54890237
#> [37,] -0.7235626683  0.10391599
#> [38,]  0.2400596667 -0.23129978
#> [39,]  0.4935579684 -0.52953802
#> [40,]  0.0586577796 -0.17532396
#> [41,] -0.2769629125  0.75836288
#> [42,]  0.6175551112  0.03628687
#> [43,] -0.2720587331 -1.48449198
#> [44,]  0.4775289770  0.54626015
#> [45,]  0.9348151487 -0.85709508
#> [46,]  0.3775238687 -0.73432045
#> [47,]  0.6787243399 -0.82080785
#> [48,]  0.9773157041  0.17514022
#> [49,]  0.4698664257 -0.60264126
#> [50,]  0.7398021318 -0.78901542
#> [51,]  0.1085461193 -0.38953680
#> [52,]  0.3488510511  1.06276154
#> [53,]  1.1266977613  0.07284961
#> [54,]  1.9004916755 -0.62245691
#> [55,] -0.0378348839  0.37764272
#> [56,]  1.0523231134  0.71489379
#> [57,]  0.0178368274 -0.28670312
#> [58,]  0.0666502031 -0.37521566
#> [59,] -0.2894725332  0.40796744
#> [60,]  0.4197350756  0.49289990
#> attr(,"basis")
#>         ilr1       ilr2
#> A  0.7071068  0.4082483
#> B -0.7071068  0.4082483
#> C  0.0000000 -0.8164966
#> 
#> $parts
#> [1] "A" "B" "C"
#> 
#> $basis
#>         ilr1       ilr2
#> A  0.7071068  0.4082483
#> B -0.7071068  0.4082483
#> C  0.0000000 -0.8164966
#> 
#> $denominator
#> NULL
#> 
#> $total
#> [1] 1
#> 
#> $power
#> NULL
#> 
#> $weights
#> NULL
#> 
#> $weighted_basis
#> NULL
#> 
#> attr(,"class")
#> [1] "agri_coda_transform"
#> 
#> $backend
#> Call:
#> qda(m$z, grouping = g, prior = prior)
#> 
#> Prior probabilities of groups:
#>         a         b         c 
#> 0.3333333 0.3333333 0.3333333 
#> 
#> Group means:
#>         ilr1         ilr2
#> a 0.13081169 -0.051695723
#> b 0.04841922  0.003465827
#> c 0.49955035  0.033562228
#> 
#> $method
#> [1] "qda"
#> 
#> $levels
#> [1] "a" "b" "c"
#> 
#> $prior
#> [1] 0.3333333 0.3333333 0.3333333
#> 
#> $validation
#> [1] "apparent fit only; independent or grouped validation required"
#> 
#> attr(,"class")
#> [1] "agri_coda_discriminant"
# }
# \donttest{
# coda_discriminant-03: Predict held-out class probabilities
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  if (requireNamespace("MASS", quietly = TRUE)) {
    f <- coda_discriminant(x[1:45, ], d$trt[1:45])
    print(predict(f, x[46:60, ]))
  } else {
    message("Optional dependency unavailable: MASS")
  }
})
#> $class
#>  [1] c c c c c a c c c b c a a b c
#> Levels: a b c
#> 
#> $posterior
#>               a          b         c
#>  [1,] 0.3855995 0.21414680 0.4002537
#>  [2,] 0.3618935 0.15490396 0.4832025
#>  [3,] 0.2969507 0.14903993 0.5540094
#>  [4,] 0.3730877 0.20333925 0.4235730
#>  [5,] 0.3540544 0.14651580 0.4994298
#>  [6,] 0.3811632 0.29615005 0.3226868
#>  [7,] 0.3028961 0.34385803 0.3532459
#>  [8,] 0.2828797 0.12194899 0.5951713
#>  [9,] 0.1978222 0.03639434 0.7657834
#> [10,] 0.3379034 0.39415193 0.2679446
#> [11,] 0.2732236 0.15959697 0.5671794
#> [12,] 0.3766298 0.32601781 0.2973524
#> [13,] 0.3811077 0.30730058 0.3115917
#> [14,] 0.3260398 0.46515682 0.2088033
#> [15,] 0.3279838 0.28329934 0.3887169
#> 
#> $x
#>               LD1         LD2
#>  [1,]  0.64716290  1.19738470
#>  [2,]  1.17339746  1.37719524
#>  [3,]  1.36998192 -0.09835069
#>  [4,]  0.76095273  1.01064625
#>  [5,]  1.26528209  1.33823572
#>  [6,]  0.09681591  0.62775300
#>  [7,]  0.05944454 -1.55471781
#>  [8,]  1.64882207  0.08163945
#>  [9,]  3.14292744  1.26693191
#> [10,] -0.37686675 -0.56831712
#> [11,]  1.33233778 -0.91173572
#> [12,] -0.08474221  0.45620082
#> [13,]  0.02293000  0.59923919
#> [14,] -0.80390688 -0.65443088
#> [15,]  0.34843766 -0.67225451
#> 
# }
```
