# Release 0.9.0: consolidation candidate

Blocks 55–60 partially addressed. 147 exported functions (145 previous + 2 reporting/inventory); 27 R modules. The 26 previous source files are byte-identical. All exports have individual Rd aliases, usage and examples; all are directly mentioned in test source. This is not execution coverage or individual scientific validation.

## Executed
- Static inventory of exports, aliases, module ownership, S3 registrations, duplicate declarations, direct textual test mentions and byte comparison.
- Independent Python 24-scenario simulation, 400 replicates per scenario (9,600); balanced two-group Hotelling contrast under Gaussian or covariance-standardized t5 errors, 24/60/120 total observations, 3/6 components, effect 0 or 0.5 on first ILR coordinate. Wilson intervals quantify Monte Carlo uncertainty.
- Real botanical Iris data: size/shape, PCA, pooled descriptive allometry, no causal inference. First PC explains 96.7993% of total shape variation; no field trial claim.

## Prepared but not executed
- R parser, R CMD build/install/check, all R tests, vignettes, pkgdown site, external backend comparisons and GEMAS study. R/Rscript are absent; system repository DNS failed. GitHub CI configuration is included but not run. Full dependency and reference verification, package name availability, CRAN submission, external benchmarks and paper readiness remain pending. Maintainer and authorship metadata are placeholders inherited from previous versions.

## Release gate
From package root with R installed: `Rscript dev/validate_release.R full`. Inspect `validation-local/status.csv`, check logs (including warnings and notes even if exit status is zero), optional skips, comparison CSV and case outputs. Build site using `pkgdown::build_site()` after dependency installation. Do not publish as stable until all relevant R executions and scientific validations pass. No DRIS/CND module added. No novelty claim.

## Accumulated reference rerun
All eight independent Python scripts (core, 020, 030, 040, 050, 060, 070, 090) were rerun in a separate temporary copy and returned exit code 0. Logs are in `docs/recheck_*.txt` and `docs/RECHECK_090.txt`. Frozen input fixtures in the release tree were not overwritten. These are numerical reference scripts, not R runtime or backend validations.

Distribution: 286 files, 9 R test scripts, 7 vignette sources.
