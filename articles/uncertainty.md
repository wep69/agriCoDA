# Bootstrap, Bayesian inference, uncertainty and sensitivity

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

- Choose a resampling unit and distinguish confidence, credibility and
  prediction.
- Derive the conjugate posterior and understand the joint
  random-intercept model.
- Compare relevant posterior contrasts, equivalence and sensitivity
  scenarios.
- Report Monte Carlo accuracy and limitations of each uncertainty
  source.

## 1. What exactly is uncertain?

A composition estimated from a sample is not a population composition.
Different sources of uncertainty arise from sampling experimental units,
measurement and censoring, parameters estimated from data, and future
observations. A single interval cannot represent all of them unless the
procedure explicitly propagates each source. In an agricultural block
experiment the unit of resampling might be a complete independent block,
whereas repeated records on the same plant cannot generally be sampled
as independent rows. A confidence interval describes repeated-sampling
performance; a Bayesian credible interval is conditional on the model,
prior and observed data. Predictive intervals include future variability
and are usually wider than intervals for a population center.

Use the native bootstrap interfaces to estimate sampling distributions
of explicit statistics. The default statistic is the vector of mean ILR
coordinates, not the componentwise arithmetic mean. This default is
convenient for an Aitchison center but does not define uncertainty on an
absolute mass. A valid custom statistic should have a fixed numeric
output dimension and names across replicates. If a replicate is not
estimable, record its failure and check whether failures compromise the
interpretation rather than using only successful fits without
disclosure.

## 2. Bootstrap choices and experimental units

For independent observations, draw $`n`$ indices with replacement. For
stratified resampling draw within each prespecified stratum, keeping its
sample size. For a cluster bootstrap, resample independent groups as
complete sets of rows; repeated copies of one group receive new
identifiers. A time-series circular block bootstrap samples contiguous
runs of length $`l`$ on a circular index; it is appropriate only under a
defensible stationarity and dependence assumption. Too-short blocks lose
correlation, while too-long blocks reduce the effective number of
independent resampling units. A parametric bootstrap instead generates
data from an estimated probability model and refits or recomputes the
statistic. It is conditional on the model class and is not a cure for
misspecification.

