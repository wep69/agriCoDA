# Omics, relative differential analysis and interpretability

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

- Distinguish observed totals from absolute biological abundance.
- Filter and analyze relative contrasts with a prespecified reference.
- Interpret proportionality networks and held-out pivot importance.
- Document independence, multiplicity and generalization constraints.

## 1. Relative profiles and absolute quantities

A microbiome read table records allocations of sequencing reads among
taxa. The total library size is often influenced by sequencing effort
and processing; it is not a direct measurement of microbial load. A
taxon’s relative abundance can rise if other taxa decline while its
absolute abundance remains unchanged. This is why ordinary univariate
comparisons of percentages can be misleading. Ionomic and metabolomic
profiles also require careful definitions: some measurements are
concentrations in a common unit and some are instrument-dependent
intensities with incompatible calibration. Closure is meaningful only
when the scientific ratio interpretation is defensible. The package does
not diagnose individual plant nutrient status through DRIS or CND; those
specialist workflows remain separate.

Consider two samples with absolute microbial amounts (100,100,800) and
(100,100,300). The first taxon’s share increases from 10% to 20%,
although its absolute amount is unchanged. The A/B ratio remains one. A
ratio-based differential analysis using B as reference correctly reports
no A/B change. A total read count of 10,000 in both samples would not
reveal the differing actual microbial loads. Independent absolute
quantification could help, but cannot be manufactured from closed
proportions alone.

## 2. Structure and filter an omics table

Preserve raw values, original totals, feature names and aligned
metadata. Distinguish integer counts from intensities. Every row
represents a unit, not a feature. The package’s native container retains
totals and prevalence. Filtering can improve numerical feasibility, but
retained components define a new subcomposition and the retained total
differs from the original. Record what was dropped. Use an explicit
prevalence threshold and a rationale for its choice. Filtering an
exploratory full dataset is not equivalent to filtering within each
training fold of a predictive workflow.

