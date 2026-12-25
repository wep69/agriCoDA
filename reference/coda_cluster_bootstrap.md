# Bootstrap stability of clusters

Bootstrap stability of clusters.

## Usage

``` r
coda_cluster_bootstrap(object, B = 100L, seed = NULL)
```

## Arguments

- object:

  Fitted object returned by the indicated fitting function.

- B:

  Number of independent resampling replicates.

- seed:

  Optional integer seed; a supplied seed preserves the caller RNG state.

## Value

Clusterwise Jaccard summaries and individual replicate status.

## Details

IID in-bag row bootstrap, duplicates contribute to refitting but overlap
uses unique sampled rows. Ambiguous duplicate assignment is a failed
replicate. Not out-of-bag prediction or confidence intervals.

## Examples

``` r
# \donttest{
# coda_cluster_bootstrap-01: Assess Ward clusters using in-bag bootstrap
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_cluster_bootstrap(coda_cluster(x,k=3),B=20,seed=12))
})
#> $summary
#>          cluster mean_jaccard valid      q025      q975
#> cluster1       1    0.6660705    20 0.3783696 0.8712963
#> cluster2       2    0.6529167    20 0.3396635 0.9000000
#> cluster3       3    0.5260134    20 0.1519886 1.0000000
#> 
#> $jaccard
#>        cluster1  cluster2  cluster3
#>  [1,] 0.8888889 0.9000000 0.6666667
#>  [2,] 0.7894737 0.7142857 1.0000000
#>  [3,] 0.8076923 0.7500000 0.6666667
#>  [4,] 0.7500000 0.6000000 1.0000000
#>  [5,] 0.5312500 0.9000000 0.1818182
#>  [6,] 0.6666667 0.3750000 0.2500000
#>  [7,] 0.8518519 0.7142857 0.5000000
#>  [8,] 0.6153846 0.5238095 1.0000000
#>  [9,] 0.5312500 0.7500000 0.1904762
#> [10,] 0.8214286 0.6923077 0.8333333
#> [11,] 0.5652174 0.6666667 0.1250000
#> [12,] 0.8148148 0.6428571 1.0000000
#> [13,] 0.7727273 0.8333333 0.4166667
#> [14,] 0.3913043 0.3076923 0.1923077
#> [15,] 0.6086957 0.7000000 0.4545455
#> [16,] 0.6521739 0.5000000 0.2727273
#> [17,] 0.3666667 0.6666667 0.3888889
#> [18,] 0.8461538 0.7500000 0.8571429
#> [19,] 0.5312500 0.5714286 0.2608696
#> [20,] 0.5185185 0.5000000 0.2631579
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
#> [1] "iid bootstrap in-bag"
#> 
#> $interpretation
#> [1] "Descriptive resampling stability, not confidence intervals or external validation."
#> 
# }

# \donttest{
# coda_cluster_bootstrap-02: Assess average-linkage clusters
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_cluster_bootstrap(coda_cluster(x,method="average"),B=20,seed=12))
})
#> $summary
#>          cluster mean_jaccard valid       q025 q975
#> cluster1       1    0.9732144    20 0.87222222    1
#> cluster2       2    0.7740354    15 0.02795699    1
#> 
#> $jaccard
#>        cluster1   cluster2
#>  [1,] 1.0000000 1.00000000
#>  [2,] 0.8571429 0.03225806
#>  [3,] 0.9743590 0.50000000
#>  [4,] 1.0000000 1.00000000
#>  [5,] 1.0000000 1.00000000
#>  [6,] 0.8888889         NA
#>  [7,] 1.0000000 1.00000000
#>  [8,] 1.0000000 1.00000000
#>  [9,] 0.9756098         NA
#> [10,] 1.0000000 1.00000000
#> [11,] 0.9696970         NA
#> [12,] 1.0000000 1.00000000
#> [13,] 0.9230769 0.05263158
#> [14,] 0.9750000         NA
#> [15,] 1.0000000 1.00000000
#> [16,] 0.9736842         NA
#> [17,] 1.0000000 1.00000000
#> [18,] 0.9268293 0.02564103
#> [19,] 1.0000000 1.00000000
#> [20,] 1.0000000 1.00000000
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
#> [1] "iid bootstrap in-bag"
#> 
#> $interpretation
#> [1] "Descriptive resampling stability, not confidence intervals or external validation."
#> 
# }

# \donttest{
# coda_cluster_bootstrap-03: Assess a two-cluster K-means solution
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_cluster_bootstrap(coda_cluster(x4,method="kmeans",seed=12),B=20,seed=12))
})
#> $summary
#>          cluster mean_jaccard valid   q025 q975
#> cluster1       1    0.6536842    20 0.3825    1
#> cluster2       2    0.5874627    20 0.2500    1
#> 
#> $jaccard
#>        cluster1  cluster2
#>  [1,] 1.0000000 1.0000000
#>  [2,] 0.4000000 0.5000000
#>  [3,] 0.6206897 0.4500000
#>  [4,] 0.4090909 0.4705882
#>  [5,] 0.4583333 0.5357143
#>  [6,] 0.7878788 0.5333333
#>  [7,] 0.9583333 0.9166667
#>  [8,] 0.4285714 0.2500000
#>  [9,] 0.8928571 0.7692308
#> [10,] 0.5625000 0.3333333
#> [11,] 1.0000000 1.0000000
#> [12,] 0.8400000 0.7333333
#> [13,] 0.6000000 0.6521739
#> [14,] 0.8888889 0.8125000
#> [15,] 0.5675676 0.3437500
#> [16,] 0.3666667 0.3448276
#> [17,] 0.9444444 0.9375000
#> [18,] 0.4705882 0.2500000
#> [19,] 0.4772727 0.4324324
#> [20,] 0.4000000 0.4838710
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
#> [1] "iid bootstrap in-bag"
#> 
#> $interpretation
#> [1] "Descriptive resampling stability, not confidence intervals or external validation."
#> 
# }
```
