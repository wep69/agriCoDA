# agriCoDA 1.0.0 | release candidate

**Status:** source candidate, not an approved stable release. R runtime checks, benchmarks against R packages, final authorship and maintenance metadata, and publication approval remain pending. The 147 functions and S3 API from 0.9.0 are preserved. DRIS/CND diagnosis is outside scope.

## Installation for local evaluation

Extract the ZIP. With R >= 4.1 installed, run from the directory containing `agriCoDA/`:

```sh
R CMD build --no-build-vignettes agriCoDA
R CMD INSTALL agriCoDA_1.0.0.tar.gz
```

For qualification, work from inside `agriCoDA/`, install the suggested dependencies, pkgdown, Pandoc and a LaTeX distribution, then run:

```sh
Rscript dev/validate_release.R full
```

The runner writes a new `validation-local/run-*` directory with dependency versions, check and test logs, benchmark results, session information and a release gate. It does not authorize publication. `Rscript dev/validate_release.R` runs the limited core mode; missing comparators are reported as partial, not pass. See `docs/RELEASE_100.md`, `docs/INSTALL_100.md`, `docs/MANUAL_100.md` and `docs/RELEASE_GATES_100.md`.

Source ZIP only: not a CRAN binary or R-built tarball. The existing GPL-3 proposal and placeholder maintainer remain subject to confirmation. No CRAN submission has been made.

## Example: soil texture (synthetic)

```r
library(agriCoDA)
soil <- read.csv(system.file("extdata", "soil_texture_example.csv", package="agriCoDA"))
x <- coda_data(soil, c("sand", "silt", "clay"), units="%", total=100)
coda_audit(x)
tr <- coda_transform(x, "ilr")
coda_inverse(tr)
coda_eda(x)$variation
coda_ternary(x)
bench <- coda_transform_benchmark(x, powers=c(.1,.25,.5,1))
bench$ranking
```

## New in 0.2.0: explicit preparation and geometry

```r
x <- rbind(c(A=2,B=0,C=5), c(A=4,B=1,C=3),
           c(A=1,B=4,C=8), c(A=3,B=2,C=1))
prepared <- coda_zero_replace(x, delta=.005, mechanism="rounded")
prepared$changed
coda_audit(prepared)
coda_zero_sensitivity(x, c(.001,.005,.01), "rounded")$summary
cp <- coda_transform(x, "chipower", power=.5)
coda_transform_apply(cp, x[1,,drop=FALSE])
coda_inverse(cp)
coda_transform_benchmark(x, methods=c("alpha","chipower"),
                         reference=prepared)$ranking
w <- c(A=1,B=2,C=1)
tr <- coda_transform(prepared,"weighted_ilr",weights=w)
coda_inverse(tr)
fit <- coda_logistic_normal(prepared, shrinkage=.1)
coda_density(fit, prepared, log=TRUE)
set.seed(42)
coda_simulate(fit, n=5)
```

Never interpret missing values as zeros. Deterministic replacement is a sensitivity baseline, not a general missingness model. ChiPower training masses are frozen, and geometric comparison on zero-containing data requires an explicit positive reference. Transformations do not recover total absolute amounts; weighted geometry changes the metric except for equal weights. Outlier flags are exploratory, not automatic exclusion rules. Density is defined on the unit simplex in the first D-1 proportions.

## Documentation and validation

Use `help(package="agriCoDA")` after installation. Source includes 61 Rd pages, core, advanced and multivariate R tests, independent Python reference scripts and frozen fixtures. See `docs/RELEASE_030.md`, `docs/METHODS_030.md` and `docs/LOCAL_VALIDATION.md`. R package build, check, examples, integration and backend tests remain pending. No claims of CRAN readiness or demonstrated agronomic performance.

## New in 0.3.0: multivariate analysis

```r
set.seed(42)
x <- matrix(exp(rnorm(120)), 40, 3,
            dimnames=list(NULL,c("sand","silt","clay")))
p <- coda_pca(x)
p$variance_fraction
coda_biplot(p)
predict(p, x[1:3,,drop=FALSE])
q <- coda_pcoa(x)
c <- coda_cluster(x,k=3,method="ward")
plot(c)
coda_cluster_stability(c,B=100,seed=42)$summary
coda_proportionality(x,"variation")
```

Optional adapters: install.packages(c("MASS","cluster","elasticnet","mclust","pls","vegan")).
All analysis in this release uses unscaled ILR coordinates, not arbitrary scaling of balances. Positive compositions are required. Sparse PCA is basis dependent. Bootstrap/subsampling stability assumes independent rows; it is not external prediction or uncertainty coverage. PERMANOVA has a specific randomized complete-block option; other designs require an explicitly justified permutation strategy and appropriate model.

## New in 0.4.0: regression and agricultural experiments

```r
library(agriCoDA)
set.seed(404)
d <- expand.grid(trt = factor(c("A", "B", "C")), block = factor(1:10))
d$id <- seq_len(nrow(d))
v <- coda_basis(c("leaf", "stem", "root"))
z <- matrix(rnorm(60), 30, 2, dimnames = list(NULL, colnames(v)))
z[, 1] <- z[, 1] + 0.5 * as.integer(d$trt)
y <- coda_ilr_inv(z, v, total = 100)
spec <- coda_design(d, "DBC", "trt", "id", block = "block")
fit <- coda_experiment(y, spec, total = 100)
coda_manova(fit)
means <- coda_emmeans(fit, spec$data, group = spec$data$trt)
means$centers
coda_contrasts(means)$table
coda_model_diagnostics(fit)
```

