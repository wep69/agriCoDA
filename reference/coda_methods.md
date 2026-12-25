# Inspect the agriCoDA method registry

Return the versioned inventory of exported functions and their
structural audit status.

## Usage

``` r
coda_methods(module = NULL)
```

## Arguments

- module:

  Character vector of source module names, or NULL for all.

## Value

A data frame of function names, source modules, documentation titles and
audit information.

## Details

A static inventory is not certification of numerical or statistical
correctness. Runtime validation is recorded separately.

## Examples

``` r
# coda_methods-01: Inspect complete installed function registry
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(head(coda_methods()))
})
#>       function_name            module
#> 1    coda_allometry complete-mixtures
#> 2        coda_alpha       alternative
#> 3    coda_alpha_inv       alternative
#> 4          coda_alr   transformations
#> 5      coda_alr_inv   transformations
#> 6 coda_amalgamation         selection
#>                                        title has_usage has_examples
#> 1 Descriptive loglinear size-shape allometry      true         true
#> 2                 Alpha power transformation      true         true
#> 3               Inverse alpha transformation      true         true
#> 4              Additive logratio coordinates      true         true
#> 5                  Inverse additive logratio      true         true
#> 6  Amalgamate composition parts by summation      true         true
#>         direct_test_mentions module_namespaces    structural_status
#> 1               extensions.R       stats;utils export_alias_present
#> 2 advanced.R;coverage-gaps.R                   export_alias_present
#> 3            coverage-gaps.R                   export_alias_present
#> 4                     core.R             utils export_alias_present
#> 5                     core.R             utils export_alias_present
#> 6                 learning.R             stats export_alias_present
#>   runtime_status
#> 1        not_run
#> 2        not_run
#> 3        not_run
#> 4        not_run
#> 5        not_run
#> 6        not_run

# coda_methods-02: Filter spatial functions
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_methods("spatial"))
})
#>           function_name  module                                        title
#> 1        coda_cokriging spatial Collocated separable compositional cokriging
#> 2          coda_kriging spatial     Separable compositional ordinary kriging
#> 3              coda_map spatial       Plot spatial compositional predictions
#> 4       coda_spatial_cv spatial            Spatial hold-group-out validation
#> 5 coda_spatial_simulate spatial         Joint conditional spatial simulation
#> 6        coda_variogram spatial               Empirical ILR cross-variograms
#>   has_usage has_examples         direct_test_mentions        module_namespaces
#> 1      true         true                 extensions.R grDevices;graphics;stats
#> 2      true         true coverage-gaps.R;extensions.R grDevices;graphics;stats
#> 3      true         true              coverage-gaps.R grDevices;graphics;stats
#> 4      true         true                 extensions.R grDevices;graphics;stats
#> 5      true         true                 extensions.R grDevices;graphics;stats
#> 6      true         true                 extensions.R grDevices;graphics;stats
#>      structural_status runtime_status
#> 1 export_alias_present        not_run
#> 2 export_alias_present        not_run
#> 3 export_alias_present        not_run
#> 4 export_alias_present        not_run
#> 5 export_alias_present        not_run
#> 6 export_alias_present        not_run

# coda_methods-03: Find functions in two modules
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  print(coda_methods(c("geometry","weights")))
})
#>            function_name   module                                   title
#> 1            coda_center geometry                        Aitchison center
#> 2               coda_clr geometry           Centered logratio coordinates
#> 3           coda_clr_inv geometry               Inverse centered logratio
#> 4              coda_dist geometry                      Aitchison distance
#> 5           coda_perturb geometry                  Aitchison perturbation
#> 6             coda_power geometry                      Aitchison powering
#> 7    coda_subcomposition geometry                Extract a subcomposition
#> 8   coda_total_variation geometry           Total compositional variation
#> 9         coda_variation geometry               Logratio variation matrix
#> 10     coda_weighted_clr  weights             Weighted centered logratios
#> 11     coda_weighted_ilr  weights Weighted isometric logratio coordinates
#> 12 coda_weighted_ilr_inv  weights                    Inverse weighted ILR
#>    has_usage has_examples                          direct_test_mentions
#> 1       true         true                                        core.R
#> 2       true         true advanced.R;core.R;extensions.R;multivariate.R
#> 3       true         true                                        core.R
#> 4       true         true              advanced.R;core.R;multivariate.R
#> 5       true         true                                        core.R
#> 6       true         true                                        core.R
#> 7       true         true                                        core.R
#> 8       true         true                         core.R;multivariate.R
#> 9       true         true                         core.R;multivariate.R
#> 10      true         true                                    advanced.R
#> 11      true         true                                    advanced.R
#> 12      true         true                                    advanced.R
#>    module_namespaces    structural_status runtime_status
#> 1              stats export_alias_present        not_run
#> 2              stats export_alias_present        not_run
#> 3              stats export_alias_present        not_run
#> 4              stats export_alias_present        not_run
#> 5              stats export_alias_present        not_run
#> 6              stats export_alias_present        not_run
#> 7              stats export_alias_present        not_run
#> 8              stats export_alias_present        not_run
#> 9              stats export_alias_present        not_run
#> 10                   export_alias_present        not_run
#> 11                   export_alias_present        not_run
#> 12                   export_alias_present        not_run
```
