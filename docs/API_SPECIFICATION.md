# API specification, initial release

All functions below have corresponding Rd help pages. Coordinate matrices preserve part ordering; transformations with zeros fail rather than imputing.

## `coda_data`

```r
coda_data(data, parts = NULL, units = NULL, total = 1)
```

{'data': 'Numeric matrix, named numeric vector or data frame.', 'parts': 'Character vector of selected part columns; other columns are retained as metadata.', 'units': 'Optional common physical unit; no conversion is performed.', 'total': 'Positive closure constant.'}

**Return:** An S3 agri_coda_data list containing original measurements, original totals, closed composition, part names, metadata and audit information.

Preserves the measured scale before closure. Nonnegative finite values and at least two parts are required. Missing values and all-zero rows are rejected. Zeros are retained, not imputed. Units and scientific relevance of ratios must be established by the user.

## `coda_audit`

```r
coda_audit(x)
```

{'x': 'Numeric matrix, vector, numeric data frame or compositional object.'}

**Return:** A list with counts of missing, infinite, negative and zero values, original totals and logratio readiness.

Inspects observed data, not closed values, for a compositional object. Does not infer the mechanism of zeros or verify scientific suitability.

## `coda_zero_audit`

```r
coda_zero_audit(x)
```

{'x': 'Numeric input or compositional object.'}

**Return:** A list with counts by part and row, positions and explicit unknown mechanism.

Zeros are not replaced. Distinguishing structural absence, sampling and censoring requires scientific metadata.

## `coda_close`

```r
coda_close(x, total = 1)
```

{'x': 'Nonnegative finite numeric input or compositional object.', 'total': 'Positive closure constant.'}

**Return:** Matrix with rows summing to total, up to floating point rounding.

Rows are scaled by their maxima before normalization. All-zero rows and unrepresentable underflow are rejected.

## `coda_clr`

```r
coda_clr(x)
```

{'x': 'Strictly positive finite numeric input or compositional object.'}

**Return:** Matrix of CLR coordinates.

Subtracts each row mean of log parts. The coordinate sum is zero; the covariance is singular.

## `coda_clr_inv`

```r
coda_clr_inv(z, total = 1, tol = 1e-8)
```

{'z': 'Numeric CLR matrix or vector with zero-sum rows.', 'total': 'Positive closure constant.', 'tol': 'Relative tolerance for zero-sum constraint.'}

**Return:** Positive closed matrix.

Uses a stabilized exponential normalization. Invalid coordinates and unrepresentable numerical ranges are rejected.

## `coda_dist`

```r
coda_dist(x)
```

{'x': 'Strictly positive numeric input or compositional object.'}

**Return:** An object of class dist.

Euclidean distances in CLR coordinates equal Aitchison distances.

## `coda_center`

```r
coda_center(x, total = 1)
```

{'x': 'Strictly positive numeric input or compositional object.', 'total': 'Positive closure constant.'}

**Return:** Named numeric vector.

Closed componentwise geometric means, not arithmetic mean proportions.

## `coda_variation`

```r
coda_variation(x)
```

{'x': 'Strictly positive numeric input with at least two observations.'}

**Return:** Symmetric matrix of sample variances of pairwise logratios.

The diagonal is zero. Sample variances use n-1.

## `coda_total_variation`

```r
coda_total_variation(x)
```

{'x': 'Strictly positive numeric input with at least two observations.'}

**Return:** Scalar total sample variation.

Equals the trace of the CLR covariance and the sum of the variation matrix divided by twice the number of parts.

## `coda_perturb`

```r
coda_perturb(x, y, total = 1)
```

{'x': 'Strictly positive numeric input.', 'y': 'Positive input with identical part names and order; one row or matching rows.', 'total': 'Positive closure constant.'}

**Return:** Closed matrix of elementwise products.

Computed in log space. A single row of y may be applied to all rows of x; multirow inputs require matching row names.

## `coda_power`

```r
coda_power(x, alpha, total = 1)
```

{'x': 'Strictly positive numeric input.', 'alpha': 'Finite real scalar exponent.', 'total': 'Positive closure constant.'}

**Return:** Closed matrix of component powers.

Computed using scaled CLR coordinates, with stabilized inversion.

## `coda_subcomposition`

```r
coda_subcomposition(x, parts, total = 1)
```

{'x': 'Nonnegative finite numeric input or compositional object.', 'parts': 'At least two distinct observed part names, in desired order.', 'total': 'Positive closure constant.'}