Optional engines: `DirichletReg`, `nnet`, `nlme`. Mixed-effects models are separate ILR coordinate models, not joint multivariate models. Dirichlet-multinomial and joint mixed inference are not implemented. See docs/METHODS_040.md and docs/RELEASE_040.md.

## New in 0.5.0: uncertainty and Bayesian modeling

```r
library(agriCoDA)
set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("leaf", "stem", "root")))
d <- data.frame(block = factor(rep(1:8, each = 3)),
                trt = factor(rep(c("A", "B", "C"), 8)))
# Independent experimental blocks, not individual rows
b <- coda_clustered_bootstrap(x, d$block, data = d, B = 999, seed = 11)
coda_bootstrap_ci(b)
# Joint Bayesian fixed model, direct posterior draws
fit <- coda_bayes_regression(x, d, ~ trt, draws = 1000, seed = 12)
coda_posterior(fit)$summary
p <- coda_posterior_predict(fit, data.frame(trt = factor(c("A", "B"), levels = levels(d$trt))))
a <- matrix(p[,1,], ncol = 3, dimnames = list(NULL, colnames(x)))
b <- matrix(p[,2,], ncol = 3, dimnames = list(NULL, colnames(x)))
coda_probability_relevance(a, b, threshold = 0.3, source = "posterior", iid = TRUE)
# One-level multivariate random intercept; requires sampling diagnostics
mix <- coda_bayes_mixed(x, d, "block", ~ trt, seed = 13)
if (requireNamespace("posterior", quietly = TRUE)) coda_bayes_diagnostics(mix)
```

The threshold in this synthetic example is illustrative. See `docs/METHODS_050.md` for priors, resampling assumptions, equivalence and limitations. R execution remains pending.

## New in 0.6.0: grouped nested prediction, sparse logcontrasts and omics

```r
set.seed(606)
x <- matrix(exp(rnorm(240)), 48, 5,
            dimnames=list(NULL, LETTERS[1:5]))
y <- log(x[,"A"]/x[,"B"]) + rnorm(48)/3
farm <- rep(1:12, each=4)
configs <- list(
  ridge=list(method="ridge", params=list(lambda=.1)),
  sparse=list(method="logcontrast",params=list(lambda=.05,alpha=.8)),
  balance=list(method="balance",params=list(max_size=3,complexity=.01))
)
cv <- coda_nested_cv(x,y,configs,group=farm,outer_k=4,inner_k=3)
cv$metrics
cv$chosen
predict(cv$final_model,x[1:3,,drop=FALSE])
```

All data above are synthetic. For raw omics measurements use `coda_omics()` and `coda_omics_filter()` for descriptive exploration; for prediction use the raw matrix and let the CV recipe fit the filter. Specify `delta` and `mechanism` explicitly for nonstructural zeros if using logratios. Optional engines: `ranger`, `xgboost`, `e1071`. Do not use the outer scores to select a winner and claim unbiased evaluation of that winner. See `docs/METHODS_060.md`, `docs/RELEASE_060.md`, `tests/learning.R` and `dev/reference_validation_060.py`. R runtime verification remains pending.

## New in 0.7.0: spatial, temporal, multiblock and mixtures

```r
set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3, dimnames=list(NULL,c("A","B","C")))
xy <- cbind(seq_len(32), sin(seq_len(32))) # projected units, synthetic
f <- coda_kriging(x, xy, range=5, nugget=.05)
p <- predict(f, xy, joint=TRUE)
sim <- coda_spatial_simulate(f, xy, B=20, seed=707)
s <- coda_ts(x, seq_len(32))
coda_forecast(coda_dynamic(s, lambda=1), h=4, B=20)$center
coda_wavelet(s)$energy
b <- coda_multiblock(list(soil=x, plant=x[,1:2]))
coda_multiblock_pca(b)$block_contribution
g <- coda_mixture_design(c("A","B","C"), degree=4)
y <- drop(g %*% c(1,2,3)) + 4*g[,1]*g[,2]
coda_optimize(coda_mixture_regression(g,y), g)$composition
```

Spatial covariance settings must be chosen in advance or within training data. Temporal forecasts use conditional innovation uncertainty only. Wavelet is descriptive Haar DWT. No general spatiotemporal GP, Morlet coherence, or continuous optimization yet. Optional PLS uses the previously declared `pls` backend. See `docs/METHODS_070.md`.


## English teaching collection (documentation update)

The integrative tutorial and eleven focused vignettes now cover all 147 public functions. See `docs/VIGNETTES_UPDATE_100.md`. R examples and vignette builds remain pending local validation; the estimator implementation and release-candidate version are unchanged.

## English reference manual: three examples per function

All 147 exports have three contrasting examples in their individual R help pages. The expanded installed manual is available at `system.file("examples", "contrastive", "manual.html", package="agriCoDA")`. The source manual is `docs/MANUAL_441_EXAMPLES_EN.md`. Run `Rscript inst/examples/contrastive/run_examples.R` after installing this source snapshot, or append a function name to run its three cases. Optional dependencies are reported as skips, not passes. No R execution was performed during preparation.
