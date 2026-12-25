# CRAN submission comments - agriCoDA 1.0.0

## General

This is a new submission of agriCoDA 1.0.0. The package was validated locally on
Windows 11 x86_64 with R 4.6.2 (2026-10-29 ucrt) and on win-builder
(R-release, R-oldrelease and R-devel).

## R CMD check results

Local R 4.6.2, all suggested packages installed:

* `R CMD check`: `Status: OK` (0 ERROR, 0 WARNING, 0 NOTE).
* `R CMD check --as-cran`: 0 ERROR, 0 WARNING, 1 NOTE (CRAN incoming
  feasibility: new submission). No other notes were reported.
* Test scripts in `tests/` (10 files) pass; all 441 documented contrasting
  examples, the 12 vignettes with opt-in teaching chunks and the 8 backend
  comparison benchmarks pass.

win-builder results: see the validation report shipped with the repository
(`RELATORIO_VALIDACAO.md` in the validation workspace; logs are preserved in
`10_winbuilder/`).

## Comments

* All optional backends (compositions, easyCODA, Compositional, MASS, cluster,
  elasticnet, mclust, pls, vegan, DirichletReg, nnet, nlme, posterior, ranger,
  xgboost, e1071, robCompositions, zCompositions, gstat, vars, waveslim,
  multiblock and knitr/rmarkdown) are declared in `Suggests` and are used only
  through `requireNamespace()`; examples and tests skip gracefully when they
  are absent.
* The package uses only base R packages for its core and has no compiled code
  and no system dependencies.
* No external data are redistributed; bundled data are synthetic or derived
  from `datasets::iris`.