**Return:** Closed numeric matrix of selected parts.

Subcomposition uses selected parts only. All-zero selected rows are rejected.

## `coda_basis`

```r
coda_basis(parts)
```

{'parts': 'Character vector of at least two unique part names.'}

**Return:** Named D by (D-1) matrix.

Column k contrasts the first k parts positively against part k+1. Other orthonormal bases can be supplied to ILR.

## `coda_balance`

```r
coda_balance(x, numerator, denominator)
```

{'x': 'Strictly positive numeric input.', 'numerator': 'Nonempty character vector of numerator parts.', 'denominator': 'Nonempty character vector of disjoint denominator parts.'}

**Return:** Numeric vector of balances, one per observation.

Uses sqrt(r*s/(r+s)) times the difference of mean log parts of the two groups. A single balance does not itself define a full basis.

## `coda_sbp`

```r
coda_sbp(partition)
```

{'partition': 'Numeric matrix with named rows and entries -1, 0 or 1; columns describe balance groups.'}

**Return:** An orthonormal D by (D-1) basis matrix.

Checks group presence, orthogonality and centering. Rejects incompatible partitions. Does not infer a hierarchical tree.

## `coda_alr`

```r
coda_alr(x, denominator)
```

{'x': 'Strictly positive numeric input.', 'denominator': 'Name of reference part.'}

**Return:** Numeric matrix with denominator and part-order attributes.

Log ratios of each nonreference part to the denominator. Not generally isometric.

## `coda_alr_inv`

```r
coda_alr_inv(z, denominator = attr(z, "denominator"),
  parts = attr(z, "parts"), total = 1)
```

{'z': 'Named ALR coordinate matrix or named vector.', 'denominator': 'Reference part name, default from attributes.', 'parts': 'Original ordered part names, default from attributes.', 'total': 'Positive closure constant.'}

**Return:** Closed positive numeric matrix.

Explicit reference and coordinate names prevent ambiguous inversions; provide metadata if attributes are lost.

## `coda_ilr`

```r
coda_ilr(x, basis = NULL)
```

{'x': 'Strictly positive numeric input.', 'basis': 'Optional named orthonormal contrast basis; defaults to coda_basis.'}

**Return:** Coordinate matrix with basis attribute.

Projects CLR coordinates on an orthonormal basis of the zero-sum hyperplane.

## `coda_ilr_inv`

```r
coda_ilr_inv(z, basis = attr(z, "basis"), total = 1)
```

{'z': 'Named ILR coordinate matrix or named vector.', 'basis': 'Basis from the original transformation; supplied explicitly if attributes are lost.', 'total': 'Positive closure constant.'}

**Return:** Closed positive matrix with original part names.

Requires exact correspondence between coordinate names and basis columns.

## `coda_plr`

```r
coda_plr(x)
```

{'x': 'Strictly positive numeric input.'}

**Return:** Matrix with D(D-1)/2 columns and a pairs attribute.

Computes all logratios for unordered part pairs with fixed orientation. Quadratic growth; redundant coordinates; no inversion in this release.

## `coda_transform`

```r
coda_transform(x, method = c("ilr", "clr", "alr", "plr"),
  basis = NULL, denominator = NULL)
```

{'x': 'Strictly positive numeric input or compositional object.', 'method': 'Transformation name.', 'basis': 'Optional ILR basis only.', 'denominator': 'Required ALR reference part; NULL otherwise.'}

**Return:** S3 agri_coda_transform list containing coordinates, part order, basis or reference and closure constant.

Retain the specification and apply it unchanged to new data. This release does not select transformations or references automatically.

## `coda_transform_apply`

```r
coda_transform_apply(object, newdata)
```

{'object': 'Fitted agri_coda_transform object.', 'newdata': 'Positive numeric input with identical part names and order.'}

**Return:** Numeric coordinate matrix.

Reuses the original basis or ALR reference; does not refit anything.

## `coda_inverse`

```r
coda_inverse(object, z = object$coordinates, total = object$total)
```

{'object': 'Fitted agri_coda_transform object.', 'z': 'Coordinates with exactly matching names and order.', 'total': 'Positive closure constant, default from specification.'}

**Return:** Closed positive matrix.

Supports CLR, ALR and ILR. PLR inversion is intentionally unavailable.

## `coda_eda`

```r
coda_eda(x, total = 1)
```

{'x': 'Positive numeric input with at least two observations.', 'total': 'Closure constant for reported center.'}

