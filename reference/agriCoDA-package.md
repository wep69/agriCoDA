# Compositional Data Analysis for Agricultural and Environmental Sciences

Integrated infrastructure for compositional data preparation,
exploratory analysis, inference, prediction and reproducible reporting.

## Details

The package preserves original totals when available, requires explicit
zero handling for logratio methods, and separates compositional effects
from absolute quantities. Start with
[`coda_data`](https://wep69.github.io/agriCoDA/reference/coda_data.md),
[`coda_audit`](https://wep69.github.io/agriCoDA/reference/coda_audit.md)
and
[`coda_methods`](https://wep69.github.io/agriCoDA/reference/coda_methods.md).
Consult function documentation for assumptions, backend requirements and
limitations. Each exported function has three contrasting examples. The
installed reference manual can be opened with
`utils::browseURL(system.file("examples", "contrastive", "manual.html", package = "agriCoDA"))`.
Version 1.0.0 was validated with R 4.6.2 on Windows: R CMD check reports
no errors or warnings, and the test scripts, contrasting examples and
vignettes execute successfully. Nutrient diagnostic engines for DRIS and
CND are intentionally outside scope.

## See also

[`coda_eda`](https://wep69.github.io/agriCoDA/reference/coda_eda.md),
[`coda_design`](https://wep69.github.io/agriCoDA/reference/coda_design.md),
[`coda_nested_cv`](https://wep69.github.io/agriCoDA/reference/coda_nested_cv.md),
[`coda_report`](https://wep69.github.io/agriCoDA/reference/coda_report.md)
