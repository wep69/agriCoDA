---
title: "agriCoDA 1.0.0 — Cheatsheet of exported functions"
subtitle: "147 exports | GPL-3 | R >= 4.1.0 | remotes::install_github(\"wep69/agriCoDA\", dependencies=TRUE, build_vignettes=TRUE)"
geometry: margin=1.4cm
fontsize: 9pt
header-includes:
  - \usepackage{longtable}
---

## 01 Overview and workflow

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `coda_data` | Construct a compositional data object | `coda_data(data, parts = NULL, units = NULL, total = 1)` |
| `coda_audit` | Audit compositional input | `coda_audit(x)` |
| `coda_close` | Close a composition | `coda_close(x, total = 1)` |
| `coda_eda` | Exploratory compositional summaries | `coda_eda(x, total = 1)` |
| `coda_methods` | Inspect the agriCoDA method registry | `coda_methods(module = NULL)` |
| `coda_report` | Export explicitly selected analytical results | `coda_report(sections, file, title = "agriCoDA analysis report", format = c("html", "md"), overwrite = FALSE, include_session = TRUE)` |

## 02 Log-ratio coordinates

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `coda_alr` | Additive logratio coordinates | `coda_alr(x, denominator)` |
| `coda_alr_inv` | Inverse additive logratio | `coda_alr_inv(z, denominator = attr(z, "denominator"), parts = attr(z, "parts"), total = 1)` |
| `coda_clr` | Centered logratio coordinates | `coda_clr(x)` |
| `coda_clr_inv` | Inverse centered logratio | `coda_clr_inv(z, total = 1, tol = 1e-8)` |
| `coda_ilr` | Isometric logratio coordinates | `coda_ilr(x, basis = NULL)` |
| `coda_ilr_inv` | Inverse isometric logratio | `coda_ilr_inv(z, basis = attr(z, "basis"), total = 1)` |
| `coda_plr` | Pairwise logratios | `coda_plr(x)` |
| `coda_select_alr` | Rank candidate ALR denominators | `coda_select_alr(x)` |

## 03 Bases balances and parts

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `coda_basis` | Construct an orthonormal Helmert basis | `coda_basis(parts)` |
| `coda_sbp` | Construct a basis from a signed partition matrix | `coda_sbp(partition)` |
| `coda_balance` | Compute a logratio balance | `coda_balance(x, numerator, denominator)` |
| `coda_amalgamation` | Amalgamate composition parts by summation | `coda_amalgamation(x, groups, total=1)` |
| `coda_subcomposition` | Extract a subcomposition | `coda_subcomposition(x, parts, total = 1)` |
| `coda_total_relative` | Separate total magnitude from relative composition | `coda_total_relative(x, measured_total = NULL, total = 1)` |
| `coda_size_shape` | Geometric mean size and logratio shape | `coda_size_shape(x, basis = NULL, total = 1)` |
| `coda_allometry` | Descriptive loglinear size-shape allometry | `coda_allometry(x, basis = NULL, total = 1)` |

## 04 Aitchison geometry

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `coda_center` | Aitchison center | `coda_center(x, total = 1)` |
| `coda_dist` | Aitchison distance | `coda_dist(x)` |
| `coda_perturb` | Aitchison perturbation | `coda_perturb(x, y, total = 1)` |
| `coda_power` | Aitchison powering | `coda_power(x, alpha, total = 1)` |
| `coda_effect_size` | Aitchison effect size between compositions | `coda_effect_size(x, y)` |
| `coda_variation` | Logratio variation matrix | `coda_variation(x)` |
| `coda_total_variation` | Total compositional variation | `coda_total_variation(x)` |
| `coda_proportionality` | Logratio variation or symmetric proportionality | `coda_proportionality(x, method = c("rho", "variation"))` |

