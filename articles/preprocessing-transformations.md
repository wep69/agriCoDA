# Zeros, censoring, logratios and alternative geometry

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

- Classify zeros and missing observations before replacement.
- Compare CLR, ALR, ILR, PLR, power and weighted representations.
- Construct orthonormal balances and preserve a fitted transformation.
- Assess sensitivity to explicit choices of replacement and geometry.

## 1. A zero is a scientific observation, not a numerical inconvenience

A logarithm cannot be evaluated at zero, but replacing every zero by a
small arbitrary number is not a defensible universal solution. A soil
laboratory can record zero because a concentration lies below a
reporting limit. A sequencing table can record zero because a rare taxon
was not sampled. A material can be absent by definition, for example a
pure mixture vertex. The three mechanisms do not have the same meaning.
A missing measurement is different again: no numerical value was
observed. The distinction must be established from the measurement
protocol and the scientific definition of the parts, not inferred solely
from a histogram of zeros.

The native zero replacement routines handle declared rounded or sampling
zeros as deterministic sensitivity preprocessing. Structural zeros are
explicitly outside that replacement model. An appropriate
subcomposition, stratification by support, or a different statistical
family may be needed. For an exhaustive composition with genuine
boundary zeros, the Hellinger analysis described in the multiblock
vignette may be useful, but it answers a different geometric question.
For integer counts with meaningful totals, a multinomial model can
retain sampling zeros. Never add a pseudocount only to make a particular
p-value available.

A useful audit records the number of zeros per row and per part, the
original measured totals, the limit of detection in the original unit,
the source of missing observations, and whether any part is absent in
the entire training dataset. All-zero rows cannot be closed. Infinite
values, negative quantities, ambiguous units and duplicate component
names require clarification before model fitting. A numeric audit
identifies symptoms; it cannot establish that the chosen mechanism is
scientifically true.

## 2. Multiplicative replacement and sensitivity

