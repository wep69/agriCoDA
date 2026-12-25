# Selection, balances and compositional machine learning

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

**Learning level:** Advanced.

**Learning objectives**

- Screen and learn balances without leaking test information.
- Fit a sum-zero constrained sparse Gaussian regression.
- Compare supervised and unsupervised approaches.
- Evaluate candidate pipelines in nested group-aware folds.

## 1. Prediction begins with the population of future observations

A model can predict new samples from a farm already measured or new
farms that were never represented in training. These are distinct
prediction targets. A random split of individual soil cores may place
nearly identical samples from the same farm in both training and test
sets. The resulting error can be small even if a model generalizes
poorly to a new farm. Identify the unit of generalization first. Group
identifiers should correspond to independent units or to the intended
held-out units, not merely convenient batch numbers. For prospective
series, use a chronological origin scheme instead of shuffled folds.

A prediction pipeline contains all choices influenced by the data:
screening of components, zero replacement learned from data,
transformations, selection of denominator or basis, learned balances,
scaling, fitting and tuning. Each choice has to be repeated within the
appropriate training fold. A descriptive PCA of the complete dataset may
be a useful exploratory figure but must not be reused as a trained
feature representation for a held-out validation. The native nested CV
interface is designed around fold-local recipes.

## 2. Filter components without claiming significance

Prevalence is the fraction of rows with a positive observed amount. Mean
relative abundance is the average closed proportion. These criteria can
be used to remove components that are too rarely observed for a stated
application, but rare components can be scientifically important. CLR
variance ranking is available after filtering positive parts; it is a
measure of relative variability rather than association with the
outcome. An all-zero training column cannot define a logratio predictor
and is removed by the screening rule. A part seen only in the test data
is not an opportunity to learn a new feature: its presence is a
limitation of the training support.