## 05 Zeros missing and sensitivity

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `coda_zero_audit` | Locate zeros without replacement | `coda_zero_audit(x)` |
| `coda_zero_replace` | Explicit multiplicative zero replacement | `coda_zero_replace(x, delta, mechanism, total = .total_of(x))` |
| `coda_zero_censored` | Detection-limit multiplicative replacement | `coda_zero_censored(x, detection_limit, known_total, fraction = 0.65, total = .total_of(x))` |
| `coda_zero_sensitivity` | Sensitivity to multiplicative zero replacement | `coda_zero_sensitivity(x, deltas, mechanism)` |
| `coda_impute` | Reference logratio imputation of missing parts | `coda_impute(x, reference, total = .total_of(x))` |
| `coda_assumption_audit` | Audit compositional assumptions | `coda_assumption_audit(x, data = NULL, design = NULL, sensitivity = NULL)` |
| `coda_sensitivity` | Auditable compositional sensitivity analysis | `coda_sensitivity(x, scenarios, analysis, data = NULL, baseline = NULL, seed = NULL)` |
| `coda_multiverse` | Compositional multiverse analysis | `coda_multiverse(x, scenarios, analysis, data = NULL, baseline = NULL, seed = NULL)` |

## 06 Reusable transformations

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `coda_transform` | Create a reusable transformation specification | `coda_transform(x, method = c("ilr", "clr", "alr", "plr", "alpha", "chipower", "weighted_ilr", "weighted_clr"), basis = NULL, denominator = NULL, power = NULL, weights ...` |
| `coda_transform_apply` | Apply a transformation to new data | `coda_transform_apply(object, newdata)` |
| `coda_transform_benchmark` | Compare candidate compositional transformations | `coda_transform_benchmark(x, methods = c("ilr","clr","alr","alpha","chipower"), powers = c(0.25,0.5,1), weights = NULL, reference = NULL, denominator = NULL)` |
| `coda_inverse` | Invert a fitted transformation | `coda_inverse(object, z = object$coordinates, total = object$total)` |
| `coda_alpha` | Alpha power transformation | `coda_alpha(x, alpha = 1, basis = NULL)` |
| `coda_alpha_inv` | Inverse alpha transformation | `coda_alpha_inv(z, alpha, basis, total = 1)` |
| `coda_chipower` | Fit a reusable ChiPower transformation | `coda_chipower(x, power = 0.5)` |
| `coda_chipower_apply` | Apply fitted ChiPower transformation | `coda_chipower_apply(object, newdata)` |

## 07 Weighted and alternative geometry

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `coda_weighted_clr` | Weighted centered logratios | `coda_weighted_clr(x, weights)` |
| `coda_weighted_ilr` | Weighted isometric logratio coordinates | `coda_weighted_ilr(x, weights)` |
| `coda_weighted_ilr_inv` | Inverse weighted ILR | `coda_weighted_ilr_inv(z, weights = attr(z,"weights"), basis = attr(z,"weighted_basis"), total = 1)` |
| `coda_isometry` | Compare coordinate distance geometry | `coda_isometry(reference, candidate)` |
| `coda_procrustes` | Symmetric Procrustes geometry comparison | `coda_procrustes(reference, candidate)` |
| `coda_complete_analysis` | Hellinger analysis of complete compositions | `coda_complete_analysis(x, complete = FALSE)` |
| `coda_network` | Descriptive compositional association network | `coda_network(x, method=c("rho","variation"), threshold=0.8, max_parts=1000L)` |

## 08 Exploration and graphics

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `coda_ternary` | Plot a three-part composition | `coda_ternary(x, col = "#246B52", pch = 19, main = "Ternary composition", ...)` |
| `coda_heatmap` | Heatmap of compositional variation or coordinates | `coda_heatmap(x, method = c("variation", "rho", "clr"), cluster = TRUE, ...)` |
| `coda_biplot` | Compositional covariance biplot | `coda_biplot(object, axes = c(1L, 2L), scaling = 0.5, group = NULL, labels = TRUE)` |
| `coda_outliers` | Exploratory compositional outlier flags | `coda_outliers(x, probability = 0.975, shrinkage = 0, method = c("classical","mcd"))` |
| `coda_dispersion` | Multivariate group dispersion | `coda_dispersion(x, group, permutations = 999L, basis = NULL, seed = NULL, type = c("median", "centroid"), bias_adjust = TRUE)` |
| `coda_relevance` | Assess point-estimate agronomic relevance | `coda_relevance(x, y, threshold)` |
| `coda_probability_relevance` | Paired-draw compositional relevance | `coda_probability_relevance(x, y, threshold, source = c("posterior", "bootstrap", "simulation"), iid = FALSE)` |

