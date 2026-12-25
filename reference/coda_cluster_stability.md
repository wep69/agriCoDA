# Subsampling stability of clusters

Subsampling stability of clusters.

## Usage

``` r
coda_cluster_stability(object, B = 100L, fraction = 0.8, seed = NULL)
```

## Arguments

- object:

  Fitted object returned by the indicated fitting function.

- B:

  Number of independent resampling replicates.

- fraction:

  Fraction of rows sampled without replacement.

- seed:

  Optional integer seed; a supplied seed preserves the caller RNG state.

## Value

Clusterwise mean Jaccard overlap, empirical quantiles, valid counts,
replicate matrix and failure reasons.

## Details

IID subsampling of rows, matching each original cluster to its best
resampled cluster on common observations. Matching is not one-to-one.
Quantiles are descriptive, not confidence intervals. Not appropriate for
dependent units without redesigned sampling.

## Examples

``` r
# \donttest{
# coda_cluster_stability-01: Assess Ward labels under subsampling
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_cluster_stability(coda_cluster(x,k=3),B=20,seed=12))
})
#> $summary
#>          cluster mean_jaccard valid      q025      q975
#> cluster1       1    0.7363191    20 0.5284848 0.9508351
#> cluster2       2    0.6202877    20 0.3083333 0.9568182
#> cluster3       3    0.7019623    20 0.1855090 1.0000000
#> 
#> $jaccard
#>        cluster1  cluster2  cluster3
#>  [1,] 0.8214286 0.3846154 0.3500000
#>  [2,] 0.6333333 0.3636364 0.2631579
#>  [3,] 0.7500000 0.6666667 1.0000000
#>  [4,] 0.4857143 1.0000000 0.2916667
#>  [5,] 0.8181818 0.6875000 0.8000000
#>  [6,] 0.6896552 0.5500000 1.0000000
#>  [7,] 0.8214286 0.7058824 1.0000000
#>  [8,] 0.6451613 0.5714286 0.7142857
#>  [9,] 0.9310345 0.8461538 1.0000000
#> [10,] 0.8620690 0.7333333 1.0000000
#> [11,] 0.6756757 0.9090909 0.1379310
#> [12,] 0.8387097 0.6666667 1.0000000
#> [13,] 0.8333333 0.7058824 1.0000000
#> [14,] 0.9687500 0.9000000 1.0000000
#> [15,] 0.6000000 0.4545455 1.0000000
#> [16,] 0.6363636 0.3333333 0.2666667
#> [17,] 0.6666667 0.5000000 1.0000000
#> [18,] 0.6666667 0.3913043 0.2380952
#> [19,] 0.5757576 0.2857143 0.2631579
#> [20,] 0.8064516 0.7500000 0.7142857
#> 
#> $status
#>  [1] "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok"
#> [16] "ok" "ok" "ok" "ok" "ok"
#> 
#> $successful
#> [1] 20
#> 
#> $B
#> [1] 20
#> 
#> $seed
#> [1] 12
#> 
#> $scheme
#> [1] "iid subsampling"
#> 
#> $interpretation
#> [1] "Descriptive resampling stability, not confidence intervals or external validation."
#> 
# }

# \donttest{
# coda_cluster_stability-02: Assess stability of K-means assignments
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_cluster_stability(coda_cluster(x,method="kmeans",seed=12),B=20,seed=12))
})
#> $summary
#>          cluster mean_jaccard valid      q025 q975
#> cluster1       1    0.9451781    20 0.8120235    1
#> cluster2       2    0.9101223    20 0.6984962    1
#> 
#> $jaccard
#>        cluster1  cluster2
#>  [1,] 0.9375000 0.8888889
#>  [2,] 0.9687500 0.9411765
#>  [3,] 0.8181818 0.7142857
#>  [4,] 1.0000000 1.0000000
#>  [5,] 1.0000000 1.0000000
#>  [6,] 1.0000000 1.0000000
#>  [7,] 1.0000000 1.0000000
#>  [8,] 0.9375000 0.8888889
#>  [9,] 0.8064516 0.7391304
#> [10,] 1.0000000 1.0000000
#> [11,] 0.8285714 0.6842105
#> [12,] 1.0000000 1.0000000
#> [13,] 1.0000000 1.0000000
#> [14,] 0.8181818 0.7142857
#> [15,] 0.8529412 0.7368421
#> [16,] 1.0000000 1.0000000
#> [17,] 1.0000000 1.0000000
#> [18,] 1.0000000 1.0000000
#> [19,] 0.9354839 0.8947368
#> [20,] 1.0000000 1.0000000
#> 
#> $status
#>  [1] "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok"
#> [16] "ok" "ok" "ok" "ok" "ok"
#> 
#> $successful
#> [1] 20
#> 
#> $B
#> [1] 20
#> 
#> $seed
#> [1] 12
#> 
#> $scheme
#> [1] "iid subsampling"
#> 
#> $interpretation
#> [1] "Descriptive resampling stability, not confidence intervals or external validation."
#> 
# }

# \donttest{
# coda_cluster_stability-03: Use a smaller sampling fraction to probe sensitivity
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_cluster_stability(coda_cluster(x4,k=3),B=20,fraction=.6,seed=12))
})
#> $summary
#>          cluster mean_jaccard valid      q025      q975
#> cluster1       1    0.6061760    20 0.3531250 0.8761364
#> cluster2       2    0.6303046    20 0.4012500 0.9068376
#> cluster3       3    0.5087429    20 0.1105769 1.0000000
#> 
#> $jaccard
#>        cluster1  cluster2   cluster3
#>  [1,] 0.6315789 0.6666667 0.57142857
#>  [2,] 0.6666667 0.3571429 0.38461538
#>  [3,] 0.7368421 0.5333333 0.23076923
#>  [4,] 0.6500000 0.6190476 0.66666667
#>  [5,] 0.5714286 0.6666667 0.50000000
#>  [6,] 0.9545455 0.9230769 1.00000000
#>  [7,] 0.6875000 0.5714286 0.07142857
#>  [8,] 0.6250000 0.8095238 0.60000000
#>  [9,] 0.5000000 0.5714286 0.80000000
#> [10,] 0.6956522 0.6666667 0.60000000
#> [11,] 0.6363636 0.5000000 1.00000000
#> [12,] 0.4736842 0.4736842 0.15384615
#> [13,] 0.6111111 0.7222222 0.71428571
#> [14,] 0.4444444 0.8888889 0.20000000
#> [15,] 0.7647059 0.5263158 0.18181818
#> [16,] 0.7894737 0.4500000 0.20000000
#> [17,] 0.3750000 0.6000000 1.00000000
#> [18,] 0.5000000 0.8888889 0.20000000
#> [19,] 0.4761905 0.6111111 0.50000000
#> [20,] 0.3333333 0.5600000 0.60000000
#> 
#> $status
#>  [1] "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok" "ok"
#> [16] "ok" "ok" "ok" "ok" "ok"
#> 
#> $successful
#> [1] 20
#> 
#> $B
#> [1] 20
#> 
#> $seed
#> [1] 12
#> 
#> $scheme
#> [1] "iid subsampling"
#> 
#> $interpretation
#> [1] "Descriptive resampling stability, not confidence intervals or external validation."
#> 
# }
```
