# Changelog

## agriCoDA 1.0.0

- Documentation: README now provides installation instructions for
  ‘remotes’ and ‘pak’ plus five self-contained worked examples with
  executed tables and figures (`scripts/README_figures.R`,
  `man/figures/readme/`). Vignette status notes reflect the executed
  validation state; all 173 `\donttest` Rd blocks and all 63 opt-in
  teaching chunks were re-executed with no errors or warnings.

- Validation update: corrected Dirichlet regression formula evaluation
  with ‘DirichletReg’, supplied permutation matrices for PERMANOVA and
  dispersion tests with recent ‘vegan’/‘permute’, overlong Rd example
  lines, the main vignette file name and canonical CRAN URLs; completed
  author, maintainer and repository metadata; fixed a teaching example
  of
  [`coda_relevance()`](https://wep69.github.io/agriCoDA/reference/coda_relevance.md)
  and a validation-log path override for Windows.

- Validation evidence: local `R CMD check` is `Status: OK`;
  `R CMD check --as-cran` has 0 ERROR and 0 WARNING and only the CRAN
  incoming feasibility NOTE expected for a new submission; 10 test
  scripts, 441 contrasting examples, 8 backend comparisons, the Iris and
  GEMAS case scripts and all 12 vignettes with opt-in teaching chunks
  execute successfully.

- Documentation update: 441 contrasting examples covering all 147 public
  functions, an installed English HTML/Markdown manual, a case registry,
  and a local execution harness. The 12 expanded vignettes and estimator
  source remain unchanged.

- Preserves all 147 exports and 27 R source files from 0.9.0.

- Consolidates CI qualification across Linux, Windows and macOS, with a
  separate minimal R 4.1.3 core job.

- Adds fresh-run validation logs, explicit status and skip handling,
  parser checks, metadata gate and a test of joint equivalence.

- Adds an independent 48,000-replicate equivalence simulation and
  formal-argument audit, package-level help, release manual, offline
  installation guidance and a manuscript plan.

- No R execution or CRAN approval in the delivery environment; final
  attribution and release remain pending.

## agriCoDA 0.9.0

- Consolidation release: preserved 145 previous exports; added
  [`coda_methods()`](https://wep69.github.io/agriCoDA/reference/coda_methods.md)
  and
  [`coda_report()`](https://wep69.github.io/agriCoDA/reference/coda_report.md).
- Added per-function static audit, targeted tests, external comparison
  scripts, 24-scenario independent calibration, Iris and GEMAS case
  scripts.
- Added vignettes, pkgdown configuration, a complete API catalog and
  release gate.
- R execution, external backend comparisons and package check remain
  pending.

## agriCoDA 0.7.0

- Added 24 exports covering projected-coordinate variograms, separable
  ordinary kriging and collocated cokriging, joint predictive simulation
  and group holdout.
- Added regular time series, ridge VAR, expanding-window validation,
  descriptive mean-change scan and orthonormal Haar DWT.
- Added weighted concatenated ILR multiblock PCA/PLS and descriptive RV,
  Hellinger analysis of complete compositions, size-shape and allometry.
- Added simplex-lattice design, linear/quadratic Scheffe regression,
  finite-grid optimization and Pareto nondominance.
- Retained all prior R source files. Python reference checks executed; R
  execution remains pending.

## agriCoDA 0.6.0

- Added 22 exports for screening, balance learning, amalgamation,
  constrained Gaussian elastic net, group-aware stability and nested CV,
  prediction and interpretation, relative omics, and descriptive
  networks.
- Optional ranger, xgboost, e1071 engines; base-R ridge and penalized
  solvers.
- R runtime checks pending; independent Python reference checks
  available. No specialized DRIS/CND.

## agriCoDA 0.5.0

- Added iid/stratified, whole-cluster, circular moving-block and
  parametric bootstrap; pointwise percentile/basic/normal intervals.
- Added direct matrix-normal inverse-Wishart posterior draws and joint
  multivariate one-level random-intercept Gibbs sampler; posterior
  summaries, prediction and optional diagnostics.
- Added uncertainty propagation, explicit posterior/bootstrap exceedance
  semantics, scalar TOST and conservative joint ILR equivalence,
  sensitivity multiverse and assumption audit.
- 19 new exports. Existing R files preserved. R runtime verification
  remains pending. No specialized DRIS/CND.

## agriCoDA 0.4.0

- Added scalar log-contrast lm and GLM, joint logistic-normal
  regression, optional Dirichlet and multinomial models.
- Added design validation for DIC, DBC, DQL, factorial, complete
  splitplot and restricted repeated designs.
- Added coordinate-wise nlme models, joint fixed-model MANOVA and
  contrasts, explicit weighted reference grids, effects and diagnostics.
- Added 19 exported functions, Rd help, R tests, Python independent
  reference validation and CI. Prior R code preserved.
- DRIS/CND excluded. R runtime, optional engines and package check
  pending; not a validated stable release.

## agriCoDA 0.2.0 (development candidate)

- Added auditable multiplicative replacement, detection-limit
  replacement, deterministic reference imputation and zero sensitivity
  summaries.
- Added alpha and ChiPower, frozen transform specifications and
  inverse-domain checks.
- Added weighted CLR/ILR with a documented sum-D convention and frozen
  basis.
- Added Procrustes, distance stress, ALR denominator ranking and
  geometry benchmark with candidate-specific errors.
- Added logistic-normal and Dirichlet fitting, density, simulation and
  exploratory outlier flags with optional MASS MCD.
- Expanded help to 46 public functions, added advanced tests and
  independent mathematical reference fixture.
- Retained base-R/S3 and excluded DRIS/CND. R runtime and package
  release checks remain pending.

## agriCoDA 0.1.0.9000 (development snapshot)

- Defined the revised 28-module scope; excluded DRIS and CND diagnosis.
- Added a base-R/S3 core for data, auditing, closure, geometry, CLR,
  ALR, ILR, pairwise logratios, balance and partition bases, reusable
  transforms, descriptive summaries and ternary plots.
- Retained original totals and blocked silent zero replacement.
- Added help pages, a synthetic soil example, R property tests and
  optional cross-package comparison.
- R runtime validation and release metadata are pending. Not a validated
  release.

## agriCoDA 0.3.0

Development candidate; R runtime verification is still pending.

- Added 15 public multivariate functions: classical ILR PCA and PCoA,
  MCD covariance PCA, sparse ILR PCA, compositional covariance biplots,
  clustering, iid subsampling/bootstrap stability, logistic-normal
  mixtures, PLS, LDA/QDA, PERMANOVA, dispersion, proportionality and
  heatmaps.
- Added fixed-basis prediction for PCA, PLS, discriminant analysis and
  mixtures, and dendrogram plotting for hierarchical clusters.
- Added opt-in dependency adapters, explicit rank checks, positive-data
  requirements and reproducible local seeds.
- Added restricted complete-block PERMANOVA and user-supplied
  permutation matrices; arbitrary complex experimental designs remain
  unsupported.
- Preserved all 46 prior exports; no DRIS/CND-specific code.
- Added frozen independent numerical fixture, R regression tests, method
  registry and release audit.

### English teaching collection (documentation update)

The integrative tutorial and eleven focused vignettes now cover all 147
public functions. See `docs/VIGNETTES_UPDATE_100.md`. R examples and
vignette builds remain pending local validation; the estimator
implementation and release-candidate version are unchanged.