## 09 Distributions on the simplex

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `coda_dirichlet` | Fit a Dirichlet distribution by maximum likelihood | `coda_dirichlet(x, maxit = 1000L)` |
| `coda_logistic_normal` | Fit a logistic-normal composition distribution | `coda_logistic_normal(x, shrinkage = 0)` |
| `coda_density` | Evaluate fitted compositional density | `coda_density(object, x, log = FALSE)` |
| `coda_simulate` | Generate compositions from a fitted distribution | `coda_simulate(object, n = 100L, total = 1)` |
| `coda_mixture` | Logistic-normal mixture clustering | `coda_mixture(x, G = 1:3, basis = NULL, modelNames = c("EII", "VII"), seed = NULL)` |
| `coda_discriminant` | Discriminant analysis of compositions | `coda_discriminant(x, group, method = c("lda", "qda"), basis = NULL, prior = NULL)` |

## 10 Ordination and clustering

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `coda_pca` | Principal component analysis in Aitchison geometry | `coda_pca(x, ncomp = NULL, basis = NULL)` |
| `coda_pcoa` | Classical principal coordinates analysis | `coda_pcoa(x, ncomp = NULL, basis = NULL)` |
| `coda_robust_pca` | MCD covariance principal component analysis | `coda_robust_pca(x, ncomp = 2L, basis = NULL, alpha = 0.75, seed = NULL)` |
| `coda_sparse_pca` | Sparse PCA of ILR coordinates | `coda_sparse_pca(x, ncomp = 2L, nonzero = 2L, basis = NULL)` |
| `coda_pls` | Partial least squares with compositional predictors | `coda_pls(x, y, ncomp = 2L, basis = NULL)` |
| `coda_cluster` | Clustering in Aitchison geometry | `coda_cluster(x, k = 2L, method = c("ward", "kmeans", "pam", "complete", "average"), basis = NULL, nstart = 25L, seed = NULL, silhouette = TRUE)` |
| `coda_cluster_bootstrap` | Bootstrap stability of clusters | `coda_cluster_bootstrap(object, B = 100L, seed = NULL)` |
| `coda_cluster_stability` | Subsampling stability of clusters | `coda_cluster_stability(object, B = 100L, fraction = 0.8, seed = NULL)` |

## 11 Compositional regression

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `coda_lm` | Linear log-contrast regression | `coda_lm(x, y, data = NULL, rhs = ~1, basis = NULL)` |
| `coda_logcontrast` | Log-contrast regression | `coda_logcontrast(x, y, data = NULL, rhs = ~1, basis = NULL)` |
| `coda_glm` | Generalized log-contrast regression | `coda_glm(x, y, family = stats::binomial(), data = NULL, rhs = ~1, basis = NULL)` |
| `coda_logistic_regression` | Joint logistic-normal linear regression | `coda_logistic_regression(y, data, rhs = ~1, basis = NULL, total = 1)` |
| `coda_dirichlet_regression` | Dirichlet regression | `coda_dirichlet_regression(y, data, rhs = ~1, total = 1)` |
| `coda_multinomial` | Multinomial regression for compositional counts | `coda_multinomial(y, data, rhs = ~1, total = 1, maxit = 200L)` |
| `coda_mixed` | Coordinate-wise Gaussian mixed models | `coda_mixed(y, data, rhs, random, correlation = NULL, basis = NULL, total = 1, method = c("REML", "ML"))` |

