# Foundations and Aitchison geometry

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

**Learning level:** Beginner to intermediate.

**Learning objectives**

- Define the scientific whole and original measurement scale.
- Calculate closure, logratios, centers, distances and variation by hand
  and in R.
- Distinguish subcomposition, amalgamation and physical mixing.
- Interpret ternary plots without confusing barycentric and Aitchison
  distances.

## 1. Start with a scientific whole, not a column sum

A composition describes relative information among parts of a defined
whole. The three fractions of a soil texture measurement, sand, silt and
clay, are a natural example. The mass of roots, stems and leaves can
also define a composition if the investigation is about biomass
allocation. The total dry mass is then a separate scientific variable. A
list of arbitrary laboratory variables is not a composition merely
because software can normalize it. Before applying closure, check that
the units are commensurable, that each part has an interpretable
relationship to the others, and that the relative question is
meaningful.

Imagine two plants with leaf, stem and root masses of (50, 30, 20) g and
(100, 60, 40) g. Both allocate half of their measured biomass to leaves,
but the second plant has twice the total biomass. A relative analysis
considers them identical. An analysis of absolute growth does not.
Neither conclusion is wrong; the estimands differ. If total biomass and
allocation both matter, retain both rather than claiming a compositional
analysis is a complete analysis of productivity.

For a positive vector $`x=(x_1,\ldots,x_D)^\top`$, closure to a total
$`\kappa>0`$ is

``` math
\mathcal C_\kappa(x)_j=\kappa\frac{x_j}{\sum_{k=1}^D x_k}.
```

For $`x=(20,12,8)`$ g, the sum is 40 g and closure to 100 gives
(50,30,20) percent. Multiplying the vector by five does not change the
closure. The operation is idempotent at the same total. A vector of
nonnegative parts with at least one positive part can be closed, but an
ordinary logratio requires every participating part to be positive. This
distinction is essential at the boundary of the simplex.

## 2. A small reproducible soil example