**Return:** S3 agri_coda_eda list with audit, center, variation matrix, total variation, ILR coordinates and distances.

Provides descriptive statistics only. Distance matrix uses quadratic memory in sample size.

## `coda_ternary`

```r
coda_ternary(x, col = "#246B52", pch = 19, main = "Ternary composition", ...)
```

{'x': 'Nonnegative numeric input with exactly three parts.', 'col': 'Point color(s).', 'pch': 'Point symbol(s).', 'main': 'Plot title.', '...': 'Additional arguments passed to graphics::points.'}

**Return:** Invisibly returns two-dimensional plotting coordinates.

First part is left vertex, second right vertex, third top vertex. Boundary zeros are permitted. This is a barycentric plot, not an Aitchison isometric map.

## Extensão 0.2.0

A API original é mantida. `coda_transform()` agora admite `alpha`, `chipower`, `weighted_clr`, `weighted_ilr`, com `power` e `weights`. Consulte as páginas Rd individuais e `METHODS_020.md`. Preprocessamento retorna `agri_coda_preprocess`, aceito pelos operadores existentes, com dados brutos e preparados. Distribuições usam `agri_coda_distribution`. As referências são conservadas e transformações não devem ser ajustadas com dados de validação. `coda_inverse()` suporta as novas transformações, mas não PLR.

## Multivariate API (0.3.0)

### `coda_biplot`

```r
coda_biplot(object, axes = c(1L, 2L), scaling = 0.5,
  group = NULL, labels = TRUE)
```

Invisibly, the plotted scores and part vectors.

### `coda_cluster`

```r
coda_cluster(x, k = 2L, method = c("ward", "kmeans", "pam",
  "complete", "average"), basis = NULL, nstart = 25L,
  seed = NULL, silhouette = TRUE)
```

An agri_coda_cluster object with labels, Aitchison centers, optional silhouette, transform and backend.

### `coda_cluster_bootstrap`

```r
coda_cluster_bootstrap(object, B = 100L, seed = NULL)
```

Clusterwise Jaccard summaries and individual replicate status.

### `coda_cluster_stability`

```r
coda_cluster_stability(object, B = 100L, fraction = 0.8, seed = NULL)
```

Clusterwise mean Jaccard overlap, empirical quantiles, valid counts, replicate matrix and failure reasons.

### `coda_discriminant`

```r
coda_discriminant(x, group, method = c("lda", "qda"),
  basis = NULL, prior = NULL)
```

An agri_coda_discriminant object with transform, backend and class metadata. predict returns backend classes and posterior probabilities.

### `coda_dispersion`

```r
coda_dispersion(x, group, permutations = 999L, basis = NULL,
  seed = NULL, type = c("median", "centroid"), bias_adjust = TRUE)
```

Distances to group centers, permutation test, table, backend and permutation matrix.

### `coda_heatmap`

```r
coda_heatmap(x, method = c("variation", "rho", "clr"),
  cluster = TRUE, ...)
```

Invisibly, the plotted matrix or matrix and ordering.

### `coda_mixture`

```r
coda_mixture(x, G = 1:3, basis = NULL,
  modelNames = c("EII", "VII"), seed = NULL)
```

An agri_coda_mixture object with labels, posterior membership, uncertainty, BIC, transform and backend.

### `coda_pca`

```r
coda_pca(x, ncomp = NULL, basis = NULL)
```

A fitted agri_coda_pca object with scores, ILR rotation, CLR part loadings, eigenvalues, variance fractions and fitted transform.

### `coda_pcoa`

```r
coda_pcoa(x, ncomp = NULL, basis = NULL)
```

An agri_coda_pcoa object with points, eigenvalues, distances and retained variance fractions.

### `coda_permanova`

```r
coda_permanova(x, group, permutations = 999L, basis = NULL,
  seed = NULL, block = NULL)
```

Permutation test table, scheme, permutation matrix, transform and seed.

### `coda_pls`

```r
coda_pls(x, y, ncomp = 2L, basis = NULL)
```

An agri_coda_pls object with fitted transform, model, fitted responses and zero-sum part coefficients.

### `coda_proportionality`

```r
coda_proportionality(x, method = c("rho", "variation"))
```

Symmetric matrix named by parts; undefined rho entries are NA.

### `coda_robust_pca`

```r
coda_robust_pca(x, ncomp = 2L, basis = NULL, alpha = 0.75,
  seed = NULL)
```

A fitted agri_coda_pca object with MCD center, rotation, scores, robust eigenvalues and backend fit.