## 12 Designs and joint inference

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `coda_design` | Specify and validate an agricultural experimental design | `coda_design(data, type = c("DIC", "DBC", "DQL", "factorial", "splitplot", "repeated"), treatment, unit, block = NULL, row = NULL, column = NULL, wholeplot = NULL, time...` |
| `coda_experiment` | Fit a model respecting the specified experimental design | `coda_experiment(y, design, basis = NULL, total = 1)` |
| `coda_anova` | Analysis of variance or deviance for compositional models | `coda_anova(object, test = c("Pillai", "Wilks", "Hotelling-Lawley", "Roy"))` |
| `coda_manova` | Joint tests for multivariate linear models | `coda_manova(object, test = c("Pillai", "Wilks", "Hotelling-Lawley", "Roy"))` |
| `coda_model_compare` | Compare nested compositional linear models | `coda_model_compare(reduced, full, test = c("Pillai", "Wilks", "Hotelling-Lawley", "Roy"))` |
| `coda_contrasts` | Joint compositional contrasts | `coda_contrasts(object, contrasts = NULL, adjust = "holm", level = 0.95)` |
| `coda_emmeans` | Adjusted compositional centers on an explicit reference grid | `coda_emmeans(object, grid, group = NULL, weights = NULL, level = 0.95)` |

## 13 Permutation diagnostics and prediction

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `coda_permanova` | Permutational multivariate analysis of variance | `coda_permanova(x, group, permutations = 999L, basis = NULL, seed = NULL, block = NULL)` |
| `coda_differential` | Two-group relative differential logratio tests | `coda_differential(x, group, reference, parts=NULL, delta=NULL, mechanism=NULL, adjust="BH", level=0.95)` |
| `coda_equivalence` | Scalar and joint ILR equivalence | `coda_equivalence(estimate, margin, se = NULL, df = Inf, alpha = 0.05, covariance = NULL)` |
| `coda_predict` | Predict using a fitted compositional model | `coda_predict(object, newdata, ...)` |
| `coda_residuals` | Extract model residuals | `coda_residuals(object)` |
| `coda_model_diagnostics` | Exploratory model diagnostics | `coda_model_diagnostics(object)` |
| `coda_changepoint` | Descriptive compositional mean-change scan | `coda_changepoint(x, min_size = 5)` |
| `coda_wavelet` | Multivariate Haar wavelet decomposition | `coda_wavelet(x, levels = NULL)` |

## 14 Bootstrap and uncertainty

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `coda_bootstrap` | Row and stratified compositional bootstrap | `coda_bootstrap(x, statistic = .unc_default, data = NULL, B = 999L, strata = NULL, seed = NULL, min_success = 1, keep_indices = FALSE)` |
| `coda_clustered_bootstrap` | Whole-cluster compositional bootstrap | `coda_clustered_bootstrap(x, cluster, statistic = .unc_default, data = NULL, B = 999L, strata = NULL, seed = NULL, min_success = 1, keep_indices = FALSE)` |
| `coda_block_bootstrap` | Circular moving-block bootstrap | `coda_block_bootstrap(x, block_length, statistic = .unc_default, data = NULL, B = 999L, seed = NULL, min_success = 1, keep_indices = FALSE)` |
| `coda_parametric_bootstrap` | Parametric compositional bootstrap | `coda_parametric_bootstrap(object, x = NULL, statistic = .unc_default, B = 999L, seed = NULL, min_success = 1)` |
| `coda_bootstrap_ci` | Pointwise bootstrap confidence intervals | `coda_bootstrap_ci(object, level = 0.95, method = c("percentile", "basic", "normal"))` |
| `coda_uncertainty` | Summarize uncertainty draws | `coda_uncertainty(draws, level = 0.95)` |
| `coda_uncertainty_propagate` | Monte Carlo propagation of input uncertainty | `coda_uncertainty_propagate(generator, statistic, B = 1000L, seed = NULL, level = 0.95)` |

