# Clustering in Aitchison geometry

Clustering in Aitchison geometry.

## Usage

``` r
coda_cluster(x, k = 2L, method = c("ward", "kmeans", "pam",
  "complete", "average"), basis = NULL, nstart = 25L,
  seed = NULL, silhouette = TRUE)
# S3 method for class 'agri_coda_cluster'
plot(x, ...)
```

## Arguments

- ...:

  Additional arguments for dendrogram plot.

- x:

  Positive numeric matrix, data frame or compositional object; for plot,
  a fitted cluster object. Rows are observations; named columns are
  parts. Zeros must be handled explicitly.

- k:

  Number of clusters, at least two and less than the sample size.

- method:

  Ward.D2, k-means, PAM, complete or average linkage. PAM requires
  cluster.

- basis:

  Named orthonormal ILR basis, or NULL for the default Helmert basis.

- nstart:

  Number of random k-means starts.

- seed:

  Optional integer seed; a supplied seed preserves the caller RNG state.

- silhouette:

  Logical; compute individual silhouette widths (quadratic memory).

## Value

An agri_coda_cluster object with labels, Aitchison centers, optional
silhouette, transform and backend.

## Details

All distances are Euclidean on unscaled ILR. Reported centers are
Aitchison means even for PAM; medoids remain in the backend.
plot(object) draws a dendrogram for hierarchical fits.

## Examples

``` r
# \donttest{
# coda_cluster-01: Group by Ward minimum variance
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_cluster(x,k=3,method="ward")$cluster)
})
#>  [1] 1 1 1 1 2 1 1 2 1 1 3 2 1 3 1 3 1 2 2 1 2 1 3 2 1 1 3 3 1 1 1 2 1 2 1 3 3 1
#> [39] 1 1 2 1 1 2 1 1 1 1 1 1 1 2 1 1 1 2 1 1 2 2
# }

# \donttest{
# coda_cluster-02: Use K-means with reproducible starts
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_cluster(x,k=3,method="kmeans",seed=12)$centers)
})
#>           A         B         C
#> 1 0.6266814 0.2254868 0.1478318
#> 2 0.3379224 0.1940810 0.4679967
#> 3 0.2452760 0.4545952 0.3001288
# }

# \donttest{
# coda_cluster-03: Use complete linkage for four-part profiles
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_cluster(x4,k=2,method="complete")$silhouette)
})
#>  [1]  0.316108288  0.254201576  0.366950690  0.285687689  0.335227027
#>  [6] -0.049385124  0.392442599  0.249085540  0.438411158  0.198891782
#> [11]  0.406808985  0.254029937  0.204738324  0.328842552  0.329836890
#> [16]  0.362040046  0.158455505  0.279166982  0.323009802  0.279843732
#> [21]  0.307062435 -0.067135399  0.348003548  0.375481901  0.230357799
#> [26]  0.225747729  0.172068948  0.373965391  0.301746585  0.335393501
#> [31]  0.123583356  0.213691968  0.344540702  0.302042840  0.118731089
#> [36]  0.249537671  0.348079119  0.329490408  0.185340481  0.226914378
#> [41]  0.245597967  0.334738040  0.259415277  0.171228638  0.240190153
#> [46]  0.096109378  0.189846976  0.444464673  0.152628837  0.264728039
#> [51]  0.009007489  0.221795375  0.418375606  0.298384854  0.039427417
#> [56]  0.429794076 -0.137022944  0.210939709  0.079366773  0.399622755
# }
```