The following synthetic counts derive from the package’s reference
fixture by multiplying its positive proportions by 1,000, rounding and
adding one. This is a teaching construction, not a simulated sequencing
mechanism. The added one ensures positivity for the following logratio
examples and is not a recommended replacement for observed zeros in real
sequencing studies. We retain the genuine raw teaching count table so
that its totals can be inspected.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`agriCoDA`](https://wep69.github.io/agriCoDA/)`)`\
`f`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"extdata"``,``"reference_060.csv"``,package``=``"agriCoDA"``)``)`\
`x`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``f``[`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``,``"D"``,``"E"``)``]``)``; ``y`` ``<-`` ``f``$``y`\
`n`` ``<-`` `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``x``)`\
`counts`` ``<-`` `[`round`](https://rdrr.io/r/base/Round.html)`(``1000``*``x``)``+``1`\
`metadata`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``sample``=`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``n``)``,group``=`[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"control"``,``"treated"``)``,each``=``n``/``2``)``)``)`\
`om`` ``<-`` `[`coda_omics`](https://wep69.github.io/agriCoDA/reference/coda_omics.md)`(``counts``,metadata``=``metadata``,type``=``"counts"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``om``$``original_total``)`\
`of`` ``<-`` `[`coda_omics_filter`](https://wep69.github.io/agriCoDA/reference/coda_omics_filter.md)`(``om``,min_prevalence``=``.1``,max_parts``=``3``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``of``$``retained_total``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``of``$``raw``[``1``:``3``,,drop``=``FALSE``]``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(``of``$``retained_total``<=``of``$``original_total``)``)`

In a real study, the metadata should include farm, plot, sampling time,
treatment, batch, technical replicate and relevant laboratory controls.
Independent group comparison requires independent experimental units.
Multiple reads and taxa do not increase the number of experimental
replicates. A pooled sequencing library cannot be disaggregated into
independent biological samples by software. If repeated or clustered
samples are present, the simple Welch method below is not a valid
default inference procedure. A design-aware external model may be
required.

## 3. Differential analysis with a reference set

For each target part j and prespecified positive reference set R
disjoint from the target, define

``` math
z_{ij}=\log x_{ij}-\frac1{|R|}\sum_{k\in R}\log x_{ik}.
```

The contrast is the difference between the mean logratios in the second
and first factor levels, $`\widehat\Delta_j=\bar z_{2j}-\bar z_{1j}`$.
Its exponential is a ratio of geometric mean ratios, not an absolute
fold change. A value of 2 means the target-to-reference ratio is
estimated to be twice as large, not necessarily that the target’s
absolute amount doubled. Welch’s t statistic uses separate group
variances; multiplicity adjustment across the family of tested targets
uses BH by default. The tests require positive values and independent
units; the validity of BH depends on assumptions about the joint testing
procedure. A reference chosen after inspecting the smallest p-values
invalidates the interpretation. A reference itself may respond to
treatment, so sensitivity to credible alternatives is essential.

\
`da`` ``<-`` `[`coda_differential`](https://wep69.github.io/agriCoDA/reference/coda_differential.md)`(``counts``,``metadata``$``group``,reference``=``"E"``,adjust``=``"BH"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``da``$``table``)`\
`da2`` ``<-`` `[`coda_differential`](https://wep69.github.io/agriCoDA/reference/coda_differential.md)`(``counts``,``metadata``$``group``,reference``=`[`c`](https://rdrr.io/r/base/c.html)`(``"D"``,``"E"``)``,adjust``=``"BH"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``da2``$``table``)`

The second comparison excludes D from the set of tested targets because
it is now part of the reference. The number of hypotheses, estimands and
adjusted p-values may differ. Compare only targets and reference
contrasts with an explicit scientific meaning. A lack of agreement is
not proof that one analysis is false. The reference defines the
estimand. Specialized external methods, including models for
differential abundance with explicit bias corrections, answer additional
questions not solved by the native two-group Welch adapter. Do not label
it ANCOM-BC or ALDEx2, and do not claim it handles longitudinal
confounding.

## 4. Association and proportionality networks

The pairwise variation $`T_{jk}=\operatorname{Var}\log(X_j/X_k)`$ is a
measure of instability of a ratio. It remains unchanged when other parts
are removed from the composition, provided the same positive
observations are retained. CLR proportionality
$`\rho_{jk}=2S_{jk}/(S_{jj}+S_{kk})`$ measures concordance in centered
log profiles. Its numerical value depends on the reference set used to
compute the CLR. A large positive value can suggest coordinated relative
variation, whereas a negative value suggests opposition relative to that
reference. Neither establishes direct interaction between organisms. The
common denominator and uncontrolled environmental variables can induce
associations.

![Figure 1. Independently computed CLR proportionality matrix from the
frozen five-part synthetic fixture. This is a descriptive numerical
display, not a significant network.](figures/07-proportionality.png)

Figure 1. Independently computed CLR proportionality matrix from the
frozen five-part synthetic fixture. This is a descriptive numerical
display, not a significant network.

\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_proportionality`](https://wep69.github.io/agriCoDA/reference/coda_proportionality.md)`(``x``,method``=``"rho"``)``)`\
[`coda_heatmap`](https://wep69.github.io/agriCoDA/reference/coda_heatmap.md)`(``x``,method``=``"rho"``)`\
`net`` ``<-`` `[`coda_network`](https://wep69.github.io/agriCoDA/reference/coda_network.md)`(``x``,method``=``"rho"``,threshold``=``.6``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``net``$``nodes``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``net``$``edges``)`\
`net2`` ``<-`` `[`coda_network`](https://wep69.github.io/agriCoDA/reference/coda_network.md)`(``x``,method``=``"variation"``,threshold``=``.5``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``net2``$``edges``)`

The `rho` threshold is applied to absolute rho; the variation threshold
selects sufficiently small ratio variance. Threshold scales are not
comparable. Edges are descriptive and there is no native inference of
conditional dependence, causality or interaction. The network
calculation is quadratic in the number of features; a sparse-looking
display does not imply computation is sparse. Apply screening based on
the intended study, not simply to make a visually attractive network.
Document all threshold choices and do not treat network degree as an
automatically validated biomarker.

## 5. Interpret predictive models without violating closure

A permutation of one raw percentage column changes the row sum, and
closure afterward also changes all other components. The native held-out
importance procedure instead permutes the coordinate in a unit pivot
direction. For part j, the direction has entry $`\sqrt{(D-1)/D}`$ at j
and $`-1/\sqrt{D(D-1)}`$ elsewhere. This contrasts the part with the
geometric mean of all remaining parts. Decompose the CLR profile into
projection on the pivot and its orthogonal complement, permute the pivot
among exchangeable evaluation rows, reconstruct and predict. This
preserves the complementary directions but can still generate unusual
combinations. The procedure is unconditional, requires positive data,
assumes suitable exchangeability, and does not provide block
permutations or causal inference.

The importance is an increase in loss averaged across repetitions, which
can be negative due to variation. It is conditional on the fitted model,
held-out distribution and perturbation. Correlated ratios can substitute
for one another. A small importance does not establish irrelevance and a
large one does not prove causality. For clustered rows, ordinary row
permutation may break dependence; use a defensible external grouped
scheme or restrict interpretation to an independent evaluation
population.

\
`train`` ``<-`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`floor`](https://rdrr.io/r/base/Round.html)`(``n``*``.65``)``)``; ``test`` ``<-`` `[`setdiff`](https://rdrr.io/r/base/sets.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``n``)``,``train``)`\
`fit`` ``<-`` `[`coda_ml`](https://wep69.github.io/agriCoDA/reference/coda_ml.md)`(``x``[``train``,,drop``=``FALSE``]``,``y``[``train``]``,method``=``"ridge"``)`\
`imp`` ``<-`` `[`coda_feature_importance`](https://wep69.github.io/agriCoDA/reference/coda_feature_importance.md)`(``fit``,``x``[``test``,,drop``=``FALSE``]``,``y``[``test``]``,B``=``10``,seed``=``42``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``imp``$``table``)`\
`ex`` ``<-`` `[`coda_model_explain`](https://wep69.github.io/agriCoDA/reference/coda_model_explain.md)`(``fit``,``x``[``test``,,drop``=``FALSE``]``,``"A"``,factors``=`[`c`](https://rdrr.io/r/base/c.html)`(``.5``,``1``,``2``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(``ex``$``table``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``ex``$``table``$``change``[``ex``$``table``$``factor``==``1``]``)``<``1e-8``)``)`

For scenario explanation, multiply one part by factor f and close again.
All ratios among the unchanged parts are preserved. If the model is a
linear log-contrast, the predicted change is $`\beta_j\log f`$. This
supplies a transparent interpretation check. For a nonlinear model, the
same perturbation can yield different changes depending on the starting
composition. Do not extrapolate to implausible compositions or claim the
calculation is a treatment intervention. Examine whether a feasible
biological action could produce the proposed relative change and whether
the model has support in that region.

## 6. High-dimensional evaluation and reporting

Separate the exploratory analysis of full-data associations from
supervised evaluation. An outcome-informed choice of parts belongs
inside training.
[`coda_highdim_benchmark()`](https://wep69.github.io/agriCoDA/reference/coda_highdim_benchmark.md)
compares named strategy grids using shared outer folds, records failures
and returns complete evaluations. It is descriptive unless an additional
independent test confirms a model selected from those outer results.
Multiple measurements on one farm cannot be treated as independent in
the test set if prediction for new farms is intended.

\
`g`` ``<-`` `[`rep`](https://rdrr.io/r/base/rep.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``n``/``4``)``,each``=``4``)`\
`bench`` ``<-`` `[`coda_highdim_benchmark`](https://wep69.github.io/agriCoDA/reference/coda_highdim_benchmark.md)`(``x``,``y``,`[`list`](https://rdrr.io/r/base/list.html)`(``ridge``=`[`list`](https://rdrr.io/r/base/list.html)`(``a``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"ridge"``,params``=`[`list`](https://rdrr.io/r/base/list.html)`(``lambda``=``.1``)``)``)``, sparse``=`[`list`](https://rdrr.io/r/base/list.html)`(``b``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"logcontrast"``,params``=`[`list`](https://rdrr.io/r/base/list.html)`(``lambda``=``.08``,alpha``=``.5``)``)``)``)``,group``=``g``,outer_k``=``3``,inner_k``=``2``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``bench``$``table``)`

For a scientific report, state the data-generating technology, feature
definition, reference and denominator, biological replicate, all
filtering decisions, multiplicity family, and whether the estimand is
relative or absolute. Include observed logratio distributions by group,
uncertainty for estimated effects, and a separate description of model
interpretation. When high-dimensional screening removes taxa, report the
original feature count and the final count; do not silently describe the
reduced table as the complete microbiome. Provide the fitted
preprocessing specification and group splits for reproduction.

**Exercises with guidance.** (1) Two microbial parts double in absolute
amount while all others stay fixed. Can their mutual logratio change?
No. Their proportions may change; their mutual ratio does not. (2)
Explain why two groups with equal sequencing depth need not have equal
microbial load. Sequencing depth is an observed technical total. (3)
Choose a plausible reference set before reading response labels, and
compare the resulting estimand with an alternative. (4) Remove an
irrelevant third part and compare T for two retained parts, then compare
CLR rho; the first is invariant to the removed part, the second may
change. (5) Explain why feature importance from training observations is
optimistic and why the held-out samples must match the intended
prediction population. (6) Draw a network at two thresholds and report
the change in descriptive edges, not a causal claim.

## Function reference and independent practice recipes

The reference cards reproduce the actual 1.0.0 interfaces, documented
returns, and restrictions. Each example is independent; reference
signatures are not calls, and all 441 contrasting help examples were
executed during validation. Cross-module recipes are identified
explicitly.

### `coda_differential()` \| Two-group relative differential logratio tests

**Interface (reference, not a call):**

\
[`coda_differential`](https://wep69.github.io/agriCoDA/reference/coda_differential.md)`(``x``,`\
`  ``group``,`\
`  ``reference``,`\
`  parts``=``NULL``,`\
`  delta``=``NULL``,`\
`  mechanism``=``NULL``,`\
`  adjust``=``"BH"``,`\
`  level``=``0.95``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data. |
| `group` | Row-aligned independent group identifiers; NULL means individual rows for resampling. For differential analysis, two group labels. |
| `reference` | Prespecified character vector of reference parts, disjoint from targets. |
| `parts` | Optional prespecified target parts, excluding reference parts. |
| `delta` | Optional fixed positive replacement fraction on unit closure. Required with explicit mechanism if using logratios on zeros. |
| `mechanism` | Explicit zero mechanism: rounded or sampling. Structural zeros are not supported by replacement. |
| `adjust` | Multiplicity adjustment accepted by stats::p.adjust. |
| `level` | Marginal confidence level strictly between zero and one. |

**What comes back.** Table with logratio differences, ratios of
geometric ratios, marginal intervals, p-values, adjusted p-values and
status.

**Interpretation and restrictions.** Welch tests comparing the second
factor level to the first. Prespecify stable reference and targets
independently of outcomes. Independent rows only; no absolute abundance
claim. Not ANCOM-BC or ALDEx2.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``606``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``,``30``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``/``3`\
[`coda_differential`](https://wep69.github.io/agriCoDA/reference/coda_differential.md)`(``x``,`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"g1"``,``"g2"``)``,each``=``15``)``,reference``=``"C"``)`

### `coda_feature_importance()` \| Held-out pivot logratio permutation importance

**Interface (reference, not a call):**

\
[`coda_feature_importance`](https://wep69.github.io/agriCoDA/reference/coda_feature_importance.md)`(``object``,`\
`  ``x``,`\
`  ``y``,`\
`  B``=``30L``,`\
`  seed``=``123L``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `object` | Fitted agriCoDA model or omics object appropriate to the function. |
| `x` | Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data. |
| `y` | Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous. |
| `B` | Number of repeated resamples or permutations (at least two). |
| `seed` | Integer seed, or NULL to use current RNG state. |

**What comes back.** Table of loss increases and permutation draws.

**Interpretation and restrictions.** Positive raw holdout data only, row
exchangeability required. Permutes one normalized pivot direction,
preserving the orthogonal logratio complement. Does not isolate an
absolute part effect or establish causality. Binary evaluation requires
both classes.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``606``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``,``30``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``/``3`\
`m`` ``<-`` `[`coda_ml`](https://wep69.github.io/agriCoDA/reference/coda_ml.md)`(``x``[``1``:``20``,``]``,``y``[``1``:``20``]``)``; `[`coda_feature_importance`](https://wep69.github.io/agriCoDA/reference/coda_feature_importance.md)`(``m``,``x``[``21``:``30``,``]``,``y``[``21``:``30``]``,B``=``3``)`

### `coda_highdim_benchmark()` \| Compare learning strategies on shared outer folds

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

### `coda_model_explain()` \| Relative multiplicative prediction scenarios

**Interface (reference, not a call):**

\
[`coda_model_explain`](https://wep69.github.io/agriCoDA/reference/coda_model_explain.md)`(``object``,`\
`  ``x``,`\
`  ``part``,`\
`  factors``=`[`c`](https://rdrr.io/r/base/c.html)`(``.5``,``1``,``2``)``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `object` | Fitted agriCoDA model or omics object appropriate to the function. |
| `x` | Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data. |
| `part` | Name of one retained part. |
| `factors` | Positive multiplicative perturbation factors. |

**What comes back.** A table of predictions and changes for each
observation and factor.

**Interpretation and restrictions.** Positive raw compositions only.
Multiplies the chosen part and recloses; all other ratios among
remaining parts stay unchanged. Not causal or a recommendation.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``606``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``,``30``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``/``3`\
`m`` ``<-`` `[`coda_ml`](https://wep69.github.io/agriCoDA/reference/coda_ml.md)`(``x``,``y``)``; `[`coda_model_explain`](https://wep69.github.io/agriCoDA/reference/coda_model_explain.md)`(``m``,``x``[``1``:``2``,``]``,``"A"``)`

### `coda_network()` \| Descriptive compositional association network

**Interface (reference, not a call):**

\
[`coda_network`](https://wep69.github.io/agriCoDA/reference/coda_network.md)`(``x``,`\
`  method``=`[`c`](https://rdrr.io/r/base/c.html)`(``"rho"``,``"variation"``)``,`\
`  threshold``=``0.8``,`\
`  max_parts``=``1000L``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data. |
| `method` | Method from the stated choices; unsupervised clustering accepts ward, kmeans, pam, complete or average. |
| `threshold` | Selection frequency cutoff, network absolute rho minimum or logratio variance maximum, as appropriate. |
| `max_parts` | Optional maximum retained parts, ranked by CLR variance within the prevalence-filtered training data. |

**What comes back.** Node and edge tables and full association matrix.

**Interpretation and restrictions.** Dense pairwise rho or logratio
variance; rho depends on the CLR reference. Thresholding is descriptive,
not statistical or causal network inference.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``606``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``,``30``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``/``3`\
[`coda_network`](https://wep69.github.io/agriCoDA/reference/coda_network.md)`(``x``,threshold``=``.3``)`

### `coda_omics()` \| Store raw omics measurements and library totals

**Interface (reference, not a call):**

\
[`coda_omics`](https://wep69.github.io/agriCoDA/reference/coda_omics.md)`(``x``,`\
`  metadata``=``NULL``,`\
`  type``=`[`c`](https://rdrr.io/r/base/c.html)`(``"counts"``,``"intensity"``)``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data. |
| `metadata` | Optional data frame aligned to samples; no automatic matching. |
| `type` | Counts (integer raw observations) or intensity. |

**What comes back.** An agri_coda_omics object with counts/intensity and
metadata.

**Interpretation and restrictions.** No normalization or zero
replacement. Totals are observed measurement totals, not estimates of
absolute biological abundance.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``606``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``,``30``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``/``3`\
[`coda_omics`](https://wep69.github.io/agriCoDA/reference/coda_omics.md)`(`[`round`](https://rdrr.io/r/base/Round.html)`(``100``*``x``)``+``1``)`

### `coda_omics_filter()` \| Filter omics parts without losing raw totals

**Interface (reference, not a call):**

\
[`coda_omics_filter`](https://wep69.github.io/agriCoDA/reference/coda_omics_filter.md)`(``object``,`\
`  min_prevalence``=``0.1``,`\
`  min_mean``=``0``,`\
`  max_parts``=``NULL``,`\
`  delta``=``NULL``,`\
`  mechanism``=``NULL``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `object` | Fitted agriCoDA model or omics object appropriate to the function. |
| `min_prevalence` | Minimum fraction of rows in which a part is positive (0 to 1). All-zero parts are excluded. |
| `min_mean` | Minimum arithmetic mean relative abundance in the original closed composition (0 to 1). |
| `max_parts` | Optional maximum retained parts, ranked by CLR variance within the prevalence-filtered training data. |
| `delta` | Optional fixed positive replacement fraction on unit closure. Required with explicit mechanism if using logratios on zeros. |
| `mechanism` | Explicit zero mechanism: rounded or sampling. Structural zeros are not supported by replacement. |

**What comes back.** Filtered raw data, original and retained totals,
metadata and selection record.

**Interpretation and restrictions.** Errors if a row loses all mass;
never silently drops a row. Fit filtering within training folds for
prediction.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``606``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``,``30``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``/``3`\
[`coda_omics_filter`](https://wep69.github.io/agriCoDA/reference/coda_omics_filter.md)`(`[`coda_omics`](https://wep69.github.io/agriCoDA/reference/coda_omics.md)`(`[`round`](https://rdrr.io/r/base/Round.html)`(``100``*``x``)``+``1``)``)`

### `coda_select_parts()` \| Training-only part screening

**Cross-module recipe.** Primary treatment:
[prediction](https://wep69.github.io/agriCoDA/articles/prediction.md).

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

### `coda_zero_audit()` \| Locate zeros without replacement

**Cross-module recipe.** Primary treatment:
[preprocessing-transformations](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md).

**Interface (reference, not a call):**

\
[`coda_zero_audit`](https://wep69.github.io/agriCoDA/reference/coda_zero_audit.md)`(``x``)`

**Arguments.**

| Argument | Meaning in this interface              |
|----------|----------------------------------------|
| `x`      | Numeric input or compositional object. |

**What comes back.** A list with counts by part and row, positions and
explicit unknown mechanism.

**Interpretation and restrictions.** Zeros are not replaced.
Distinguishing structural absence, sampling and censoring requires
scientific metadata.

**Standalone help example (executed during validation).**

\
[`coda_zero_audit`](https://wep69.github.io/agriCoDA/reference/coda_zero_audit.md)`(`[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``0``, ``8``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``3``, ``6``)``)``)`

### `coda_zero_replace()` \| Explicit multiplicative zero replacement

**Cross-module recipe.** Primary treatment:
[preprocessing-transformations](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md).

**Interface (reference, not a call):**

\
[`coda_zero_replace`](https://wep69.github.io/agriCoDA/reference/coda_zero_replace.md)`(``x``, ``delta``, ``mechanism``, total ``=`` ``.total_of``(``x``)``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Nonnegative numeric composition or compositional object. |
| `delta` | Positive fraction of unit closure assigned to each zero; sum in each row must be less than one. |
| `mechanism` | Explicitly choose “rounded” or “sampling”. Structural zeros are not supported. |
| `total` | Positive output closure constant. |

**What comes back.** Preprocessing object with raw data, composition,
settings and changed zero positions.

**Interpretation and restrictions.** Positive parts are proportionally
rescaled, preserving their pairwise ratios. This is deterministic
sensitivity preprocessing, not a model of count zeros.

**Standalone help example (executed during validation).**

\
[`coda_zero_replace`](https://wep69.github.io/agriCoDA/reference/coda_zero_replace.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A``=``1``,B``=``0``,C``=``3``)``, ``0.01``, ``"rounded"``)`

### `coda_proportionality()` \| Logratio variation or symmetric proportionality

**Cross-module recipe.** Primary treatment:
[multivariate-analysis](https://wep69.github.io/agriCoDA/articles/multivariate-analysis.md).

**Interface (reference, not a call):**

\
[`coda_proportionality`](https://wep69.github.io/agriCoDA/reference/coda_proportionality.md)`(``x``, method ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"rho"``, ``"variation"``)``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly. |
| `method` | CLR-based symmetric rho or variance of pairwise logratios. |

**What comes back.** Symmetric matrix named by parts; undefined rho
entries are NA.

**Interpretation and restrictions.** Rho is twice CLR covariance divided
by sum of CLR variances. It is reference-dependent; variation of
logratios is subcompositionally coherent. Neither implies biological
interaction or causation.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``17``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
[`coda_proportionality`](https://wep69.github.io/agriCoDA/reference/coda_proportionality.md)`(``x``)`

### `coda_heatmap()` \| Heatmap of compositional variation or coordinates

**Cross-module recipe.** Primary treatment:
[multivariate-analysis](https://wep69.github.io/agriCoDA/articles/multivariate-analysis.md).

**Interface (reference, not a call):**

\
[`coda_heatmap`](https://wep69.github.io/agriCoDA/reference/coda_heatmap.md)`(``x``, method ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"variation"``, ``"rho"``, ``"clr"``)``,`\
`  cluster ``=`` ``TRUE``, ``...``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly. |
| `method` | Variation matrix, CLR-based rho or CLR data. |
| `cluster` | Logical; reorder by hierarchical clustering of matrix profiles. |
| `...` | Additional arguments passed to the graphics or backend method. |

**What comes back.** Invisibly, the plotted matrix or matrix and
ordering.

**Interpretation and restrictions.** No automatic scaling. Symmetric
matrices share one row and column order. Undefined rho entries are
rejected. Matrix-profile clustering is descriptive, not a test of
association.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``17``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
[`coda_heatmap`](https://wep69.github.io/agriCoDA/reference/coda_heatmap.md)`(``x``)`

### `coda_grouped_cv()` \| Construct independent-group cross-validation folds

**Cross-module recipe.** Primary treatment:
[prediction](https://wep69.github.io/agriCoDA/articles/prediction.md).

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

### `coda_ml()` \| Fit a frozen compositional learning workflow

**Cross-module recipe.** Primary treatment:
[prediction](https://wep69.github.io/agriCoDA/articles/prediction.md).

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

### `coda_logcontrast_penalized()` \| Constrained Gaussian elastic-net logcontrast

**Cross-module recipe.** Primary treatment:
[prediction](https://wep69.github.io/agriCoDA/articles/prediction.md).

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

### `coda_balance_learning()` \| Greedy learning of an interpretable balance

**Cross-module recipe.** Primary treatment:
[prediction](https://wep69.github.io/agriCoDA/articles/prediction.md).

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

### `coda_total_relative()` \| Separate total magnitude from relative composition

**Cross-module recipe.** Primary treatment:
[multiblock-mixtures](https://wep69.github.io/agriCoDA/articles/multiblock-mixtures.md).

**Interface (reference, not a call):**

\
[`coda_total_relative`](https://wep69.github.io/agriCoDA/reference/coda_total_relative.md)`(``x``, measured_total ``=`` ``NULL``, total ``=`` ``1``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros. |
| `measured_total` | Optional positive measured total for each observation. |
| `total` | Positive closure total. |

**What comes back.** Composition, observed sum, total, log total,
reconstructed amounts and provenance.

**Interpretation and restrictions.** Measured total is optional. Sum of
supplied parts is not automatically a physical absolute total. Absolute
reconstructed quantities require a total corresponding to the same
measured whole.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``96``)``)``, ``32``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
[`coda_total_relative`](https://wep69.github.io/agriCoDA/reference/coda_total_relative.md)`(``x``)``$``source`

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
- Aitchison, J. (1982). The Statistical Analysis of Compositional Data.
  *Journal of the Royal Statistical Society: Series B*, 44(2), 139–160.
  <https://doi.org/10.1111/j.2517-6161.1982.tb01195.x>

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
[Spatial and temporal compositional
workflows](https://wep69.github.io/agriCoDA/articles/spatial-temporal.md)
· [Multiblock analysis, size-shape and mixture
experiments](https://wep69.github.io/agriCoDA/articles/multiblock-mixtures.md)
· [Real-data case studies: botanical morphometry and agricultural
soils](https://wep69.github.io/agriCoDA/articles/real-cases.md) ·
[Scientific validation, diagnostics and reproducible
reporting](https://wep69.github.io/agriCoDA/articles/release-validation.md)