## 15 Bayesian compositional models

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `coda_bayes` | Conjugate Bayesian compositional center model | `coda_bayes(y, basis = NULL, total = 1, prior = list(), draws = 1000L, chains = 4L, seed = NULL)` |
| `coda_bayes_regression` | Conjugate Bayesian joint logistic-normal regression | `coda_bayes_regression(y, data = NULL, rhs = ~1, basis = NULL, total = 1, prior = list(), draws = 1000L, chains = 4L, seed = NULL)` |
| `coda_bayes_mixed` | Bayesian multivariate random-intercept model | `coda_bayes_mixed(y, data, group, rhs = ~1, basis = NULL, total = 1, prior = list(), draws = 1000L, chains = 4L, warmup = 1000L, seed = NULL)` |
| `coda_bayes_diagnostics` | Bayesian sampling diagnostics | `coda_bayes_diagnostics(object)` |
| `coda_posterior` | Summarize Bayesian parameter draws | `coda_posterior(object, level = 0.95, keep_draws = FALSE)` |
| `coda_posterior_predict` | Joint posterior predictions | `coda_posterior_predict(object, newdata = NULL, type = c("center", "predictive", "ilr_center"), new_group = NULL, seed = NULL)` |
| `coda_prior_sensitivity` | Compare Bayesian prior specifications | `coda_prior_sensitivity(y, data = NULL, rhs = ~1, priors, group = NULL, basis = NULL, total = 1, draws = 1000L, chains = 4L, warmup = 1000L, seed = NULL, level = 0.95)` |

## 16 Penalized and balance learning

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `coda_elasticnet` | Constrained Gaussian elastic net | `coda_elasticnet(x, y, lambda=0.1, alpha=0.5, tol=1e-7, maxit=10000L)` |
| `coda_lasso` | Constrained Gaussian LASSO | `coda_lasso(x, y, lambda=0.1, tol=1e-7, maxit=10000L)` |
| `coda_logcontrast_penalized` | Constrained Gaussian elastic-net logcontrast | `coda_logcontrast_penalized(x, y, lambda=0.1, alpha=1, tol=1e-7, maxit=10000L)` |
| `coda_balance_learning` | Greedy learning of an interpretable balance | `coda_balance_learning(x, y, max_size=min(4L,ncol(.coda_matrix(x))), complexity=0, allowed_numerator=NULL, allowed_denominator=NULL, max_candidates=50000L)` |
| `coda_select_balances` | Rank prespecified balances using selection CV | `coda_select_balances(x, y, candidates, folds=NULL, k=5L, group=NULL, complexity=0, penalties=NULL, seed=123L)` |
| `coda_stability_selection` | Descriptive stability of selected logcontrast parts | `coda_stability_selection(x, y, lambda=0.1, alpha=1, B=100L, fraction=0.5, group=NULL, threshold=0.8, coefficient_tol=1e-6, seed=123L)` |
| `coda_feature_importance` | Held-out pivot logratio permutation importance | `coda_feature_importance(object, x, y, B=30L, seed=123L)` |

## 17 Machine learning and validation

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `coda_ml` | Fit a frozen compositional learning workflow | `coda_ml(x, y, method=c("ridge","logcontrast","balance","random_forest","xgboost","svm"), family=c("gaussian","binomial"), transform=c("ilr","clr","alr","alpha","chipow...` |
| `coda_ml_unsupervised` | Exploratory compositional PCA and clustering | `coda_ml_unsupervised(x, k=3L, ncomp=NULL, filter=list(), delta=NULL, mechanism=NULL, method="ward", seed=123L)` |
| `coda_random_forest` | Optional compositional random forest | `coda_random_forest(x, y, ...)` |
| `coda_xgboost` | Optional compositional gradient boosting | `coda_xgboost(x, y, ...)` |
| `coda_svm` | Optional compositional support vector machine | `coda_svm(x, y, ...)` |
| `coda_grouped_cv` | Construct independent-group cross-validation folds | `coda_grouped_cv(n, group=NULL, k=5L, seed=123L)` |
| `coda_nested_cv` | Nested group-aware evaluation and final refit | `coda_nested_cv(x, y, candidates, family=c("gaussian","binomial"), group=NULL, outer_k=5L, inner_k=4L, outer_folds=NULL, seed=123L, refit=TRUE)` |