Let $`p`$ be the closure of a nonnegative vector to one, with $`k`$ zero
entries. For a declared replacement fraction $`\delta>0`$ with
$`k\delta<1`$, the native method sets $`p_j^*=\delta`$ for zeros and
$`p_j^*=(1-k\delta)p_j`$ for observed positive entries. The new vector
sums to one. Importantly, the ratio of any two originally positive parts
remains unchanged. For (2,0,3) with one zero and $`\delta=0.01`$,
closure initially gives (0.4,0,0.6), then replacement gives
(0.396,0.01,0.594). The ratio A/C is still 2/3, but A/B now depends on
the selected value of $`\delta`$. It is not a newly observed
measurement.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`agriCoDA`](https://wep69.github.io/agriCoDA/)`)`\
`x`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``2``, B ``=`` ``0``, C ``=`` ``3``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``4``, B ``=`` ``1``, C ``=`` ``3``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``1``, B ``=`` ``4``, C ``=`` ``8``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``3``, B ``=`` ``2``, C ``=`` ``1``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_zero_audit`](https://wep69.github.io/agriCoDA/reference/coda_zero_audit.md)`(``x``)``)`\
`a`` ``<-`` `[`coda_zero_replace`](https://wep69.github.io/agriCoDA/reference/coda_zero_replace.md)`(``x``, delta ``=`` ``.01``, mechanism ``=`` ``"rounded"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``a``$``composition``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``a``$``changed``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_audit`](https://wep69.github.io/agriCoDA/reference/coda_audit.md)`(``a``)``)`\
`s`` ``<-`` `[`coda_zero_sensitivity`](https://wep69.github.io/agriCoDA/reference/coda_zero_sensitivity.md)`(``x``, deltas ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``.001``, ``.01``, ``.05``)``, mechanism ``=`` ``"rounded"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``s``$``summary``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``a``$``composition``[``1``,``"A"``]``/``a``$``composition``[``1``,``"C"``]`` ``-`` ``2``/``3``)`` ``<`` ``1e-10``)`

![Figure 1. Exact logratio sensitivity under multiplicative replacement
for (2,0,3). Calculated independently from the formula, not from an R
fit.](figures/02-zero-sensitivity.png)

Figure 1. Exact logratio sensitivity under multiplicative replacement
for (2,0,3). Calculated independently from the formula, not from an R
fit.

This figure shows that the ratio between observed A and C is fixed,
whereas the ratio involving B changes as the replacement increases. Very
small replacements create large logratios and can dominate PCA or a
distance. A sensitivity table reports Aitchison shifts relative to the
first replacement and total variation for each scenario; the first
scenario is a reference, not a truth standard. Consider whether the
downstream scientific conclusion changes materially across credible
values. In prediction, learn any data-derived choice on training samples
only; applying a fixed physically justified value is different from
optimizing it using the test response.

## 3. Censoring and missing values

For a censored raw measurement,
[`coda_zero_censored()`](https://wep69.github.io/agriCoDA/reference/coda_zero_censored.md)
uses the reporting limit and a known total in the same original unit. If
the reported value is zero because the true amount is below limit
$`L_{ij}`$, the assigned fraction is $`\delta_{ij}=fL_{ij}/T_i`$, where
$`0<f<1`$. Positive parts are proportionally rescaled. For the row
(2,0,7), known total 10 and reporting limit 1 for B, $`f=0.65`$ yields B
fraction 0.065. The remaining 0.935 is split in ratio 2:7. This is not
an expectation-maximization estimate from a censored likelihood. It can
change measured absolute positive amounts after reallocation, so retain
the raw input and do not confuse the prepared composition with a
corrected laboratory record.

Missing values are handled by
[`coda_impute()`](https://wep69.github.io/agriCoDA/reference/coda_impute.md)
using an explicitly supplied positive reference composition. Let $`O_i`$
be observed parts and $`r`$ the reference. The imputed log amount is

``` math
\log x_{im}=\log r_m+\frac1{|O_i|}\sum_{j\in O_i}(\log x_{ij}-\log r_j).
```

The observed parts determine a row-specific log scale factor. If a
sample has A=2 and C=8 with B missing and reference (1,2,4), the log
scale factors for observed parts both equal $`\log 2`$. The imputed B is
4 before closure. The method assumes the reference ratios are relevant;
it does not recover a value from no information, account for
missing-not-at-random mechanisms or propagate imputation uncertainty. In
an applied analysis, vary reference profiles or use a scientifically
justified multiple-imputation model outside the current native
implementation.

\
`cens`` ``<-`` `[`coda_zero_censored`](https://wep69.github.io/agriCoDA/reference/coda_zero_censored.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A``=``2``,B``=``0``,C``=``7``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``A``=``0``,B``=``1``,C``=``0``)``, known_total``=``10``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``cens``$``composition``)`\
`mis`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A``=``2``,B``=``NA``,C``=``8``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``A``=``1``,B``=``2``,C``=``4``)``)`\
`imp`` ``<-`` `[`coda_impute`](https://wep69.github.io/agriCoDA/reference/coda_impute.md)`(``mis``, reference ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``A``=``1``,B``=``2``,C``=``4``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``imp``$``raw``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``imp``$``composition``)`

## 4. Four ways to represent relative information

The additive logratio with denominator $`r`$ returns $`D-1`$ coordinates
$`\log(x_j/x_r)`$ for $`j\ne r`$. Its axes are readily interpreted but
not orthonormal in the usual Aitchison metric. Changing the denominator
changes Euclidean distances in ALR coordinates. The centered logratio
uses all $`D`$ parts symmetrically, returning a zero-sum vector. Its
redundant coordinate representation is convenient for partwise
explanations, while a full CLR covariance is singular. The isometric
logratio gives $`D-1`$ orthonormal coordinates and preserves Aitchison
distances. Pairwise logratios provide $`D(D-1)/2`$ distinct unordered
pairs, with redundancy and no unique inverse in the package’s PLR
transformation interface.

For (2,3,5), using C as denominator gives ALR ($`\log(2/5),\log(3/5)`$).
Using B changes the coordinate interpretation but does not change the
underlying composition. A basis $`V`$ maps CLR to ILR, and
$`V^\top V=I`$ guarantees isometry. Two valid ILR bases differ by an
orthogonal transformation. Gaussian joint fixed-model inference using
the full coordinate vector is invariant under coherent rotation, but
sparse coordinate selection and nonlinear machine learning generally are
not. An analyst must distinguish a change of coordinates from a change
of metric or model restrictions.

\
`xp`` ``<-`` ``a``$``composition`\
`V`` ``<-`` `[`coda_basis`](https://wep69.github.io/agriCoDA/reference/coda_basis.md)`(`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``xp``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_alr`](https://wep69.github.io/agriCoDA/reference/coda_alr.md)`(``xp``, denominator ``=`` ``"C"``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_alr_inv`](https://wep69.github.io/agriCoDA/reference/coda_alr_inv.md)`(`[`coda_alr`](https://wep69.github.io/agriCoDA/reference/coda_alr.md)`(``xp``, ``"C"``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_clr_inv`](https://wep69.github.io/agriCoDA/reference/coda_clr_inv.md)`(`[`coda_clr`](https://wep69.github.io/agriCoDA/reference/coda_clr.md)`(``xp``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_plr`](https://wep69.github.io/agriCoDA/reference/coda_plr.md)`(``xp``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``V``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_ilr_inv`](https://wep69.github.io/agriCoDA/reference/coda_ilr_inv.md)`(`[`coda_ilr`](https://wep69.github.io/agriCoDA/reference/coda_ilr.md)`(``xp``, ``V``)``, basis``=``V``)``)`\
`tr`` ``<-`` `[`coda_transform`](https://wep69.github.io/agriCoDA/reference/coda_transform.md)`(``xp``, method``=``"ilr"``, basis``=``V``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_transform_apply`](https://wep69.github.io/agriCoDA/reference/coda_transform_apply.md)`(``tr``, ``xp``[``1``:``2``,,drop``=``FALSE``]``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_inverse`](https://wep69.github.io/agriCoDA/reference/coda_inverse.md)`(``tr``)``)`

## 5. Balances and scientifically interpretable axes

A balance compares two disjoint sets $`R`$ and $`S`$ of sizes $`r`$ and
$`s`$ by

``` math
b(x)=\sqrt{\frac{rs}{r+s}}\log\frac{g(x_R)}{g(x_S)}.
```

For a three-part biomass allocation, leaves and stems can form the
numerator and roots the denominator, giving
$`\sqrt{2/3}\log(\sqrt{x_Lx_S}/x_R)`$. The sign depends on group
orientation. A second balance comparing leaves with stems gives an
orthonormal partition of the full two-dimensional space. The first may
express an aboveground-versus-belowground relative allocation
hypothesis; the second describes allocation within the aboveground
portion. A simple sum of aboveground parts is not the same as their
geometric mean. Choose the ratio that matches the actual biological
question.

The sequential binary partition uses signs +1 and -1 for the two groups
and zero for parts not involved at a given split. An arbitrary
collection of balances need not be orthogonal and does not automatically
form a valid basis. The package validates the completed partition. In a
predictive analysis, an outcome-driven choice of balances is feature
learning and belongs inside resampling; a prespecified biological
balance can instead be defined before analysis.

\
`sbp`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(``above_vs_root``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``1``,``-``1``)``, leaf_vs_stem``=`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``-``1``,``0``)``)`\
[`rownames`](https://rdrr.io/r/base/colnames.html)`(``sbp``)`` ``<-`` `[`colnames`](https://rdrr.io/r/base/colnames.html)`(``xp``)`\
`VB`` ``<-`` `[`coda_sbp`](https://wep69.github.io/agriCoDA/reference/coda_sbp.md)`(``sbp``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`crossprod`](https://rdrr.io/r/base/crossprod.html)`(``VB``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_balance`](https://wep69.github.io/agriCoDA/reference/coda_balance.md)`(``xp``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``)``, ``"C"``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_ilr`](https://wep69.github.io/agriCoDA/reference/coda_ilr.md)`(``xp``, ``VB``)``)`

## 6. Weighted geometry and alternatives to logratios

Part weights are not sampling weights. With positive named weights
normalized to sum $`D`$, the weighted center of logs is
$`m_w=\sum_jw_j\log(x_j)/D`$. Weighted CLR coordinates are
$`c_j^w=\log x_j-m_w`$. The Euclidean representation uses
$`\sqrt{w_j}c_j^w`$ projected onto a basis orthogonal to $`\sqrt w`$.
Equal weights recover ordinary Aitchison distances; unequal weights
change which part relations are emphasized. Select them based on a
scientific rationale, such as measurement relevance, rather than
selecting those that give the most favorable conclusion. The unweighted
and weighted effect sizes are on different scales.

The alpha transformation forms $`u=\mathcal C_1(x^\alpha)`$ and
$`z=V^\top(Du-\mathbf1)/\alpha`$ for nonzero alpha. For positive data
the limit at alpha zero is ILR. Positive alpha values allow zeros in the
original input, while negative alpha or zero do not. The inverse has a
restricted domain; a prediction from an unrestricted Euclidean model may
fall outside it. ChiPower uses a positive power, a closed profile,
training column masses and a stored translation. Its parameters must be
frozen for new samples. A component absent from all training rows cannot
provide a positive mass and is rejected. Neither method automatically
gives the same distances as ILR. Greenacre (2024) and Tsagris et
al. (2011) discuss these alternatives; the package’s exact
implementation and conventions are recorded in the function
documentation.

\
`w`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``A``=``1``,B``=``2``,C``=``1``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_weighted_clr`](https://wep69.github.io/agriCoDA/reference/coda_weighted_clr.md)`(``xp``, ``w``)``)`\
`wi`` ``<-`` `[`coda_weighted_ilr`](https://wep69.github.io/agriCoDA/reference/coda_weighted_ilr.md)`(``xp``, ``w``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_weighted_ilr_inv`](https://wep69.github.io/agriCoDA/reference/coda_weighted_ilr_inv.md)`(``wi``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_alpha`](https://wep69.github.io/agriCoDA/reference/coda_alpha.md)`(``x``, alpha``=``.5``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_alpha_inv`](https://wep69.github.io/agriCoDA/reference/coda_alpha_inv.md)`(`[`coda_alpha`](https://wep69.github.io/agriCoDA/reference/coda_alpha.md)`(``x``,``.5``)``, alpha``=``.5``, basis``=``V``)``)`\
`cp`` ``<-`` `[`coda_chipower`](https://wep69.github.io/agriCoDA/reference/coda_chipower.md)`(``x``, power``=``.5``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``cp``$``coordinates``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_chipower_apply`](https://wep69.github.io/agriCoDA/reference/coda_chipower_apply.md)`(``cp``, ``x``[``1``:``2``,,drop``=``FALSE``]``)``)`

## 7. Compare representations without choosing by significance

The geometric comparison uses matched observations. Procrustes analysis
centers and normalizes configurations, pads unequal dimensions where
necessary, and finds an optimal orthogonal alignment. A high Procrustes
correlation means the overall configurations are similar after this
alignment; it is not evidence that the transformations have identical
inference. Distance stress compares distance vectors after an optional
rescaling. A transformation that doubles every distance can have zero
scale-adjusted stress and substantial unscaled error. Report both
metrics.
[`coda_select_alr()`](https://wep69.github.io/agriCoDA/reference/coda_select_alr.md)
ranks denominator choices relative to Aitchison geometry, not prediction
of an external response. When a zero-containing input is benchmarked
against a positive reference, that reference must be explicitly supplied
and aligned. The results are conditional on how the reference was
prepared.

\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_isometry`](https://wep69.github.io/agriCoDA/reference/coda_isometry.md)`(`[`coda_ilr`](https://wep69.github.io/agriCoDA/reference/coda_ilr.md)`(``xp``)``, `[`coda_clr`](https://wep69.github.io/agriCoDA/reference/coda_clr.md)`(``xp``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_procrustes`](https://wep69.github.io/agriCoDA/reference/coda_procrustes.md)`(`[`coda_ilr`](https://wep69.github.io/agriCoDA/reference/coda_ilr.md)`(``xp``)``, `[`coda_alpha`](https://wep69.github.io/agriCoDA/reference/coda_alpha.md)`(``xp``,``.5``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_select_alr`](https://wep69.github.io/agriCoDA/reference/coda_select_alr.md)`(``xp``)``$``ranking``)`\
`bm`` ``<-`` `[`coda_transform_benchmark`](https://wep69.github.io/agriCoDA/reference/coda_transform_benchmark.md)`(``x``, reference``=``a``, methods``=`[`c`](https://rdrr.io/r/base/c.html)`(``"ilr"``,``"alpha"``,``"chipower"``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``bm``$``ranking``)`

## 8. Practice and scientific interpretation

**Exercise 1.** For two zeros and $`\delta=0.03`$, what fraction remains
for observed positive parts? Solution: 0.94. A delta of 0.6 is invalid
because two replacements would consume more than the entire composition.

**Exercise 2.** If the reporting limit changes from mg/kg to g/kg, what
else must change in censoring replacement? The known total must be
expressed in the same new unit. The ratio of limit to total, rather than
its numerical value alone, determines the replacement fraction.

**Exercise 3.** Compare `coda_transform_apply(tr, xp)` with stored
training coordinates, then deliberately permute the columns. The
original ordering must reproduce the representation. A changed component
order is an error, not a reason to silently reinterpret coefficients.

**Exercise 4.** Choose an ALR denominator for communication and an ILR
basis for joint inference. Explain why a single denominator can be
useful for an interpretable ratio while a full joint ILR test does not
require one component to be scientifically privileged.

**Exercise 5.** Construct a sample with a genuine structural absence.
Explain why a mixture model, a complete-composition Hellinger analysis,
or a support-specific analysis may be preferable to pretending every
structural zero is a tiny positive observation. State which ratios
remain defined under each choice.

Document the original data, zero categories, explicit parameters,
selected reference, part weights, basis and inverse feasibility. Treat
preprocessing as part of the estimand and the prediction pipeline. A
later investigator should be able to reconstruct both the original
sample and the transformation applied to it.

## Function reference and independent practice recipes

The reference cards reproduce the actual 1.0.0 interfaces, documented
returns, and restrictions. Each example is independent; reference
signatures are not calls, and all 441 contrasting help examples were
executed during validation. Cross-module recipes are identified
explicitly.

### `coda_alpha()` \| Alpha power transformation

**Interface (reference, not a call):**

\
[`coda_alpha`](https://wep69.github.io/agriCoDA/reference/coda_alpha.md)`(``x``, alpha ``=`` ``1``, basis ``=`` ``NULL``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Nonnegative compositions for positive alpha; strictly positive otherwise. |
| `alpha` | Finite real power; zero is the ILR limit. |
| `basis` | Optional named orthonormal CLR basis. |

**What comes back.** Coordinate matrix with basis attribute.

**Interpretation and restrictions.** Uses (D times closed powered
composition minus one) divided by alpha, projected onto basis. Not
generally Aitchison-isometric.

**Standalone help example (executed during validation).**

\
[`coda_alpha`](https://wep69.github.io/agriCoDA/reference/coda_alpha.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A``=``1``,B``=``0``,C``=``3``)``, ``.5``)`

### `coda_alpha_inv()` \| Inverse alpha transformation

**Interface (reference, not a call):**

\
[`coda_alpha_inv`](https://wep69.github.io/agriCoDA/reference/coda_alpha_inv.md)`(``z``, ``alpha``, ``basis``, total ``=`` ``1``)`

**Arguments.**

| Argument | Meaning in this interface         |
|----------|-----------------------------------|
| `z`      | Named coordinate matrix.          |
| `alpha`  | Power used in forward transform.  |
| `basis`  | Original named orthonormal basis. |
| `total`  | Positive closure constant.        |

**What comes back.** Composition matrix.

**Interpretation and restrictions.** Rejects coordinates outside the
inverse domain rather than projecting predictions onto the simplex. Tiny
roundoff at boundary is tolerated.

**Standalone help example (executed during validation).**

\
`z`` ``<-`` `[`coda_alpha`](https://wep69.github.io/agriCoDA/reference/coda_alpha.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A``=``1``,B``=``2``,C``=``3``)``, ``.5``)`\
[`coda_alpha_inv`](https://wep69.github.io/agriCoDA/reference/coda_alpha_inv.md)`(``z``,``.5``,`[`attr`](https://rdrr.io/r/base/attr.html)`(``z``,``"basis"``)``)`

### `coda_alr()` \| Additive logratio coordinates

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

### `coda_alr_inv()` \| Inverse additive logratio

**Interface (reference, not a call):**

\
[`coda_alr_inv`](https://wep69.github.io/agriCoDA/reference/coda_alr_inv.md)`(``z``, denominator ``=`` `[`attr`](https://rdrr.io/r/base/attr.html)`(``z``, ``"denominator"``)``,`\
`  parts ``=`` `[`attr`](https://rdrr.io/r/base/attr.html)`(``z``, ``"parts"``)``, total ``=`` ``1``)`

**Arguments.**

| Argument      | Meaning in this interface                             |
|---------------|-------------------------------------------------------|
| `z`           | Named ALR coordinate matrix or named vector.          |
| `denominator` | Reference part name, default from attributes.         |
| `parts`       | Original ordered part names, default from attributes. |
| `total`       | Positive closure constant.                            |

**What comes back.** Closed positive numeric matrix.

**Interpretation and restrictions.** Explicit reference and coordinate
names prevent ambiguous inversions; provide metadata if attributes are
lost.

**Standalone help example (executed during validation).**

\
[`coda_alr_inv`](https://wep69.github.io/agriCoDA/reference/coda_alr_inv.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` `[`log`](https://rdrr.io/r/base/Log.html)`(``2``/``5``)``, B ``=`` `[`log`](https://rdrr.io/r/base/Log.html)`(``3``/``5``)``)``, ``"C"``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)`

### `coda_balance()` \| Compute a logratio balance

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

### `coda_basis()` \| Construct an orthonormal Helmert basis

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

### `coda_chipower()` \| Fit a reusable ChiPower transformation

**Interface (reference, not a call):**

\
[`coda_chipower`](https://wep69.github.io/agriCoDA/reference/coda_chipower.md)`(``x``, power ``=`` ``0.5``)`

**Arguments.**

| Argument | Meaning in this interface                                       |
|----------|-----------------------------------------------------------------|
| `x`      | Nonnegative composition matrix, each part observed in training. |
| `power`  | Positive power at least 1e-7.                                   |

**What comes back.** agri_coda_transform object with coordinates, column
masses and translation.

**Interpretation and restrictions.** Power closure, chi-square column
scaling and CLR-limit translation. Freeze masses and translation for
prediction. No guarantee of exact isometry at nonzero power.

**Standalone help example (executed during validation).**

\
[`coda_chipower`](https://wep69.github.io/agriCoDA/reference/coda_chipower.md)`(`[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``0``,``3``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``1``,``1``)``)``,``.5``)`

### `coda_chipower_apply()` \| Apply fitted ChiPower transformation

**Interface (reference, not a call):**

\
[`coda_chipower_apply`](https://wep69.github.io/agriCoDA/reference/coda_chipower_apply.md)`(``object``, ``newdata``)`

**Arguments.**

| Argument  | Meaning in this interface                           |
|-----------|-----------------------------------------------------|
| `object`  | Fitted ChiPower transformation.                     |
| `newdata` | Nonnegative compositions with identical part order. |

**What comes back.** Coordinate matrix.

**Interpretation and restrictions.** Uses training masses and
translation; never recalculates from new observations.

**Standalone help example (executed during validation).**

\
`x`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``0``,``3``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``1``,``1``)``)`\
[`coda_chipower_apply`](https://wep69.github.io/agriCoDA/reference/coda_chipower_apply.md)`(`[`coda_chipower`](https://wep69.github.io/agriCoDA/reference/coda_chipower.md)`(``x``)``,``x``)`

### `coda_ilr()` \| Isometric logratio coordinates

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

### `coda_impute()` \| Reference logratio imputation of missing parts

**Interface (reference, not a call):**

\
[`coda_impute`](https://wep69.github.io/agriCoDA/reference/coda_impute.md)`(``x``, ``reference``, total ``=`` ``.total_of``(``x``)``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix with NA, no zeros, at least one positive observed part per row. |
| `reference` | Single positive composition with identical part names and order; estimate using training data only. |
| `total` | Positive output closure constant. |

**What comes back.** Preprocessing object with imputed composition and
missing positions.

**Interpretation and restrictions.** Aligns reference logratios to
geometric mean of observed parts. Preserves observed ratios.
Deterministic baseline; does not represent imputation uncertainty or
MNAR mechanism.

**Standalone help example (executed during validation).**

\
[`coda_impute`](https://wep69.github.io/agriCoDA/reference/coda_impute.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A``=``2``,B``=``NA_real_``,C``=``8``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``A``=``1``,B``=``2``,C``=``4``)``)`

### `coda_inverse()` \| Invert a fitted transformation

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

### `coda_isometry()` \| Compare coordinate distance geometry

**Interface (reference, not a call):**

\
[`coda_isometry`](https://wep69.github.io/agriCoDA/reference/coda_isometry.md)`(``reference``, ``candidate``)`

**Arguments.**

| Argument    | Meaning in this interface                              |
|-------------|--------------------------------------------------------|
| `reference` | Finite reference coordinates with at least three rows. |
| `candidate` | Matched candidate coordinates.                         |

**What comes back.** Scale, rescaled stress, unscaled error, maximum
absolute error, Pearson distance correlation and Procrustes correlation.

**Interpretation and restrictions.** Zero rescaled stress only indicates
equality up to scale. Unscaled error is needed to assess exact isometry.

**Standalone help example (executed during validation).**

\
`x`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(``1``:``4``,`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``3``,``2``,``5``)``)`\
[`coda_isometry`](https://wep69.github.io/agriCoDA/reference/coda_isometry.md)`(``x``,``x``*``2``)`

### `coda_plr()` \| Pairwise logratios

**Interface (reference, not a call):**

\
[`coda_plr`](https://wep69.github.io/agriCoDA/reference/coda_plr.md)`(``x``)`

**Arguments.**

| Argument | Meaning in this interface        |
|----------|----------------------------------|
| `x`      | Strictly positive numeric input. |

**What comes back.** Matrix with D(D-1)/2 columns and a pairs attribute.

**Interpretation and restrictions.** Computes all logratios for
unordered part pairs with fixed orientation. Quadratic growth; redundant
coordinates; no inversion in this release.

**Standalone help example (executed during validation).**

\
[`coda_plr`](https://wep69.github.io/agriCoDA/reference/coda_plr.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A ``=`` ``2``, B ``=`` ``3``, C ``=`` ``5``)``)`

### `coda_procrustes()` \| Symmetric Procrustes geometry comparison

**Interface (reference, not a call):**

\
[`coda_procrustes`](https://wep69.github.io/agriCoDA/reference/coda_procrustes.md)`(``reference``, ``candidate``)`

**Arguments.**

| Argument    | Meaning in this interface                                     |
|-------------|---------------------------------------------------------------|
| `reference` | Finite coordinate matrix with at least three rows.            |
| `candidate` | Matched coordinate matrix with identical row order and names. |

**What comes back.** List with Procrustes correlation, squared residual,
rotation and normalized fitted configurations.

**Interpretation and restrictions.** Centers configurations, normalizes
Frobenius norms, zero-pads unequal dimensions and uses SVD. Descriptive;
no permutation inference.

**Standalone help example (executed during validation).**

\
`x`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(``1``:``4``,`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``3``,``2``,``5``)``)`\
[`coda_procrustes`](https://wep69.github.io/agriCoDA/reference/coda_procrustes.md)`(``x``,``x``*``2``)`

### `coda_sbp()` \| Construct a basis from a signed partition matrix

**Interface (reference, not a call):**

\
[`coda_sbp`](https://wep69.github.io/agriCoDA/reference/coda_sbp.md)`(``partition``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `partition` | Numeric matrix with named rows and entries -1, 0 or 1; columns describe balance groups. |

**What comes back.** An orthonormal D by (D-1) basis matrix.

**Interpretation and restrictions.** Checks group presence,
orthogonality and centering. Rejects incompatible partitions. Does not
infer a hierarchical tree.

**Standalone help example (executed during validation).**

\
`p`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(``b1 ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``1``, ``-``1``)``, b2 ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``-``1``, ``0``)``)`\
[`rownames`](https://rdrr.io/r/base/colnames.html)`(``p``)`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)`\
[`coda_sbp`](https://wep69.github.io/agriCoDA/reference/coda_sbp.md)`(``p``)`

### `coda_select_alr()` \| Rank candidate ALR denominators

**Interface (reference, not a call):**

\
[`coda_select_alr`](https://wep69.github.io/agriCoDA/reference/coda_select_alr.md)`(``x``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Strictly positive compositions with at least three rows and nonconstant geometry. |

**What comes back.** Best denominator and ranking.

**Interpretation and restrictions.** Minimizes rescaled distance stress
against ordinary Aitchison geometry; ties use Procrustes and denominator
log variance. In-sample descriptive selection only.

**Standalone help example (executed during validation).**

\
[`coda_select_alr`](https://wep69.github.io/agriCoDA/reference/coda_select_alr.md)`(`[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``3``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``3``,``1``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``4``,``2``,``3``)``)``)`

### `coda_transform()` \| Create a reusable transformation specification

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

### `coda_transform_benchmark()` \| Compare candidate compositional transformations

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

### `coda_weighted_ilr()` \| Weighted isometric logratio coordinates

**Interface (reference, not a call):**

\
[`coda_weighted_ilr`](https://wep69.github.io/agriCoDA/reference/coda_weighted_ilr.md)`(``x``, ``weights``)`

**Arguments.**

| Argument  | Meaning in this interface                  |
|-----------|--------------------------------------------|
| `x`       | Positive compositions.                     |
| `weights` | Positive named part weights in part order. |

**What comes back.** Coordinates with normalized weights and
weighted_basis attributes.

**Interpretation and restrictions.** Orthonormal coordinates for the
weighted metric with weights summing to D; distinct from observation
weights.

**Standalone help example (executed during validation).**

\
[`coda_weighted_ilr`](https://wep69.github.io/agriCoDA/reference/coda_weighted_ilr.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A``=``1``,B``=``2``,C``=``4``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``A``=``1``,B``=``2``,C``=``1``)``)`

### `coda_weighted_ilr_inv()` \| Inverse weighted ILR

**Interface (reference, not a call):**

\
[`coda_weighted_ilr_inv`](https://wep69.github.io/agriCoDA/reference/coda_weighted_ilr_inv.md)`(``z``, weights ``=`` `[`attr`](https://rdrr.io/r/base/attr.html)`(``z``,``"weights"``)``,`\
`  basis ``=`` `[`attr`](https://rdrr.io/r/base/attr.html)`(``z``,``"weighted_basis"``)``, total ``=`` ``1``)`

**Arguments.**

| Argument  | Meaning in this interface       |
|-----------|---------------------------------|
| `z`       | Named weighted ILR coordinates. |
| `weights` | Fitted part weights.            |
| `basis`   | Fitted weighted basis.          |
| `total`   | Closure constant.               |

**What comes back.** Composition matrix.

**Interpretation and restrictions.** Retain weights and basis from the
forward transformation.

**Standalone help example (executed during validation).**

\
`z`` ``<-`` `[`coda_weighted_ilr`](https://wep69.github.io/agriCoDA/reference/coda_weighted_ilr.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A``=``1``,B``=``2``,C``=``4``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``A``=``1``,B``=``2``,C``=``1``)``)`\
[`coda_weighted_ilr_inv`](https://wep69.github.io/agriCoDA/reference/coda_weighted_ilr_inv.md)`(``z``)`

### `coda_zero_audit()` \| Locate zeros without replacement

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

### `coda_zero_censored()` \| Detection-limit multiplicative replacement

**Interface (reference, not a call):**

\
[`coda_zero_censored`](https://wep69.github.io/agriCoDA/reference/coda_zero_censored.md)`(``x``, ``detection_limit``, ``known_total``, fraction ``=`` ``0.65``,`\
`  total ``=`` ``.total_of``(``x``)``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Raw nonnegative measured values; zero marks left censoring. |
| `detection_limit` | Named vector or same-dimension named matrix of limits in the raw measurement unit. Positive at zeros. |
| `known_total` | Known positive total in raw unit, scalar or per row. |
| `fraction` | Strictly between zero and one. |
| `total` | Output closure constant. |

**What comes back.** Preprocessing object with censored positions and
settings.

**Interpretation and restrictions.** Assigns fraction times detection
limit divided by known total, then rescales observed positive parts
proportionally. Observed absolute amounts can change. Not censored
likelihood or EM.

**Standalone help example (executed during validation).**

\
[`coda_zero_censored`](https://wep69.github.io/agriCoDA/reference/coda_zero_censored.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``A``=``2``,B``=``0``,C``=``7``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``A``=``0``,B``=``1``,C``=``0``)``, ``10``)`

### `coda_zero_replace()` \| Explicit multiplicative zero replacement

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

### `coda_zero_sensitivity()` \| Sensitivity to multiplicative zero replacement

**Interface (reference, not a call):**

\
[`coda_zero_sensitivity`](https://wep69.github.io/agriCoDA/reference/coda_zero_sensitivity.md)`(``x``, ``deltas``, ``mechanism``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Nonnegative compositions. |
| `deltas` | At least two distinct replacement fractions. First is baseline. |
| `mechanism` | Explicit rounded or sampling mechanism. |

**What comes back.** List of summary and preprocessing results.

**Interpretation and restrictions.** Reports Aitchison shift relative to
the first replacement and sample total variation. Does not select a
scientifically correct delta.

**Standalone help example (executed during validation).**

\
[`coda_zero_sensitivity`](https://wep69.github.io/agriCoDA/reference/coda_zero_sensitivity.md)`(`[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``0``,``3``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``1``,``1``)``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``.001``,``.01``)``, ``"rounded"``)`

### `coda_audit()` \| Audit compositional input

**Cross-module recipe.** Primary treatment:
[fundamentals](https://wep69.github.io/agriCoDA/articles/fundamentals.md).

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

### `coda_clr()` \| Centered logratio coordinates

**Cross-module recipe.** Primary treatment:
[fundamentals](https://wep69.github.io/agriCoDA/articles/fundamentals.md).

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

**Cross-module recipe.** Primary treatment:
[fundamentals](https://wep69.github.io/agriCoDA/articles/fundamentals.md).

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
- Greenacre, M. (2024). The chiPower transformation: a valid alternative
  to logratio transformations in compositional data analysis. *Advances
  in Data Analysis and Classification*.
  <https://doi.org/10.1007/s11634-024-00600-x>
- Tsagris, M., Preston, S., & Wood, A. T. (2011). A data-based power
  transformation for compositional data. Preprint.
  <https://arxiv.org/abs/1106.1451>
- zCompositions package documentation.
  <https://search.r-project.org/CRAN/refmans/zCompositions/html/00Index.html>

## Where to go next

[Main
tutorial](https://wep69.github.io/agriCoDA/articles/foundations-to-advanced-tutorial.md)
· [Foundations and Aitchison
geometry](https://wep69.github.io/agriCoDA/articles/fundamentals.md) ·
[Distributions, ordination and multivariate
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
