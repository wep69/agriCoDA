# Scientific validation, diagnostics and reproducible reporting

> **Execution status.** Written for agriCoDA 1.0.0. Teaching chunks are
> opt-in: set the environment variable `AGRICODA_RUN_VIGNETTES=true`
> before rendering to execute them. All teaching chunks and 441
> contrasting help examples were executed during validation with R
> 4.6.2. Embedded statistical figures are independent numerical
> illustrations or frozen reference results; their captions identify the
> origin. Short bootstrap or MCMC settings teach syntax and do not
> qualify an analysis. Optional engines are checked with
> [`requireNamespace()`](https://rdrr.io/r/base/ns-load.html). No
> specialized DRIS/CND diagnosis is included.

**Learning level:** Advanced / developer.

**Learning objectives**

- Distinguish mathematical, structural, runtime and statistical
  evidence.
- Use frozen fixtures and match estimands in external benchmarks.
- Audit assumptions and produce a reproducible report.
- Interpret local qualification gates and retain honest release status.

## 1. A scientific package is more than a large API

The package has 147 exported functions. The package includes individual
Rd pages, a static method registry, ten test scripts, independent
numerical references, an executor for contrasting examples and backend
comparison benchmarks. These are important ingredients of scientific
software, but none by itself proves that all estimators are correct.
Static lexical checks can verify that an argument name occurs in
documentation; they cannot prove that an optional backend accepts the
supplied formula. A successful independent calculation in Python can
support a mathematical identity but cannot prove that an R wrapper calls
the correct code. An R CMD check can establish many technical
properties, but does not establish statistical calibration under every
data-generating process. A scientific release therefore requires
distinct evidence for each claim.

Version 1.0.0 was validated with R 4.6.2 on Windows 11: R CMD check, the
10 test scripts, 8 backend benchmarks, the Iris and GEMAS workflows, 441
contrasting examples, 12 vignettes with teaching chunks enabled, 17
standalone scripts and the pkgdown site all passed. Numerical figures in
this vignette remain independent illustrations or frozen reference
results derived from explicit mathematical expressions. The distinction
is retained in captions and the data catalogue. An unexecuted example is
not a validated example. When a dependency is missing, an explicit skip
is a partial outcome, not a pass.

## 2. Inspect capabilities and the method registry

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`agriCoDA`](https://wep69.github.io/agriCoDA/)`)`\
`reg`` ``<-`` `[`coda_methods`](https://wep69.github.io/agriCoDA/reference/coda_methods.md)`(``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`packageVersion`](https://rdrr.io/r/utils/packageDescription.html)`(``"agriCoDA"``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`table`](https://rdrr.io/r/base/table.html)`(``reg``$``module``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`setequal`](https://rdrr.io/r/base/sets.html)`(``reg``$``function_name``,`[`getNamespaceExports`](https://rdrr.io/r/base/ns-reflect.html)`(``"agriCoDA"``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_methods`](https://wep69.github.io/agriCoDA/reference/coda_methods.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"geometry"``,``"transformations"``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`sessionInfo`](https://rdrr.io/r/utils/sessionInfo.html)`(``)``)`

The registry is a versioned inventory of the exports, documented titles,
direct test mentions and structural status. It is static and does not
update automatically after an analysis. A method with a test mention may
not have been exercised on all supported input classes, nor in an
optional backend. Use the namespace export check to ensure the registry
is aligned with the actual installed package. For developers, compare
function formals with their Rd usage and check methods registered in the
NAMESPACE. For users, inspect
[`help()`](https://rdrr.io/r/utils/help.html) and test a small
representative example before committing a full research pipeline to the
package.

## 3. Local installation and clean qualification

Download the release-candidate source archive from the supplied
distribution and verify its published SHA-256. After extracting,
preserve the original archive and perform experiments on a working copy.
Install R \>=4.1 and appropriate compilation tools for any optional
compiled packages. On Windows, use a compatible Rtools version if
compilation is required; on macOS use the required developer tools; on
Linux install necessary system libraries. Inspect the actual dependency
list in DESCRIPTION. An isolated R library reduces interference from
packages installed for other work, but the R version, compiler and
system libraries still influence results. The installed package is not
the same as a source ZIP; use R CMD build to create a proper tarball.

The following commands run in the package root in a terminal, not at the
R console. They assume the executor remains in `dev/`, as in the
candidate source. Run the core mode first to isolate fundamental
failures. Full mode adds suggested dependencies, CRAN check and site
construction. Do not publish or replace the original distribution
automatically.

``` bash
Rscript dev/validate_release.R
Rscript dev/validate_release.R full
```

The executor creates a new validation-local directory for each run. It
records dependency versions, parse and build logs, check summary,
install result, ten test logs, external benchmark results, case reports
and a gate. A `Status: OK` in R CMD check is necessary for the strict
automatic criterion; a successful process exit with warnings or notes is
not enough. A gate named `CORE_ONLY` indicates the scope was limited.
`BLOCKED_METADATA` indicates a metadata heuristic detected provisional
information, not that scientific validation is complete.
`TECHNICAL_CHECKS_PASS_MANUAL_REVIEW_REQUIRED` still requires human
review of evidence, authorship and release authorization.
`TECHNICAL_REVIEW_REQUIRED` indicates a failure, partial stage or review
condition. Always inspect the full logs and actual checked version.

To install an isolated library and repeat a particular test manually
from a parent directory, use the R executable and Rscript appropriate to
the same installation. Substitute your actual local directory. A missing
dependency in a guarded test should appear as a skip, not disappear from
reporting. Avoid replacing package code just to obtain a pass without
documenting the defect and verifying the scientific consequence.

``` bash
R CMD build --no-build-vignettes agriCoDA
R CMD check --no-manual --ignore-vignettes agriCoDA_1.0.0.tar.gz
R CMD INSTALL agriCoDA_1.0.0.tar.gz
Rscript agriCoDA/tests/core.R
Rscript agriCoDA/tests/extensions.R
```

## 4. Mathematical properties as independent tests

A numerical example with a plausible result is not sufficient. Test
properties that should remain true across input values. Closure is
idempotent and invariant to a common scale; CLR sums to zero; ILR bases
are orthonormal; forward and inverse maps round-trip within tolerance;
Aitchison distance equals Euclidean ILR distance; the variation matrix
is symmetric with zero diagonal. Weighted distances reduce to ordinary
distances when weights are equal; pairwise ratios of observed positives
survive multiplicative replacement. A joint Gaussian fixed model and
full-space PCA should be invariant to a coherent orthogonal rotation of
ILR coordinates. Sparse coordinate selection and nonlinear learning need
not be invariant, so do not test them against a false mathematical
requirement.

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``10000``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``60``)``)``,``20``,``3``,dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`V`` ``<-`` `[`coda_basis`](https://wep69.github.io/agriCoDA/reference/coda_basis.md)`(`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``x``)``)`\
`near`` ``<-`` ``function``(``a``,``b``,``tol``=``1e-8``)`` `[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``a``)``,`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``b``)``,tolerance``=``tol``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(``near``(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(`[`coda_clr`](https://wep69.github.io/agriCoDA/reference/coda_clr.md)`(``x``)``)``,`[`rep`](https://rdrr.io/r/base/rep.html)`(``0``,`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``x``)``)``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(``near``(`[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``V``)``,`[`diag`](https://rdrr.io/r/base/diag.html)`(``2``)``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(``near``(`[`coda_ilr_inv`](https://wep69.github.io/agriCoDA/reference/coda_ilr_inv.md)`(`[`coda_ilr`](https://wep69.github.io/agriCoDA/reference/coda_ilr.md)`(``x``,``V``)``,``V``)``,`[`coda_close`](https://wep69.github.io/agriCoDA/reference/coda_close.md)`(``x``)``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(``near``(`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(`[`coda_ilr`](https://wep69.github.io/agriCoDA/reference/coda_ilr.md)`(``x``,``V``)``)``)``,`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(`[`coda_dist`](https://wep69.github.io/agriCoDA/reference/coda_dist.md)`(``x``)``)``)``)`\
`rot`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(`[`cos`](https://rdrr.io/r/base/Trig.html)`(``.7``)``,`[`sin`](https://rdrr.io/r/base/Trig.html)`(``.7``)``,``-`[`sin`](https://rdrr.io/r/base/Trig.html)`(``.7``)``,`[`cos`](https://rdrr.io/r/base/Trig.html)`(``.7``)``)``,``2``)`\
`Vr`` ``<-`` ``V`[`%*%`](https://rdrr.io/r/base/matmult.html)`rot``; `[`dimnames`](https://rdrr.io/r/base/dimnames.html)`(``Vr``)``<-`[`dimnames`](https://rdrr.io/r/base/dimnames.html)`(``V``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(``near``(`[`coda_pca`](https://wep69.github.io/agriCoDA/reference/coda_pca.md)`(``x``,basis``=``V``)``$``eigenvalues``,`[`coda_pca`](https://wep69.github.io/agriCoDA/reference/coda_pca.md)`(``x``,basis``=``Vr``)``$``eigenvalues``)``)`

Test invalid inputs as well as valid ones: negative or nonfinite parts,
all-zero rows, invalid bases, reordered columns, infeasible mixture
constraints, insufficient residual rank, unsupported randomization
schemes and future data unavailable during training. A function
returning an error for an unsupported input is often correct. Tests
should verify the intended error rather than merely allowing any
exception to count as success. Use tolerances based on numerical
precision and conditioning, not exact equality of floating-point values
unless the property is exact and the representation supports it. Record
random seeds, sample dimensions and the maximum discrepancy. An error
tolerance for a distance should not be conflated with the acceptable
scientific error of a prediction.

## 5. Frozen reference datasets and external benchmarks

The source candidate contains independently computed fixtures for the
geometry, transformations, ordination, joint regression, Bayesian
posterior, sparse optimization and spatial prediction modules. Use exact
expected values to compare the R implementation with a separately
written formula. When a discrepancy occurs, check input order, closure
total, logarithm base, covariance divisor, basis orientation and
prediction target. Do not widen tolerances before explaining the
discrepancy. An apparently different PCA loading may be due only to
sign; a different eigenvalue or reconstructed distance cannot be
explained by a sign reversal. For a sparse solver compare objective
values, constraints and proximal residual, not only one coefficient in a
potentially nonunique solution.

\
`f`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"extdata"``,``"reference_040.csv"``,package``=``"agriCoDA"``)``)`\
`e`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"extdata"``,``"reference_040_expected.csv"``,package``=``"agriCoDA"``)``)`\
`Y`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``f``[`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``]``)``; ``d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group``=`[`factor`](https://rdrr.io/r/base/factor.html)`(``f``$``group``)``)`\
`fit`` ``<-`` `[`coda_logistic_regression`](https://wep69.github.io/agriCoDA/reference/coda_logistic_regression.md)`(``Y``,``d``,``~``group``)`\
`cc`` ``<-`` `[`coda_contrasts`](https://wep69.github.io/agriCoDA/reference/coda_contrasts.md)`(`[`coda_emmeans`](https://wep69.github.io/agriCoDA/reference/coda_emmeans.md)`(``fit``,``d``,``d``$``group``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(``near``(``cc``$``table``$``distance``,``e``$``distance``)``,``near``(``cc``$``table``$``F``,``e``$``F``)``,``near``(``cc``$``table``$``p``,``e``$``p``)``)`

External benchmarks should compare equivalent estimands, not merely
similar names. `compositions` can provide reference logratio geometry;
different ILR basis conventions require comparing distances. `easyCODA`
ChiPower output may differ by translation or orientation; compare
distance profiles. `gstat` comparisons require the same exponential
range convention, nugget and target. `vars` comparisons require
identical lag order, intercept, regularization and training rows.
`waveslim` Haar coefficients may differ by sign or scale indexing;
compare energy and reconstruction under matched boundary settings.
`stats` covariance PCA should use no coordinate standardization. The
earlier package includes eight scripted comparisons in
`benchmarks/compare.R`; they remain unexecuted here. Do not interpret a
missing external package as a successful benchmark.

## 6. Statistical calibration is a different experiment

The joint Gaussian contrast statistic follows an F law under independent
multivariate normal errors, common covariance and estimable parameters.
The validation simulation varied total sample size n=24,60,120, parts
D=3,6, Gaussian or rescaled t with five degrees of freedom, and effect 0
or 0.5 on the first ILR coordinate. There were 400 replications per cell
and 24 cells, or 9,600 replications. For a rejection count k out of R,
$`\widehat p=k/R`$ and Monte Carlo standard error is
$`\sqrt{\widehat p(1-\widehat p)/R}`$. A Wilson interval is useful even
for zero counts. These intervals describe uncertainty about the
simulated rejection frequency, not uncertainty about a particular
composition or field treatment.

![Figure 1. Independently simulated Gaussian null rejection rates from
the frozen 0.9.0 table, with 95% Wilson intervals. The dotted line is
the nominal 5% rate.](figures/11-calibration.png)

Figure 1. Independently simulated Gaussian null rejection rates from the
frozen 0.9.0 table, with 95% Wilson intervals. The dotted line is the
nominal 5% rate.

Under Gaussian errors the simulated null rejection rates ranged from
3.0% to 6.75%. Under t errors they ranged from 4.0% to 7.25%. These
variations reflect Monte Carlo error and possible departure from exact
calibration under non-Gaussian errors. The result does not demonstrate
uniform calibration for every covariance, sample size, dimension or
design. With D=3 and n=24 under t errors, 29 out of 400 null datasets
were rejected, 7.25%, with Wilson bounds about 5.10% and 10.22%. A
larger simulation and a wider range of plausible data-generating
mechanisms are needed before making general performance claims. The
1.0.0 equivalence study further shows the conservative behavior
discussed in the uncertainty vignette. Neither study substitutes for
running the R implementation on the corresponding scenarios.

## 7. Audit of assumptions and report preparation

An assumption audit records the composition, observed support, sample
size and a validated design if supplied. It cannot certify the
experimental randomization, exchangeability, Gaussian error law,
prediction transportability or causal identification. A diagnostic
function returns evidence for the analyst to interpret. Marginal
normality tests cannot establish multivariate normality; multiple
nonsignificant tests are not a certificate. Inspect residual plots and
covariance conditioning, then investigate sensitivity to defensible
model choices. For mixed models examine backend convergence,
random-effect estimation and correlation. For Bayesian models inspect
sampling diagnostics and predictive behavior. For learning, inspect
fold-local preprocessing and group overlap. For spatial and temporal
prediction, distinguish latent targets and future observations and avoid
using future or held-out data to tune parameters.

\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_assumption_audit`](https://wep69.github.io/agriCoDA/reference/coda_assumption_audit.md)`(``Y``,data``=``d``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_model_diagnostics`](https://wep69.github.io/agriCoDA/reference/coda_model_diagnostics.md)`(``fit``)``)`\
`fout`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext``=``".html"``)`\
[`coda_report`](https://wep69.github.io/agriCoDA/reference/coda_report.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``Design``=``"Independent synthetic fixture; not a field experiment"``,Audit``=`[`coda_assumption_audit`](https://wep69.github.io/agriCoDA/reference/coda_assumption_audit.md)`(``Y``,data``=``d``)``,Contrasts``=``cc``$``table``,Limits``=``"Conditional Gaussian inference; independent reference expected values checked separately."``)``,``fout``,title``=``"Reproducible validation example"``,include_session``=``TRUE``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``fout``)`

The report interface accepts a named list of explicitly selected
printable results and text, not a general analysis engine. It does not
fit a model or validate assumptions. HTML content is escaped and
Markdown is formatted as indented text. Review session information, file
paths and selected outputs for confidential content before sharing.
Store the input data hash, exact commands and logs separately from the
narrative. A report with attractive typography does not change the
quality of the estimator.

## 8. Documentation qualification and release checklist

The new vignettes are distributed both as R Markdown sources and as
plain Markdown reading copies. Local execution is opt-in, because the
code has not been run in this environment. After the package is
installed, set `AGRICODA_RUN_VIGNETTES=true` to evaluate the marked
teaching chunks when rendering R Markdown; all other reference examples
remain display-only. Use a fresh R process for each document and inspect
the resulting warnings. Computationally expensive settings are
intentionally small in examples; scale them for a real analysis only
after checking accuracy, effective sample size and memory. Static HTML
reading copies were rendered without running R, and must not be treated
as knitted execution results.

\
[`Sys.setenv`](https://rdrr.io/r/base/Sys.setenv.html)`(``AGRICODA_RUN_VIGNETTES``=``"true"``)`\
`# Execute from the source package root after installing it and knitr/rmarkdown.`\
`rmarkdown``::`[`render`](https://pkgs.rstudio.com/rmarkdown/reference/render.html)`(``"vignettes/fundamentals.Rmd"``)`

For the full package, run the validator in both core and full modes and
check all outcomes. Render each vignette with the intended dependencies;
run R CMD check without ignoring vignettes; build the pkgdown site.
Confirm that references, cross-links, figure captions, units and
equations display correctly. Do not hide skips, errors or warnings.
Review the individual method documentation against the code, especially
model return fields and optional backends. Resolve provisional
maintainer metadata, authorship and license decisions before preparing a
CRAN submission. A source ZIP is not the R-generated release tarball. No
GitHub, CRAN or DOI publication has occurred as part of this
documentation update.

**Exercises.** (1) Explain the difference between static audit,
numerical reference agreement, runtime tests, statistical calibration
and scientific validity. (2) Verify a logratio round trip with random
positive data at two totals and compare the maximum discrepancy. (3)
Introduce a zero and ensure the selected logratio method rejects it
unless an explicit valid preprocessing step is used. (4) Determine which
steps are partial if an optional backend is absent. (5) Design a
calibration simulation with unequal covariance between groups and report
rejection frequencies with Monte Carlo intervals. (6) Explain why
comparing two packages with different estimands cannot validate either.
(7) Prepare a release evidence folder with version, hashes, dependency
versions and log files; identify every unresolved gate.

## Function reference and independent practice recipes

The reference cards reproduce the actual 1.0.0 interfaces, documented
returns, and restrictions. Each example is independent; reference
signatures are not calls, and all 441 contrasting help examples were
executed during validation. Cross-module recipes are identified
explicitly.

### `coda_methods()` \| Inspect the agriCoDA method registry

**Interface (reference, not a call):**

\
[`coda_methods`](https://wep69.github.io/agriCoDA/reference/coda_methods.md)`(``module ``=`` ``NULL``)`

**Arguments.**

| Argument | Meaning in this interface                                 |
|----------|-----------------------------------------------------------|
| `module` | Character vector of source module names, or NULL for all. |

**What comes back.** A data frame of function names, source modules,
documentation titles and audit information.

**Interpretation and restrictions.** A static inventory is not
certification of numerical or statistical correctness. Runtime
validation is recorded separately.

**Standalone help example (executed during validation).**

\
[`head`](https://rdrr.io/r/utils/head.html)`(`[`coda_methods`](https://wep69.github.io/agriCoDA/reference/coda_methods.md)`(``)``)`

### `coda_report()` \| Export explicitly selected analytical results

**Interface (reference, not a call):**

\
[`coda_report`](https://wep69.github.io/agriCoDA/reference/coda_report.md)`(``sections``, ``file``, title ``=`` ``"agriCoDA analysis report"``,`\
`  format ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"html"``, ``"md"``)``, overwrite ``=`` ``FALSE``, include_session ``=`` ``TRUE``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `sections` | Named list of printable results or text. Select only information intended for disclosure. |
| `file` | Output path with matching extension in an existing directory. |
| `title` | Report title. |
| `format` | HTML or Markdown. |
| `overwrite` | Allow replacement of an existing file. |
| `include_session` | Include R session information. |

**What comes back.** Invisibly, the normalized output path.

**Interpretation and restrictions.** No model fitting or automatic
inference is performed. HTML text is escaped; Markdown output uses
indented text blocks. Review results and session information before
sharing.

**Standalone help example (executed during validation).**

\
`x`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A``=``1``,B``=``2``,C``=``3``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``A``=``2``,B``=``3``,C``=``4``)``)`\
`f`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext``=``".html"``)`\
[`coda_report`](https://wep69.github.io/agriCoDA/reference/coda_report.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``Audit``=`[`coda_audit`](https://wep69.github.io/agriCoDA/reference/coda_audit.md)`(``x``)``, Center``=`[`coda_center`](https://wep69.github.io/agriCoDA/reference/coda_center.md)`(``x``)``)``, ``f``)`\
[`unlink`](https://rdrr.io/r/base/unlink.html)`(``f``)`

### `coda_assumption_audit()` \| Audit compositional assumptions

**Cross-module recipe.** Primary treatment:
[uncertainty](https://wep69.github.io/agriCoDA/articles/uncertainty.md).

**Interface (reference, not a call):**

\
[`coda_assumption_audit`](https://wep69.github.io/agriCoDA/reference/coda_assumption_audit.md)`(``x``, data ``=`` ``NULL``, design ``=`` ``NULL``, sensitivity ``=`` ``NULL``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling. |
| `data` | Complete aligned metadata data frame, or NULL when not needed. |
| `design` | Optional validated coda_design object aligned with x. |
| `sensitivity` | Optional sensitivity result. |

**What comes back.** List containing estimates, draws or scenario
results and audit metadata.

**Interpretation and restrictions.** Screens zeros, invalid values,
sample dimension and experimental structure. Supply a coda_design
object; if data also supplied it must match the validated design
metadata. Cannot certify independence, model fit or causal
interpretation.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``505``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``72``)``)``, ``24``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``8``, each ``=`` ``3``)``, dose ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, ``8``)``)`\
[`coda_assumption_audit`](https://wep69.github.io/agriCoDA/reference/coda_assumption_audit.md)`(``x``)`

### `coda_sensitivity()` \| Auditable compositional sensitivity analysis

**Cross-module recipe.** Primary treatment:
[uncertainty](https://wep69.github.io/agriCoDA/articles/uncertainty.md).

**Interface (reference, not a call):**

\
[`coda_sensitivity`](https://wep69.github.io/agriCoDA/reference/coda_sensitivity.md)`(``x``, ``scenarios``, ``analysis``, data ``=`` ``NULL``, baseline ``=`` ``NULL``, seed ``=`` ``NULL``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling. |
| `scenarios` | At least two named scientifically admissible scenario specifications. |
| `analysis` | Function(x, data, spec) returning a common finite named numeric vector. |
| `data` | Complete aligned metadata data frame, or NULL when not needed. |
| `baseline` | Name of reference scenario; defaults to first. |
| `seed` | Optional local integer random seed; previous RNG state restored. |

**What comes back.** List containing estimates, draws or scenario
results and audit metadata.

**Interpretation and restrictions.** Runs explicitly named scenarios and
retains failures and warnings. Callback returns a common named finite
numeric vector with comparable estimands and units; baseline failure
stops. Not p-value pooling or automatic model selection.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``505``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``72``)``)``, ``24``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``8``, each ``=`` ``3``)``, dose ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, ``8``)``)`\
[`coda_sensitivity`](https://wep69.github.io/agriCoDA/reference/coda_sensitivity.md)`(``x``, `[`list`](https://rdrr.io/r/base/list.html)`(``a ``=`` ``1``, b ``=`` ``2``)``, ``function``(``x``, ``data``, ``spec``)`` `[`c`](https://rdrr.io/r/base/c.html)`(``value ``=`` ``spec`` ``*`` `[`mean`](https://rdrr.io/r/base/mean.html)`(`[`coda_ilr`](https://wep69.github.io/agriCoDA/reference/coda_ilr.md)`(``x``)``)``)``)`

### `coda_multiverse()` \| Compositional multiverse analysis

**Cross-module recipe.** Primary treatment:
[uncertainty](https://wep69.github.io/agriCoDA/articles/uncertainty.md).

**Interface (reference, not a call):**

\
[`coda_multiverse`](https://wep69.github.io/agriCoDA/reference/coda_multiverse.md)`(``x``, ``scenarios``, ``analysis``, data ``=`` ``NULL``, baseline ``=`` ``NULL``, seed ``=`` ``NULL``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling. |
| `scenarios` | At least two named scientifically admissible scenario specifications. |
| `analysis` | Function(x, data, spec) returning a common finite named numeric vector. |
| `data` | Complete aligned metadata data frame, or NULL when not needed. |
| `baseline` | Name of reference scenario; defaults to first. |
| `seed` | Optional local integer random seed; previous RNG state restored. |

**What comes back.** List containing estimates, draws or scenario
results and audit metadata.

**Interpretation and restrictions.** Alias for explicit sensitivity
scenarios. Predefine scientifically admissible alternatives and compare
common estimands, preferably on frozen data splits.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``505``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``72``)``)``, ``24``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``8``, each ``=`` ``3``)``, dose ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, ``8``)``)`\
[`coda_multiverse`](https://wep69.github.io/agriCoDA/reference/coda_multiverse.md)`(``x``, `[`list`](https://rdrr.io/r/base/list.html)`(``a ``=`` ``1``, b ``=`` ``2``)``, ``function``(``x``, ``data``, ``spec``)`` `[`c`](https://rdrr.io/r/base/c.html)`(``value ``=`` ``spec`` ``*`` `[`mean`](https://rdrr.io/r/base/mean.html)`(`[`coda_ilr`](https://wep69.github.io/agriCoDA/reference/coda_ilr.md)`(``x``)``)``)``)`

### `coda_transform_benchmark()` \| Compare candidate compositional transformations

**Cross-module recipe.** Primary treatment:
[preprocessing-transformations](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md).

**Interface (reference, not a call):**

\
[`coda_transform_benchmark`](https://wep69.github.io/agriCoDA/reference/coda_transform_benchmark.md)`(``x``, methods ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"ilr"``,``"clr"``,``"alr"``,``"alpha"``,``"chipower"``)``,`\
`  powers ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0.25``,``0.5``,``1``)``, weights ``=`` ``NULL``, reference ``=`` ``NULL``, denominator ``=`` ``NULL``)`

**Arguments.**

| Argument      | Meaning in this interface                                  |
|---------------|------------------------------------------------------------|
| `x`           | Compositions, possibly containing zeros.                   |
| `methods`     | Unique supported method names.                             |
| `powers`      | Distinct candidate powers for alpha and ChiPower.          |
| `weights`     | Named positive part weights for weighted methods.          |
| `reference`   | Matched positive reference; mandatory if x contains zeros. |
| `denominator` | ALR reference name; selected on positive inputs if NULL.   |

**What comes back.** Ranking with per-candidate status, fitted
transforms, and reference description.

**Interpretation and restrictions.** In-sample descriptive comparison.
Errors are retained; no silent imputation or predictive selection.
Weighted CLR uses the weighted metric.

**Standalone help example (executed during validation).**

\
`x`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``3``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``3``,``1``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``4``,``2``,``3``)``)`\
[`coda_transform_benchmark`](https://wep69.github.io/agriCoDA/reference/coda_transform_benchmark.md)`(``x``)``$``ranking`

### `coda_procrustes()` \| Symmetric Procrustes geometry comparison

**Cross-module recipe.** Primary treatment:
[preprocessing-transformations](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md).

**Interface (reference, not a call):**

\
[`coda_procrustes`](https://wep69.github.io/agriCoDA/reference/coda_procrustes.md)`(``reference``, ``candidate``)`

**Arguments.**

| Argument    | Meaning in this interface                                     |
|-------------|---------------------------------------------------------------|
| `reference` | Finite coordinate matrix with at least three rows.            |
| `candidate` | Matched coordinate matrix with identical row order and names. |

**What comes back.** List with Procrustes correlation, squared residual,
rotation and normalized fitted configurations.

**Interpretation and restrictions.** Centers configurations, normalizes
Frobenius norms, zero-pads unequal dimensions and uses SVD. Descriptive;
no permutation inference.

**Standalone help example (executed during validation).**

\
`x`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(``1``:``4``,`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``3``,``2``,``5``)``)`\
[`coda_procrustes`](https://wep69.github.io/agriCoDA/reference/coda_procrustes.md)`(``x``,``x``*``2``)`

### `coda_isometry()` \| Compare coordinate distance geometry

**Cross-module recipe.** Primary treatment:
[preprocessing-transformations](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md).

**Interface (reference, not a call):**

\
[`coda_isometry`](https://wep69.github.io/agriCoDA/reference/coda_isometry.md)`(``reference``, ``candidate``)`

**Arguments.**

| Argument    | Meaning in this interface                              |
|-------------|--------------------------------------------------------|
| `reference` | Finite reference coordinates with at least three rows. |
| `candidate` | Matched candidate coordinates.                         |

**What comes back.** Scale, rescaled stress, unscaled error, maximum
absolute error, Pearson distance correlation and Procrustes correlation.

**Interpretation and restrictions.** Zero rescaled stress only indicates
equality up to scale. Unscaled error is needed to assess exact isometry.

**Standalone help example (executed during validation).**

\
`x`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(``1``:``4``,`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``3``,``2``,``5``)``)`\
[`coda_isometry`](https://wep69.github.io/agriCoDA/reference/coda_isometry.md)`(``x``,``x``*``2``)`

### `coda_model_diagnostics()` \| Exploratory model diagnostics

**Cross-module recipe.** Primary treatment:
[experiment](https://wep69.github.io/agriCoDA/articles/experiment.md).

**Interface (reference, not a call):**

\
[`coda_model_diagnostics`](https://wep69.github.io/agriCoDA/reference/coda_model_diagnostics.md)`(``object``)`

**Arguments.**

| Argument | Meaning in this interface                             |
|----------|-------------------------------------------------------|
| `object` | Fitted object of the class required by this function. |

**What comes back.** List with residuals and applicable marginal tests,
leverage, distance or dispersion diagnostics.

**Interpretation and restrictions.** Shapiro tests are marginal,
adjusted by Holm; they do not establish joint normality. GLM uses
Pearson dispersion, not Shapiro tests. Mixed-model covariance and
convergence require backend inspection.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``, ``"b"``)``, each ``=`` ``15``)``)``,`\
`                dose ``=`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``30``)``, id ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``30``)``)`\
`m`` ``<-`` `[`coda_logistic_regression`](https://wep69.github.io/agriCoDA/reference/coda_logistic_regression.md)`(``x``, ``d``, ``~``group``)`\
[`coda_model_diagnostics`](https://wep69.github.io/agriCoDA/reference/coda_model_diagnostics.md)`(``m``)`

### `coda_model_compare()` \| Compare nested compositional linear models

**Cross-module recipe.** Primary treatment:
[experiment](https://wep69.github.io/agriCoDA/articles/experiment.md).

**Interface (reference, not a call):**

\
[`coda_model_compare`](https://wep69.github.io/agriCoDA/reference/coda_model_compare.md)`(``reduced``, ``full``, test ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Pillai"``, ``"Wilks"``, ``"Hotelling-Lawley"``, ``"Roy"``)``)`

**Arguments.**

| Argument  | Meaning in this interface                       |
|-----------|-------------------------------------------------|
| `reduced` | Reduced fitted logistic-normal linear model.    |
| `full`    | Full fitted logistic-normal linear model.       |
| `test`    | Multivariate test statistic; Pillai by default. |

**What comes back.** List with nested F or multivariate test.

**Interpretation and restrictions.** Only joint Gaussian ILR fixed
models with identical data, response and basis. Reduced design must be
strictly nested. No cross-family AIC or REML comparison.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``, ``"b"``)``, each ``=`` ``15``)``)``,`\
`                dose ``=`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``30``)``, id ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``30``)``)`\
`a`` ``<-`` `[`coda_logistic_regression`](https://wep69.github.io/agriCoDA/reference/coda_logistic_regression.md)`(``x``, ``d``, ``~``1``)`\
`b`` ``<-`` `[`coda_logistic_regression`](https://wep69.github.io/agriCoDA/reference/coda_logistic_regression.md)`(``x``, ``d``, ``~``group``)`\
[`coda_model_compare`](https://wep69.github.io/agriCoDA/reference/coda_model_compare.md)`(``a``, ``b``)`

### `coda_residuals()` \| Extract model residuals

**Cross-module recipe.** Primary treatment:
[experiment](https://wep69.github.io/agriCoDA/articles/experiment.md).

**Interface (reference, not a call):**

\
[`coda_residuals`](https://wep69.github.io/agriCoDA/reference/coda_residuals.md)`(``object``)`

**Arguments.**

| Argument | Meaning in this interface                             |
|----------|-------------------------------------------------------|
| `object` | Fitted object of the class required by this function. |

**What comes back.** Numeric vector or matrix of model residuals.

**Interpretation and restrictions.** Raw ILR residuals for joint
Gaussian model, normalized coordinate residuals for nlme, backend
default for scalar lm/glm. Dirichlet/count residuals not standardized
here.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``, ``"b"``)``, each ``=`` ``15``)``)``,`\
`                dose ``=`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``30``)``, id ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``30``)``)`\
`m`` ``<-`` `[`coda_logistic_regression`](https://wep69.github.io/agriCoDA/reference/coda_logistic_regression.md)`(``x``, ``d``, ``~``group``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(`[`coda_residuals`](https://wep69.github.io/agriCoDA/reference/coda_residuals.md)`(``m``)``)`

### `coda_equivalence()` \| Scalar and joint ILR equivalence

**Cross-module recipe.** Primary treatment:
[uncertainty](https://wep69.github.io/agriCoDA/articles/uncertainty.md).

**Interface (reference, not a call):**

\
[`coda_equivalence`](https://wep69.github.io/agriCoDA/reference/coda_equivalence.md)`(``estimate``, ``margin``, se ``=`` ``NULL``, df ``=`` ``Inf``, alpha ``=`` ``0.05``, covariance ``=`` ``NULL``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `estimate` | Scalar effect or vector of ILR contrast estimates. |
| `margin` | Positive pre-specified equivalence margin. |
| `se` | Positive scalar standard error for TOST. |
| `df` | Residual degrees of freedom or Inf for normal/known covariance approximation. |
| `alpha` | Test significance in (0,0.5). |
| `covariance` | Symmetric positive-definite covariance of joint contrast estimate, mutually exclusive with se. |

**What comes back.** List with equivalence decision, margin, interval or
upper bound and method.

**Interpretation and restrictions.** Scalar TOST tests equivalence in
(-margin, margin). Joint ILR procedure uses a conservative upper bound
for norm over a confidence ellipsoid. For finite df the covariance is h
times the independent Gaussian regression residual covariance; df must
be residual degrees of freedom. Infinite df uses a known/asymptotic
covariance. Failure to establish equivalence does not demonstrate
difference.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``505``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``72``)``)``, ``24``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``8``, each ``=`` ``3``)``, dose ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, ``8``)``)`\
[`coda_equivalence`](https://wep69.github.io/agriCoDA/reference/coda_equivalence.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``0.01``, ``0.02``)``, ``0.5``, covariance ``=`` `[`diag`](https://rdrr.io/r/base/diag.html)`(``0.001``, ``2``)``, df ``=`` ``30``)`

### `coda_bayes_diagnostics()` \| Bayesian sampling diagnostics

**Cross-module recipe.** Primary treatment:
[uncertainty](https://wep69.github.io/agriCoDA/articles/uncertainty.md).

**Interface (reference, not a call):**

\
[`coda_bayes_diagnostics`](https://wep69.github.io/agriCoDA/reference/coda_bayes_diagnostics.md)`(``object``)`

**Arguments.**

| Argument | Meaning in this interface                                        |
|----------|------------------------------------------------------------------|
| `object` | Compatible fitted model or bootstrap result, as described below. |

**What comes back.** List containing estimates, draws or scenario
results and audit metadata.

**Interpretation and restrictions.** For Gibbs sampling, optional
posterior package computes rank-normalized split Rhat, bulk/tail ESS and
MCSE for stored parameters. Thresholds are screening only. Direct
independent conjugate draws do not require MCMC convergence diagnostics.
No automatic model adequacy or posterior predictive checks.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``505``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``72``)``)``, ``24``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``8``, each ``=`` ``3``)``, dose ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, ``8``)``)`\
[`coda_bayes_diagnostics`](https://wep69.github.io/agriCoDA/reference/coda_bayes_diagnostics.md)`(`[`coda_bayes`](https://wep69.github.io/agriCoDA/reference/coda_bayes.md)`(``x``, draws ``=`` ``20``, chains ``=`` ``1``, seed ``=`` ``1``)``)`

### `coda_cluster_stability()` \| Subsampling stability of clusters

**Cross-module recipe.** Primary treatment:
[multivariate-analysis](https://wep69.github.io/agriCoDA/articles/multivariate-analysis.md).

**Interface (reference, not a call):**

\
[`coda_cluster_stability`](https://wep69.github.io/agriCoDA/reference/coda_cluster_stability.md)`(``object``, B ``=`` ``100L``, fraction ``=`` ``0.8``, seed ``=`` ``NULL``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `object` | Fitted object returned by the indicated fitting function. |
| `B` | Number of independent resampling replicates. |
| `fraction` | Fraction of rows sampled without replacement. |
| `seed` | Optional integer seed; a supplied seed preserves the caller RNG state. |

**What comes back.** Clusterwise mean Jaccard overlap, empirical
quantiles, valid counts, replicate matrix and failure reasons.

**Interpretation and restrictions.** IID subsampling of rows, matching
each original cluster to its best resampled cluster on common
observations. Matching is not one-to-one. Quantiles are descriptive, not
confidence intervals. Not appropriate for dependent units without
redesigned sampling.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``17``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
[`coda_cluster_stability`](https://wep69.github.io/agriCoDA/reference/coda_cluster_stability.md)`(`[`coda_cluster`](https://wep69.github.io/agriCoDA/reference/coda_cluster.md)`(``x``)``, B ``=`` ``5``, seed ``=`` ``42``)`

### `coda_nested_cv()` \| Nested group-aware evaluation and final refit

**Cross-module recipe.** Primary treatment:
[prediction](https://wep69.github.io/agriCoDA/articles/prediction.md).

**Interface (reference, not a call):**

\
[`coda_nested_cv`](https://wep69.github.io/agriCoDA/reference/coda_nested_cv.md)`(``x``,`\
`  ``y``,`\
`  ``candidates``,`\
`  family``=`[`c`](https://rdrr.io/r/base/c.html)`(``"gaussian"``,``"binomial"``)``,`\
`  group``=``NULL``,`\
`  outer_k``=``5L``,`\
`  inner_k``=``4L``,`\
`  outer_folds``=``NULL``,`\
`  seed``=``123L``,`\
`  refit``=``TRUE``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data. |
| `y` | Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous. |
| `candidates` | Named list of prespecified balances (numerator and denominator character vectors), or named model configurations for nested CV, as appropriate. |
| `family` | Gaussian continuous outcome or binomial binary outcome. |
| `group` | Row-aligned independent group identifiers; NULL means individual rows for resampling. For differential analysis, two group labels. |
| `outer_k` | Number of outer folds. |
| `inner_k` | Number of inner folds, also used for final tuning. |
| `outer_folds` | Optional outer train/test partition (each row tested once). |
| `seed` | Integer seed, or NULL to use current RNG state. |
| `refit` | Whether to tune and fit a final model on all supplied observations, after outer evaluation. |

**What comes back.** Out-of-fold predictions, pooled metrics, history,
models and optional final refit.

**Interpretation and restrictions.** Each inner/outer training fit
learns screening and transforms from training rows. Failed inner
candidates are ineligible; no outer failures are silently discarded.
Final tuning is separate from outer evaluation. Metrics weight rows
equally. Groups must encode independent sampling units.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``606``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``,``30``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``/``3`\
[`coda_nested_cv`](https://wep69.github.io/agriCoDA/reference/coda_nested_cv.md)`(``x``,``y``,`[`list`](https://rdrr.io/r/base/list.html)`(``ridge``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"ridge"``)``)``,outer_k``=``3``,inner_k``=``2``,refit``=``FALSE``)`

### `coda_spatial_cv()` \| Spatial hold-group-out validation

**Cross-module recipe.** Primary treatment:
[spatial-temporal](https://wep69.github.io/agriCoDA/articles/spatial-temporal.md).

**Interface (reference, not a call):**

\
[`coda_spatial_cv`](https://wep69.github.io/agriCoDA/reference/coda_spatial_cv.md)`(``x``, ``coords``, ``group``, ``range``, nugget ``=`` ``0.05``, shrinkage ``=`` ``0``, basis ``=`` ``NULL``, total ``=`` ``1``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros. |
| `coords` | Two-column matrix of projected coordinates in a common distance unit; rows aligned to x. |
| `group` | Spatial group label per row; groups are held out whole. |
| `range` | Positive exponential e-folding distance, in coordinate units. |
| `nugget` | Nonnegative independent nugget-to-spatial variance ratio. |
| `shrinkage` | Isotropic covariance shrinkage fraction between zero and one. |
| `basis` | Named orthonormal ILR basis or NULL for default Helmert. |
| `total` | Positive closure total. |

**What comes back.** Predictions, Aitchison errors and RMSE.

**Interpretation and restrictions.** Groups must be defined
independently of response. All sites of each group held out. Range,
nugget and shrinkage fixed in advance; no buffered or nested tuning.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``96``)``)``, ``32``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`xy`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``32``)``, `[`rep`](https://rdrr.io/r/base/rep.html)`(``0``,``32``)``)`\
[`coda_spatial_cv`](https://wep69.github.io/agriCoDA/reference/coda_spatial_cv.md)`(``x``, ``xy``, `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``4``, each ``=`` ``8``)``, range ``=`` ``5``)``$``rmse`

### `coda_temporal_cv()` \| Expanding-window compositional validation

**Cross-module recipe.** Primary treatment:
[spatial-temporal](https://wep69.github.io/agriCoDA/articles/spatial-temporal.md).

**Interface (reference, not a call):**

\
[`coda_temporal_cv`](https://wep69.github.io/agriCoDA/reference/coda_temporal_cv.md)`(``x``, ``initial``, h ``=`` ``1``, step ``=`` ``1``, lag ``=`` ``1``, lambda ``=`` ``0``, shrinkage ``=`` ``0``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros. |
| `initial` | Initial training length. |
| `h` | Forecast horizon in observation steps. |
| `step` | Spacing between forecast origins, in rows. |
| `lag` | Positive integer VAR order. |
| `lambda` | Nonnegative ridge penalty on lag coefficients (unscaled sum of squares). |
| `shrinkage` | Isotropic covariance shrinkage fraction between zero and one. |

**What comes back.** Aitchison errors by origin and horizon,
horizon-specific RMSE.

**Interpretation and restrictions.** Fixed model settings; refit at each
origin using only earlier data. Overlapping horizons are not
independent.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``96``)``)``, ``32``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`s`` ``<-`` `[`coda_ts`](https://wep69.github.io/agriCoDA/reference/coda_ts.md)`(``x``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``32``)``)`\
[`coda_temporal_cv`](https://wep69.github.io/agriCoDA/reference/coda_temporal_cv.md)`(``s``, initial ``=`` ``20``, h ``=`` ``2``, lambda ``=`` ``1``)``$``rmse`

### `coda_probability_relevance()` \| Paired-draw compositional relevance

**Cross-module recipe.** Primary treatment:
[uncertainty](https://wep69.github.io/agriCoDA/articles/uncertainty.md).

**Interface (reference, not a call):**

\
[`coda_probability_relevance`](https://wep69.github.io/agriCoDA/reference/coda_probability_relevance.md)`(``x``, ``y``, ``threshold``, source ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"posterior"``, ``"bootstrap"``, ``"simulation"``)``, iid ``=`` ``FALSE``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling. |
| `y` | Positive compositional responses aligned with metadata; for relevance, paired draws matched to x. |
| `threshold` | Positive pre-specified Aitchison distance threshold. |
| `source` | Explicit draw provenance: posterior, bootstrap or simulation. |
| `iid` | Compute binomial Monte Carlo standard error only if independent draws. |

**What comes back.** List with comparison table, paired distance draws,
provenance and interpretation.

**Interpretation and restrictions.** Computes fraction of paired
Aitchison distances at or above threshold. Source must be explicitly
supplied. Bootstrap fraction is not posterior probability or frequentist
p-value. IID Monte Carlo SE is meaningful only for independent draws,
not autocorrelated MCMC.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``505``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``72``)``)``, ``24``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``8``, each ``=`` ``3``)``, dose ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, ``8``)``)`\
[`coda_probability_relevance`](https://wep69.github.io/agriCoDA/reference/coda_probability_relevance.md)`(``x``, ``x``, ``0.2``, source ``=`` ``"simulation"``)`

## References and further reading

The bibliographic core is taken from the 1.0.0 release’s recorded
reference checks; technical documentation links are retained as sources
for verification. The entire historical bibliography has not been newly
audited for this documentation update.

- NIST/SEMATECH. Two-sample Hotelling T-squared test (technical
  reference).
  <https://www.itl.nist.gov/div898/software/dataplot/refman2/auxillar/2samphot.htm>
- CRAN. Repository policies.
  <https://cran.r-project.org/web/packages/policies.html>
- R Core Team. Writing R Extensions.
  <https://cran.r-project.org/doc/manuals/R-exts.html>
- CRAN. Submission checklist.
  <https://cran.r-project.org/web/packages/submission_checklist.html>
- Varma, S., & Simon, R. (2006). Bias in error estimation when using
  cross-validation for model selection. *BMC Bioinformatics*, 7, 91.
  <https://doi.org/10.1186/1471-2105-7-91>

## Where to go next

[Main
tutorial](https://wep69.github.io/agriCoDA/articles/foundations-to-advanced-tutorial.md)
· [Foundations and Aitchison
geometry](https://wep69.github.io/agriCoDA/articles/fundamentals.md) ·
[Zeros, censoring, logratios and alternative
geometry](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md)
· [Distributions, ordination and multivariate
structure](https://wep69.github.io/agriCoDA/articles/multivariate-analysis.md)
· [Regression and agricultural experimental
design](https://wep69.github.io/agriCoDA/articles/experiment.md) ·
[Bootstrap, Bayesian inference, uncertainty and
sensitivity](https://wep69.github.io/agriCoDA/articles/uncertainty.md) ·
[Selection, balances and compositional machine
learning](https://wep69.github.io/agriCoDA/articles/prediction.md) ·
[Omics, relative differential analysis and
interpretability](https://wep69.github.io/agriCoDA/articles/omics-interpretability.md)
· [Spatial and temporal compositional
workflows](https://wep69.github.io/agriCoDA/articles/spatial-temporal.md)
· [Multiblock analysis, size-shape and mixture
experiments](https://wep69.github.io/agriCoDA/articles/multiblock-mixtures.md)
· [Real-data case studies: botanical morphometry and agricultural
soils](https://wep69.github.io/agriCoDA/articles/real-cases.md)
