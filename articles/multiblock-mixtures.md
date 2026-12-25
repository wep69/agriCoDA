# Multiblock analysis, size-shape and mixture experiments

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

**Learning level:** Intermediate to advanced.

**Learning objectives**

- Preserve separate simplexes and align observations across blocks.
- Explain block weighting, PCA, PLS and RV.
- Distinguish complete compositions, totals and morphometric shape.
- Construct finite mixture grids, Scheffé models and Pareto sets.

## 1. More than one simplex can describe one agricultural unit

A plot can have a texture composition (sand, silt, clay), a biomass
allocation composition (leaf, stem, root) and a microbial profile. These
are not parts of a single exhaustive material total. They each have
their own scale and interpretation. Closing all columns together can
introduce a false relationship between measurement technologies and
destroy the meaning of their ratios. Analyze each block in its own
simplex, then integrate aligned rows using a common statistical
representation. The observational unit must be the same across blocks or
a scientifically justified aggregation must be defined first. A row in a
soil table is not automatically aligned with a row in a plant table just
because the tables have the same length.

For block b, calculate ILR coordinates $`Z_b`$ and center each column.
Concatenate $`Z=[w_1Z_{1,c}|\cdots|w_BZ_{B,c}]`$. The default
equal-inertia weight is $`w_b=\sqrt{(n-1)/\|Z_{b,c}\|_F^2}`$. This makes
the total covariance trace of each nonconstant block equal to one. Equal
weights leave natural variation scales unchanged. First-singular
weighting normalizes by the largest singular value and is inspired by
multiple factor analysis (MFA); the native implementation is not full
MFA. External weights may represent scientifically justified priorities.
Changing weights changes the geometry and therefore can change the
apparent joint structure. Weights learned from a training dataset must
be frozen for prediction.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`agriCoDA`](https://wep69.github.io/agriCoDA/)`)`\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``260818``)`\
`n`` ``<-`` ``40`\
`soil`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n``*``3``)``)``,``n``,``3``,dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"sand"``,``"silt"``,``"clay"``)``)``)`\
`plant`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n``*``3``)``)``,``n``,``3``,dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"leaf"``,``"stem"``,``"root"``)``)``)`\
[`rownames`](https://rdrr.io/r/base/colnames.html)`(``soil``)``<-`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``plant``)``<-`[`paste0`](https://rdrr.io/r/base/paste.html)`(``"plot"``,`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``n``)``)`\
`blocks`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``soil``=``soil``,plant``=``plant``)`\
`b`` ``<-`` `[`coda_multiblock`](https://wep69.github.io/agriCoDA/reference/coda_multiblock.md)`(``blocks``,weighting``=``"equal_inertia"``)`\
`p`` ``<-`` `[`coda_multiblock_pca`](https://wep69.github.io/agriCoDA/reference/coda_multiblock_pca.md)`(``b``,ncomp``=``2``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``p``$``variance_fraction``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``p``$``block_contribution``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(`[`predict`](https://rdrr.io/r/stats/predict.html)`(``p``,``blocks``)``)``)`\
`rv`` ``<-`` `[`coda_joint_analysis`](https://wep69.github.io/agriCoDA/reference/coda_joint_analysis.md)`(``b``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``rv``$``RV``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"pls"``,quietly``=``TRUE``)``)`` ``{`\
`  ``y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``soil``[``,``"sand"``]``/``soil``[``,``"clay"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``n``,sd``=``.3``)`\
`  ``fit`` ``<-`` `[`coda_multiblock_pls`](https://wep69.github.io/agriCoDA/reference/coda_multiblock_pls.md)`(``b``,``y``,ncomp``=``1``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(`[`predict`](https://rdrr.io/r/stats/predict.html)`(``fit``,``blocks``)``)``)`\
`}`

The blocks above were independently simulated, so a large apparent
association would need to be interpreted in light of finite-sample
variation. A block contribution to a PCA axis is the sum of squared
entries of that axis’s global rotation within the block; contributions
sum to one for each axis. This is not a causal variance decomposition. A
high contribution can result from weighting and covariance structure.
Examine the sensitivity of the result under equal and equal-inertia
weights. PLS is supervised and must be validated by fitting all block
preprocessing and component selection inside training folds; the
multiblock PLS example is only a direct fit, not measured performance.

## 2. Association between blocks without causal interpretation

For centered coordinates let $`G_b=Z_bZ_b^\top`$. The RV coefficient is

``` math
RV(b,c)=\frac{\operatorname{tr}(G_bG_c)}{\sqrt{\operatorname{tr}(G_b^2)\operatorname{tr}(G_c^2)}}.
```

This compares configurations of the same observations. It is invariant
to orthogonal changes of basis within a block and to multiplication of
an entire block by a positive scale. It can be inflated in small samples
with many dimensions. The native RV is descriptive and does not correct
finite-dimensional bias or provide a permutation test. Two blocks may be
related because they share a farm-level driver or because the same
experimental treatment affects both. The coefficient alone cannot
establish direction, mediation or ecological causality. If a permutation
inference is needed, exchangeability must reflect the actual design
rather than independently shuffling correlated rows.

## 3. Complete compositions and alternative geometry

A complete composition has mutually exclusive and exhaustive parts
relative to a stated whole. Land cover categories summing to the total
classified area can satisfy this condition; a selected set of
metabolites need not. Completeness is a scientific declaration, not a
consequence of closure. The native Hellinger workflow requires the
explicit argument `complete=TRUE`. For unit proportions p and q,

``` math
H(p,q)=\frac1{\sqrt2}\|\sqrt p-\sqrt q\|_2.
```

This metric is bounded between zero and one and permits zeros. It uses
the square root of proportions rather than logarithms, and is not
Aitchison subcomposition geometry. For (1,0,0) and (0,1,0), the
Hellinger distance is one; for identical proportions it is zero. The
native workflow provides the arithmetic center and PCA of square-root
profiles. In contrast, the Aitchison center is based on geometric means
and requires positivity. Do not apply a generic zero replacement to a
true mixture boundary simply to enable an ILR analysis if the intended
model is a polynomial mixture model or an exhaustive-proportion
geometry.

\
`land`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``forest``=``.5``,crop``=``.5``,water``=``0``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``forest``=``.7``,crop``=``.2``,water``=``.1``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``forest``=``0``,crop``=``.8``,water``=``.2``)``)`\
`h`` ``<-`` `[`coda_complete_analysis`](https://wep69.github.io/agriCoDA/reference/coda_complete_analysis.md)`(``land``,complete``=``TRUE``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``h``$``arithmetic_center``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``h``$``hellinger_dist``)`

If land classification has an unclassified category, include it or
report the defined classified area as the denominator. Removing it
changes the scientific whole. When comparing a Hellinger analysis with
an Aitchison one, do not expect equal distances or inferential
thresholds. Both are coherent for their specified questions, but they
emphasize different aspects of relative information. An independent
total, e.g. hectares of a study region, may be scientifically important
in addition to proportions.

## 4. Restore magnitude and separate size from shape

For commensurable nonnegative amounts, $`T_i=\sum_jx_{ij}`$ and
$`p_i=\mathcal C_1(x_i)`$ give the decomposition $`x_i=T_ip_i`$. An
independent physical total can be multiplied by the corresponding
relative profile to recover absolute amounts only if the measurement
definitions and support match. A sequencing library size is not a
biological abundance total. Likewise, closing lengths does not create a
physical fraction of plant biomass. For positive linear measurements, a
useful size index is the geometric mean
$`g_i=\exp(D^{-1}\sum_j\log x_{ij})`$. Then
$`\log x_i=\log(g_i)\mathbf1+\operatorname{clr}(x_i)`$, an exact
separation of common size and relative shape. Multiplying every
measurement by a factor changes size but not shape.

\
`mass`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``leaf``=``50``,stem``=``30``,root``=``20``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``leaf``=``100``,stem``=``60``,root``=``40``)``)`\
`tr`` ``<-`` `[`coda_total_relative`](https://wep69.github.io/agriCoDA/reference/coda_total_relative.md)`(``mass``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``tr``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`coda_dist`](https://wep69.github.io/agriCoDA/reference/coda_dist.md)`(``mass``)``)``<``1e-10``)`\
`shape`` ``<-`` `[`coda_size_shape`](https://wep69.github.io/agriCoDA/reference/coda_size_shape.md)`(``mass``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``shape``$``size``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``shape``$``shape``)`

For morphometry, allometry models the relationship between relative
shape and log size. Regress $`\operatorname{ilr}(x_i)=a+b\log g_i+e_i`$.
Mapping b back to CLR yields slopes that sum to zero; adding one to each
yields log-absolute slopes that sum to D. A constant shape corresponds
to all relative slopes zero and absolute slopes one. An absolute slope
above one means the measurement rises faster than geometric size in the
fitted cross-sectional relationship; below one means slower. This is a
descriptive regression with size derived from the same measurements. It
is not an errors-in-variables model or a longitudinal growth mechanism.
Species differences, ontogenetic stages and environment can confound the
pooled relationship.

\
`d`` ``<-`` ``datasets``::`[`iris`](https://rdrr.io/r/datasets/iris.html)\
`xx`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``d``[``,``1``:``4``]``)`\
`sh`` ``<-`` `[`coda_size_shape`](https://wep69.github.io/agriCoDA/reference/coda_size_shape.md)`(``xx``)`\
`fit`` ``<-`` `[`coda_allometry`](https://wep69.github.io/agriCoDA/reference/coda_allometry.md)`(``xx``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``fit``$``shape_slopes``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``fit``$``absolute_log_slopes``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(`[`predict`](https://rdrr.io/r/stats/predict.html)`(``fit``,`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``)``)``)``)`

The prediction method returns relative shape for positive size values.
It should not be extrapolated well beyond observed sizes. The real-case
vignette discusses the independent Iris summaries and the distinction
between species and actual growth trajectories.

## 5. Mixture experiments are not ordinary factorial experiments

If substrate proportions A, B and C sum to one, they cannot vary
independently. An increase in one ingredient requires a compensating
decrease in at least one other. A polynomial in the mixture proportions
is often more meaningful than a logratio at the boundary, because pure
components can be tested and zeros are genuine design points. A
simplex-lattice design of degree m uses integer counts $`k_j\ge0`$ with
$`\sum k_j=m`$, and proportions $`k_j/m`$. The number of unrestricted
points is $`\binom{m+D-1}{D-1}`$. For three ingredients and degree two
there are six vertices and edge-midpoints in total (three vertices and
three midpoints); degree four yields 15 points. Bounds on ingredient
proportions remove infeasible points but may also remove the variation
needed for a full-rank fit. A grid is not a randomized or D-optimal
design; assign runs using a real experimental protocol, include
replication and blocks when necessary, and preserve independent units.

The Scheffé linear mixture model is $`E(Y)=\sum_j\beta_jp_j`$ without a
separate intercept because the proportions sum to one. Its quadratic
extension is $`E(Y)=\sum_j\beta_jp_j+\sum_{j<k}\beta_{jk}p_jp_k`$. The
coefficient for a pure component is its predicted response at that
vertex when the vertex is supported by the design; a positive pairwise
term represents deviation from the linear mixing response, not
automatically biological synergy. A saturated design may fit every run
exactly without estimating residual variance. Include replication and
lack-of-fit points when the scientific objective requires inference. The
native regression supports linear and quadratic ordinary least-squares
models, not mixed, process-variable or special cubic designs.

\
`g`` ``<-`` `[`coda_mixture_design`](https://wep69.github.io/agriCoDA/reference/coda_mixture_design.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``,degree``=``4``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``g``)`\
`y`` ``<-`` `[`drop`](https://rdrr.io/r/base/drop.html)`(``g`[`%*%`](https://rdrr.io/r/base/matmult.html)[`c`](https://rdrr.io/r/base/c.html)`(``2``,``3``,``4``)``)``+``8``*``g``[``,``"A"``]``*``g``[``,``"B"``]`\
`m`` ``<-`` `[`coda_mixture_regression`](https://wep69.github.io/agriCoDA/reference/coda_mixture_regression.md)`(``g``,``y``,degree``=``2``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``m``$``coefficients``)`\
`grid`` ``<-`` `[`coda_mixture_design`](https://wep69.github.io/agriCoDA/reference/coda_mixture_design.md)`(`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``g``)``,degree``=``30``)`\
`best`` ``<-`` `[`coda_optimize`](https://wep69.github.io/agriCoDA/reference/coda_optimize.md)`(``m``,``grid``,direction``=``"max"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``best``$``composition``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``best``$``value``)`

![Figure 1. Exact hypothetical Scheffé response on a finite
simplex-lattice grid. The ring identifies the highest evaluated
response; not field data or a continuous
optimum.](figures/09-mixture.png)

Figure 1. Exact hypothetical Scheffé response on a finite
simplex-lattice grid. The ring identifies the highest evaluated
response; not field data or a continuous optimum.

Because the response was constructed by the exact model, this is a
mathematical recovery exercise. No residual error was simulated, so the
perfect fit is not evidence of predictive adequacy in a laboratory. The
finite optimum may be slightly below the continuous maximum; increasing
the grid resolution can improve the discretization but not correct model
error. Extrapolating to an ingredient proportion absent from the actual
feasible region is not a useful recommendation.

## 6. Multiobjective decisions and Pareto sets

A higher predicted yield can require a higher cost. When comparing
objectives oriented to maximization, candidate a dominates b if it is at
least as good on every objective and strictly better on at least one.
For cost minimization reverse the inequality for cost. A Pareto set
contains nondominated candidates. Multiple candidates with identical
objective values remain tied. The choice among them needs a scientific
or economic preference such as a budget, minimum performance or
environmental constraint; the mathematical frontier alone does not
provide that preference. The native quadratic search is bounded to at
most 10,000 candidates and operates on point estimates in a finite grid.

\
`pred`` ``<-`` `[`predict`](https://rdrr.io/r/stats/predict.html)`(``m``,``grid``)`\
`cost`` ``<-`` `[`drop`](https://rdrr.io/r/base/drop.html)`(``grid`[`%*%`](https://rdrr.io/r/base/matmult.html)[`c`](https://rdrr.io/r/base/c.html)`(``600``,``300``,``150``)``)`\
`front`` ``<-`` `[`coda_pareto`](https://wep69.github.io/agriCoDA/reference/coda_pareto.md)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``Response``=``pred``,Cost``=``cost``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``"max"``,``"min"``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(``front``$``objectives``)``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``cost``,``pred``,xlab``=``"Hypothetical cost"``,ylab``=``"Predicted response"``)`\
[`points`](https://rdrr.io/r/graphics/points.html)`(``cost``[``front``$``index``]``,``pred``[``front``$``index``]``,pch``=``19``)`

![Figure 2. Independently evaluated finite-grid Pareto set for the
hypothetical response and costs.](figures/09b-pareto.png)

Figure 2. Independently evaluated finite-grid Pareto set for the
hypothetical response and costs.

The cost vector and response are hypothetical. A real optimization
requires units and a defensible cost function. Input cost may depend on
transport, interactions and availability, not just weighted component
prices. Include uncertainty in the response surface before recommending
a mixture; the current native optimizer does not propagate coefficient
covariance or perform stochastic or continuous optimization.

**Exercises.** (1) Why does closing soil and plant blocks together
create a misleading denominator? Their totals measure different physical
wholes. (2) Compare block contributions with two weight schemes; explain
the change. (3) Compare Hellinger distance between pure mixture vertices
with Aitchison distance and explain why the latter is undefined. (4)
Show that two proportional biomass vectors have zero Aitchison distance
but different totals. (5) Explain why the sum of allometry absolute
slopes is D. (6) Construct a degree-two mixture grid and determine
whether a quadratic model is saturated for three parts. (7) Remove
infeasible candidates and check rank before fitting. (8) Select a Pareto
candidate under a justified budget and identify what empirical evidence
would be needed to recommend it.

## Function reference and independent practice recipes

The reference cards reproduce the actual 1.0.0 interfaces, documented
returns, and restrictions. Each example is independent; reference
signatures are not calls, and all 441 contrasting help examples were
executed during validation. Cross-module recipes are identified
explicitly.

### `coda_allometry()` \| Descriptive loglinear size-shape allometry

**Interface (reference, not a call):**

\
[`coda_allometry`](https://wep69.github.io/agriCoDA/reference/coda_allometry.md)`(``x``, basis ``=`` ``NULL``, total ``=`` ``1``)`\
[`predict`](https://rdrr.io/r/stats/predict.html)`(``object``, ``newdata``, ``...``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros. |
| `basis` | Named orthonormal ILR basis or NULL for default Helmert. |
| `total` | Positive closure total. |
| `object` | Fitted object of the corresponding class. |
| `newdata` | New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate. |
| `...` | Additional graphics or prediction arguments. |

**What comes back.** Coefficients, residuals and shape slopes; predict
returns relative shape.

**Interpretation and restrictions.** Regresses ILR shape on log
geometric mean size; log measurement slopes sum to D. No causal or
errors-in-variables interpretation.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``96``)``)``, ``32``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`f`` ``<-`` `[`coda_allometry`](https://wep69.github.io/agriCoDA/reference/coda_allometry.md)`(``x``)`\
[`predict`](https://rdrr.io/r/stats/predict.html)`(``f``, `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)``)`

### `coda_complete_analysis()` \| Hellinger analysis of complete compositions

**Interface (reference, not a call):**

\
[`coda_complete_analysis`](https://wep69.github.io/agriCoDA/reference/coda_complete_analysis.md)`(``x``, complete ``=`` ``FALSE``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros. |
| `complete` | TRUE explicitly declares exhaustive mutually exclusive parts. |

**What comes back.** Arithmetic mean, Hellinger distance and PCA of
square-root proportions.

**Interpretation and restrictions.** Requires explicit declaration of
mutually exclusive exhaustive parts. Square-root proportions permit
zeros; Hellinger distance is Euclidean distance between square roots
divided by sqrt(2). Not subcomposition-invariant.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``96``)``)``, ``32``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
[`coda_complete_analysis`](https://wep69.github.io/agriCoDA/reference/coda_complete_analysis.md)`(``x``, complete ``=`` ``TRUE``)``$``arithmetic_center`

### `coda_joint_analysis()` \| Descriptive multiblock RV association

**Interface (reference, not a call):**

\
[`coda_joint_analysis`](https://wep69.github.io/agriCoDA/reference/coda_joint_analysis.md)`(``x``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros. |

**What comes back.** Symmetric RV matrix.

**Interpretation and restrictions.** RV coefficient of centered block
Gram matrices, no permutation inference or causal interpretation.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``96``)``)``, ``32``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`b`` ``<-`` `[`coda_multiblock`](https://wep69.github.io/agriCoDA/reference/coda_multiblock.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``first ``=`` ``x``, second ``=`` ``x``[``, ``1``:``2``]``)``)`\
[`coda_joint_analysis`](https://wep69.github.io/agriCoDA/reference/coda_joint_analysis.md)`(``b``)``$``RV`

### `coda_mixture_design()` \| Simplex-lattice mixture candidate design

**Interface (reference, not a call):**

\
[`coda_mixture_design`](https://wep69.github.io/agriCoDA/reference/coda_mixture_design.md)`(``parts``, degree ``=`` ``2``, lower ``=`` ``NULL``, upper ``=`` ``NULL``, max_points ``=`` ``100000``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `parts` | Unique names for 2 to 50 mixture components. |
| `degree` | Positive lattice degree; regression supports degree one or two. |
| `lower` | Optional lower proportion bounds, in part order. |
| `upper` | Optional upper proportion bounds, in part order. |
| `max_points` | Maximum number of unfiltered lattice points (at most one million). |

**What comes back.** Matrix of feasible candidate proportions.

**Interpretation and restrictions.** Enumerates integer compositions of
degree divided by degree and applies component bounds. Boundary zeros
are allowed. Grid is not a randomized design or optimal design.

**Standalone help example (executed during validation).**

\
[`coda_mixture_design`](https://wep69.github.io/agriCoDA/reference/coda_mixture_design.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``, degree ``=`` ``2``)`

### `coda_mixture_regression()` \| Scheffe linear and quadratic mixture regression

**Interface (reference, not a call):**

\
[`coda_mixture_regression`](https://wep69.github.io/agriCoDA/reference/coda_mixture_regression.md)`(``x``, ``y``, degree ``=`` ``2``)`\
[`predict`](https://rdrr.io/r/stats/predict.html)`(``object``, ``newdata``, ``...``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros. |
| `y` | Finite continuous response vector aligned to the rows. |
| `degree` | Positive lattice degree; regression supports degree one or two. |
| `object` | Fitted object of the corresponding class. |
| `newdata` | New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate. |
| `...` | Additional graphics or prediction arguments. |

**What comes back.** Fitted regression with coefficients, residuals and
predict method.

**Interpretation and restrictions.** No intercept; linear parts and
optional pairwise products. Requires proportions summing to one and full
rank. Saturated designs have no residual variance estimate.

**Standalone help example (executed during validation).**

\
`g`` ``<-`` `[`coda_mixture_design`](https://wep69.github.io/agriCoDA/reference/coda_mixture_design.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``, degree ``=`` ``4``)`\
`y`` ``<-`` ``g``[``, ``1``]`` ``+`` ``2``*``g``[``, ``2``]`` ``+`` ``3``*``g``[``, ``3``]`` ``+`` ``g``[``, ``1``]``*``g``[``, ``2``]`\
[`coda_mixture_regression`](https://wep69.github.io/agriCoDA/reference/coda_mixture_regression.md)`(``g``, ``y``)``$``coefficients`

### `coda_multiblock()` \| Aligned compositional multiblock preprocessing

**Interface (reference, not a call):**

\
[`coda_multiblock`](https://wep69.github.io/agriCoDA/reference/coda_multiblock.md)`(``blocks``, weighting ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"equal_inertia"``, ``"equal"``, ``"first_singular"``)``, weights ``=`` ``NULL``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `blocks` | Named list of at least two aligned positive compositional matrices. |
| `weighting` | Rule for scaling centered blocks. |
| `weights` | Optional positive named block multipliers, in block order. |

**What comes back.** Fitted block recipe and weighted coordinates.

**Interpretation and restrictions.** Each block independently
transformed to ILR and centered. Weights optionally equalize inertia or
first singular value; numeric weights fixed by user. Assumes row
correspondence when row names absent.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``96``)``)``, ``32``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`b`` ``<-`` `[`coda_multiblock`](https://wep69.github.io/agriCoDA/reference/coda_multiblock.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``first ``=`` ``x``, second ``=`` ``x``[``, ``1``:``2``]``)``)`\
`b``$``weights`

### `coda_multiblock_pca()` \| Weighted concatenated multiblock PCA

**Interface (reference, not a call):**

\
[`coda_multiblock_pca`](https://wep69.github.io/agriCoDA/reference/coda_multiblock_pca.md)`(``x``, ncomp ``=`` ``2``)`\
[`predict`](https://rdrr.io/r/stats/predict.html)`(``object``, ``newdata``, ``...``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros. |
| `ncomp` | Positive integer number of components. |
| `object` | Fitted object of the corresponding class. |
| `newdata` | New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate. |
| `...` | Additional graphics or prediction arguments. |

**What comes back.** Scores, rotation, explained fraction and block
contributions; predict supports aligned new blocks.

**Interpretation and restrictions.** PCA on weighted concatenated ILR
coordinates. Block contribution is sum of squared global loadings within
each block. First-singular weighting is MFA-style, not a complete MFA
implementation.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``96``)``)``, ``32``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`b`` ``<-`` `[`coda_multiblock`](https://wep69.github.io/agriCoDA/reference/coda_multiblock.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``first ``=`` ``x``, second ``=`` ``x``[``, ``1``:``2``]``)``)`\
[`coda_multiblock_pca`](https://wep69.github.io/agriCoDA/reference/coda_multiblock_pca.md)`(``b``)``$``block_contribution`

### `coda_multiblock_pls()` \| Weighted multiblock PLS1

**Interface (reference, not a call):**

\
[`coda_multiblock_pls`](https://wep69.github.io/agriCoDA/reference/coda_multiblock_pls.md)`(``x``, ``y``, ncomp ``=`` ``2``)`\
[`predict`](https://rdrr.io/r/stats/predict.html)`(``object``, ``newdata``, ``...``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros. |
| `y` | Finite continuous response vector aligned to the rows. |
| `ncomp` | Positive integer number of components. |
| `object` | Fitted object of the corresponding class. |
| `newdata` | New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate. |
| `...` | Additional graphics or prediction arguments. |

**What comes back.** Fitted model with coefficients and predict method.

**Interpretation and restrictions.** Optional pls SIMPLS engine on
concatenated block coordinates for continuous response. No automatic
tuning or block-specific latent model. Fit recipe inside training folds.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``96``)``)``, ``32``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`b`` ``<-`` `[`coda_multiblock`](https://wep69.github.io/agriCoDA/reference/coda_multiblock.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``first ``=`` ``x``, second ``=`` ``x``[``, ``1``:``2``]``)``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"pls"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``f`` ``<-`` `[`coda_multiblock_pls`](https://wep69.github.io/agriCoDA/reference/coda_multiblock_pls.md)`(``b``, `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``32``)``, ncomp ``=`` ``1``)`\
`  `[`predict`](https://rdrr.io/r/stats/predict.html)`(``f``, `[`list`](https://rdrr.io/r/base/list.html)`(``first``=``x``, second``=``x``[``,``1``:``2``]``)``)`\
`}`

### `coda_optimize()` \| Optimize a mixture over a finite candidate set

**Interface (reference, not a call):**

\
[`coda_optimize`](https://wep69.github.io/agriCoDA/reference/coda_optimize.md)`(``object``, ``candidates``, direction ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"max"``, ``"min"``)``)`

**Arguments.**

| Argument     | Meaning in this interface                           |
|--------------|-----------------------------------------------------|
| `object`     | Fitted object of the corresponding class.           |
| `candidates` | Matrix of feasible mixture proportions to evaluate. |
| `direction`  | Maximize or minimize fitted response.               |

**What comes back.** Selected composition, value, ties and all candidate
values.

**Interpretation and restrictions.** Evaluates fitted response on
supplied feasible candidates. No continuous global optimality guarantee
or uncertainty adjustment.

**Standalone help example (executed during validation).**

\
`g`` ``<-`` `[`coda_mixture_design`](https://wep69.github.io/agriCoDA/reference/coda_mixture_design.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``, degree ``=`` ``4``)`\
`y`` ``<-`` ``g``[``, ``1``]`` ``+`` ``2``*``g``[``, ``2``]`` ``+`` ``3``*``g``[``, ``3``]`` ``+`` ``g``[``, ``1``]``*``g``[``, ``2``]`\
[`coda_optimize`](https://wep69.github.io/agriCoDA/reference/coda_optimize.md)`(`[`coda_mixture_regression`](https://wep69.github.io/agriCoDA/reference/coda_mixture_regression.md)`(``g``,``y``)``, ``g``)``$``composition`

### `coda_pareto()` \| Finite-candidate Pareto nondominance

**Interface (reference, not a call):**

\
[`coda_pareto`](https://wep69.github.io/agriCoDA/reference/coda_pareto.md)`(``objectives``, ``directions``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `objectives` | Finite numeric matrix of objective values; rows are candidates. |
| `directions` | Character vector of max/min directions, one per objective. |

**What comes back.** Indices, logical flags and nondominated objective
matrix.

**Interpretation and restrictions.** Retains candidates not weakly
dominated with at least one strict improvement; ties retained. Quadratic
search, maximum 10000 candidates.

**Standalone help example (executed during validation).**

\
[`coda_pareto`](https://wep69.github.io/agriCoDA/reference/coda_pareto.md)`(`[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``2``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``1``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``1``)``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``"max"``, ``"max"``)``)``$``index`

### `coda_size_shape()` \| Geometric mean size and logratio shape

**Interface (reference, not a call):**

\
[`coda_size_shape`](https://wep69.github.io/agriCoDA/reference/coda_size_shape.md)`(``x``, basis ``=`` ``NULL``, total ``=`` ``1``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros. |
| `basis` | Named orthonormal ILR basis or NULL for default Helmert. |
| `total` | Positive closure total. |

**What comes back.** Size, log size, shape, ILR and basis.

**Interpretation and restrictions.** Positive commensurable linear
measurements. Geometric mean size and relative shape separated; not
landmark-based shape analysis.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``96``)``)``, ``32``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
[`coda_size_shape`](https://wep69.github.io/agriCoDA/reference/coda_size_shape.md)`(``x``)``$``size`

### `coda_total_relative()` \| Separate total magnitude from relative composition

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

### `coda_amalgamation()` \| Amalgamate composition parts by summation

**Cross-module recipe.** Primary treatment:
[fundamentals](https://wep69.github.io/agriCoDA/articles/fundamentals.md).

**Interface (reference, not a call):**

\
[`coda_amalgamation`](https://wep69.github.io/agriCoDA/reference/coda_amalgamation.md)`(``x``,`\
`  ``groups``,`\
`  total``=``1``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data. |
| `groups` | Named list of nonempty disjoint groups partitioning all parts exactly once. |
| `total` | Positive closure total. |

**What comes back.** A closed matrix of group sums.

**Interpretation and restrictions.** Amalgamation sums amounts, not
geometric means. The groups must cover all parts. Distances need not
preserve Aitchison geometry.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``606``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``,``30``,``3``,`\
`            dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``)`\
`y`` ``<-`` `[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``/``3`\
[`coda_amalgamation`](https://wep69.github.io/agriCoDA/reference/coda_amalgamation.md)`(``x``, `[`list`](https://rdrr.io/r/base/list.html)`(``AB ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``)``, C ``=`` ``"C"``)``)`

### `coda_close()` \| Close a composition

**Cross-module recipe.** Primary treatment:
[fundamentals](https://wep69.github.io/agriCoDA/articles/fundamentals.md).

**Interface (reference, not a call):**

\
[`coda_close`](https://wep69.github.io/agriCoDA/reference/coda_close.md)`(``x``, total ``=`` ``1``)`

**Arguments.**

| Argument | Meaning in this interface                                 |
|----------|-----------------------------------------------------------|
| `x`      | Nonnegative finite numeric input or compositional object. |
| `total`  | Positive closure constant.                                |

**What comes back.** Matrix with rows summing to total, up to floating
point rounding.

**Interpretation and restrictions.** Rows are scaled by their maxima
before normalization. All-zero rows and unrepresentable underflow are
rejected.

**Standalone help example (executed during validation).**

\
[`coda_close`](https://wep69.github.io/agriCoDA/reference/coda_close.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``sand ``=`` ``50``, silt ``=`` ``30``, clay ``=`` ``20``)``)`

### `coda_center()` \| Aitchison center

**Cross-module recipe.** Primary treatment:
[fundamentals](https://wep69.github.io/agriCoDA/articles/fundamentals.md).

**Interface (reference, not a call):**

\
[`coda_center`](https://wep69.github.io/agriCoDA/reference/coda_center.md)`(``x``, total ``=`` ``1``)`

**Arguments.**

| Argument | Meaning in this interface                                |
|----------|----------------------------------------------------------|
| `x`      | Strictly positive numeric input or compositional object. |
| `total`  | Positive closure constant.                               |

**What comes back.** Named numeric vector.

**Interpretation and restrictions.** Closed componentwise geometric
means, not arithmetic mean proportions.

**Standalone help example (executed during validation).**

\
[`coda_center`](https://wep69.github.io/agriCoDA/reference/coda_center.md)`(`[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``3``, ``5``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``4``, ``3``, ``3``)``)``)`

### `coda_dist()` \| Aitchison distance

**Cross-module recipe.** Primary treatment:
[fundamentals](https://wep69.github.io/agriCoDA/articles/fundamentals.md).

**Interface (reference, not a call):**

\
[`coda_dist`](https://wep69.github.io/agriCoDA/reference/coda_dist.md)`(``x``)`

**Arguments.**

| Argument | Meaning in this interface                                |
|----------|----------------------------------------------------------|
| `x`      | Strictly positive numeric input or compositional object. |

**What comes back.** An object of class dist.

**Interpretation and restrictions.** Euclidean distances in CLR
coordinates equal Aitchison distances.

**Standalone help example (executed during validation).**

\
[`coda_dist`](https://wep69.github.io/agriCoDA/reference/coda_dist.md)`(`[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``3``, ``5``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``4``, ``3``, ``3``)``)``)`

### `coda_ilr()` \| Isometric logratio coordinates

**Cross-module recipe.** Primary treatment:
[preprocessing-transformations](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md).

**Interface (reference, not a call):**

\
[`coda_ilr`](https://wep69.github.io/agriCoDA/reference/coda_ilr.md)`(``x``, basis ``=`` ``NULL``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Strictly positive numeric input. |
| `basis` | Optional named orthonormal contrast basis; defaults to coda_basis. |

**What comes back.** Coordinate matrix with basis attribute.

**Interpretation and restrictions.** Projects CLR coordinates on an
orthonormal basis of the zero-sum hyperplane.

**Standalone help example (executed during validation).**

\
`z`` ``<-`` `[`coda_ilr`](https://wep69.github.io/agriCoDA/reference/coda_ilr.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``2``, B ``=`` ``3``, C ``=`` ``5``)``)`\
[`coda_ilr_inv`](https://wep69.github.io/agriCoDA/reference/coda_ilr_inv.md)`(``z``)`

### `coda_pca()` \| Principal component analysis in Aitchison geometry

**Cross-module recipe.** Primary treatment:
[multivariate-analysis](https://wep69.github.io/agriCoDA/articles/multivariate-analysis.md).

**Interface (reference, not a call):**

\
[`coda_pca`](https://wep69.github.io/agriCoDA/reference/coda_pca.md)`(``x``, ncomp ``=`` ``NULL``, basis ``=`` ``NULL``)`\
[`predict`](https://rdrr.io/r/stats/predict.html)`(``object``, ``newdata``, ``...``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `newdata` | New positive compositions with matching part names and order. |
| `...` | Additional backend arguments, where supported. |
| `object` | Fitted object. |
| `x` | Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly. |
| `ncomp` | Number of retained components; NULL selects the positive numerical rank where supported. |
| `basis` | Named orthonormal ILR basis, or NULL for the default Helmert basis. |

**What comes back.** A fitted agri_coda_pca object with scores, ILR
rotation, CLR part loadings, eigenvalues, variance fractions and fitted
transform.

**Interpretation and restrictions.** Covariance PCA of unscaled ILR
coordinates. Eigenvalues and fitted subspaces are invariant to
orthonormal basis changes, up to numerical precision and tied axes. The
sign of an axis is arbitrary. Predict on new compositions with
predict(object, newdata).

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``17``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
[`coda_pca`](https://wep69.github.io/agriCoDA/reference/coda_pca.md)`(``x``)`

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

### `coda_report()` \| Export explicitly selected analytical results

**Cross-module recipe.** Primary treatment:
[release-validation](https://wep69.github.io/agriCoDA/articles/release-validation.md).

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
- NIST/SEMATECH. Simplex-lattice designs (technical reference).
  <https://www.itl.nist.gov/div898/handbook/pri/section5/pri542.htm>
- multiblock package reference manual.
  <https://CRAN.R-project.org/package=multiblock>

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
· [Real-data case studies: botanical morphometry and agricultural
soils](https://wep69.github.io/agriCoDA/articles/real-cases.md) ·
[Scientific validation, diagnostics and reproducible
reporting](https://wep69.github.io/agriCoDA/articles/release-validation.md)