For $`B_v`$ valid replicates $`t_b^*`$, the sample standard deviation is
the bootstrap standard error. The bias estimate is
$`\overline t^*-\widehat t`$. A percentile interval uses empirical
quantiles; a basic interval reflects quantiles around the observed
estimate; a normal interval uses the estimated standard error and bias.
The native interface does not offer BCa, studentized or simultaneous
simplex regions. For a custom nonlinear estimand, percentile intervals
may be asymmetric. Inverse-transforming unrelated marginal ILR endpoints
does not guarantee simultaneous coverage or valid bounds for each
component.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`agriCoDA`](https://wep69.github.io/agriCoDA/)`)`\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``505``)`\
`V`` ``<-`` `[`coda_basis`](https://wep69.github.io/agriCoDA/reference/coda_basis.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)`\
`z`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``72``)``,``36``,``2``,dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``V``)``)``)`\
`x`` ``<-`` `[`coda_ilr_inv`](https://wep69.github.io/agriCoDA/reference/coda_ilr_inv.md)`(``z``,``V``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group``=`[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``12``,each``=``3``)``)``,trt``=`[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``,``"b"``,``"c"``)``,``12``)``)``)`\
`b`` ``<-`` `[`coda_bootstrap`](https://wep69.github.io/agriCoDA/reference/coda_bootstrap.md)`(``x``,B``=``100``,seed``=``11``,keep_indices``=``TRUE``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_bootstrap_ci`](https://wep69.github.io/agriCoDA/reference/coda_bootstrap_ci.md)`(``b``,method``=``"percentile"``)``)`\
`bs`` ``<-`` `[`coda_bootstrap`](https://wep69.github.io/agriCoDA/reference/coda_bootstrap.md)`(``x``,data``=``d``,strata``=``d``$``trt``,B``=``100``,seed``=``11``)`\
`cb`` ``<-`` `[`coda_clustered_bootstrap`](https://wep69.github.io/agriCoDA/reference/coda_clustered_bootstrap.md)`(``x``,``d``$``group``,data``=``d``,B``=``100``,seed``=``12``,keep_indices``=``TRUE``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_bootstrap_ci`](https://wep69.github.io/agriCoDA/reference/coda_bootstrap_ci.md)`(``cb``)``)`\
`mb`` ``<-`` `[`coda_block_bootstrap`](https://wep69.github.io/agriCoDA/reference/coda_block_bootstrap.md)`(``x``,block_length``=``4``,B``=``100``,seed``=``13``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_bootstrap_ci`](https://wep69.github.io/agriCoDA/reference/coda_bootstrap_ci.md)`(``mb``)``)`\
`pb`` ``<-`` `[`coda_parametric_bootstrap`](https://wep69.github.io/agriCoDA/reference/coda_parametric_bootstrap.md)`(`[`coda_logistic_normal`](https://wep69.github.io/agriCoDA/reference/coda_logistic_normal.md)`(``x``)``,``x``,B``=``100``,seed``=``13``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_bootstrap_ci`](https://wep69.github.io/agriCoDA/reference/coda_bootstrap_ci.md)`(``pb``)``)`

The time bootstrap in this demonstration only illustrates syntax on a
regularly indexed sequence; it does not establish that these rows form a
stationary temporal process. The group labels identify teaching units,
not a real experimental layout. For a real block experiment define a
statistic that refits the treatment comparison with sampled block
identifiers. Resampling rows within treatment strata alone does not
retain the pairing of a randomized complete block. For inference-scale
calculations increase B after monitoring Monte Carlo stability, rather
than treating 100 as sufficient by default.

The earlier independent simulation used 300 experiments with 20 groups
of five observations and 399 bootstrap repetitions. Coverage for a mean
ILR coordinate was 61.7% with row resampling and 93.7% with whole-group
resampling at nominal 95%, in that specific dependence scenario. These
figures are frozen independent Python results; they do not certify the R
implementations. The mechanism explains the difference: row bootstrap
counts within-group information as if it were independent. Its precision
estimate can be too optimistic when within-group correlations are
positive.

## 3. Conjugate Bayesian regression

Assume $`Z=XB+E`$ with independent Gaussian residual rows and common
$`q\times q`$ covariance $`\Sigma`$. Let
$`B\mid\Sigma\sim MN(M_0,V_0,\Sigma)`$ and $`\Sigma\sim IW(S_0,\nu_0)`$.
The matrix-normal prior couples coefficient uncertainty with residual
covariance. The default $`M_0=0`$, $`V_0=10I`$, $`S_0=I`$, $`\nu_0=q+2`$
is configurable. These are not universal biological priors. Scale
ordinary predictors appropriately and check the implied prior variation
in ratios. A diffuse prior on a logratio can imply extreme proportions
near the boundary.

The posterior parameters are

``` math
V_n=(V_0^{-1}+X^\top X)^{-1},\qquad M_n=V_n(V_0^{-1}M_0+X^\top Z),
```

``` math
S_n=S_0+(Z-XM_n)^\top(Z-XM_n)+(M_n-M_0)^\top V_0^{-1}(M_n-M_0),\qquad \nu_n=\nu_0+n.
```

The posterior is again MNIW: draw $`\Sigma`$ from $`IW(S_n,\nu_n)`$ then
$`B`$ from the conditional matrix-normal. These direct draws are
independent, so convergence of a Markov chain is not an issue. Numerical
conditioning, prior sensitivity and adequacy of the likelihood remain
issues. Under a rotation of ILR basis, coherent prior transformations
preserve the model; an anisotropic covariance prior held fixed
numerically in a new basis changes the prior.

![Figure 1. Independent univariate Gaussian conjugate illustration with
known variance, not the multivariate MNIW model
fit.](figures/05b-posterior.png)

Figure 1. Independent univariate Gaussian conjugate illustration with
known variance, not the multivariate MNIW model fit.

\
`f`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"extdata"``,``"reference_050.csv"``,package``=``"agriCoDA"``)``)`\
`Y`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``f``[`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``]``)``; ``dd`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``dose``=``f``$``dose``)`\
`fit`` ``<-`` `[`coda_bayes_regression`](https://wep69.github.io/agriCoDA/reference/coda_bayes_regression.md)`(``Y``,``dd``,``~``dose``,draws``=``200``,chains``=``2``,seed``=``123``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``fit``$``posterior``$``M``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_posterior`](https://wep69.github.io/agriCoDA/reference/coda_posterior.md)`(``fit``)``$``summary``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_bayes_diagnostics`](https://wep69.github.io/agriCoDA/reference/coda_bayes_diagnostics.md)`(``fit``)``)`\
`new`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``dose``=`[`c`](https://rdrr.io/r/base/c.html)`(``-``.5``,``.5``)``)`\
`pr`` ``<-`` `[`coda_posterior_predict`](https://wep69.github.io/agriCoDA/reference/coda_posterior_predict.md)`(``fit``,``new``,type``=``"center"``)`\
`pp`` ``<-`` `[`coda_posterior_predict`](https://wep69.github.io/agriCoDA/reference/coda_posterior_predict.md)`(``fit``,``new``,type``=``"predictive"``,seed``=``14``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_uncertainty`](https://wep69.github.io/agriCoDA/reference/coda_uncertainty.md)`(``pr``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_uncertainty`](https://wep69.github.io/agriCoDA/reference/coda_uncertainty.md)`(``pp``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`apply`](https://rdrr.io/r/base/apply.html)`(``pr``,`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``)``,``sum``)``-``1``)``<``1e-10``)``)`

For `type="center"`, each draw gives the inverse ILR fixed linear
predictor. For `type="predictive"`, add a residual vector before
inversion. In a mixed model this also includes a new group intercept
when requested. The array has dimensions draw by row by part; the same
draw across prediction rows shares the same parameters. Never
independently shuffle the posterior samples of two treatments when
estimating their difference. That would discard posterior covariance.
Coordinatewise or partwise quantile summaries are marginal, not a
jointly calibrated set of possible compositions.

## 4. Joint random intercepts and diagnostics

For grouped data the Bayesian mixed model uses
$`z_{ig}=x_{ig}^\top B+u_g+\epsilon_{ig}`$ with $`u_g\sim N_q(0,\Psi)`$
and $`\epsilon_{ig}\sim N_q(0,\Sigma)`$. Both covariance matrices allow
association between ILR coordinates. Given parameters, the conditional
group covariance is $`C_g=(\Psi^{-1}+n_g\Sigma^{-1})^{-1}`$ and its mean
is $`C_g\Sigma^{-1}\sum_{i\in g}(z_i-x_i^\top B)`$. Gibbs updates group
effects, then the joint fixed coefficients and residual covariance, then
the group covariance. The retained draws contain B, Sigma and Psi, not
the original random intercepts. This is a single grouping-level
random-intercept model. It does not implement cross-classified, nested
or slope structures, AR1 residual correlation, non-Gaussian likelihoods
or conditional prediction for already observed groups. It cannot
automatically replace the split-plot coordinate-wise mixed fit.

\
`mix`` ``<-`` `[`coda_bayes_mixed`](https://wep69.github.io/agriCoDA/reference/coda_bayes_mixed.md)`(``x``,``d``,``"group"``,``~``trt``,draws``=``100``,chains``=``2``,warmup``=``100``,seed``=``10``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_posterior`](https://wep69.github.io/agriCoDA/reference/coda_posterior.md)`(``mix``)``$``summary``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"posterior"``,quietly``=``TRUE``)``)`` `[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_bayes_diagnostics`](https://wep69.github.io/agriCoDA/reference/coda_bayes_diagnostics.md)`(``mix``)``)`` ``else`` `[`message`](https://rdrr.io/r/base/message.html)`(``"SKIP: posterior diagnostics unavailable"``)`\
`newd`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``trt``=`[`factor`](https://rdrr.io/r/base/factor.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``,``"b"``)``,levels``=`[`levels`](https://rdrr.io/r/base/levels.html)`(``d``$``trt``)``)``)`\
`mp`` ``<-`` `[`coda_posterior_predict`](https://wep69.github.io/agriCoDA/reference/coda_posterior_predict.md)`(``mix``,``newd``,type``=``"predictive"``,new_group``=`[`c`](https://rdrr.io/r/base/c.html)`(``"new"``,``"new"``)``,seed``=``12``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_uncertainty`](https://wep69.github.io/agriCoDA/reference/coda_uncertainty.md)`(``mp``)``)`\
`ps`` ``<-`` `[`coda_prior_sensitivity`](https://wep69.github.io/agriCoDA/reference/coda_prior_sensitivity.md)`(``x``,priors``=`[`list`](https://rdrr.io/r/base/list.html)`(``default``=`[`list`](https://rdrr.io/r/base/list.html)`(``)``,tighter``=`[`list`](https://rdrr.io/r/base/list.html)`(``V0``=`[`matrix`](https://rdrr.io/r/base/matrix.html)`(``2``,``1``,``1``)``)``)``,draws``=``100``,chains``=``2``,seed``=``11``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``ps``$``summaries``)`

Short chains are a syntax demonstration only. An analysis-scale fit
requires multiple chains, enough effective samples, inspection of
traces, R-hat, bulk and tail ESS, MCSE, prior and posterior predictive
behavior, and sensitivity to priors. R-hat near one is not proof of
model adequacy. The current optional `posterior` adapter supplies
quantitative diagnostics, not a complete graphical convergence and
model-checking suite. New rows sharing a `new_group` label share a
simulated group effect; different labels draw independent effects
conditional on covariance. Clarify whether the predictive estimand
refers to a new plant, new group, or population center.

## 5. Practical relevance and equivalence

For paired posterior composition draws $`x_s,y_s`$, calculate
$`d_s=d_A(x_s,y_s)`$. The fraction with $`d_s\ge\delta`$ estimates
posterior probability of exceeding the scientific threshold if the draws
are posterior draws. The same calculation from bootstrap draws is a
bootstrap frequency, not a posterior probability or a p-value. An
independent-draw MCSE is appropriate only for independent draws, not an
autocorrelated Gibbs chain. The threshold must be justified for the
particular parts and metric; there is no universal agronomic cutoff.

\
`A`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``pr``[``,``1``,``]``,ncol``=``3``,dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``Y``)``)``)`\
`B`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``pr``[``,``2``,``]``,ncol``=``3``,dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``Y``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_probability_relevance`](https://wep69.github.io/agriCoDA/reference/coda_probability_relevance.md)`(``A``,``B``,``.3``,source``=``"posterior"``,iid``=``TRUE``)``$``table``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_equivalence`](https://wep69.github.io/agriCoDA/reference/coda_equivalence.md)`(``.15``,``.5``,se``=``.1``,df``=``30``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_equivalence`](https://wep69.github.io/agriCoDA/reference/coda_equivalence.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``.12``,``-``.05``)``,``.5``,covariance``=`[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``.004``,``.001``,``.001``,``.008``)``,``2``)``,df``=``28``)``)`

Scalar TOST tests both sides of a prespecified interval
$`(-\delta,\delta)`$; equivalence requires rejection of both nulls. For
a vector of ILR effects, the package uses a conservative upper bound
$`U=\|\widehat d\|+\sqrt{r^2\lambda_{\max}(C)}`$, where $`C`$ is the
contrast covariance and $`r^2=q\nu F_{q,\nu-q+1;1-\alpha}/(\nu-q+1)`$.
If $`U<\delta`$, the entire confidence ellipsoid is within the
equivalence ball. Failure to establish equivalence is inconclusive; it
does not prove an important difference. With many dimensions and small
samples the bound may be very wide.

![Figure 2. Independent frozen equivalence simulation, true distance
0.25, margin 0.50. Error bars are Wilson intervals for the simulated
declaration rate.](figures/05-equivalence.png)

Figure 2. Independent frozen equivalence simulation, true distance 0.25,
margin 0.50. Error bars are Wilson intervals for the simulated
declaration rate.

In the earlier 48,000-repetition study, 2,000 replicates per scenario,
the six-part scenario with n=300 and true distance 0.25 declared
equivalence only 10.45% of the time, compared with 88.05% for three
parts. No false equivalence declarations were observed in 24,000 null
repetitions across different scenarios; this does not imply zero risk or
uniform control beyond the assumed Gaussian setting. The simulated power
depends on the covariance, margin, contrast and sample design. Do not
reuse these numbers for arbitrary sample-size calculations.

## 6. Sensitivity and uncertainty propagation

The uncertainty propagation interface accepts a generator of jointly
distributed uncertain inputs and a statistic computed from each
generated input. This makes dependence an explicit responsibility. A
deterministic replacement grid is a sensitivity analysis; it becomes a
probability calculation only when a scientifically defensible
probability distribution on the inputs is specified. For multiverse
analysis, define scenarios with the same estimand and output names,
retain failure messages, and compare changes relative to a designated
reference. Do not select a scenario simply because its p-value is
smaller. Report whether the conclusion is stable across scientifically
defensible alternatives.

\
`u`` ``<-`` `[`coda_uncertainty_propagate`](https://wep69.github.io/agriCoDA/reference/coda_uncertainty_propagate.md)`(``function``(``)`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``3``)``,``function``(``z``)`[`c`](https://rdrr.io/r/base/c.html)`(``sum``=`[`sum`](https://rdrr.io/r/base/sum.html)`(``z``)``)``,B``=``100``,seed``=``4``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``u``$``draws``[``1``:``5``,,drop``=``FALSE``]``)`\
`raw`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A``=``2``,B``=``0``,C``=``3``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``A``=``4``,B``=``1``,C``=``3``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``A``=``1``,B``=``4``,C``=``8``)``)`\
`scenarios`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``small``=``.001``,medium``=``.01``,large``=``.05``)`\
`anal`` ``<-`` ``function``(``x``,``data``,``spec``)`` ``{`\
`  ``a`` ``<-`` `[`coda_zero_replace`](https://wep69.github.io/agriCoDA/reference/coda_zero_replace.md)`(``x``,``spec``,``"rounded"``)`\
`  `[`c`](https://rdrr.io/r/base/c.html)`(``log_AC``=`[`mean`](https://rdrr.io/r/base/mean.html)`(`[`log`](https://rdrr.io/r/base/Log.html)`(``a``$``composition``[``,``"A"``]``/``a``$``composition``[``,``"C"``]``)``)``, log_AB``=`[`mean`](https://rdrr.io/r/base/mean.html)`(`[`log`](https://rdrr.io/r/base/Log.html)`(``a``$``composition``[``,``"A"``]``/``a``$``composition``[``,``"B"``]``)``)``)`\
`}`\
`ss`` ``<-`` `[`coda_multiverse`](https://wep69.github.io/agriCoDA/reference/coda_multiverse.md)`(``raw``,``scenarios``,``anal``,seed``=``1``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``ss``$``estimates``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``ss``$``status``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_assumption_audit`](https://wep69.github.io/agriCoDA/reference/coda_assumption_audit.md)`(``raw``,sensitivity``=``ss``)``)`

**Exercises.** (1) A block contains three treatment plots. Describe the
resampling unit if blocks are independently sampled. Answer: keep the
complete block; treatment stratification alone would break pairing. (2)
Why does a credible interval not imply repeated-sampling coverage at
every fixed parameter? Its probability statement conditions on the prior
and observed data. (3) Contrast predictions for new groups with
fixed-center estimates. (4) Explain why a bootstrap relevance fraction
and posterior probability cannot be pooled. (5) If equivalence is not
established, report the estimated distance, bound, margin and
uncertainty rather than claiming dissimilarity. (6) Vary the prior scale
and replacement delta separately, then jointly; define a common estimand
and register failures. The appropriate conclusion is a statement about
sensitivity, not an automated selection of a favorable result.

## Function reference and independent practice recipes

The reference cards reproduce the actual 1.0.0 interfaces, documented
returns, and restrictions. Each example is independent; reference
signatures are not calls, and all 441 contrasting help examples were
executed during validation. Cross-module recipes are identified
explicitly.

### `coda_assumption_audit()` \| Audit compositional assumptions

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

### `coda_bayes()` \| Conjugate Bayesian compositional center model

**Interface (reference, not a call):**

\
[`coda_bayes`](https://wep69.github.io/agriCoDA/reference/coda_bayes.md)`(``y``, basis ``=`` ``NULL``, total ``=`` ``1``, prior ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``)``, draws ``=`` ``1000L``,`\
`  chains ``=`` ``4L``, seed ``=`` ``NULL``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `y` | Positive compositional responses aligned with metadata; for relevance, paired draws matched to x. |
| `basis` | Optional named orthonormal ILR basis. |
| `total` | Positive closure total for predictions. |
| `prior` | Named list of M0 (p by q), V0 (p by p SPD), S0 (q by q SPD), nu0 (integer at least q+2), and for mixed models T0 and eta0 (same constraints as S0 and nu0). |
| `draws` | Retained draws per chain for Bayesian fits; numeric draw matrix/array or supported result for uncertainty summaries. |
| `chains` | Number of chains or independent direct-draw batches. |
| `seed` | Optional local integer random seed; previous RNG state restored. |

**What comes back.** Bayesian fit with frozen design, prior, transform
and posterior arrays.

**Interpretation and restrictions.** Intercept-only joint Gaussian ILR
model using direct posterior draws. Inverse ILR of mean coordinates is a
compositional center, not the arithmetic expectation.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``505``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``72``)``)``, ``24``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``8``, each ``=`` ``3``)``, dose ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, ``8``)``)`\
[`coda_bayes`](https://wep69.github.io/agriCoDA/reference/coda_bayes.md)`(``x``, draws ``=`` ``20``, chains ``=`` ``1``, seed ``=`` ``1``)`

### `coda_bayes_diagnostics()` \| Bayesian sampling diagnostics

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

### `coda_bayes_mixed()` \| Bayesian multivariate random-intercept model

**Interface (reference, not a call):**

\
[`coda_bayes_mixed`](https://wep69.github.io/agriCoDA/reference/coda_bayes_mixed.md)`(``y``, ``data``, ``group``, rhs ``=`` ``~``1``, basis ``=`` ``NULL``, total ``=`` ``1``,`\
`  prior ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``)``, draws ``=`` ``1000L``, chains ``=`` ``4L``, warmup ``=`` ``1000L``, seed ``=`` ``NULL``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `y` | Positive compositional responses aligned with metadata; for relevance, paired draws matched to x. |
| `data` | Complete aligned metadata data frame, or NULL when not needed. |
| `group` | Name of one grouping column, or NULL for independent model. |
| `rhs` | Explicit one-sided model formula referencing metadata columns. |
| `basis` | Optional named orthonormal ILR basis. |
| `total` | Positive closure total for predictions. |
| `prior` | Named list of M0 (p by q), V0 (p by p SPD), S0 (q by q SPD), nu0 (integer at least q+2), and for mixed models T0 and eta0 (same constraints as S0 and nu0). |
| `draws` | Retained draws per chain for Bayesian fits; numeric draw matrix/array or supported result for uncertainty summaries. |
| `chains` | Number of chains or independent direct-draw batches. |
| `warmup` | Discarded Gibbs iterations per chain. |
| `seed` | Optional local integer random seed; previous RNG state restored. |

**What comes back.** Bayesian fit with posterior fixed coefficients,
residual and group covariance arrays.

**Interpretation and restrictions.** One grouping level, joint Gaussian
ILR random intercepts and residual covariance. Gibbs sampling with
proper conjugate priors and separate inverse-Wishart scale T0 and df
eta0 for group covariance. No crossed or nested effects, slopes, AR1,
non-Gaussian likelihoods, or prediction conditional on existing group
effects. At least three groups, each with two or more rows, are
required. This minimum is not a sample-size recommendation.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``505``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``72``)``)``, ``24``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``8``, each ``=`` ``3``)``, dose ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, ``8``)``)`\
[`coda_bayes_mixed`](https://wep69.github.io/agriCoDA/reference/coda_bayes_mixed.md)`(``x``, ``d``, ``"group"``, ``~`` ``dose``, draws ``=`` ``20``, chains ``=`` ``2``, warmup ``=`` ``20``, seed ``=`` ``1``)`

### `coda_bayes_regression()` \| Conjugate Bayesian joint logistic-normal regression

**Interface (reference, not a call):**

\
[`coda_bayes_regression`](https://wep69.github.io/agriCoDA/reference/coda_bayes_regression.md)`(``y``, data ``=`` ``NULL``, rhs ``=`` ``~``1``, basis ``=`` ``NULL``, total ``=`` ``1``,`\
`  prior ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``)``, draws ``=`` ``1000L``, chains ``=`` ``4L``, seed ``=`` ``NULL``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `y` | Positive compositional responses aligned with metadata; for relevance, paired draws matched to x. |
| `data` | Complete aligned metadata data frame, or NULL when not needed. |
| `rhs` | Explicit one-sided model formula referencing metadata columns. |
| `basis` | Optional named orthonormal ILR basis. |
| `total` | Positive closure total for predictions. |
| `prior` | Named list of M0 (p by q), V0 (p by p SPD), S0 (q by q SPD), nu0 (integer at least q+2), and for mixed models T0 and eta0 (same constraints as S0 and nu0). |
| `draws` | Retained draws per chain for Bayesian fits; numeric draw matrix/array or supported result for uncertainty summaries. |
| `chains` | Number of chains or independent direct-draw batches. |
| `seed` | Optional local integer random seed; previous RNG state restored. |

**What comes back.** Bayesian fit with frozen design, exact posterior
parameters and posterior arrays.

**Interpretation and restrictions.** Gaussian multivariate regression in
fixed ILR coordinates. Matrix-normal inverse-Wishart conjugate prior,
independent direct posterior draws (not MCMC). Defaults M0=0, V0=10 I,
S0=I, nu0=q+2. Priors are on the ILR scale and must be justified; for
custom priors rotation requires consistent transformation. Full rank
design required.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``505``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``72``)``)``, ``24``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``8``, each ``=`` ``3``)``, dose ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, ``8``)``)`\
[`coda_bayes_regression`](https://wep69.github.io/agriCoDA/reference/coda_bayes_regression.md)`(``x``, ``d``, ``~`` ``dose``, draws ``=`` ``20``, chains ``=`` ``1``, seed ``=`` ``1``)`

### `coda_block_bootstrap()` \| Circular moving-block bootstrap

**Interface (reference, not a call):**

\
[`coda_block_bootstrap`](https://wep69.github.io/agriCoDA/reference/coda_block_bootstrap.md)`(``x``, ``block_length``, statistic ``=`` ``.unc_default``, data ``=`` ``NULL``,`\
`  B ``=`` ``999L``, seed ``=`` ``NULL``, min_success ``=`` ``1``, keep_indices ``=`` ``FALSE``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling. |
| `block_length` | Integer block length, less than number of ordered rows. |
| `statistic` | Function(x, data, index) returning a finite fixed-length named numeric vector for bootstrap; for propagation, function(draw). index contains source row and resampled group IDs. |
| `data` | Complete aligned metadata data frame, or NULL when not needed. |
| `B` | Number of bootstrap or Monte Carlo repetitions, at least two. |
| `seed` | Optional local integer random seed; previous RNG state restored. |
| `min_success` | Minimum successful replicate fraction in (0,1\]; default requires all successes. |
| `keep_indices` | Retain source and resampling group identifiers for each successful replicate. |

**What comes back.** Bootstrap object with observed statistic, replicate
matrix, failure status, warnings, seed and optionally indices.

**Interpretation and restrictions.** For a single stationary ordered
series, circular blocks are sampled and concatenated, truncating the
last block. Not the same as resampling agricultural experimental blocks.
Use whole-cluster bootstrap for independent experimental blocks. No
automatic block length selection.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``505``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``72``)``)``, ``24``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``8``, each ``=`` ``3``)``, dose ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, ``8``)``)`\
[`coda_block_bootstrap`](https://wep69.github.io/agriCoDA/reference/coda_block_bootstrap.md)`(``x``, ``3``, B ``=`` ``20``, seed ``=`` ``1``)`

### `coda_bootstrap()` \| Row and stratified compositional bootstrap

**Interface (reference, not a call):**

\
[`coda_bootstrap`](https://wep69.github.io/agriCoDA/reference/coda_bootstrap.md)`(``x``, statistic ``=`` ``.unc_default``, data ``=`` ``NULL``, B ``=`` ``999L``,`\
`  strata ``=`` ``NULL``, seed ``=`` ``NULL``, min_success ``=`` ``1``, keep_indices ``=`` ``FALSE``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling. |
| `statistic` | Function(x, data, index) returning a finite fixed-length named numeric vector for bootstrap; for propagation, function(draw). index contains source row and resampled group IDs. |
| `data` | Complete aligned metadata data frame, or NULL when not needed. |
| `B` | Number of bootstrap or Monte Carlo repetitions, at least two. |
| `strata` | Optional stratum label per original row. Clusters cannot span strata. |
| `seed` | Optional local integer random seed; previous RNG state restored. |
| `min_success` | Minimum successful replicate fraction in (0,1\]; default requires all successes. |
| `keep_indices` | Retain source and resampling group identifiers for each successful replicate. |

**What comes back.** Bootstrap object with observed statistic, replicate
matrix, failure status, warnings, seed and optionally indices.

**Interpretation and restrictions.** Row resampling is appropriate only
for independent units within strata. The default statistic is the mean
ILR vector, not the arithmetic mean of parts.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``505``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``72``)``)``, ``24``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``8``, each ``=`` ``3``)``, dose ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, ``8``)``)`\
[`coda_bootstrap`](https://wep69.github.io/agriCoDA/reference/coda_bootstrap.md)`(``x``, B ``=`` ``20``, seed ``=`` ``1``)`

### `coda_bootstrap_ci()` \| Pointwise bootstrap confidence intervals

**Interface (reference, not a call):**

\
[`coda_bootstrap_ci`](https://wep69.github.io/agriCoDA/reference/coda_bootstrap_ci.md)`(``object``, level ``=`` ``0.95``, method ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"percentile"``, ``"basic"``, ``"normal"``)``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `object` | Compatible fitted model or bootstrap result, as described below. |
| `level` | Marginal confidence or credible level strictly between zero and one. |
| `method` | Interval method. |

**What comes back.** Data frame with point estimates, bias, standard
errors and pointwise interval endpoints.

**Interpretation and restrictions.** Quantile, basic or bias-corrected
normal approximation, based on successful replicates. No BCa,
studentized, simultaneous or compositional confidence region.
Inverse-transforming marginal bounds does not construct a joint
interval.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``505``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``72``)``)``, ``24``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``8``, each ``=`` ``3``)``, dose ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, ``8``)``)`\
[`coda_bootstrap_ci`](https://wep69.github.io/agriCoDA/reference/coda_bootstrap_ci.md)`(`[`coda_bootstrap`](https://wep69.github.io/agriCoDA/reference/coda_bootstrap.md)`(``x``, B ``=`` ``30``, seed ``=`` ``1``)``)`

### `coda_clustered_bootstrap()` \| Whole-cluster compositional bootstrap

**Interface (reference, not a call):**

\
[`coda_clustered_bootstrap`](https://wep69.github.io/agriCoDA/reference/coda_clustered_bootstrap.md)`(``x``, ``cluster``, statistic ``=`` ``.unc_default``, data ``=`` ``NULL``, B ``=`` ``999L``,`\
`  strata ``=`` ``NULL``, seed ``=`` ``NULL``, min_success ``=`` ``1``, keep_indices ``=`` ``FALSE``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling. |
| `cluster` | Cluster identifier per row; independent clusters are sampled with replacement. |
| `statistic` | Function(x, data, index) returning a finite fixed-length named numeric vector for bootstrap; for propagation, function(draw). index contains source row and resampled group IDs. |
| `data` | Complete aligned metadata data frame, or NULL when not needed. |
| `B` | Number of bootstrap or Monte Carlo repetitions, at least two. |
| `strata` | Optional stratum label per original row. Clusters cannot span strata. |
| `seed` | Optional local integer random seed; previous RNG state restored. |
| `min_success` | Minimum successful replicate fraction in (0,1\]; default requires all successes. |
| `keep_indices` | Retain source and resampling group identifiers for each successful replicate. |

**What comes back.** Bootstrap object with observed statistic, replicate
matrix, failure status, warnings, seed and optionally indices.

**Interpretation and restrictions.** Samples independent clusters within
strata, preserving all rows in each sampled cluster. Duplicate copies
have distinct index\$group IDs. A refit callback must use these IDs
rather than merge repeated original cluster labels. Default row-weighted
estimand may be inappropriate for informative cluster size.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``505``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``72``)``)``, ``24``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``8``, each ``=`` ``3``)``, dose ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, ``8``)``)`\
[`coda_clustered_bootstrap`](https://wep69.github.io/agriCoDA/reference/coda_clustered_bootstrap.md)`(``x``, ``d``$``group``, B ``=`` ``20``, seed ``=`` ``1``)`

### `coda_equivalence()` \| Scalar and joint ILR equivalence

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

### `coda_multiverse()` \| Compositional multiverse analysis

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

### `coda_parametric_bootstrap()` \| Parametric compositional bootstrap

**Interface (reference, not a call):**

\
[`coda_parametric_bootstrap`](https://wep69.github.io/agriCoDA/reference/coda_parametric_bootstrap.md)`(``object``, x ``=`` ``NULL``, statistic ``=`` ``.unc_default``, B ``=`` ``999L``,`\
`  seed ``=`` ``NULL``, min_success ``=`` ``1``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `object` | Compatible fitted model or bootstrap result, as described below. |
| `x` | Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling. |
| `statistic` | Function(x, data, index) returning a finite fixed-length named numeric vector for bootstrap; for propagation, function(draw). index contains source row and resampled group IDs. |
| `B` | Number of bootstrap or Monte Carlo repetitions, at least two. |
| `seed` | Optional local integer random seed; previous RNG state restored. |
| `min_success` | Minimum successful replicate fraction in (0,1\]; default requires all successes. |

**What comes back.** Bootstrap object with observed statistic, replicate
matrix, failure status, warnings, seed and optionally indices.

**Interpretation and restrictions.** Supports fitted compositional
distributions or independent Gaussian ILR regression. For distributions,
supply original fitting rows, which cannot be independently verified
from the fit; closure is to one. Regression preserves fixed covariates
and the model total. Refitting within callback is required for estimator
uncertainty.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``505``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``72``)``)``, ``24``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``8``, each ``=`` ``3``)``, dose ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, ``8``)``)`\
[`coda_parametric_bootstrap`](https://wep69.github.io/agriCoDA/reference/coda_parametric_bootstrap.md)`(`[`coda_logistic_normal`](https://wep69.github.io/agriCoDA/reference/coda_logistic_normal.md)`(``x``)``, ``x``, B ``=`` ``20``, seed ``=`` ``1``)`

### `coda_posterior()` \| Summarize Bayesian parameter draws

**Interface (reference, not a call):**

\
[`coda_posterior`](https://wep69.github.io/agriCoDA/reference/coda_posterior.md)`(``object``, level ``=`` ``0.95``, keep_draws ``=`` ``FALSE``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `object` | Compatible fitted model or bootstrap result, as described below. |
| `level` | Marginal confidence or credible level strictly between zero and one. |
| `keep_draws` | Return raw parameter draws in addition to summaries. |

**What comes back.** List with summary, optional draws, chain and
iteration identifiers.

**Interpretation and restrictions.** Marginal equal-tail credible
intervals, chain and iteration IDs. Includes fixed effects and lower
triangles of residual and (if present) group covariance. Random
intercepts are not retained.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``505``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``72``)``)``, ``24``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``8``, each ``=`` ``3``)``, dose ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, ``8``)``)`\
[`coda_posterior`](https://wep69.github.io/agriCoDA/reference/coda_posterior.md)`(`[`coda_bayes`](https://wep69.github.io/agriCoDA/reference/coda_bayes.md)`(``x``, draws ``=`` ``20``, chains ``=`` ``1``, seed ``=`` ``1``)``)`

### `coda_posterior_predict()` \| Joint posterior predictions

**Interface (reference, not a call):**

\
[`coda_posterior_predict`](https://wep69.github.io/agriCoDA/reference/coda_posterior_predict.md)`(``object``, newdata ``=`` ``NULL``, type ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"center"``, ``"predictive"``, ``"ilr_center"``)``,`\
`  new_group ``=`` ``NULL``, seed ``=`` ``NULL``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `object` | Compatible fitted model or bootstrap result, as described below. |
| `newdata` | Prediction metadata; NULL uses training design matrix. |
| `type` | Population compositional center, predictive composition, or ILR center. |
| `new_group` | Labels for new groups, required for mixed predictive draws; matching labels share a simulated random intercept. |
| `seed` | Optional local integer random seed; previous RNG state restored. |