The four rows distributed as `soil_texture_example.csv` are synthetic
and intended for demonstration, not a sample of a particular farm. The
`site` identifier is not a part. Keep it as metadata. Read the file
using [`system.file()`](https://rdrr.io/r/base/system.file.html) so that
the script can be run from an arbitrary working directory after
installation.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`agriCoDA`](https://wep69.github.io/agriCoDA/)`)`\
`d`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"extdata"``, ``"soil_texture_example.csv"``, package ``=`` ``"agriCoDA"``)``)`\
`parts`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"sand"``, ``"silt"``, ``"clay"``)`\
`x`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``d``[``parts``]``)`\
`obj`` ``<-`` `[`coda_data`](https://wep69.github.io/agriCoDA/reference/coda_data.md)`(``d``, parts ``=`` ``parts``, units ``=`` ``"%"``, total ``=`` ``100``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``obj``$``original_total``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``obj``$``metadata``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_audit`](https://wep69.github.io/agriCoDA/reference/coda_audit.md)`(``obj``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_close`](https://wep69.github.io/agriCoDA/reference/coda_close.md)`(``x``, total ``=`` ``1``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``obj``$``composition``)`` ``-`` ``100``)`` ``<`` ``1e-10``)``)`

| Site | Sand (%) | Silt (%) | Clay (%) | Interpretation before modeling |
|------|---------:|---------:|---------:|--------------------------------|
| A    |       50 |       30 |       20 | Intermediate sand fraction     |
| B    |       40 |       35 |       25 | Higher fines fraction than A   |
| C    |       70 |       20 |       10 | Sand-rich example              |
| D    |       25 |       35 |       40 | Clay-rich example              |

These are recorded values of a teaching file, not fitted means. With
only four artificial rows, neither population inference nor a soil
classification claim is warranted. Texture classes require an
independently chosen classification system and its thresholds. The point
of the table is to connect operations to known quantities, while
retaining row identifiers for subsequent checks.

![Figure 1. Barycentric positions of the four frozen synthetic soil
samples. Independent reference drawing; not output from the R
package.](figures/01-ternary.png)

Figure 1. Barycentric positions of the four frozen synthetic soil
samples. Independent reference drawing; not output from the R package.

The three vertices denote pure sand, pure silt and pure clay. A point
moves toward a vertex as the corresponding fraction rises. A straight
Euclidean segment in the triangle is not generally an Aitchison
geodesic. Do not use physical distance on the printed triangle as an
inferential distance. Use the plot to inspect the spread and the
mathematical geometry to compare samples.

\
[`coda_ternary`](https://wep69.github.io/agriCoDA/reference/coda_ternary.md)`(``obj``, main ``=`` ``"Four synthetic soil texture samples"``)`

## 3. Derive logratios by hand

For parts $`x_j`$ and $`x_k`$, $`\log(x_j/x_k)=\log x_j-\log x_k`$. The
ratio is unchanged by a common multiplication, including a change from
grams to milligrams applied to every part. The log maps a multiplicative
factor to an additive difference. A doubling of a ratio produces
$`\log 2`$; halving produces $`-\log 2`$. For soil A, sand to clay is
$`2.5`$ and its natural log is approximately 0.9163. For soil C, the
same ratio is $`7`$ and its natural log is about 1.9459. The difference
is $`\log(7/2.5)`$, not the difference in sand percentages alone.

The geometric mean is $`g(x)=\exp(D^{-1}\sum_j\log x_j)`$. For
(50,30,20), it is approximately 31.0723. The centered logratio is

``` math
\operatorname{clr}(x)_j=\log x_j-\frac1D\sum_k\log x_k.
```

The coordinates for A are approximately (0.4757, -0.0351, -0.4406).
Their sum is zero by construction; hence a CLR covariance matrix in
$`D`$ coordinates has rank at most $`D-1`$. A method that needs an
invertible covariance matrix should use ILR or a justified
regularization rather than inverting an ordinary CLR covariance matrix.
A positive CLR value means above the geometric mean of the parts, not
above a physical critical concentration.

The isometric logratio uses an orthonormal basis $`V`$ for the zero-sum
hyperplane, $`V^\top V=I`$ and $`V^\top\mathbf1=0`$. For the package’s
Helmert convention the first two coordinates of a three-part composition
can be written

``` math
z_1=\frac{\log(x_1/x_2)}{\sqrt2},\qquad z_2=\sqrt{\frac23}\log\frac{\sqrt{x_1x_2}}{x_3}.
```

For A, $`z_1\approx0.3612`$ and $`z_2\approx0.5396`$. These values are
independent hand calculations rounded for teaching. Signs or axes can
differ in another orthonormal convention. The inverse is
$`\mathcal C_\kappa\{\exp(Vz)\}`$, which produces a positive
composition. The default logarithm is natural.

\
`z`` ``<-`` `[`coda_ilr`](https://wep69.github.io/agriCoDA/reference/coda_ilr.md)`(``x``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_clr`](https://wep69.github.io/agriCoDA/reference/coda_clr.md)`(``x``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``z``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_ilr_inv`](https://wep69.github.io/agriCoDA/reference/coda_ilr_inv.md)`(``z``, total ``=`` ``100``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`unname`](https://rdrr.io/r/base/unname.html)`(`[`coda_ilr_inv`](https://wep69.github.io/agriCoDA/reference/coda_ilr_inv.md)`(``z``, total ``=`` ``100``)``)``, `[`unname`](https://rdrr.io/r/base/unname.html)`(`[`coda_close`](https://wep69.github.io/agriCoDA/reference/coda_close.md)`(``x``, total ``=`` ``100``)``)``, check.attributes ``=`` ``FALSE``)``)``)`

## 4. Distance and variation describe relations

The Aitchison distance is the Euclidean distance between CLR vectors.
Equivalently,
$`d_A(x,y)=\|\operatorname{ilr}(x)-\operatorname{ilr}(y)\|_2`$. A
Euclidean difference between percentage vectors is a different metric.
In particular, equal absolute percentage changes can represent unequal
proportional changes. Moving from 1 to 2 percent doubles a part, while
moving from 50 to 51 percent barely changes its relative abundance.
Aitchison geometry responds to ratios, which may be scientifically
appropriate when these multiplicative changes matter.

The center of $`n`$ positive compositions is the closed vector of
partwise geometric means:

``` math
\operatorname{cen}(X)=\mathcal C_\kappa\left(\exp\left[n^{-1}\sum_i\log x_i\right]\right).
```

It is the minimizer of summed squared Aitchison distances. It need not
equal the vector of arithmetic mean proportions. The latter answers a
different question, e.g., the expected share of a uniformly sampled
unit. For an aggregation of physical material, one may instead need a
total-weighted sum of parts. For a treatment contrast in a Gaussian ILR
model, the inverse of an average linear predictor is a conditional
compositional center. These distinctions will recur in the experiment
and uncertainty vignettes.

The variation matrix $`T_{jk}=\operatorname{Var}\{\log(X_j/X_k)\}`$
describes the sample variation of each pairwise relationship. Its
diagonal is zero and it is symmetric. The total variation is
$`(2D)^{-1}\sum_{j,k}T_{jk}`$, equivalently the trace of the ILR sample
covariance. A small $`T_{jk}`$ indicates a relatively stable ratio, not
necessarily stable absolute amounts. If both components rise together by
a large common factor their ratio may remain almost constant.
Conversely, high variation can reflect a variable denominator or
numerator or both; the matrix alone cannot identify a causal source.

\
`ed`` ``<-`` `[`coda_eda`](https://wep69.github.io/agriCoDA/reference/coda_eda.md)`(``obj``, total ``=`` ``100``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``ed``$``center``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``ed``$``variation``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``ed``$``total_variation``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``ed``$``distance``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`isTRUE`](https://rdrr.io/r/base/Logic.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(`[`coda_dist`](https://wep69.github.io/agriCoDA/reference/coda_dist.md)`(``obj``)``)``, `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``z``)``)``, check.attributes ``=`` ``FALSE``)``)``)`

Review the variation table before fitting PCA. If almost all ratios are
constant, the effective sample covariance can be rank deficient.
Numerical roundoff in a near-constant dataset is not evidence of a
second meaningful dimension. Conversely, high total variation may be
caused by a few unusual but valid samples. Inspect raw data before
requesting a resistant covariance estimator.

## 5. Operations in the simplex

Perturbation is componentwise multiplication followed by closure:
$`x\oplus y=\mathcal C(x_1y_1,\ldots,x_Dy_D)`$. It is addition in
logratio coordinates. Powering is
$`a\odot x=\mathcal C(x_1^a,\ldots,x_D^a)`$ and corresponds to scalar
multiplication. The identity composition has equal parts; power zero
gives this identity, while power minus one reverses the logratios. These
algebraic operations require positive inputs and should not be confused
with ordinary addition or dilution of a physical mixture.

For A, doubling only its sand amount leads to closure of (100,30,20), or
(66.67,20,13.33) percent. The silt-to-clay ratio remains 1.5 even though
both percentages decline. This is a useful way to construct a relative
scenario for a fitted model. It is not a physical intervention
prescription: feasible changes may be constrained by agronomy, cost,
conservation of mass or the measurement process.

![Figure 2. Exact closure after multiplying the sand part by a factor.
The silt/clay ratio stays constant.](figures/01b-perturbation.png)

Figure 2. Exact closure after multiplying the sand part by a factor. The
silt/clay ratio stays constant.

A subcomposition retains selected parts and recloses them. A
subcomposition of sand and clay for A is (71.43,28.57) percent, and the
sand/clay ratio remains 2.5. An amalgamation adds parts within groups
before closure, for example silt plus clay as a single fines component.
The two operations answer different scientific questions. The ratio of
sand to the sum of fines is not generally equivalent to the ratio of
sand to the geometric mean of silt and clay. Amalgamation loses
information about the ratio among the grouped parts. Do not claim an
amalgamation is isometric unless it is separately demonstrated for the
relevant data.

\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_perturb`](https://wep69.github.io/agriCoDA/reference/coda_perturb.md)`(``x``, `[`c`](https://rdrr.io/r/base/c.html)`(``sand ``=`` ``2``, silt ``=`` ``1``, clay ``=`` ``1``)``, total ``=`` ``100``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_power`](https://wep69.github.io/agriCoDA/reference/coda_power.md)`(``x``, ``0``, total ``=`` ``100``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_subcomposition`](https://wep69.github.io/agriCoDA/reference/coda_subcomposition.md)`(``x``, `[`c`](https://rdrr.io/r/base/c.html)`(``"sand"``, ``"clay"``)``, total ``=`` ``100``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_amalgamation`](https://wep69.github.io/agriCoDA/reference/coda_amalgamation.md)`(``x``, `[`list`](https://rdrr.io/r/base/list.html)`(``coarse ``=`` ``"sand"``, fines ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"silt"``, ``"clay"``)``)``, total ``=`` ``100``)``)`

## 6. Interpretation and classroom investigation

Compare site A with site C. A high sand fraction can occur because more
sand was measured or because less of the other material was measured. A
texture fraction cannot establish which absolute mechanism operated.
Record the sample mass and sampling protocol before drawing a process
conclusion. In a classroom, have students compute the sand/clay logratio
for each row, then ask them to repeat the calculation after changing the
total from 100 to 1. The logratios must agree up to numerical precision.

**Exercise 1.** Close (12, 6, 2) to 100, then close (120,60,20). Explain
the agreement. Solution: both are (60,30,10); their ratio information is
identical. Their absolute totals, 20 and 200, are not.

**Exercise 2.** Compare ratios of (40,30,30) and (50,25,25). What is
preserved by the perturbation that multiplies the first part by 1.5? The
silt/clay ratio remains one. Closure of (60,30,30) gives (50,25,25), so
this perturbation produces the second composition exactly.

**Exercise 3.** Why can a correlation between raw percentages be
misleading? The constant-sum constraint requires changes to be
coordinated. A pair of declining percentages may be induced by a third
increasing percentage, even when their absolute quantities are
independent. Calculate a variation matrix and interpret ratios instead
of assuming ordinary percentage correlations reveal physical
interactions.

**Exercise 4.** Suppose a sample has a reported zero clay fraction. Is
[`coda_close()`](https://wep69.github.io/agriCoDA/reference/coda_close.md)
enough to prepare it for PCA? No. Closure accepts a boundary zero, but
logratio PCA requires strictly positive parts. Determine whether the
zero is structural, censored or due to sampling before selecting an
analysis. See the next vignette.

**Reporting model.** In a real study, report the measured units,
definition of the whole, original totals if relevant, zero mechanism and
treatment, metric, number of observations, and why a center or distance
on relative information answers the question. Include actual points in a
ternary display, identify whether a summary is descriptive, and avoid
treating a reference plot as proof of an agronomic effect.

## Function reference and independent practice recipes

The reference cards reproduce the actual 1.0.0 interfaces, documented
returns, and restrictions. Each example is independent; reference
signatures are not calls, and all 441 contrasting help examples were
executed during validation. Cross-module recipes are identified
explicitly.

### `coda_amalgamation()` \| Amalgamate composition parts by summation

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

### `coda_audit()` \| Audit compositional input

**Interface (reference, not a call):**

\
[`coda_audit`](https://wep69.github.io/agriCoDA/reference/coda_audit.md)`(``x``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix, vector, numeric data frame or compositional object. |

**What comes back.** A list with counts of missing, infinite, negative
and zero values, original totals and logratio readiness.

**Interpretation and restrictions.** Inspects observed data, not closed
values, for a compositional object. Does not infer the mechanism of
zeros or verify scientific suitability.

**Standalone help example (executed during validation).**

\
[`coda_audit`](https://wep69.github.io/agriCoDA/reference/coda_audit.md)`(`[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``3``, ``0``, ``7``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``NA``, ``8``)``)``)`

### `coda_center()` \| Aitchison center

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

### `coda_close()` \| Close a composition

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

### `coda_clr()` \| Centered logratio coordinates

**Interface (reference, not a call):**

\
[`coda_clr`](https://wep69.github.io/agriCoDA/reference/coda_clr.md)`(``x``)`

**Arguments.**

| Argument | Meaning in this interface                                       |
|----------|-----------------------------------------------------------------|
| `x`      | Strictly positive finite numeric input or compositional object. |

**What comes back.** Matrix of CLR coordinates.

**Interpretation and restrictions.** Subtracts each row mean of log
parts. The coordinate sum is zero; the covariance is singular.

**Standalone help example (executed during validation).**

\
[`coda_clr`](https://wep69.github.io/agriCoDA/reference/coda_clr.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``2``, B ``=`` ``3``, C ``=`` ``5``)``)`

### `coda_clr_inv()` \| Inverse centered logratio

**Interface (reference, not a call):**

\
[`coda_clr_inv`](https://wep69.github.io/agriCoDA/reference/coda_clr_inv.md)`(``z``, total ``=`` ``1``, tol ``=`` ``1e-8``)`

**Arguments.**

| Argument | Meaning in this interface                        |
|----------|--------------------------------------------------|
| `z`      | Numeric CLR matrix or vector with zero-sum rows. |
| `total`  | Positive closure constant.                       |
| `tol`    | Relative tolerance for zero-sum constraint.      |

**What comes back.** Positive closed matrix.

**Interpretation and restrictions.** Uses a stabilized exponential
normalization. Invalid coordinates and unrepresentable numerical ranges
are rejected.

**Standalone help example (executed during validation).**

\
`z`` ``<-`` `[`coda_clr`](https://wep69.github.io/agriCoDA/reference/coda_clr.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``2``, B ``=`` ``3``, C ``=`` ``5``)``)`\
[`coda_clr_inv`](https://wep69.github.io/agriCoDA/reference/coda_clr_inv.md)`(``z``)`

### `coda_data()` \| Construct a compositional data object

**Interface (reference, not a call):**

\
[`coda_data`](https://wep69.github.io/agriCoDA/reference/coda_data.md)`(``data``, parts ``=`` ``NULL``, units ``=`` ``NULL``, total ``=`` ``1``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `data` | Numeric matrix, named numeric vector or data frame. |
| `parts` | Character vector of selected part columns; other columns are retained as metadata. |
| `units` | Optional common physical unit; no conversion is performed. |
| `total` | Positive closure constant. |

**What comes back.** An S3 agri_coda_data list containing original
measurements, original totals, closed composition, part names, metadata
and audit information.

**Interpretation and restrictions.** Preserves the measured scale before
closure. Nonnegative finite values and at least two parts are required.
Missing values and all-zero rows are rejected. Zeros are retained, not
imputed. Units and scientific relevance of ratios must be established by
the user.

**Standalone help example (executed during validation).**

\
`x`` ``<-`` `[`coda_data`](https://wep69.github.io/agriCoDA/reference/coda_data.md)`(`[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``site ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``)``, sand ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``50``, ``40``)``,`\
`  silt ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``30``, ``35``)``, clay ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``20``, ``25``)``)``,`\
`  parts ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"sand"``, ``"silt"``, ``"clay"``)``, units ``=`` ``"%"``, total ``=`` ``100``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``x``)`

### `coda_dist()` \| Aitchison distance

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

### `coda_eda()` \| Exploratory compositional summaries

**Interface (reference, not a call):**

\
[`coda_eda`](https://wep69.github.io/agriCoDA/reference/coda_eda.md)`(``x``, total ``=`` ``1``)`

**Arguments.**

| Argument | Meaning in this interface                              |
|----------|--------------------------------------------------------|
| `x`      | Positive numeric input with at least two observations. |
| `total`  | Closure constant for reported center.                  |

**What comes back.** S3 agri_coda_eda list with audit, center, variation
matrix, total variation, ILR coordinates and distances.

**Interpretation and restrictions.** Provides descriptive statistics
only. Distance matrix uses quadratic memory in sample size.

**Standalone help example (executed during validation).**

\
`e`` ``<-`` `[`coda_eda`](https://wep69.github.io/agriCoDA/reference/coda_eda.md)`(`[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``3``, ``5``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``4``, ``3``, ``3``)``)``)`\
`e``$``center`

### `coda_perturb()` \| Aitchison perturbation

**Interface (reference, not a call):**

\
[`coda_perturb`](https://wep69.github.io/agriCoDA/reference/coda_perturb.md)`(``x``, ``y``, total ``=`` ``1``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Strictly positive numeric input. |
| `y` | Positive input with identical part names and order; one row or matching rows. |
| `total` | Positive closure constant. |

**What comes back.** Closed matrix of elementwise products.

**Interpretation and restrictions.** Computed in log space. A single row
of y may be applied to all rows of x; multirow inputs require matching
row names.

**Standalone help example (executed during validation).**

\
[`coda_perturb`](https://wep69.github.io/agriCoDA/reference/coda_perturb.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``2``, B ``=`` ``3``, C ``=`` ``5``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``1``, B ``=`` ``2``, C ``=`` ``1``)``)`

### `coda_power()` \| Aitchison powering

**Interface (reference, not a call):**

\
[`coda_power`](https://wep69.github.io/agriCoDA/reference/coda_power.md)`(``x``, ``alpha``, total ``=`` ``1``)`

**Arguments.**

| Argument | Meaning in this interface        |
|----------|----------------------------------|
| `x`      | Strictly positive numeric input. |
| `alpha`  | Finite real scalar exponent.     |
| `total`  | Positive closure constant.       |

**What comes back.** Closed matrix of component powers.

**Interpretation and restrictions.** Computed using scaled CLR
coordinates, with stabilized inversion.

**Standalone help example (executed during validation).**

\
[`coda_power`](https://wep69.github.io/agriCoDA/reference/coda_power.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``2``, B ``=`` ``3``, C ``=`` ``5``)``, ``0.5``)`

### `coda_subcomposition()` \| Extract a subcomposition

**Interface (reference, not a call):**

\
[`coda_subcomposition`](https://wep69.github.io/agriCoDA/reference/coda_subcomposition.md)`(``x``, ``parts``, total ``=`` ``1``)`

**Arguments.**

| Argument | Meaning in this interface                                    |
|----------|--------------------------------------------------------------|
| `x`      | Nonnegative finite numeric input or compositional object.    |
| `parts`  | At least two distinct observed part names, in desired order. |
| `total`  | Positive closure constant.                                   |

**What comes back.** Closed numeric matrix of selected parts.

**Interpretation and restrictions.** Subcomposition uses selected parts
only. All-zero selected rows are rejected.

**Standalone help example (executed during validation).**

\
[`coda_subcomposition`](https://wep69.github.io/agriCoDA/reference/coda_subcomposition.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``2``, B ``=`` ``3``, C ``=`` ``5``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"C"``)``)`

### `coda_ternary()` \| Plot a three-part composition

**Interface (reference, not a call):**

\
[`coda_ternary`](https://wep69.github.io/agriCoDA/reference/coda_ternary.md)`(``x``, col ``=`` ``"#246B52"``, pch ``=`` ``19``, main ``=`` ``"Ternary composition"``, ``...``)`

**Arguments.**

| Argument | Meaning in this interface                           |
|----------|-----------------------------------------------------|
| `x`      | Nonnegative numeric input with exactly three parts. |
| `col`    | Point color(s).                                     |
| `pch`    | Point symbol(s).                                    |
| `main`   | Plot title.                                         |
| `...`    | Additional arguments passed to graphics::points.    |

**What comes back.** Invisibly returns two-dimensional plotting
coordinates.

**Interpretation and restrictions.** First part is left vertex, second
right vertex, third top vertex. Boundary zeros are permitted. This is a
barycentric plot, not an Aitchison isometric map.

**Standalone help example (executed during validation).**

\
[`coda_ternary`](https://wep69.github.io/agriCoDA/reference/coda_ternary.md)`(`[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``sand ``=`` ``50``, silt ``=`` ``30``, clay ``=`` ``20``)``,`\
`  `[`c`](https://rdrr.io/r/base/c.html)`(``sand ``=`` ``40``, silt ``=`` ``35``, clay ``=`` ``25``)``)``)`

### `coda_total_variation()` \| Total compositional variation

**Interface (reference, not a call):**

\
[`coda_total_variation`](https://wep69.github.io/agriCoDA/reference/coda_total_variation.md)`(``x``)`

**Arguments.**

| Argument | Meaning in this interface                                       |
|----------|-----------------------------------------------------------------|
| `x`      | Strictly positive numeric input with at least two observations. |

**What comes back.** Scalar total sample variation.

**Interpretation and restrictions.** Equals the trace of the CLR
covariance and the sum of the variation matrix divided by twice the
number of parts.

**Standalone help example (executed during validation).**

\
[`coda_total_variation`](https://wep69.github.io/agriCoDA/reference/coda_total_variation.md)`(`[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``3``, ``5``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``4``, ``3``, ``3``)``)``)`

### `coda_variation()` \| Logratio variation matrix

**Interface (reference, not a call):**

\
[`coda_variation`](https://wep69.github.io/agriCoDA/reference/coda_variation.md)`(``x``)`

**Arguments.**

| Argument | Meaning in this interface                                       |
|----------|-----------------------------------------------------------------|
| `x`      | Strictly positive numeric input with at least two observations. |

**What comes back.** Symmetric matrix of sample variances of pairwise
logratios.

**Interpretation and restrictions.** The diagonal is zero. Sample
variances use n-1.

**Standalone help example (executed during validation).**

\
[`coda_variation`](https://wep69.github.io/agriCoDA/reference/coda_variation.md)`(`[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``2``, ``3``, ``5``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``4``, ``3``, ``3``)``)``)`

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

### `coda_size_shape()` \| Geometric mean size and logratio shape

**Cross-module recipe.** Primary treatment:
[multiblock-mixtures](https://wep69.github.io/agriCoDA/articles/multiblock-mixtures.md).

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

### `coda_complete_analysis()` \| Hellinger analysis of complete compositions

**Cross-module recipe.** Primary treatment:
[multiblock-mixtures](https://wep69.github.io/agriCoDA/articles/multiblock-mixtures.md).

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

### `coda_basis()` \| Construct an orthonormal Helmert basis

**Cross-module recipe.** Primary treatment:
[preprocessing-transformations](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md).

**Interface (reference, not a call):**

\
[`coda_basis`](https://wep69.github.io/agriCoDA/reference/coda_basis.md)`(``parts``)`

**Arguments.**

| Argument | Meaning in this interface                           |
|----------|-----------------------------------------------------|
| `parts`  | Character vector of at least two unique part names. |

**What comes back.** Named D by (D-1) matrix.

**Interpretation and restrictions.** Column k contrasts the first k
parts positively against part k+1. Other orthonormal bases can be
supplied to ILR.

**Standalone help example (executed during validation).**

\
`v`` ``<-`` `[`coda_basis`](https://wep69.github.io/agriCoDA/reference/coda_basis.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)`\
[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``v``)`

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

### `coda_ilr_inv()` \| Inverse isometric logratio

**Cross-module recipe.** Primary treatment:
[preprocessing-transformations](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md).

**Interface (reference, not a call):**

\
[`coda_ilr_inv`](https://wep69.github.io/agriCoDA/reference/coda_ilr_inv.md)`(``z``, basis ``=`` `[`attr`](https://rdrr.io/r/base/attr.html)`(``z``, ``"basis"``)``, total ``=`` ``1``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `z` | Named ILR coordinate matrix or named vector. |
| `basis` | Basis from the original transformation; supplied explicitly if attributes are lost. |
| `total` | Positive closure constant. |

**What comes back.** Closed positive matrix with original part names.

**Interpretation and restrictions.** Requires exact correspondence
between coordinate names and basis columns.

**Standalone help example (executed during validation).**

\
`z`` ``<-`` `[`coda_ilr`](https://wep69.github.io/agriCoDA/reference/coda_ilr.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``2``, B ``=`` ``3``, C ``=`` ``5``)``)`\
[`coda_ilr_inv`](https://wep69.github.io/agriCoDA/reference/coda_ilr_inv.md)`(``z``)`

### `coda_alr()` \| Additive logratio coordinates

**Cross-module recipe.** Primary treatment:
[preprocessing-transformations](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md).

**Interface (reference, not a call):**

\
[`coda_alr`](https://wep69.github.io/agriCoDA/reference/coda_alr.md)`(``x``, ``denominator``)`

**Arguments.**

| Argument      | Meaning in this interface        |
|---------------|----------------------------------|
| `x`           | Strictly positive numeric input. |
| `denominator` | Name of reference part.          |

**What comes back.** Numeric matrix with denominator and part-order
attributes.

**Interpretation and restrictions.** Log ratios of each nonreference
part to the denominator. Not generally isometric.

**Standalone help example (executed during validation).**

\
`z`` ``<-`` `[`coda_alr`](https://wep69.github.io/agriCoDA/reference/coda_alr.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``2``, B ``=`` ``3``, C ``=`` ``5``)``, ``"C"``)`\
[`coda_alr_inv`](https://wep69.github.io/agriCoDA/reference/coda_alr_inv.md)`(``z``)`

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

### `coda_inverse()` \| Invert a fitted transformation

**Cross-module recipe.** Primary treatment:
[preprocessing-transformations](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md).

**Interface (reference, not a call):**

\
[`coda_inverse`](https://wep69.github.io/agriCoDA/reference/coda_inverse.md)`(``object``, z ``=`` ``object``$``coordinates``, total ``=`` ``object``$``total``)`

**Arguments.**

| Argument | Meaning in this interface                              |
|----------|--------------------------------------------------------|
| `object` | Fitted agri_coda_transform object.                     |
| `z`      | Coordinates with exactly matching names and order.     |
| `total`  | Positive closure constant, default from specification. |

**What comes back.** Closed composition matrix.

**Interpretation and restrictions.** Supports CLR, ALR, ILR, weighted
CLR and ILR, alpha and ChiPower. Rejects coordinates outside supported
inverse domains. PLR inversion is intentionally unavailable.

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

### `coda_transform_benchmark()` \| Compare candidate compositional transformations

**Cross-module recipe.** Primary treatment:
[preprocessing-transformations](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md).

**Interface (reference, not a call):**

\
[`coda_transform_benchmark`](https://wep69.github.io/agriCoDA/reference/coda_transform_benchmark.md)`(``x``, methods ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"ilr"``,``"clr"``,``"alr"``,``"alpha"``,``"chipower"``)``,`\
`  powers ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0.25``,``0.5``,``1``)``, weights ``=`` ``NULL``, reference ``=`` ``NULL``, denominator ``=`` ``NULL``)`

**Arguments.**

| Argument      | Meaning in this interface                                  |
|---------------|------------------------------------------------------------|
| `x`           | Compositions, possibly containing zeros.                   |
| `methods`     | Unique supported method names.                             |
| `powers`      | Distinct candidate powers for alpha and ChiPower.          |
| `weights`     | Named positive part weights for weighted methods.          |
| `reference`   | Matched positive reference; mandatory if x contains zeros. |
| `denominator` | ALR reference name; selected on positive inputs if NULL.   |

**What comes back.** Ranking with per-candidate status, fitted
transforms, and reference description.

**Interpretation and restrictions.** In-sample descriptive comparison.
Errors are retained; no silent imputation or predictive selection.
Weighted CLR uses the weighted metric.

**Standalone help example (executed during validation).**

\
`x`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``3``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``3``,``1``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``4``,``2``,``3``)``)`\
[`coda_transform_benchmark`](https://wep69.github.io/agriCoDA/reference/coda_transform_benchmark.md)`(``x``)``$``ranking`

### `coda_weighted_clr()` \| Weighted centered logratios

**Cross-module recipe.** Primary treatment:
[preprocessing-transformations](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md).

**Interface (reference, not a call):**

\
[`coda_weighted_clr`](https://wep69.github.io/agriCoDA/reference/coda_weighted_clr.md)`(``x``, ``weights``)`

**Arguments.**

| Argument  | Meaning in this interface                                  |
|-----------|------------------------------------------------------------|
| `x`       | Positive compositions.                                     |
| `weights` | Positive named weights in part order; normalized to sum D. |

**What comes back.** Weighted centered logratio matrix with weights
attribute.

**Interpretation and restrictions.** Subtracts weighted mean log
abundance. For weighted Euclidean distance multiply columns by square
roots of weights. Equal weights recover CLR.

**Standalone help example (executed during validation).**

\
[`coda_weighted_clr`](https://wep69.github.io/agriCoDA/reference/coda_weighted_clr.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A``=``1``,B``=``2``,C``=``4``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``A``=``1``,B``=``2``,C``=``1``)``)`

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

## Where to go next

[Main
tutorial](https://wep69.github.io/agriCoDA/articles/foundations-to-advanced-tutorial.md)
· [Zeros, censoring, logratios and alternative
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
· [Multiblock analysis, size-shape and mixture
experiments](https://wep69.github.io/agriCoDA/articles/multiblock-mixtures.md)
· [Real-data case studies: botanical morphometry and agricultural
soils](https://wep69.github.io/agriCoDA/articles/real-cases.md) ·
[Scientific validation, diagnostics and reproducible
reporting](https://wep69.github.io/agriCoDA/articles/release-validation.md)