### `coda_sparse_pca`

```r
coda_sparse_pca(x, ncomp = 2L, nonzero = 2L, basis = NULL)
```

A fitted agri_coda_pca object with sparse ILR rotation, scores, actual nonzero counts and backend explained-variance summary.



## Regression and experimentation API (0.4.0)

### `coda_lm`

`coda_lm(x, y, data = NULL, rhs = ~1, basis = NULL)`

Fitted S3 agri_coda_reg with an lm backend, frozen ILR transform, zero-sum part coefficients and covariance. Fits independent Gaussian errors with a complete unscaled ILR block and additive ordinary covariates. No imputation or variable selection.

### `coda_logcontrast`

`coda_logcontrast(x, y, data = NULL, rhs = ~1, basis = NULL)`

Same object as coda_lm. Alias for ordinary linear log-contrast regression. Coefficients sum to zero and are invariant to common positive rescaling.

### `coda_glm`

`coda_glm(x, y, family = stats::binomial(), data = NULL, rhs = ~1, basis = NULL)`

Fitted agri_coda_reg with glm backend and coefficients on the link scale. Independent scalar responses; binary, Poisson, Gaussian, Gamma and quasi families. Binary response is 0/1; no grouped trials, offsets or weights. Check separation and overdispersion.

### `coda_logistic_regression`

`coda_logistic_regression(y, data, rhs = ~1, basis = NULL, total = 1)`

agri_coda_response with lm/mlm backend, ILR coefficients, residual covariance and frozen transform. Assumes independent Gaussian ILR errors with common covariance. Requires full rank and nonsingular residual covariance. Inverse mean in ILR gives the compositional center, not the arithmetic mean. Two parts reduce to ordinary linear regression.

### `coda_dirichlet_regression`

`coda_dirichlet_regression(y, data, rhs = ~1, total = 1)`

agri_coda_response with DirichletReg backend. Strictly positive response, closed to one. Alternative mean/precision parametrization with constant precision. No automatic zero replacement, random effects, or dispersion formula. Inspect backend fit.

### `coda_multinomial`

`coda_multinomial(y, data, rhs = ~1, total = 1, maxit = 200L)`

agri_coda_response with nnet multinom backend. Nonnegative integer counts with positive row totals; sampling zeros allowed. All categories observed in training. Conditional multinomial likelihood, not Dirichlet-multinomial or zero-inflated.

### `coda_predict`

`coda_predict(object, newdata, ...)`

Prediction on the scale supported by the fitted class. Scalar models receive new compositions and optional ordinary covariates through data. Composition-response models receive new metadata. Logistic-normal and coordinate-wise mixed models return centers by default; Dirichlet and multinomial return means.

### `coda_design`

`coda_design(data, type = c("DIC", "DBC", "DQL", "factorial", "splitplot", "repeated"), treatment, unit, block = NULL, row = NULL, column = NULL, wholeplot = NULL, time = NULL)`

agri_coda_design containing metadata, validated factors and explicit formulas. DIC requires replication; DBC and DQL require complete layouts; blocked factorial requires complete cells once per block. Splitplot requires globally unique wholeplot identifiers with a complete subplot factorial. Repeated design requires integer time indices, constant treatment within unit and replicated units per treatment. Layout checks do not prove randomization.

### `coda_mixed`

`coda_mixed(y, data, rhs, random, correlation = NULL, basis = NULL, total = 1, method = c("REML", "ML"))`

agri_coda_mixed with one nlme lme backend per ILR coordinate. Separate fits do not model cross-coordinate residual or random-effect covariance. Estimates and tests may depend on basis. No joint MANOVA or global contrasts. Correlation is an optional AR1 formula; prediction uses fixed effects only. Inspect convergence and grouping.

### `coda_experiment`

`coda_experiment(y, design, basis = NULL, total = 1)`

Joint agri_coda_response for fixed designs or agri_coda_mixed for splitplot and repeated. Fixed-effects designs fit Gaussian ILR errors jointly; mixed designs fit coordinate-wise. No silent simplification of strata.

### `coda_manova`

`coda_manova(object, test = c("Pillai", "Wilks", "Hotelling-Lawley", "Roy"))`

List with sequential test table and test description. Joint independent Gaussian ILR model only. Type I tests are order dependent in nonorthogonal designs. Two-part responses use ordinary F. Coordinate-wise mixed models are refused.

### `coda_anova`

`coda_anova(object, test = c("Pillai", "Wilks", "Hotelling-Lawley", "Roy"))`