**What comes back.** Numeric array with draws on first dimension;
predictions share draw order.

**Interpretation and restrictions.** Returns draw x row x part array (or
ILR coordinates for ilr_center). Center sets random intercept and
residual to zero. Predictive includes residual noise and, for mixed
models, new random intercepts shared by matching new_group labels.
Existing group effects are not retained. Paired treatment contrasts
should use the same posterior draws.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``505``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``72``)``)``, ``24``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``8``, each ``=`` ``3``)``, dose ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, ``8``)``)`\
[`coda_posterior_predict`](https://wep69.github.io/agriCoDA/reference/coda_posterior_predict.md)`(`[`coda_bayes`](https://wep69.github.io/agriCoDA/reference/coda_bayes.md)`(``x``, draws ``=`` ``20``, chains ``=`` ``1``, seed ``=`` ``1``)``, type ``=`` ``"predictive"``, seed ``=`` ``2``)`

### `coda_prior_sensitivity()` \| Compare Bayesian prior specifications

**Interface (reference, not a call):**

\
[`coda_prior_sensitivity`](https://wep69.github.io/agriCoDA/reference/coda_prior_sensitivity.md)`(``y``, data ``=`` ``NULL``, rhs ``=`` ``~``1``, ``priors``, group ``=`` ``NULL``, basis ``=`` ``NULL``,`\
`  total ``=`` ``1``, draws ``=`` ``1000L``, chains ``=`` ``4L``, warmup ``=`` ``1000L``,`\
`  seed ``=`` ``NULL``, level ``=`` ``0.95``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `y` | Positive compositional responses aligned with metadata; for relevance, paired draws matched to x. |
| `data` | Complete aligned metadata data frame, or NULL when not needed. |
| `rhs` | Explicit one-sided model formula referencing metadata columns. |
| `priors` | Named list of at least two prior specifications. |
| `group` | Name of one grouping column, or NULL for independent model. |
| `basis` | Optional named orthonormal ILR basis. |
| `total` | Positive closure total for predictions. |
| `draws` | Retained draws per chain for Bayesian fits; numeric draw matrix/array or supported result for uncertainty summaries. |
| `chains` | Number of chains or independent direct-draw batches. |
| `warmup` | Discarded Gibbs iterations per chain. |
| `seed` | Optional local integer random seed; previous RNG state restored. |
| `level` | Marginal confidence or credible level strictly between zero and one. |

**What comes back.** List containing estimates, draws or scenario
results and audit metadata.

**Interpretation and restrictions.** Fits each named prior, with no
automatic selection, averaging or evidence ranking. For hierarchical
fits inspect diagnostics for every scenario. Errors stop the comparison.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``505``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``72``)``)``, ``24``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``8``, each ``=`` ``3``)``, dose ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, ``8``)``)`\
[`coda_prior_sensitivity`](https://wep69.github.io/agriCoDA/reference/coda_prior_sensitivity.md)`(``x``, priors ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``a ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``)``, b ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``V0 ``=`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``2``, ``1``, ``1``)``)``)``, draws ``=`` ``20``, chains ``=`` ``1``, seed ``=`` ``1``)`