## 18 Omics screening and explanation

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `coda_omics` | Store raw omics measurements and library totals | `coda_omics(x, metadata=NULL, type=c("counts","intensity"))` |
| `coda_omics_filter` | Filter omics parts without losing raw totals | `coda_omics_filter(object, min_prevalence=0.1, min_mean=0, max_parts=NULL, delta=NULL, mechanism=NULL)` |
| `coda_select_parts` | Training-only part screening | `coda_select_parts(x, min_prevalence=0, min_mean=0, max_parts=NULL, delta=NULL, mechanism=NULL)` |
| `coda_highdim_benchmark` | Compare learning strategies on shared outer folds | `coda_highdim_benchmark(x, y, strategies, family=c("gaussian","binomial"), group=NULL, outer_k=5L, inner_k=4L, seed=123L)` |
| `coda_model_explain` | Relative multiplicative prediction scenarios | `coda_model_explain(object, x, part, factors=c(.5,1,2))` |

## 19 Spatial and temporal

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `coda_spatial_simulate` | Joint conditional spatial simulation | `coda_spatial_simulate(object, newdata, B = 100, target = c("latent", "observation"), seed = NULL)` |
| `coda_kriging` | Separable compositional ordinary kriging | `coda_kriging(x, coords, range, nugget = 0.05, shrinkage = 0, basis = NULL, total = 1)` |
| `coda_cokriging` | Collocated separable compositional cokriging | `coda_cokriging(x, coords, range, nugget = 0.05, shrinkage = 0, basis = NULL, total = 1)` |
| `coda_variogram` | Empirical ILR cross-variograms | `coda_variogram(x, coords, breaks, basis = NULL)` |
| `coda_spatial_cv` | Spatial hold-group-out validation | `coda_spatial_cv(x, coords, group, range, nugget = 0.05, shrinkage = 0, basis = NULL, total = 1)` |
| `coda_map` | Plot spatial compositional predictions | `coda_map(prediction, part, values = NULL, ...)` |
| `coda_ts` | Regular compositional time series | `coda_ts(x, time, basis = NULL, total = 1)` |
| `coda_dynamic` | Vector autoregression in ILR | `coda_dynamic(x, lag = 1, lambda = 0, shrinkage = 0)` |
| `coda_forecast` | Joint compositional forecasts | `coda_forecast(object, h = 1, B = 0, level = 0.95, seed = NULL)` |
| `coda_temporal_cv` | Expanding-window compositional validation | `coda_temporal_cv(x, initial, h = 1, step = 1, lag = 1, lambda = 0, shrinkage = 0)` |

## 20 Mixtures multiblock and limits

| Function | Purpose | Signature (from Rd usage) |
|---|---|---|
| `coda_mixture_design` | Simplex-lattice mixture candidate design | `coda_mixture_design(parts, degree = 2, lower = NULL, upper = NULL, max_points = 100000)` |
| `coda_mixture_regression` | Scheffe linear and quadratic mixture regression | `coda_mixture_regression(x, y, degree = 2)` |
| `coda_optimize` | Optimize a mixture over a finite candidate set | `coda_optimize(object, candidates, direction = c("max", "min"))` |
| `coda_pareto` | Finite-candidate Pareto nondominance | `coda_pareto(objectives, directions)` |
| `coda_multiblock` | Aligned compositional multiblock preprocessing | `coda_multiblock(blocks, weighting = c("equal_inertia", "equal", "first_singular"), weights = NULL)` |
| `coda_multiblock_pca` | Weighted concatenated multiblock PCA | `coda_multiblock_pca(x, ncomp = 2)` |
| `coda_multiblock_pls` | Weighted multiblock PLS1 | `coda_multiblock_pls(x, y, ncomp = 2)` |
| `coda_joint_analysis` | Descriptive multiblock RV association | `coda_joint_analysis(x)` |

Declared limits: DRIS/CND nutritional diagnosis is out of scope; compositional analysis is relative and log-ratio methods require explicit zero treatment; optional backends run via requireNamespace() and estimands/assumptions differ across engines; bootstrap intervals, Bayesian summaries, permutation tests, diagnostics and spatial predictions are conditional on design, model, priors and covariance settings; simulated data and examples illustrate methods and are not agronomic recommendations; distribution is via GitHub (wep69/agriCoDA), not CRAN.