List with test table or coordinate-specific tables. Fixed independent models use sequential tests; coordinate-wise mixed models use approximate marginal F with Holm adjustment across non-intercept terms and coordinates. No joint mixed inference.

### `coda_emmeans`

`coda_emmeans(object, grid, group = NULL, weights = NULL, level = 0.95)`

agri_coda_emmeans with centers, ILR means, contrast design rows and covariance/pointwise ILR intervals. Only for joint independent Gaussian ILR model. Grid and scientific weights must be supplied; equal weights within group by default. Inverse averaged linear predictor is not arithmetic mean. Intervals are coordinate-wise, not simultaneous simplex regions.

### `coda_contrasts`

`coda_contrasts(object, contrasts = NULL, adjust = "holm", level = 0.95)`

List with global F tests, adjusted p-values, Aitchison distances, CLR differences, perturbation compositions and pointwise ILR intervals. Uses rank-one multivariate general linear hypotheses (Hotelling-type F). Independent Gaussian errors and full covariance assumed. Pairwise contrasts default; custom named zero-sum rows accepted. Multiplicity adjustment applies to global p-values, not intervals.

### `coda_effect_size`

`coda_effect_size(x, y)`

List with distances, CLR differences, centered relative changes and unit-closed perturbations. Aligned strictly positive compositions. Distance is a magnitude, not a signed or causal effect. Relative change is centered by geometric mean; it is not raw partwise fold change.

### `coda_relevance`

`coda_relevance(x, y, threshold)`

List with distances, supplied threshold and indicators. Threshold must be scientifically justified and specified before analysis. No uncertainty, equivalence claim or causal interpretation.

### `coda_residuals`

`coda_residuals(object)`

Numeric vector or matrix of model residuals. Raw ILR residuals for joint Gaussian model, normalized coordinate residuals for nlme, backend default for scalar lm/glm. Dirichlet/count residuals not standardized here.

### `coda_model_diagnostics`

`coda_model_diagnostics(object)`

List with residuals and applicable marginal tests, leverage, distance or dispersion diagnostics. Shapiro tests are marginal, adjusted by Holm; they do not establish joint normality. GLM uses Pearson dispersion, not Shapiro tests. Mixed-model covariance and convergence require backend inspection.

### `coda_model_compare`

`coda_model_compare(reduced, full, test = c("Pillai", "Wilks", "Hotelling-Lawley", "Roy"))`

List with nested F or multivariate test. Only joint Gaussian ILR fixed models with identical data, response and basis. Reduced design must be strictly nested. No cross-family AIC or REML comparison.


## 0.5.0

`coda_bootstrap`, `coda_clustered_bootstrap`, `coda_block_bootstrap`, `coda_parametric_bootstrap`, `coda_bootstrap_ci`; `coda_bayes`, `coda_bayes_regression`, `coda_bayes_mixed`, `coda_posterior`, `coda_posterior_predict`, `coda_bayes_diagnostics`, `coda_prior_sensitivity`; `coda_uncertainty`, `coda_uncertainty_propagate`, `coda_probability_relevance`, `coda_equivalence`, `coda_sensitivity`, `coda_multiverse`, `coda_assumption_audit`. See individual Rd pages and METHODS_050.md. Callback contracts: bootstrap `(x,data,index)`, sensitivity `(x,data,spec)`, propagation `generator()` then `statistic(draw)`; fixed named numeric output. No automatic zero treatment.

# Version 0.6.0 API

## `coda_select_parts`

```r
coda_select_parts(x, min_prevalence=0, min_mean=0, max_parts=NULL, delta=NULL, mechanism=NULL)
```

A list with retained names, selection table and criteria. Prevalence and mean relative abundance are measured before subcomposition. Optional ranking uses CLR variance after explicit zero treatment. No supervised inference.

## `coda_amalgamation`

```r
coda_amalgamation(x,groups,total=1)
```

A closed matrix of group sums. Amalgamation sums amounts, not geometric means. The groups must cover all parts. Distances need not preserve Aitchison geometry.

## `coda_select_balances`

```r
coda_select_balances(x,y,candidates,folds=NULL,k=5L,group=NULL,complexity=0,penalties=NULL,seed=123L)
```

A balance-learning object with ranking, chosen balance, fitted line and folds. Gaussian response only. Objective is pooled CV MSE plus complexity times size plus prespecified penalty. Candidate CV is for selection, not independent performance. Candidates must be prespecified before seeing outcomes.