### `coda_probability_relevance()` \| Paired-draw compositional relevance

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

### `coda_sensitivity()` \| Auditable compositional sensitivity analysis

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

### `coda_uncertainty()` \| Summarize uncertainty draws

**Interface (reference, not a call):**

\
[`coda_uncertainty`](https://wep69.github.io/agriCoDA/reference/coda_uncertainty.md)`(``draws``, level ``=`` ``0.95``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `draws` | Retained draws per chain for Bayesian fits; numeric draw matrix/array or supported result for uncertainty summaries. |
| `level` | Marginal confidence or credible level strictly between zero and one. |

**What comes back.** Marginal summary matrix or data frame, according to
input class.

**Interpretation and restrictions.** Summarizes numeric draw matrices or
draw x row x part arrays. Bootstrap objects return bootstrap intervals;
Bayesian fits return credible intervals. Raw quantiles are descriptive
unless provenance establishes inference.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``505``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``72``)``)``, ``24``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``8``, each ``=`` ``3``)``, dose ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, ``8``)``)`\
[`coda_uncertainty`](https://wep69.github.io/agriCoDA/reference/coda_uncertainty.md)`(`[`matrix`](https://rdrr.io/r/base/matrix.html)`(``1``:``20``, ``10``, ``2``)``)`

### `coda_uncertainty_propagate()` \| Monte Carlo propagation of input uncertainty

**Interface (reference, not a call):**

\
[`coda_uncertainty_propagate`](https://wep69.github.io/agriCoDA/reference/coda_uncertainty_propagate.md)`(``generator``, ``statistic``, B ``=`` ``1000L``, seed ``=`` ``NULL``, level ``=`` ``0.95``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `generator` | Function with no arguments generating one joint uncertainty realization. |
| `statistic` | Function(x, data, index) returning a finite fixed-length named numeric vector for bootstrap; for propagation, function(draw). index contains source row and resampled group IDs. |
| `B` | Number of bootstrap or Monte Carlo repetitions, at least two. |
| `seed` | Optional local integer random seed; previous RNG state restored. |
| `level` | Marginal confidence or credible level strictly between zero and one. |

**What comes back.** List containing estimates, draws or scenario
results and audit metadata.

**Interpretation and restrictions.** The generator must encode all
scientifically required dependence and measurement uncertainty. Callback
output is a fixed named numeric vector. Errors are not silently
discarded.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``505``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``72``)``)``, ``24``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``8``, each ``=`` ``3``)``, dose ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, ``8``)``)`\
[`coda_uncertainty_propagate`](https://wep69.github.io/agriCoDA/reference/coda_uncertainty_propagate.md)`(``function``(``)`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``3``)``, ``function``(``z``)`` `[`c`](https://rdrr.io/r/base/c.html)`(``sum ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``z``)``)``, B ``=`` ``20``, seed ``=`` ``1``)`

## References and further reading

The bibliographic core is taken from the 1.0.0 release’s recorded
reference checks; technical documentation links are retained as sources
for verification. The entire historical bibliography has not been newly
audited for this documentation update.

- Aitchison, J. (1982). The Statistical Analysis of Compositional Data.
  *Journal of the Royal Statistical Society: Series B*, 44(2), 139–160.
  <https://doi.org/10.1111/j.2517-6161.1982.tb01195.x>
- Egozcue, J. J., et al. (2003). Isometric Logratio Transformations for
  Compositional Data Analysis. *Mathematical Geology*, 35(3), 279–300.
  <https://doi.org/10.1023/A:1023818214614>
- NIST/SEMATECH. Two-sample Hotelling T-squared test (technical
  reference).
  <https://www.itl.nist.gov/div898/software/dataplot/refman2/auxillar/2samphot.htm>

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
[Selection, balances and compositional machine
learning](https://wep69.github.io/agriCoDA/articles/prediction.md) ·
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