The original component order and names are stored, and the learned
subcomposition and transformations are applied without refitting.
Filtered proportions must be interpreted relative to the retained parts,
not as proportions of the original whole. Preserve original totals and
retain a screening log. Never present a selected subcomposition as an
exhaustive material composition without checking this claim.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`agriCoDA`](https://wep69.github.io/agriCoDA/)`)`\
`f`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"extdata"``,``"reference_060.csv"``,package``=``"agriCoDA"``)``)`\
`x`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``f``[`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``,``"D"``,``"E"``)``]``)``; ``y`` ``<-`` ``f``$``y`\
`s`` ``<-`` `[`coda_select_parts`](https://wep69.github.io/agriCoDA/reference/coda_select_parts.md)`(``x``,min_prevalence``=``.1``,max_parts``=``4``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``s``$``table``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``s``$``parts``)`

## 3. Learn interpretable balances

A prespecified balance between groups R and S is a normalized contrast
of mean logs. It is scale invariant and can be interpreted as a
multiplicative ratio between two geometric means. In
[`coda_select_balances()`](https://wep69.github.io/agriCoDA/reference/coda_select_balances.md),
candidate balances are defined before selection. The objective is
cross-validated MSE plus a complexity cost proportional to the number of
selected parts and an optional prespecified scientific penalty. The
penalty must use units compatible with MSE. A balance that gives nearly
the same predictive error with fewer components may be easier to measure
and explain. A scientifically motivated penalty can exclude costly or
unreliable measurements, but cannot be inferred from a desire for a
particular effect.

[`coda_balance_learning()`](https://wep69.github.io/agriCoDA/reference/coda_balance_learning.md)
starts from oriented pairs and greedily adds parts until a stopping
limit. It chooses along a path by training loss plus complexity. This is
not a search of every possible subset, not a proof of the global optimal
balance and not a cross-validated error estimate. The entire learning
process must occur inside an outer evaluation. Prespecified candidate
balances and learned balances therefore require slightly different
validation strategies. Repeatedly selecting the best balance after
viewing test performance invalidates that test set.

\
`cand`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``ab``=`[`list`](https://rdrr.io/r/base/list.html)`(``numerator``=``"A"``,denominator``=``"B"``)``,cd``=`[`list`](https://rdrr.io/r/base/list.html)`(``numerator``=``"C"``,denominator``=``"D"``)``)`\
`bs`` ``<-`` `[`coda_select_balances`](https://wep69.github.io/agriCoDA/reference/coda_select_balances.md)`(``x``,``y``,``cand``,k``=``4``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``bs``$``ranking``)`\
`b`` ``<-`` `[`coda_balance_learning`](https://wep69.github.io/agriCoDA/reference/coda_balance_learning.md)`(``x``,``y``,max_size``=``3``,complexity``=``.02``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``b``$``balance``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``b``$``path``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(`[`predict`](https://rdrr.io/r/stats/predict.html)`(``b``,``x``)``)``)`

## 4. Sparse log-contrast regression

A sparse log-contrast selects original components, whereas a sparse
regression on an arbitrary ILR basis selects coordinates. To preserve
the relative interpretation, the native estimator minimizes

``` math
\frac1{2n}\|y-\beta_0\mathbf1-Z\beta\|^2+\lambda\{\alpha\|\beta\|_1+(1-\alpha)\|\beta\|^2/2\},\quad \mathbf1^\top\beta=0,
```

where $`Z`$ is CLR. The intercept is not penalized. Alpha zero gives
ridge, alpha one gives LASSO and intermediate values give Elastic Net.
The proximal update combines soft thresholding with a multiplier
enforcing the sum-zero constraint. For vector v and step t,
$`b_j=S_{t\lambda\alpha}(v_j-\xi)/(1+t\lambda(1-\alpha))`$. A bisection
search finds $`\xi`$ such that the coefficient sum is zero. Inspect
convergence, proximal residual and the sum constraint. The native
penalized model is Gaussian scalar only; binary ridge is a separate
supported learning workflow.

An independent numerical fixture compares the constrained solver with a
SciPy optimizer. For its particular lambda 0.08 and alpha 0.5, the
reference coefficients are approximately 0.891162 for A and -0.891162
for B, with C, D and E zero. The fitted relationship is therefore
approximately $`0.92394+0.89116\log(A/B)`$. This is a synthetic
reference solution, not a fitted R result or an agronomic
recommendation. Exact frozen values are in the expected CSV. The
coefficient sum must be zero within tolerance.

\
`m`` ``<-`` `[`coda_elasticnet`](https://wep69.github.io/agriCoDA/reference/coda_elasticnet.md)`(``x``,``y``,lambda``=``.08``,alpha``=``.5``,tol``=``1e-8``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``m``$``coefficients``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``m``$``proximal_residual``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``m``$``converged``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``m``$``coefficients``)``)``<``1e-8``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_lasso`](https://wep69.github.io/agriCoDA/reference/coda_lasso.md)`(``x``,``y``,lambda``=``.08``)``$``coefficients``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_stability_selection`](https://wep69.github.io/agriCoDA/reference/coda_stability_selection.md)`(``x``,``y``,lambda``=``.1``,B``=``20``,seed``=``4``)``$``table``)`

![Figure 1. Synthetic observations and the sparse independent reference
line, not a package fit.](figures/06-sparse.png)

Figure 1. Synthetic observations and the sparse independent reference
line, not a package fit.

Stability selection here is descriptive repeated subsampling of
independent groups or rows with a fixed penalty. Frequencies reflect the
proportion of valid fits with a nonzero coefficient above tolerance.
They are not posterior inclusion probabilities and do not control
expected false selections. Correlated features can substitute for each
other across replicates; a low selection frequency can mean competing
informative ratios rather than irrelevance. Record the number of
failures and justify selection tolerances. Do not tune a frequency
threshold on the final evaluation set.

## 5. Nonlinear learning and preprocessing

The supervised interface offers Gaussian or binary ridge, Gaussian
constrained log-contrast, learned Gaussian balances, and optional Random
Forest (`ranger`), gradient boosting (`xgboost`) and SVM (`e1071`).
Nonlinear algorithms may depend on the choice and orientation of ILR
coordinates; a rotation changes axis-aligned tree splits and may change
fitted functions. Ridge with isotropic penalty and unscaled ILR is
invariant to orthonormal rotations, but coordinatewise penalties and
nonlinear algorithms need not share that property. This distinction
motivates comparative evaluation of representations without pretending
one is universally optimal.

Zero handling is explicit. A positive power transformation can handle
some boundary zeros, while logratio methods require a declared
replacement mechanism if zeros remain. ChiPower masses and translations
are learned from training, then reused unchanged. Test observations must
have the original named schema in the expected order. A failed
prediction due to an unsupported composition is an applicability
problem, not a reason to change the model after seeing the test data.
For classification the native response coding is 0/1 with both classes
in training; probability calibration and class balance need separate
inspection.

\
`r`` ``<-`` `[`coda_ml`](https://wep69.github.io/agriCoDA/reference/coda_ml.md)`(``x``,``y``,method``=``"ridge"``,transform``=``"ilr"``,params``=`[`list`](https://rdrr.io/r/base/list.html)`(``lambda``=``.1``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(`[`predict`](https://rdrr.io/r/stats/predict.html)`(``r``,``x``)``)``)`\
`yb`` ``<-`` `[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``y``>`[`median`](https://rdrr.io/r/stats/median.html)`(``y``)``)`\
`rb`` ``<-`` `[`coda_ml`](https://wep69.github.io/agriCoDA/reference/coda_ml.md)`(``x``,``yb``,method``=``"ridge"``,family``=``"binomial"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(`[`predict`](https://rdrr.io/r/stats/predict.html)`(``rb``,``x``)``)``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ranger"``,quietly``=``TRUE``)``)`` `[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(`[`predict`](https://rdrr.io/r/stats/predict.html)`(`[`coda_random_forest`](https://wep69.github.io/agriCoDA/reference/coda_random_forest.md)`(``x``,``y``,params``=`[`list`](https://rdrr.io/r/base/list.html)`(``num.trees``=``50``)``)``,``x``)``)``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"xgboost"``,quietly``=``TRUE``)``)`` `[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(`[`predict`](https://rdrr.io/r/stats/predict.html)`(`[`coda_xgboost`](https://wep69.github.io/agriCoDA/reference/coda_xgboost.md)`(``x``,``y``,params``=`[`list`](https://rdrr.io/r/base/list.html)`(``nrounds``=``10``)``)``,``x``)``)``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"e1071"``,quietly``=``TRUE``)``)`` `[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(`[`predict`](https://rdrr.io/r/stats/predict.html)`(`[`coda_svm`](https://wep69.github.io/agriCoDA/reference/coda_svm.md)`(``x``,``y``)``,``x``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_ml_unsupervised`](https://wep69.github.io/agriCoDA/reference/coda_ml_unsupervised.md)`(``x``,k``=``2``)``)`

These direct fits teach syntax. They do not evaluate prediction on new
observations. The unsupervised workflow is descriptive PCA and
clustering after explicit preparation; it is not a classifier with
measured accuracy.

## 6. Nested grouped cross-validation: the core evaluation

Outer folds estimate performance; inner folds choose among candidate
configurations using only outer-training rows. At each inner split, the
whole preprocessing and estimation pipeline is trained on that split’s
training subset. After the inner selection, the chosen recipe is
refitted on all outer-training data and predicted on the untouched outer
test. Pool the resulting out-of-fold predictions to estimate RMSE, MAE
and predictive R-squared for regression, or log loss, Brier score,
accuracy and AUC for binary outcomes. Predictive R-squared may be
negative. Accuracy depends on a threshold and prevalence; AUC is
ranking, not probability calibration. The internal objective uses MSE or
log loss. Rows receive equal weight; unequal farm sizes therefore
contribute unequal total weight. If a farm-level target is desired,
define an external evaluation metric accordingly.

![Figure 2. Explicit illustrative outer fold allocation for 12
independent groups. This is a schematic assignment, not a fitted R
result.](figures/06b-folds.png)

Figure 2. Explicit illustrative outer fold allocation for 12 independent
groups. This is a schematic assignment, not a fitted R result.

Group folds keep all rows of a group together. The grouping algorithm
balances row counts and is not class-stratified; a binary training fold
without both classes fails. That failure must be reported. The candidate
grid below is fixed before evaluation. It uses synthetic group
assignments for illustrating the logic; they are not real farms. The
sparse reference fixture contains 48 rows, so 12 groups of four are
compatible with the package tests.

\
`group`` ``<-`` `[`rep`](https://rdrr.io/r/base/rep.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``x``)``/``4``)``,each``=``4``)`\
`folds`` ``<-`` `[`coda_grouped_cv`](https://wep69.github.io/agriCoDA/reference/coda_grouped_cv.md)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``x``)``,``group``,k``=``3``,seed``=``17``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`vapply`](https://rdrr.io/r/base/lapply.html)`(``folds``,``function``(``a``)`[`length`](https://rdrr.io/r/base/length.html)`(`[`intersect`](https://rdrr.io/r/base/sets.html)`(``group``[``a``$``train``]``,``group``[``a``$``test``]``)``)``==``0L``,`[`logical`](https://rdrr.io/r/base/logical.html)`(``1``)``)``)``)`\
`configs`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``ridge``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"ridge"``,params``=`[`list`](https://rdrr.io/r/base/list.html)`(``lambda``=``.1``)``)``,elastic``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"logcontrast"``,params``=`[`list`](https://rdrr.io/r/base/list.html)`(``lambda``=``.08``,alpha``=``.5``)``)``,balance``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"balance"``,params``=`[`list`](https://rdrr.io/r/base/list.html)`(``max_size``=``3``,complexity``=``.02``)``)``)`\
`cv`` ``<-`` `[`coda_nested_cv`](https://wep69.github.io/agriCoDA/reference/coda_nested_cv.md)`(``x``,``y``,``configs``,group``=``group``,outer_folds``=``folds``,inner_k``=``2``,refit``=``TRUE``,seed``=``19``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``cv``$``metrics``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``cv``$``chosen``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(``cv``$``predictions``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``cv``$``history``[[``1``]``]``$``selected_parts``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(`[`predict`](https://rdrr.io/r/stats/predict.html)`(``cv``$``final_model``,``x``)``)``)`

The final refit is tuned separately on all available data. Its training
fit is not a new independent performance estimate. Selecting the best
algorithm family after examining several outer-CV summaries adds another
layer of selection; a fresh test set or fully prespecified comparison is
needed for a confirmatory performance claim. The high-dimensional
benchmark can share outer folds across strategy grids and records
failures, but does not remove this selection issue. Earlier independent
KNN simulation reported RMSE 0.1362 for row folds and 1.0832 for group
folds in a synthetic clustered problem. The numerical contrast is
specific to the simulated setting, not a universal adjustment factor.

**Exercises.** (1) Design a prediction study for new farms rather than
new soil cores from sampled farms. Specify the grouping and metric. (2)
Introduce a component present only in one held-out farm; demonstrate
that it cannot appear in the training selection. (3) Explain why tuning
lambda before outer CV leaks information. (4) Compare two learned
balances across folds and report which parts remain stable, without
interpreting that frequency as a probability of causality. (5) For
binary outcomes, show that a high AUC does not ensure calibrated
probabilities. (6) Design an external assessment for a model chosen from
a benchmark leaderboard. Use the same scientific target and independent
sites.

## Function reference and independent practice recipes

The reference cards reproduce the actual 1.0.0 interfaces, documented
returns, and restrictions. Each example is independent; reference
signatures are not calls, and all 441 contrasting help examples were
executed during validation. Cross-module recipes are identified
explicitly.

### `coda_balance_learning()` \| Greedy learning of an interpretable balance

**Interface (reference, not a call):**

\
[`coda_balance_learning`](https://wep69.github.io/agriCoDA/reference/coda_balance_learning.md)`(``x``,`\
`  ``y``,`\
`  max_size``=`[`min`](https://rdrr.io/r/base/Extremes.html)`(``4L``,`[`ncol`](https://rdrr.io/r/base/nrow.html)`(``.coda_matrix``(``x``)``)``)``,`\
`  complexity``=``0``,`\
`  allowed_numerator``=``NULL``,`\
`  allowed_denominator``=``NULL``,`\
`  max_candidates``=``50000L``)`\
[`predict`](https://rdrr.io/r/stats/predict.html)`(``object``, ``newdata``, ``...``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data. |
| `y` | Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous. |
| `max_size` | Maximum number of parts in a learned balance. |
| `complexity` | Nonnegative penalty per included part in the balance objective, in squared outcome units. |
| `allowed_numerator` | Optional set of parts permitted in the numerator. |
| `allowed_denominator` | Optional set of parts permitted in the denominator. |
| `max_candidates` | Maximum candidate budget; exceeding it raises an error. |
| `object` | Fitted agriCoDA model or omics object appropriate to the function. |
| `newdata` | New raw observations with the original part names and order. |
| `...` | Arguments passed to coda_ml for wrappers; predict methods use no additional arguments. |

**What comes back.** A balance-learning object with selected groups,
coefficients and greedy path.

**Interpretation and restrictions.** Gaussian response only. Starts with
ordered pairs and greedily adds one part per step. Objective uses
training MSE plus complexity penalty. Use nested CV to tune size or
complexity. Not a global search or selbal/codacore implementation.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``606``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``,``30``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``/``3`\
[`coda_balance_learning`](https://wep69.github.io/agriCoDA/reference/coda_balance_learning.md)`(``x``, ``y``, max_size``=``3``)`

### `coda_elasticnet()` \| Constrained Gaussian elastic net

**Interface (reference, not a call):**

\
[`coda_elasticnet`](https://wep69.github.io/agriCoDA/reference/coda_elasticnet.md)`(``x``,`\
`  ``y``,`\
`  lambda``=``0.1``,`\
`  alpha``=``0.5``,`\
`  tol``=``1e-7``,`\
`  maxit``=``10000L``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data. |
| `y` | Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous. |
| `lambda` | Strictly positive regularization parameter, on the mean-loss scale. |
| `alpha` | Elastic-net mixing parameter between zero (ridge) and one (LASSO). |
| `tol` | Positive proximal-gradient convergence tolerance. |
| `maxit` | Maximum optimization iterations. |

**What comes back.** A fitted penalized logcontrast object.

**Interpretation and restrictions.** Wrapper for Gaussian constrained
regression with configurable mixing parameter.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``606``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``,``30``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``/``3`\
[`coda_elasticnet`](https://wep69.github.io/agriCoDA/reference/coda_elasticnet.md)`(``x``,``y``)`

### `coda_grouped_cv()` \| Construct independent-group cross-validation folds

**Interface (reference, not a call):**

\
[`coda_grouped_cv`](https://wep69.github.io/agriCoDA/reference/coda_grouped_cv.md)`(``n``,`\
`  group``=``NULL``,`\
`  k``=``5L``,`\
`  seed``=``123L``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `n` | Number of observations. |
| `group` | Row-aligned independent group identifiers; NULL means individual rows for resampling. For differential analysis, two group labels. |
| `k` | Number of folds or clusters, depending on function. |
| `seed` | Integer seed, or NULL to use current RNG state. |

**What comes back.** List of train/test index pairs.

**Interpretation and restrictions.** Random tie order followed by
size-balanced greedy assignment of whole groups. No outcome
stratification; binary training folds need both classes.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``606``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``,``30``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``/``3`\
[`coda_grouped_cv`](https://wep69.github.io/agriCoDA/reference/coda_grouped_cv.md)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``x``)``,`[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``10``,each``=``3``)``,k``=``3``)`

### `coda_lasso()` \| Constrained Gaussian LASSO

**Interface (reference, not a call):**

\
[`coda_lasso`](https://wep69.github.io/agriCoDA/reference/coda_lasso.md)`(``x``,`\
`  ``y``,`\
`  lambda``=``0.1``,`\
`  tol``=``1e-7``,`\
`  maxit``=``10000L``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data. |
| `y` | Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous. |
| `lambda` | Strictly positive regularization parameter, on the mean-loss scale. |
| `tol` | Positive proximal-gradient convergence tolerance. |
| `maxit` | Maximum optimization iterations. |

**What comes back.** A fitted penalized logcontrast object.

**Interpretation and restrictions.** Wrapper with alpha=1. Penalizes
original part coefficients, not ILR coordinates.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``606``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``,``30``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``/``3`\
[`coda_lasso`](https://wep69.github.io/agriCoDA/reference/coda_lasso.md)`(``x``,``y``)`

### `coda_logcontrast_penalized()` \| Constrained Gaussian elastic-net logcontrast

**Interface (reference, not a call):**

\
[`coda_logcontrast_penalized`](https://wep69.github.io/agriCoDA/reference/coda_logcontrast_penalized.md)`(``x``,`\
`  ``y``,`\
`  lambda``=``0.1``,`\
`  alpha``=``1``,`\
`  tol``=``1e-7``,`\
`  maxit``=``10000L``)`\
[`predict`](https://rdrr.io/r/stats/predict.html)`(``object``, ``newdata``, ``...``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data. |
| `y` | Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous. |
| `lambda` | Strictly positive regularization parameter, on the mean-loss scale. |
| `alpha` | Elastic-net mixing parameter between zero (ridge) and one (LASSO). |
| `tol` | Positive proximal-gradient convergence tolerance. |
| `maxit` | Maximum optimization iterations. |
| `object` | Fitted agriCoDA model or omics object appropriate to the function. |
| `newdata` | New raw observations with the original part names and order. |
| `...` | Arguments passed to coda_ml for wrappers; predict methods use no additional arguments. |

**What comes back.** A fitted penalized object with coefficients,
intercept, objective and convergence residual.

**Interpretation and restrictions.** Minimizes mean squared residual
loss divided by two plus elastic-net penalty on original part
coefficients subject to sum zero. Accelerated proximal gradient with
bisection. No scaling by coordinate. Fails if convergence criterion is
not met.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``606``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``,``30``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``/``3`\
[`coda_logcontrast_penalized`](https://wep69.github.io/agriCoDA/reference/coda_logcontrast_penalized.md)`(``x``,``y``,lambda``=``.1``,alpha``=``.5``)`

### `coda_ml()` \| Fit a frozen compositional learning workflow

**Interface (reference, not a call):**

\
[`coda_ml`](https://wep69.github.io/agriCoDA/reference/coda_ml.md)`(``x``,`\
`  ``y``,`\
`  method``=`[`c`](https://rdrr.io/r/base/c.html)`(``"ridge"``,``"logcontrast"``,``"balance"``,``"random_forest"``,``"xgboost"``,``"svm"``)``,`\
`  family``=`[`c`](https://rdrr.io/r/base/c.html)`(``"gaussian"``,``"binomial"``)``,`\
`  transform``=`[`c`](https://rdrr.io/r/base/c.html)`(``"ilr"``,``"clr"``,``"alr"``,``"alpha"``,``"chipower"``)``,`\
`  power``=``0.5``,`\
`  denominator``=``NULL``,`\
`  filter``=`[`list`](https://rdrr.io/r/base/list.html)`(``)``,`\
`  delta``=``NULL``,`\
`  mechanism``=``NULL``,`\
`  params``=`[`list`](https://rdrr.io/r/base/list.html)`(``)``,`\
`  seed``=``123L``)`\
[`predict`](https://rdrr.io/r/stats/predict.html)`(``object``, ``newdata``, ``...``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data. |
| `y` | Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous. |
| `method` | Method from the stated choices; unsupervised clustering accepts ward, kmeans, pam, complete or average. |
| `family` | Gaussian continuous outcome or binomial binary outcome. |
| `transform` | Frozen feature representation: ILR, CLR, ALR, alpha or ChiPower. Direct balance/logcontrast require the default ILR label and operate on parts. |
| `power` | Power for alpha or ChiPower transformation. |
| `denominator` | Named ALR reference part, retained during training screening. |
| `filter` | Named list of min_prevalence, min_mean and/or max_parts; learned in each training fold. |
| `delta` | Optional fixed positive replacement fraction on unit closure. Required with explicit mechanism if using logratios on zeros. |
| `mechanism` | Explicit zero mechanism: rounded or sampling. Structural zeros are not supported by replacement. |
| `params` | Named backend hyperparameters; see Details and methods registry. |
| `seed` | Integer seed, or NULL to use current RNG state. |
| `object` | Fitted agriCoDA model or omics object appropriate to the function. |
| `newdata` | New raw observations with the original part names and order. |
| `...` | Arguments passed to coda_ml for wrappers; predict methods use no additional arguments. |

**What comes back.** An agri_coda_ml model with training recipe and
fitted engine.

**Interpretation and restrictions.** Ridge supports Gaussian and binary
outcomes; direct logcontrast and balance are Gaussian only. Ranger,
xgboost, e1071 optional. Parameters: ridge lambda; logcontrast lambda,
alpha, tol, maxit; balance max_size, complexity, allowed_numerator,
allowed_denominator, max_candidates; forest num.trees, mtry,
min.node.size, max.depth; boosting nrounds, max_depth, eta,
min_child_weight, subsample, colsample_bytree, lambda, alpha; SVM cost,
gamma, epsilon, kernel. No external preprocessing or built-in tuning.
Predict on original raw parts.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``606``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``,``30``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``/``3`\
`m`` ``<-`` `[`coda_ml`](https://wep69.github.io/agriCoDA/reference/coda_ml.md)`(``x``,``y``)``; `[`predict`](https://rdrr.io/r/stats/predict.html)`(``m``,``x``[``1``:``2``,,drop``=``FALSE``]``)`

### `coda_ml_unsupervised()` \| Exploratory compositional PCA and clustering

**Interface (reference, not a call):**

\
[`coda_ml_unsupervised`](https://wep69.github.io/agriCoDA/reference/coda_ml_unsupervised.md)`(``x``,`\
`  k``=``3L``,`\
`  ncomp``=``NULL``,`\
`  filter``=`[`list`](https://rdrr.io/r/base/list.html)`(``)``,`\
`  delta``=``NULL``,`\
`  mechanism``=``NULL``,`\
`  method``=``"ward"``,`\
`  seed``=``123L``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data. |
| `k` | Number of folds or clusters, depending on function. |
| `ncomp` | Number of PCA components; NULL retains positive numerical rank. |
| `filter` | Named list of min_prevalence, min_mean and/or max_parts; learned in each training fold. |
| `delta` | Optional fixed positive replacement fraction on unit closure. Required with explicit mechanism if using logratios on zeros. |
| `mechanism` | Explicit zero mechanism: rounded or sampling. Structural zeros are not supported by replacement. |
| `method` | Method from the stated choices; unsupervised clustering accepts ward, kmeans, pam, complete or average. |
| `seed` | Integer seed, or NULL to use current RNG state. |

**What comes back.** A list containing PCA, cluster and recipe.

**Interpretation and restrictions.** Exploratory whole-data fit using
positive prepared parts. Does not evaluate predictive performance or
cluster stability automatically.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``606``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``,``30``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``/``3`\
[`coda_ml_unsupervised`](https://wep69.github.io/agriCoDA/reference/coda_ml_unsupervised.md)`(``x``,k``=``2``)`

### `coda_nested_cv()` \| Nested group-aware evaluation and final refit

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

### `coda_random_forest()` \| Optional compositional random forest

**Interface (reference, not a call):**

\
[`coda_random_forest`](https://wep69.github.io/agriCoDA/reference/coda_random_forest.md)`(``x``,`\
`  ``y``,`\
`  ``...``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data. |
| `y` | Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous. |
| `...` | Arguments passed to coda_ml for wrappers; predict methods use no additional arguments. |

**What comes back.** An agri_coda_ml model.

**Interpretation and restrictions.** Wrapper using ranger, with
single-thread training and probability forests for binary outcomes.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``606``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``,``30``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``/``3`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"ranger"``,quietly``=``TRUE``)``)`` `[`coda_random_forest`](https://wep69.github.io/agriCoDA/reference/coda_random_forest.md)`(``x``,``y``,params``=`[`list`](https://rdrr.io/r/base/list.html)`(``num.trees``=``20``)``)`

### `coda_select_balances()` \| Rank prespecified balances using selection CV

**Interface (reference, not a call):**

\
[`coda_select_balances`](https://wep69.github.io/agriCoDA/reference/coda_select_balances.md)`(``x``,`\
`  ``y``,`\
`  ``candidates``,`\
`  folds``=``NULL``,`\
`  k``=``5L``,`\
`  group``=``NULL``,`\
`  complexity``=``0``,`\
`  penalties``=``NULL``,`\
`  seed``=``123L``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data. |
| `y` | Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous. |
| `candidates` | Named list of prespecified balances (numerator and denominator character vectors), or named model configurations for nested CV, as appropriate. |
| `folds` | Optional exhaustive, disjoint test-fold partition, each with train and test indices. |
| `k` | Number of folds or clusters, depending on function. |
| `group` | Row-aligned independent group identifiers; NULL means individual rows for resampling. For differential analysis, two group labels. |
| `complexity` | Nonnegative penalty per included part in the balance objective, in squared outcome units. |
| `penalties` | Nonnegative additive costs aligned to prespecified candidates, in squared outcome units. |
| `seed` | Integer seed, or NULL to use current RNG state. |

**What comes back.** A balance-learning object with ranking, chosen
balance, fitted line and folds.

**Interpretation and restrictions.** Gaussian response only. Objective
is pooled CV MSE plus complexity times size plus prespecified penalty.
Candidate CV is for selection, not independent performance. Candidates
must be prespecified before seeing outcomes.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``606``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``,``30``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``/``3`\
[`coda_select_balances`](https://wep69.github.io/agriCoDA/reference/coda_select_balances.md)`(``x``, ``y``, `[`list`](https://rdrr.io/r/base/list.html)`(``ab ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``numerator``=``"A"``, denominator``=``"B"``)``)``, k``=``3``)`

### `coda_select_parts()` \| Training-only part screening

**Interface (reference, not a call):**

\
[`coda_select_parts`](https://wep69.github.io/agriCoDA/reference/coda_select_parts.md)`(``x``,`\
`  min_prevalence``=``0``,`\
`  min_mean``=``0``,`\
`  max_parts``=``NULL``,`\
`  delta``=``NULL``,`\
`  mechanism``=``NULL``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data. |
| `min_prevalence` | Minimum fraction of rows in which a part is positive (0 to 1). All-zero parts are excluded. |
| `min_mean` | Minimum arithmetic mean relative abundance in the original closed composition (0 to 1). |
| `max_parts` | Optional maximum retained parts, ranked by CLR variance within the prevalence-filtered training data. |
| `delta` | Optional fixed positive replacement fraction on unit closure. Required with explicit mechanism if using logratios on zeros. |
| `mechanism` | Explicit zero mechanism: rounded or sampling. Structural zeros are not supported by replacement. |

**What comes back.** A list with retained names, selection table and
criteria.

**Interpretation and restrictions.** Prevalence and mean relative
abundance are measured before subcomposition. Optional ranking uses CLR
variance after explicit zero treatment. No supervised inference.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``606``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``,``30``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``/``3`\
[`coda_select_parts`](https://wep69.github.io/agriCoDA/reference/coda_select_parts.md)`(``x``, max_parts ``=`` ``2``)`

### `coda_stability_selection()` \| Descriptive stability of selected logcontrast parts

**Interface (reference, not a call):**

\
[`coda_stability_selection`](https://wep69.github.io/agriCoDA/reference/coda_stability_selection.md)`(``x``,`\
`  ``y``,`\
`  lambda``=``0.1``,`\
`  alpha``=``1``,`\
`  B``=``100L``,`\
`  fraction``=``0.5``,`\
`  group``=``NULL``,`\
`  threshold``=``0.8``,`\
`  coefficient_tol``=``1e-6``,`\
`  seed``=``123L``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data. |
| `y` | Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous. |
| `lambda` | Strictly positive regularization parameter, on the mean-loss scale. |
| `alpha` | Elastic-net mixing parameter between zero (ridge) and one (LASSO). |
| `B` | Number of repeated resamples or permutations (at least two). |
| `fraction` | Fraction of independent units drawn without replacement, strictly between zero and one. |
| `group` | Row-aligned independent group identifiers; NULL means individual rows for resampling. For differential analysis, two group labels. |
| `threshold` | Selection frequency cutoff, network absolute rho minimum or logratio variance maximum, as appropriate. |
| `coefficient_tol` | Positive absolute coefficient tolerance used to count selections. |
| `seed` | Integer seed, or NULL to use current RNG state. |

**What comes back.** A table of frequencies, coefficient draws, success
count and errors.

**Interpretation and restrictions.** Subsamples independent groups
without replacement. Frequencies are descriptive, conditional on chosen
lambda and alpha; no formal error-control claim.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``606``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``,``30``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``/``3`\
[`coda_stability_selection`](https://wep69.github.io/agriCoDA/reference/coda_stability_selection.md)`(``x``,``y``,B``=``3``)`

### `coda_svm()` \| Optional compositional support vector machine

**Interface (reference, not a call):**

\
[`coda_svm`](https://wep69.github.io/agriCoDA/reference/coda_svm.md)`(``x``,`\
`  ``y``,`\
`  ``...``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data. |
| `y` | Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous. |
| `...` | Arguments passed to coda_ml for wrappers; predict methods use no additional arguments. |

**What comes back.** An agri_coda_ml model.

**Interpretation and restrictions.** Wrapper using e1071; scale=FALSE.
Binary probabilities are backend estimates, not externally calibrated.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``606``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``,``30``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``/``3`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"e1071"``,quietly``=``TRUE``)``)`` `[`coda_svm`](https://wep69.github.io/agriCoDA/reference/coda_svm.md)`(``x``,``y``)`

### `coda_xgboost()` \| Optional compositional gradient boosting

**Interface (reference, not a call):**

\
[`coda_xgboost`](https://wep69.github.io/agriCoDA/reference/coda_xgboost.md)`(``x``,`\
`  ``y``,`\
`  ``...``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data. |
| `y` | Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous. |
| `...` | Arguments passed to coda_ml for wrappers; predict methods use no additional arguments. |

**What comes back.** An agri_coda_ml model.

**Interpretation and restrictions.** Wrapper using xgboost with explicit
objective, single-thread training, fixed nrounds and no validation-set
early stopping.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``606``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``,``30``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``/``3`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"xgboost"``,quietly``=``TRUE``)``)`` `[`coda_xgboost`](https://wep69.github.io/agriCoDA/reference/coda_xgboost.md)`(``x``,``y``,params``=`[`list`](https://rdrr.io/r/base/list.html)`(``nrounds``=``5``)``)`

### `coda_transform()` \| Create a reusable transformation specification

**Cross-module recipe.** Primary treatment:
[preprocessing-transformations](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md).

**Interface (reference, not a call):**

\
[`coda_transform`](https://wep69.github.io/agriCoDA/reference/coda_transform.md)`(``x``, method ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"ilr"``, ``"clr"``, ``"alr"``, ``"plr"``, ``"alpha"``, ``"chipower"``,`\
`    ``"weighted_ilr"``, ``"weighted_clr"``)``,`\
`  basis ``=`` ``NULL``, denominator ``=`` ``NULL``, power ``=`` ``NULL``, weights ``=`` ``NULL``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric input or compositional object; zeros only for positive power alternatives. |
| `method` | Transformation name. |
| `basis` | Optional ILR or alpha basis. |
| `denominator` | Required ALR reference part; NULL otherwise. |
| `power` | Alpha or ChiPower parameter; NULL for other methods. |
| `weights` | Positive named weights for weighted methods; NULL otherwise. |

**What comes back.** S3 agri_coda_transform list containing coordinates,
part order, basis or reference and closure constant.

**Interpretation and restrictions.** Retain the specification and apply
it unchanged to new data. Power, masses, translation, weights and bases
are frozen where applicable.

**Standalone help example (executed during validation).**

\
`tr`` ``<-`` `[`coda_transform`](https://wep69.github.io/agriCoDA/reference/coda_transform.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``2``, B ``=`` ``3``, C ``=`` ``5``)``)`\
[`coda_inverse`](https://wep69.github.io/agriCoDA/reference/coda_inverse.md)`(``tr``)`

### `coda_transform_apply()` \| Apply a transformation to new data

**Cross-module recipe.** Primary treatment:
[preprocessing-transformations](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md).

**Interface (reference, not a call):**

\
[`coda_transform_apply`](https://wep69.github.io/agriCoDA/reference/coda_transform_apply.md)`(``object``, ``newdata``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `object` | Fitted agri_coda_transform object. |
| `newdata` | Numeric input with identical part names and order; zeros allowed only for supported positive powers. |

**What comes back.** Numeric coordinate matrix.

**Interpretation and restrictions.** Reuses all fitted parameters,
including ChiPower masses and translation, and weighted bases; does not
refit anything.

**Standalone help example (executed during validation).**

\
`tr`` ``<-`` `[`coda_transform`](https://wep69.github.io/agriCoDA/reference/coda_transform.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``2``, B ``=`` ``3``, C ``=`` ``5``)``)`\
[`coda_transform_apply`](https://wep69.github.io/agriCoDA/reference/coda_transform_apply.md)`(``tr``, `[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``4``, B ``=`` ``3``, C ``=`` ``3``)``)`

### `coda_balance()` \| Compute a logratio balance

**Cross-module recipe.** Primary treatment:
[preprocessing-transformations](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md).

**Interface (reference, not a call):**

\
[`coda_balance`](https://wep69.github.io/agriCoDA/reference/coda_balance.md)`(``x``, ``numerator``, ``denominator``)`

**Arguments.**

| Argument      | Meaning in this interface                                |
|---------------|----------------------------------------------------------|
| `x`           | Strictly positive numeric input.                         |
| `numerator`   | Nonempty character vector of numerator parts.            |
| `denominator` | Nonempty character vector of disjoint denominator parts. |

**What comes back.** Numeric vector of balances, one per observation.

**Interpretation and restrictions.** Uses sqrt(r\*s/(r+s)) times the
difference of mean log parts of the two groups. A single balance does
not itself define a full basis.

**Standalone help example (executed during validation).**

\
[`coda_balance`](https://wep69.github.io/agriCoDA/reference/coda_balance.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``2``, B ``=`` ``3``, C ``=`` ``5``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``)``, ``"C"``)`

### `coda_pls()` \| Partial least squares with compositional predictors

**Cross-module recipe.** Primary treatment:
[multivariate-analysis](https://wep69.github.io/agriCoDA/articles/multivariate-analysis.md).

**Interface (reference, not a call):**

\
[`coda_pls`](https://wep69.github.io/agriCoDA/reference/coda_pls.md)`(``x``, ``y``, ncomp ``=`` ``2L``, basis ``=`` ``NULL``)`\
[`predict`](https://rdrr.io/r/stats/predict.html)`(``object``, ``newdata``, ``...``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `newdata` | New positive compositions with matching part names and order. |
| `...` | Additional backend arguments, where supported. |
| `object` | Fitted object. |
| `x` | Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly. |
| `y` | Finite nonconstant scalar response aligned with the composition rows. |
| `ncomp` | Number of retained components; NULL selects the positive numerical rank where supported. |
| `basis` | Named orthonormal ILR basis, or NULL for the default Helmert basis. |

**What comes back.** An agri_coda_pls object with fitted transform,
model, fitted responses and zero-sum part coefficients.

**Interpretation and restrictions.** Requires pls; SIMPLS with no
coordinate scaling. The fitted values are apparent performance only.
Component selection and preprocessing must be performed within training
folds. Predict on new compositions with predict.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``17``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"pls"``, quietly ``=`` ``TRUE``)``)`` `[`coda_pls`](https://wep69.github.io/agriCoDA/reference/coda_pls.md)`(``x``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``x``)``)``, ``1L``)`

### `coda_discriminant()` \| Discriminant analysis of compositions

**Cross-module recipe.** Primary treatment:
[multivariate-analysis](https://wep69.github.io/agriCoDA/articles/multivariate-analysis.md).

**Interface (reference, not a call):**

\
[`coda_discriminant`](https://wep69.github.io/agriCoDA/reference/coda_discriminant.md)`(``x``, ``group``, method ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"lda"``, ``"qda"``)``,`\
`  basis ``=`` ``NULL``, prior ``=`` ``NULL``)`\
[`predict`](https://rdrr.io/r/stats/predict.html)`(``object``, ``newdata``, ``...``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `newdata` | New positive compositions with matching part names and order. |
| `...` | Additional backend arguments, where supported. |
| `object` | Fitted object. |
| `x` | Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly. |
| `group` | Group labels aligned with rows; missing labels are not permitted. |
| `method` | Linear or quadratic discriminant analysis. |
| `basis` | Named orthonormal ILR basis, or NULL for the default Helmert basis. |
| `prior` | Positive class probabilities summing to one, in factor-level order; NULL uses observed frequencies. |

**What comes back.** An agri_coda_discriminant object with transform,
backend and class metadata. predict returns backend classes and
posterior probabilities.

**Interpretation and restrictions.** Requires MASS. Full within-group
covariance rank is mandatory (pooled for LDA; per class for QDA). No
automatic regularization or model selection. Apparent classification is
not validated prediction.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``17``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"MASS"``, quietly ``=`` ``TRUE``)``)`` `[`coda_discriminant`](https://wep69.github.io/agriCoDA/reference/coda_discriminant.md)`(``x``, `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, each ``=`` ``10``)``)`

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

### `coda_highdim_benchmark()` \| Compare learning strategies on shared outer folds

**Cross-module recipe.** Primary treatment:
[omics-interpretability](https://wep69.github.io/agriCoDA/articles/omics-interpretability.md).

**Interface (reference, not a call):**

\
[`coda_highdim_benchmark`](https://wep69.github.io/agriCoDA/reference/coda_highdim_benchmark.md)`(``x``,`\
`  ``y``,`\
`  ``strategies``,`\
`  family``=`[`c`](https://rdrr.io/r/base/c.html)`(``"gaussian"``,``"binomial"``)``,`\
`  group``=``NULL``,`\
`  outer_k``=``5L``,`\
`  inner_k``=``4L``,`\
`  seed``=``123L``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data. |
| `y` | Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous. |
| `strategies` | Named list of candidate grids for comparison on common outer folds. |
| `family` | Gaussian continuous outcome or binomial binary outcome. |
| `group` | Row-aligned independent group identifiers; NULL means individual rows for resampling. For differential analysis, two group labels. |
| `outer_k` | Number of outer folds. |
| `inner_k` | Number of inner folds, also used for final tuning. |
| `seed` | Integer seed, or NULL to use current RNG state. |

**What comes back.** Table of metrics/status and complete nested
evaluations.

**Interpretation and restrictions.** Each strategy supplies its own
candidate grid; common outer folds. Descriptive comparison only,
selecting a winner from these outer scores requires fresh evaluation.
Failures retained.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``606``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``,``30``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``/``3`\
[`coda_highdim_benchmark`](https://wep69.github.io/agriCoDA/reference/coda_highdim_benchmark.md)`(``x``,``y``,`[`list`](https://rdrr.io/r/base/list.html)`(``ridge``=`[`list`](https://rdrr.io/r/base/list.html)`(``r``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"ridge"``)``)``)``,outer_k``=``3``,inner_k``=``2``)`

## References and further reading

The bibliographic core is taken from the 1.0.0 release’s recorded
reference checks; technical documentation links are retained as sources
for verification. The entire historical bibliography has not been newly
audited for this documentation update.

- Lin, W., Shi, P., Feng, R., & Li, H. (2014). Variable selection in
  regression with compositional covariates. *Biometrika*, 101(4),
  785–797. <https://doi.org/10.1093/biomet/asu031>
- Gordon-Rodriguez, E., et al. (2022). Learning sparse log-ratios for
  high-throughput sequencing data. *Bioinformatics*, 38(1), 157–163.
  <https://doi.org/10.1093/bioinformatics/btab645>
- Varma, S., & Simon, R. (2006). Bias in error estimation when using
  cross-validation for model selection. *BMC Bioinformatics*, 7, 91.
  <https://doi.org/10.1186/1471-2105-7-91>
- Egozcue, J. J., et al. (2003). Isometric Logratio Transformations for
  Compositional Data Analysis. *Mathematical Geology*, 35(3), 279–300.
  <https://doi.org/10.1023/A:1023818214614>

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
[Omics, relative differential analysis and
interpretability](https://wep69.github.io/agriCoDA/articles/omics-interpretability.md)
· [Spatial and temporal compositional
workflows](https://wep69.github.io/agriCoDA/articles/spatial-temporal.md)
· [Multiblock analysis, size-shape and mixture
experiments](https://wep69.github.io/agriCoDA/articles/multiblock-mixtures.md)
· [Real-data case studies: botanical morphometry and agricultural
soils](https://wep69.github.io/agriCoDA/articles/real-cases.md) ·
[Scientific validation, diagnostics and reproducible
reporting](https://wep69.github.io/agriCoDA/articles/release-validation.md)