## `coda_balance_learning`

```r
coda_balance_learning(x,y,max_size=min(4L,ncol(.coda_matrix(x))),complexity=0,allowed_numerator=NULL,allowed_denominator=NULL,max_candidates=50000L)
```

A balance-learning object with selected groups, coefficients and greedy path. Gaussian response only. Starts with ordered pairs and greedily adds one part per step. Objective uses training MSE plus complexity penalty. Use nested CV to tune size or complexity. Not a global search or selbal/codacore implementation.

## `coda_logcontrast_penalized`

```r
coda_logcontrast_penalized(x,y,lambda=0.1,alpha=1,tol=1e-7,maxit=10000L)
```

A fitted penalized object with coefficients, intercept, objective and convergence residual. Minimizes mean squared residual loss divided by two plus elastic-net penalty on original part coefficients subject to sum zero. Accelerated proximal gradient with bisection. No scaling by coordinate. Fails if convergence criterion is not met.

## `coda_lasso`

```r
coda_lasso(x,y,lambda=0.1,tol=1e-7,maxit=10000L)
```

A fitted penalized logcontrast object. Wrapper with alpha=1. Penalizes original part coefficients, not ILR coordinates.

## `coda_elasticnet`

```r
coda_elasticnet(x,y,lambda=0.1,alpha=0.5,tol=1e-7,maxit=10000L)
```

A fitted penalized logcontrast object. Wrapper for Gaussian constrained regression with configurable mixing parameter.

## `coda_stability_selection`

```r
coda_stability_selection(x,y,lambda=0.1,alpha=1,B=100L,fraction=0.5,group=NULL,threshold=0.8,coefficient_tol=1e-6,seed=123L)
```

A table of frequencies, coefficient draws, success count and errors. Subsamples independent groups without replacement. Frequencies are descriptive, conditional on chosen lambda and alpha; no formal error-control claim.

## `coda_grouped_cv`

```r
coda_grouped_cv(n,group=NULL,k=5L,seed=123L)
```

List of train/test index pairs. Random tie order followed by size-balanced greedy assignment of whole groups. No outcome stratification; binary training folds need both classes.

## `coda_ml`

```r
coda_ml(x,y,method=c("ridge","logcontrast","balance","random_forest","xgboost","svm"),family=c("gaussian","binomial"),transform=c("ilr","clr","alr","alpha","chipower"),power=0.5,denominator=NULL,filter=list(),delta=NULL,mechanism=NULL,params=list(),seed=123L)
```

An agri_coda_ml model with training recipe and fitted engine. Ridge supports Gaussian and binary outcomes; direct logcontrast and balance are Gaussian only. Ranger, xgboost, e1071 optional. Parameters: ridge lambda; logcontrast lambda, alpha, tol, maxit; balance max_size, complexity, allowed_numerator, allowed_denominator, max_candidates; forest num.trees, mtry, min.node.size, max.depth; boosting nrounds, max_depth, eta, min_child_weight, subsample, colsample_bytree, lambda, alpha; SVM cost, gamma, epsilon, kernel. No external preprocessing or built-in tuning. Predict on original raw parts.

## `coda_random_forest`

```r
coda_random_forest(x,y,...)
```

An agri_coda_ml model. Wrapper using ranger, with single-thread training and probability forests for binary outcomes.

## `coda_xgboost`

```r
coda_xgboost(x,y,...)
```

An agri_coda_ml model. Wrapper using xgboost with explicit objective, single-thread training, fixed nrounds and no validation-set early stopping.

## `coda_svm`

```r
coda_svm(x,y,...)
```

An agri_coda_ml model. Wrapper using e1071; scale=FALSE. Binary probabilities are backend estimates, not externally calibrated.

## `coda_nested_cv`

```r
coda_nested_cv(x,y,candidates,family=c("gaussian","binomial"),group=NULL,outer_k=5L,inner_k=4L,outer_folds=NULL,seed=123L,refit=TRUE)
```

Out-of-fold predictions, pooled metrics, history, models and optional final refit. Each inner/outer training fit learns screening and transforms from training rows. Failed inner candidates are ineligible; no outer failures are silently discarded. Final tuning is separate from outer evaluation. Metrics weight rows equally. Groups must encode independent sampling units.

## `coda_feature_importance`

```r
coda_feature_importance(object,x,y,B=30L,seed=123L)
```

Table of loss increases and permutation draws. Positive raw holdout data only, row exchangeability required. Permutes one normalized pivot direction, preserving the orthogonal logratio complement. Does not isolate an absolute part effect or establish causality. Binary evaluation requires both classes.

