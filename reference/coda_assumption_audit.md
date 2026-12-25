# Audit compositional assumptions

Audit compositional assumptions with explicit assumptions and
reproducibility metadata.

## Usage

``` r
coda_assumption_audit(x, data = NULL, design = NULL, sensitivity = NULL)
```

## Arguments

- x:

  Composition matrix or supported data object; in relevance, paired
  positive draw matrix or three-dimensional array. For sensitivity, raw
  matrix may contain missing values requiring explicit handling.

- data:

  Complete aligned metadata data frame, or NULL when not needed.

- design:

  Optional validated coda_design object aligned with x.

- sensitivity:

  Optional sensitivity result.

## Details

Screens zeros, invalid values, sample dimension and experimental
structure. Supply a coda_design object; if data also supplied it must
match the validated design metadata. Cannot certify independence, model
fit or causal interpretation.

## Value

List containing estimates, draws or scenario results and audit metadata.

## Examples

``` r
# \donttest{
# coda_assumption_audit-01: Identify zeros before transformation
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_assumption_audit(xz))
})
#> $data_audit
#> $data_audit$n
#> [1] 60
#> 
#> $data_audit$D
#> [1] 3
#> 
#> $data_audit$parts
#> [1] "A" "B" "C"
#> 
#> $data_audit$missing
#> A B C 
#> 0 0 0 
#> 
#> $data_audit$nonfinite
#> A B C 
#> 0 0 0 
#> 
#> $data_audit$negatives
#> A B C 
#> 0 0 0 
#> 
#> $data_audit$zeros
#> A B C 
#> 0 3 0 
#> 
#> $data_audit$zero_rows
#> integer(0)
#> 
#> $data_audit$totals
#>  [1] 1.533931 2.961020 4.251300 3.456305 6.182790 5.404129 2.503807 5.274944
#>  [9] 4.058902 2.541052 5.199280 5.048343 1.994167 3.099465 4.493233 3.341383
#> [17] 5.582331 5.959565 3.341592 5.150687 3.308091 4.243529 5.685411 2.340747
#> [25] 3.212667 3.900924 2.973075 3.217811 3.295806 3.865194 4.258639 3.839248
#> [33] 5.667443 8.959253 4.528224 2.808389 2.447483 3.281962 2.369280 1.968114
#> [41] 5.651839 3.383050 4.777407 2.709749 3.964236 3.859110 4.832208 3.192632
#> [49] 3.297964 3.326749 4.021630 3.201046 4.724501 5.980170 3.408303 4.772087
#> [57] 3.361135 4.481579 3.848842 3.987404
#> 
#> $data_audit$logratio_ready
#> [1] FALSE
#> 
#> $data_audit$current_logratio_ready
#> [1] FALSE
#> 
#> $data_audit$preprocessing
#> [1] "none"
#> 
#> $data_audit$zero_mechanism
#> [1] "not inferred"
#> 
#> 
#> $metadata_columns
#> character(0)
#> 
#> $design
#> NULL
#> 
#> $issues
#> [1] "Zeros observed: classify mechanisms; no automatic replacement."   
#> [2] "No experimental design supplied; independence is not established."
#> 
#> $sensitivity
#> NULL
#> 
#> $checks_pending
#> [1] "Scientific definition of parts and total"              
#> [2] "Zero/missing mechanisms"                               
#> [3] "Experimental unit and dependence"                      
#> [4] "Model assumptions, calibration and external validation"
#> [5] "Prior and preprocessing sensitivity"                   
#> 
#> $note
#> [1] "Audit flags are screening only, not certification or an automatic choice of method."
#> 
# }
# \donttest{
# coda_assumption_audit-02: Record complete-block design
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  print(coda_assumption_audit(x, design = coda_design(d, "DBC", "trt", "id", block = "block")))
})
#> $data_audit
#> $data_audit$n
#> [1] 60
#> 
#> $data_audit$D
#> [1] 3
#> 
#> $data_audit$parts
#> [1] "A" "B" "C"
#> 
#> $data_audit$missing
#> A B C 
#> 0 0 0 
#> 
#> $data_audit$nonfinite
#> A B C 
#> 0 0 0 
#> 
#> $data_audit$negatives
#> A B C 
#> 0 0 0 
#> 
#> $data_audit$zeros
#> A B C 
#> 0 0 0 
#> 
#> $data_audit$zero_rows
#> integer(0)
#> 
#> $data_audit$totals
#>  [1] 2.394921 2.961020 4.251300 4.632851 6.182790 5.404129 2.956959 5.274944
#>  [9] 4.058902 2.541052 5.199280 5.048343 1.994167 3.099465 4.493233 3.341383
#> [17] 5.582331 5.959565 3.341592 5.150687 3.308091 4.243529 5.685411 2.340747
#> [25] 3.212667 3.900924 2.973075 3.217811 3.295806 3.865194 4.258639 3.839248
#> [33] 5.667443 8.959253 4.528224 2.808389 2.447483 3.281962 2.369280 1.968114
#> [41] 5.651839 3.383050 4.777407 2.709749 3.964236 3.859110 4.832208 3.192632
#> [49] 3.297964 3.326749 4.021630 3.201046 4.724501 5.980170 3.408303 4.772087
#> [57] 3.361135 4.481579 3.848842 3.987404
#> 
#> $data_audit$logratio_ready
#> [1] TRUE
#> 
#> $data_audit$current_logratio_ready
#> [1] TRUE
#> 
#> $data_audit$preprocessing
#> [1] "none"
#> 
#> $data_audit$zero_mechanism
#> [1] "not inferred"
#> 
#> 
#> $metadata_columns
#> character(0)
#> 
#> $design
#> [1] "DBC"
#> 
#> $issues
#> [1] "Dependent/blocked structure: justify resampling and modeling units; no automatic row bootstrap."
#> 
#> $sensitivity
#> NULL
#> 
#> $checks_pending
#> [1] "Scientific definition of parts and total"              
#> [2] "Zero/missing mechanisms"                               
#> [3] "Experimental unit and dependence"                      
#> [4] "Model assumptions, calibration and external validation"
#> [5] "Prior and preprocessing sensitivity"                   
#> 
#> $note
#> [1] "Audit flags are screening only, not certification or an automatic choice of method."
#> 
# }
# \donttest{
# coda_assumption_audit-03: Attach a sensitivity analysis to the audit
local({
  source(system.file("examples", "contrastive", "fixture.R",
    package = "agriCoDA"
  ), local = TRUE)
  s <- coda_sensitivity(xz, list(a = .001, b = .01), function(x, data,
    spec) c(v = coda_total_variation(coda_zero_replace(x, spec, "rounded"))))
  print(coda_assumption_audit(xz, sensitivity = s))
})
#> $data_audit
#> $data_audit$n
#> [1] 60
#> 
#> $data_audit$D
#> [1] 3
#> 
#> $data_audit$parts
#> [1] "A" "B" "C"
#> 
#> $data_audit$missing
#> A B C 
#> 0 0 0 
#> 
#> $data_audit$nonfinite
#> A B C 
#> 0 0 0 
#> 
#> $data_audit$negatives
#> A B C 
#> 0 0 0 
#> 
#> $data_audit$zeros
#> A B C 
#> 0 3 0 
#> 
#> $data_audit$zero_rows
#> integer(0)
#> 
#> $data_audit$totals
#>  [1] 1.533931 2.961020 4.251300 3.456305 6.182790 5.404129 2.503807 5.274944
#>  [9] 4.058902 2.541052 5.199280 5.048343 1.994167 3.099465 4.493233 3.341383
#> [17] 5.582331 5.959565 3.341592 5.150687 3.308091 4.243529 5.685411 2.340747
#> [25] 3.212667 3.900924 2.973075 3.217811 3.295806 3.865194 4.258639 3.839248
#> [33] 5.667443 8.959253 4.528224 2.808389 2.447483 3.281962 2.369280 1.968114
#> [41] 5.651839 3.383050 4.777407 2.709749 3.964236 3.859110 4.832208 3.192632
#> [49] 3.297964 3.326749 4.021630 3.201046 4.724501 5.980170 3.408303 4.772087
#> [57] 3.361135 4.481579 3.848842 3.987404
#> 
#> $data_audit$logratio_ready
#> [1] FALSE
#> 
#> $data_audit$current_logratio_ready
#> [1] FALSE
#> 
#> $data_audit$preprocessing
#> [1] "none"
#> 
#> $data_audit$zero_mechanism
#> [1] "not inferred"
#> 
#> 
#> $metadata_columns
#> character(0)
#> 
#> $design
#> NULL
#> 
#> $issues
#> [1] "Zeros observed: classify mechanisms; no automatic replacement."   
#> [2] "No experimental design supplied; independence is not established."
#> 
#> $sensitivity
#> $sensitivity$estimates
#>          v
#> a 1.980567
#> b 1.263681
#> 
#> $sensitivity$change
#>            v
#> a  0.0000000
#> b -0.7168866
#> 
#> $sensitivity$baseline
#> [1] "a"
#> 
#> $sensitivity$scenarios
#> $sensitivity$scenarios$a
#> [1] 0.001
#> 
#> $sensitivity$scenarios$b
#> [1] 0.01
#> 
#> 
#> $sensitivity$status
#>    a    b 
#> "ok" "ok" 
#> 
#> $sensitivity$warnings
#> $sensitivity$warnings$a
#> character(0)
#> 
#> $sensitivity$warnings$b
#> character(0)
#> 
#> 
#> $sensitivity$seed
#> NULL
#> 
#> $sensitivity$interpretation
#> [1] "Descriptive scenario comparison; estimands, scales and data splits must be comparable. No pooling of p-values or selection by significance."
#> 
#> 
#> $checks_pending
#> [1] "Scientific definition of parts and total"              
#> [2] "Zero/missing mechanisms"                               
#> [3] "Experimental unit and dependence"                      
#> [4] "Model assumptions, calibration and external validation"
#> [5] "Prior and preprocessing sensitivity"                   
#> 
#> $note
#> [1] "Audit flags are screening only, not certification or an automatic choice of method."
#> 
# }
```