## `coda_model_explain`

```r
coda_model_explain(object,x,part,factors=c(.5,1,2))
```

A table of predictions and changes for each observation and factor. Positive raw compositions only. Multiplies the chosen part and recloses; all other ratios among remaining parts stay unchanged. Not causal or a recommendation.

## `coda_ml_unsupervised`

```r
coda_ml_unsupervised(x,k=3L,ncomp=NULL,filter=list(),delta=NULL,mechanism=NULL,method="ward",seed=123L)
```

A list containing PCA, cluster and recipe. Exploratory whole-data fit using positive prepared parts. Does not evaluate predictive performance or cluster stability automatically.

## `coda_omics`

```r
coda_omics(x,metadata=NULL,type=c("counts","intensity"))
```

An agri_coda_omics object with counts/intensity and metadata. No normalization or zero replacement. Totals are observed measurement totals, not estimates of absolute biological abundance.

## `coda_omics_filter`

```r
coda_omics_filter(object,min_prevalence=0.1,min_mean=0,max_parts=NULL,delta=NULL,mechanism=NULL)
```

Filtered raw data, original and retained totals, metadata and selection record. Errors if a row loses all mass; never silently drops a row. Fit filtering within training folds for prediction.

## `coda_differential`

```r
coda_differential(x,group,reference,parts=NULL,delta=NULL,mechanism=NULL,adjust="BH",level=0.95)
```

Table with logratio differences, ratios of geometric ratios, marginal intervals, p-values, adjusted p-values and status. Welch tests comparing the second factor level to the first. Prespecify stable reference and targets independently of outcomes. Independent rows only; no absolute abundance claim. Not ANCOM-BC or ALDEx2.

## `coda_network`

```r
coda_network(x,method=c("rho","variation"),threshold=0.8,max_parts=1000L)
```

Node and edge tables and full association matrix. Dense pairwise rho or logratio variance; rho depends on the CLR reference. Thresholding is descriptive, not statistical or causal network inference.

## `coda_highdim_benchmark`

```r
coda_highdim_benchmark(x,y,strategies,family=c("gaussian","binomial"),group=NULL,outer_k=5L,inner_k=4L,seed=123L)
```

Table of metrics/status and complete nested evaluations. Each strategy supplies its own candidate grid; common outer folds. Descriptive comparison only, selecting a winner from these outer scores requires fresh evaluation. Failures retained.

## API 0.7.0

### `coda_variogram`

```r
coda_variogram(x, coords, breaks, basis = NULL)
```

Matrix-valued empirical semivariograms by projected distance bin; trace is half the mean squared Aitchison increment. Empty bins return NA.

### `coda_kriging`

```r
coda_kriging(x, coords, range, nugget = 0.05, shrinkage = 0, basis = NULL, total = 1)
```

Exponential correlation exp(-h/range) and independent nugget ratio; range and nugget fixed by the user. GLS constant mean and plug-in coordinate covariance, isotropic shrinkage optional. Prediction targets latent field or new observation. Projected coordinates only; no anisotropy or automatic variogram fitting.

### `coda_cokriging`

```r
coda_cokriging(x, coords, range, nugget = 0.05, shrinkage = 0, basis = NULL, total = 1)
```

Special case of joint prediction with all coordinates observed at all sites and separable covariance. The common weights coincide with ordinary kriging. Not a general linear model of coregionalization.

### `coda_spatial_simulate`

```r
coda_spatial_simulate(object, newdata, B = 100, target = c("latent", "observation"), seed = NULL)
```

Joint Gaussian prediction-error draws using separable site and coordinate covariance with unknown constant mean correction. Fixed fitted parameters; not a posterior over covariance parameters.

### `coda_spatial_cv`

```r
coda_spatial_cv(x, coords, group, range, nugget = 0.05, shrinkage = 0, basis = NULL, total = 1)
```

Groups must be defined independently of response. All sites of each group held out. Range, nugget and shrinkage fixed in advance; no buffered or nested tuning.

### `coda_map`

```r
coda_map(prediction, part, values = NULL, ...)
```

Point map in projected coordinates. Optional values allow plotting uncertainty summaries for the selected part. No interpolation to raster or CRS conversion.

### `coda_ts`

```r
coda_ts(x, time, basis = NULL, total = 1)
```

Requires strictly increasing equally spaced observations. Does not fill missing dates; numeric time, Date or POSIX time supported.

### `coda_dynamic`

```r
coda_dynamic(x, lag = 1, lambda = 0, shrinkage = 0)
```

Joint VAR with common lags, unpenalized intercept and optional ridge. Gaussian innovation covariance estimated by residual ML-style divisor and optional isotropic shrinkage. Warns for spectral radius at least one; no automatic stationarity correction.

### `coda_forecast`

```r
coda_forecast(object, h = 1, B = 0, level = 0.95, seed = NULL)
```

Recursive VAR forecasting; center is inverse ILR of conditional mean. Simulated marginal intervals incorporate Gaussian innovation uncertainty only, not coefficient uncertainty.

### `coda_temporal_cv`

```r
coda_temporal_cv(x, initial, h = 1, step = 1, lag = 1, lambda = 0, shrinkage = 0)
```

Fixed model settings; refit at each origin using only earlier data. Overlapping horizons are not independent.

### `coda_changepoint`

```r
coda_changepoint(x, min_size = 5)
```

Maximizes weighted squared distance between segment ILR means. No significance test; serial dependence can create large scores.

### `coda_wavelet`

```r
coda_wavelet(x, levels = NULL)
```

Orthonormal dyadic Haar DWT of ILR coordinates; sum of squared coefficients is energy, invariant to orthonormal ILR rotations. No padding, coherence, significance or continuous Morlet analysis.

### `coda_multiblock`

```r
coda_multiblock(blocks, weighting = c("equal_inertia", "equal", "first_singular"), weights = NULL)
```

Each block independently transformed to ILR and centered. Weights optionally equalize inertia or first singular value; numeric weights fixed by user. Assumes row correspondence when row names absent.

### `coda_multiblock_pca`

```r
coda_multiblock_pca(x, ncomp = 2)
```

PCA on weighted concatenated ILR coordinates. Block contribution is sum of squared global loadings within each block. First-singular weighting is MFA-style, not a complete MFA implementation.

### `coda_multiblock_pls`

```r
coda_multiblock_pls(x, y, ncomp = 2)
```

Optional pls SIMPLS engine on concatenated block coordinates for continuous response. No automatic tuning or block-specific latent model. Fit recipe inside training folds.

### `coda_joint_analysis`

```r
coda_joint_analysis(x)
```

RV coefficient of centered block Gram matrices, no permutation inference or causal interpretation.

### `coda_complete_analysis`

```r
coda_complete_analysis(x, complete = FALSE)
```

Requires explicit declaration of mutually exclusive exhaustive parts. Square-root proportions permit zeros; Hellinger distance is Euclidean distance between square roots divided by sqrt(2). Not subcomposition-invariant.

### `coda_total_relative`

```r
coda_total_relative(x, measured_total = NULL, total = 1)
```

Measured total is optional. Sum of supplied parts is not automatically a physical absolute total. Absolute reconstructed quantities require a total corresponding to the same measured whole.

### `coda_size_shape`

```r
coda_size_shape(x, basis = NULL, total = 1)
```

Positive commensurable linear measurements. Geometric mean size and relative shape separated; not landmark-based shape analysis.

### `coda_allometry`

```r
coda_allometry(x, basis = NULL, total = 1)
```

Regresses ILR shape on log geometric mean size; log measurement slopes sum to D. No causal or errors-in-variables interpretation.

### `coda_mixture_design`

```r
coda_mixture_design(parts, degree = 2, lower = NULL, upper = NULL, max_points = 100000)
```

Enumerates integer compositions of degree divided by degree and applies component bounds. Boundary zeros are allowed. Grid is not a randomized design or optimal design.

### `coda_mixture_regression`

```r
coda_mixture_regression(x, y, degree = 2)
```

No intercept; linear parts and optional pairwise products. Requires proportions summing to one and full rank. Saturated designs have no residual variance estimate.

### `coda_optimize`

```r
coda_optimize(object, candidates, direction = c("max", "min"))
```

Evaluates fitted response on supplied feasible candidates. No continuous global optimality guarantee or uncertainty adjustment.

### `coda_pareto`

```r
coda_pareto(objectives, directions)
```

Retains candidates not weakly dominated with at least one strict improvement; ties retained. Quadratic search, maximum 10000 candidates.


## 0.9.0
`coda_methods(module=NULL)` returns the static method inventory (not runtime coverage). `coda_report(sections,file,title,format,overwrite,include_session)` exports user-selected summaries in self-contained HTML or Markdown. No automatic inference; review confidential content before sharing.
