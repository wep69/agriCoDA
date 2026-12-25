# Spatial and temporal compositional workflows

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

- Describe cross-semivariograms and the trace variogram.
- Use separable kriging and joint conditional simulation within their
  limits.
- Fit a regular VAR and use expanding-window validation.
- Distinguish descriptive Haar energy and change candidates from
  significance tests.

## 1. Space and time change the validation problem

A soil texture sample is not independent of its neighbors merely because
it occupies a separate row. A monthly land-cover composition is not
independent of the preceding month. Spatial and temporal models should
reflect the scientific process and measurement support. The package
provides distinct spatial and temporal workflows; it does not yet fit a
joint spatiotemporal model. Project geographic coordinates to a
scientifically appropriate planar CRS before using Euclidean distances.
A distance in degrees is not interchangeable with a distance in metres.
State the coordinate system and units, and inspect duplicate locations
and the actual spatial support. For temporal models the native interface
requires regular spacing and positive compositions. Irregular
observations, missing months and structural zeros need an explicit
strategy rather than silently pretending the series is regular.

## 2. Variograms in relative geometry

For positive observations at sites $`s_i`$, set
$`z_i=\operatorname{ilr}(x_i)`$. Group site pairs by separation
distance. For bin $`h`$ with $`N_h`$ pairs the matrix empirical
semivariogram is

``` math
\widehat\Gamma(h)=\frac1{2N_h}\sum_{(i,j)\in h}(z_i-z_j)(z_i-z_j)^\top.
```

Diagonal entries describe coordinate semivariance; off-diagonal entries
describe cross-semivariance. The trace equals half the average squared
Aitchison distance for pairs in the bin. It is invariant to orthogonal
rotation of the ILR basis. Individual cross-variograms are
basis-dependent, so interpret them in the context of the actual
balances. Empty bins return missing values. The number of pairs matters,
but pairs sharing a site are not independent observations. A
smooth-looking empirical variogram is not a fitted covariance model.
Check directional patterns and sample density, and choose bins before
interpreting changes in shape.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`agriCoDA`](https://wep69.github.io/agriCoDA/)`)`\
`f`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"extdata"``,``"reference_070.csv"``,package``=``"agriCoDA"``)``)`\
`x`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``f``[`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``]``)``; ``xy`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``f``[`[`c`](https://rdrr.io/r/base/c.html)`(``"x"``,``"y"``)``]``)`\
`vg`` ``<-`` `[`coda_variogram`](https://wep69.github.io/agriCoDA/reference/coda_variogram.md)`(``x``,``xy``,breaks``=`[`seq`](https://rdrr.io/r/base/seq.html)`(``0``,``15``,by``=``2.5``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``vg``$``table``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``vg``$``cross_variogram``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``vg``$``table``$``trace``,type``=``"b"``,xlab``=``"Distance-bin index"``,ylab``=``"Total semivariance"``)`

These coordinates are frozen synthetic projected coordinates in
arbitrary units. Do not attach a geographic location or interpret them
as a real farm. The use of an equally spaced bin sequence is a didactic
choice. In field analyses inspect the maximum reliable separation and
the number of pairs per bin. A directional variogram, nonstationary mean
or spatially varying covariance may be required outside the current
native implementation.

## 3. Ordinary compositional kriging and its restricted cokriging counterpart

The native model assumes
$`\operatorname{Cov}(z(s_i),z(s_j))=K_{ij}\Sigma`$, with
$`K_{ij}=\exp(-h_{ij}/r)+\eta I(i=j)`$. The exponential parameter r is
an e-folding distance: the correlation falls to $`e^{-1}`$ at r, and the
95% practical decay distance is approximately $`3r`$. Nugget eta is a
ratio to the spatial covariance scale, not an absolute semivariogram
sill. Both are specified by the analyst; the native implementation does
not estimate them from data. An unknown constant mean is estimated by
generalized least squares, and the covariance matrix is estimated
jointly in ILR with optional isotropic shrinkage. Positive-definite
matrices, adequate rank and distinct sites are required.

With cross-covariance C between training and target sites, let
$`u=K^{-1}\mathbf1`$ and $`d=\mathbf1-C^\top u`$. The ordinary kriging
weights are

``` math
W=K^{-1}C+ud^\top/(\mathbf1^\top u),\qquad \widehat Z=W^\top Z.
```

Each column of W sums to one. In this separable, collocated model all
coordinates share the same spatial weights. The
[`coda_cokriging()`](https://wep69.github.io/agriCoDA/reference/coda_cokriging.md)
interface implements this particular case, not general multivariate
cokriging of different variables at different sites with a linear model
of coregionalization. The package also does not automatically handle
anisotropy, spatial trends, external covariates or uncertain covariance
parameters. The inverse ILR prediction is a compositional center; a mean
of predictive draws on the simplex is an arithmetic mean of proportions
and generally differs.

\
`fit`` ``<-`` `[`coda_kriging`](https://wep69.github.io/agriCoDA/reference/coda_kriging.md)`(``x``,``xy``,range``=``3``,nugget``=``.1``)`\
`e`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"extdata"``,``"reference_070_expected.csv"``,package``=``"agriCoDA"``)``)`\
`newxy`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``e``[`[`c`](https://rdrr.io/r/base/c.html)`(``"x"``,``"y"``)``]``)`\
`p`` ``<-`` `[`predict`](https://rdrr.io/r/stats/predict.html)`(``fit``,``newxy``,joint``=``TRUE``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``p``$``center``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``p``$``variance_factor``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`colSums`](https://rdrr.io/r/base/colSums.html)`(``p``$``weights``)``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``p``$``center``)``-``1``)``<``1e-10``)``)`\
[`coda_map`](https://wep69.github.io/agriCoDA/reference/coda_map.md)`(``p``,part``=``"C"``)`

![Figure 1. Observed synthetic sites (circles) and frozen independent
spatial reference predictions (squares); the color scale is the fraction
of C.](figures/08-spatial.png)

Figure 1. Observed synthetic sites (circles) and frozen independent
spatial reference predictions (squares); the color scale is the fraction
of C.

The expected CSV contains independently calculated centers and variance
factors for the declared model. Compare these against the locally fitted
object, rather than comparing a visually similar map. A site prediction
should retain its coordinates and part names.
[`coda_map()`](https://wep69.github.io/agriCoDA/reference/coda_map.md)
is a point display; it does not make a CRS-aware raster or a
publication-ready map with geographic boundaries. Do not attach a map
projection or spatial scale that is absent from the data.

## 4. Predictive covariance, simulation and independent validation

The joint error covariance across new locations in the scalar spatial
factor is $`Q=K_{new}-C^\top K^{-1}C+dd^\top/(\mathbf1^\top u)`$. For a
latent target, omit the independent new nugget; for a future observation
include it. Together Q and Sigma define separable error covariance. The
simulation draws a matrix of independent standard normal entries and
applies covariance factors across both locations and coordinates. Return
each simulated ILR vector to the simplex so that every simulated row
closes. Marginal quantiles of parts are not a joint composition: their
sums need not equal one. The simulations condition on the specified
spatial parameters and estimated covariance, and do not propagate
parameter uncertainty.

\
`sim`` ``<-`` `[`coda_spatial_simulate`](https://wep69.github.io/agriCoDA/reference/coda_spatial_simulate.md)`(``fit``,``newxy``,B``=``100``,seed``=``707``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`apply`](https://rdrr.io/r/base/apply.html)`(``sim``,`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``)``,``sum``)``-``1``)``<``1e-10``)``)`\
`lo`` ``<-`` `[`apply`](https://rdrr.io/r/base/apply.html)`(``sim``[``,,``"C"``]``,``2``,``quantile``,``.025``)`\
`hi`` ``<-`` `[`apply`](https://rdrr.io/r/base/apply.html)`(``sim``[``,,``"C"``]``,``2``,``quantile``,``.975``)`\
[`coda_map`](https://wep69.github.io/agriCoDA/reference/coda_map.md)`(``p``,part``=``"C"``,values``=``hi``-``lo``)`\
`# Hold out whole spatial bands, defined without using response values.`\
`spatial_group`` ``<-`` `[`cut`](https://rdrr.io/r/base/cut.html)`(``xy``[``,``1``]``,breaks``=`[`quantile`](https://rdrr.io/r/stats/quantile.html)`(``xy``[``,``1``]``,probs``=`[`seq`](https://rdrr.io/r/base/seq.html)`(``0``,``1``,length.out``=``4``)``)``,include.lowest``=``TRUE``)`\
`cv`` ``<-`` `[`coda_spatial_cv`](https://wep69.github.io/agriCoDA/reference/coda_spatial_cv.md)`(``x``,``xy``,``spatial_group``,range``=``3``,nugget``=``.1``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``cv``$``rmse``)`

The held-out region must match the intended generalization target. A
checkerboard of nearby training points and test points can assess
interpolation but not transfer to a distant new region. Native spatial
CV holds out complete groups supplied by the analyst and fixes
covariance parameters in advance; it does not tune them in inner folds
or enforce buffers. If r or nugget is learned from data, refit inside
each training split externally. Report prediction errors in Aitchison
units and where errors occur, not just a pooled number. Distances depend
on the sampling design and the measurement support.

## 5. Temporal compositions and VAR

For regularly spaced positive data, a vector autoregression models
$`z_t=a+\sum_{j=1}^p A_jz_{t-j}+\epsilon_t`$. The native model fits a
Gaussian multivariate VAR with optional ridge penalization on lag
coefficients, not the intercept. The covariance of innovations is joint
in ILR, with optional shrinkage. In a p-lag model the effective sample
size is $`n-p`$, and the number of predictors is $`1+pq`$. Short series
and many parts make full unregularized estimation difficult. Ridge does
not create missing information; inspect residual behavior and stability.
The companion matrix spectral radius must be below one for the usual
stable VAR. The package reports instability rather than silently
modifying the fitted coefficients. Stationarity, seasonality and trends
require scientific attention; differencing, seasonal VAR and state-space
models are not automatically implemented.

The deterministic example below constructs 32 positive teaching
compositions. It contains smooth variation and a change in one part
after index 16. It is not a stationary stochastic process and is
deliberately used for syntax and diagnostic discussion, not a valid
forecast benchmark. A second stochastic simulation in the script
supports method illustration. Neither represents recorded phenology or
climate observations.

\
`time`` ``<-`` ``1``:``32`\
`raw`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(``A``=`[`exp`](https://rdrr.io/r/base/Log.html)`(``.6``*`[`sin`](https://rdrr.io/r/base/Trig.html)`(``time``*``.4``)``)``,B``=`[`exp`](https://rdrr.io/r/base/Log.html)`(``.5``*`[`cos`](https://rdrr.io/r/base/Trig.html)`(``time``*``.4``)``)``,C``=`[`exp`](https://rdrr.io/r/base/Log.html)`(``.4``*``(``time``>=``17``)``)``)`\
`x_time`` ``<-`` `[`coda_close`](https://wep69.github.io/agriCoDA/reference/coda_close.md)`(``raw``)`\
`s`` ``<-`` `[`coda_ts`](https://wep69.github.io/agriCoDA/reference/coda_ts.md)`(``x_time``,``time``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_changepoint`](https://wep69.github.io/agriCoDA/reference/coda_changepoint.md)`(``s``)``)`\
`w`` ``<-`` `[`coda_wavelet`](https://wep69.github.io/agriCoDA/reference/coda_wavelet.md)`(``s``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``w``$``energy``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``w``$``energy``)``+``w``$``approximation_energy``-``w``$``total_energy``)``<``1e-8``)`

![Figure 2. Deterministic regular teaching series with relative
allocation, computed directly from the stated formula. Not a
forecast.](figures/08b-temporal.png)

Figure 2. Deterministic regular teaching series with relative
allocation, computed directly from the stated formula. Not a forecast.

For a stable stochastic teaching example, generate ILR innovations and a
modest autoregressive coefficient. This separates the process used for
forecast practice from the deliberate change in the first example.

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`V`` ``<-`` `[`coda_basis`](https://wep69.github.io/agriCoDA/reference/coda_basis.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)`\
`z`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``0``,``64``,``2``,dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``V``)``)``)`\
`for``(``i`` ``in`` ``2``:``64``)`` ``z``[``i``,``]`` ``<-`` ``.5``*``z``[``i``-``1``,``]``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``2``,sd``=``.3``)`\
`s2`` ``<-`` `[`coda_ts`](https://wep69.github.io/agriCoDA/reference/coda_ts.md)`(`[`coda_ilr_inv`](https://wep69.github.io/agriCoDA/reference/coda_ilr_inv.md)`(``z``,``V``)``,``1``:``64``)`\
`dyn`` ``<-`` `[`coda_dynamic`](https://wep69.github.io/agriCoDA/reference/coda_dynamic.md)`(``s2``,lag``=``2``,lambda``=``1``,shrinkage``=``.1``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``dyn``$``spectral_radius``)`\
`fc`` ``<-`` `[`coda_forecast`](https://wep69.github.io/agriCoDA/reference/coda_forecast.md)`(``dyn``,h``=``6``,B``=``100``,seed``=``707``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``fc``$``center``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``fc``$``lower``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``fc``$``upper``)`\
`tcv`` ``<-`` `[`coda_temporal_cv`](https://wep69.github.io/agriCoDA/reference/coda_temporal_cv.md)`(``s2``,initial``=``32``,h``=``2``,lag``=``2``,lambda``=``1``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``tcv``$``rmse``)`

Forecasts simulate joint innovations and recurse through time,
preserving closure for each trajectory. Parameter uncertainty is not
included. Temporal CV expands the training window, refitting at each
origin and predicting future observations only. Report error by horizon
because a one-step forecast and a six-step forecast are different tasks.
Overlapping forecast origins have dependent errors, so ordinary
independent-sample confidence intervals for their performance are not
automatically justified.

## 6. Change candidates and multiscale analysis

The native mean-change scan evaluates
$`T(k)=k(n-k)\|\bar z_{1:k}-\bar z_{k+1:n}\|^2/n`$ over admissible split
points. It returns the maximum candidate, not a calibrated p-value under
serial dependence. Even a stationary series will have a maximizing
split. A change in observed measurement protocol can create a candidate
unrelated to an environmental process. Use external information and a
valid null procedure to support an inferential claim.

The discrete Haar transform takes pairs of adjacent coefficients and
returns their sum and difference divided by $`\sqrt2`$. Repeating the
operation yields details at dyadic scales and a coarse approximation. It
requires a regular series of dyadic length in this version. Parseval’s
identity implies the sum of detail and approximation energies equals the
total squared ILR norm. Summing detail energies over coordinates is
invariant to an orthonormal ILR rotation. The native wavelet is
descriptive Haar DWT, not a continuous Morlet transform, coherence,
phase analysis or significance test. Integration with the user’s wavelet
packages is a future direction, not an existing function. Report the
sampling interval, number of observations, scales and whether the
displayed energy includes the mean component.

![Figure 3. Independently calculated Haar detail and approximation
energy of the deterministic series shown in the temporal
chapter.](figures/08c-haar.png)

Figure 3. Independently calculated Haar detail and approximation energy
of the deterministic series shown in the temporal chapter.

**Exercises.** (1) Why must coordinates be projected before using an
exponential distance in metres? Euclidean distances in
longitude/latitude degrees are not metres and distort the assumed
process. (2) If nugget is zero and targets equal observed sites, what
should ordinary interpolation produce? The observed centers up to
numerical precision. (3) Compare a latent map and future-observation
map; the latter includes new measurement-scale nugget variability. (4)
Explain why selecting range on the held-out region invalidates its
reported error. (5) Distinguish future trajectory simulation from
uncertainty about fitted coefficients. (6) Propose a change test under
serial dependence and specify the null resampling unit. (7) Verify the
energy identity and explain why it is not proof of a significant cycle.

## Function reference and independent practice recipes

The reference cards reproduce the actual 1.0.0 interfaces, documented
returns, and restrictions. Each example is independent; reference
signatures are not calls, and all 441 contrasting help examples were
executed during validation. Cross-module recipes are identified
explicitly.

### `coda_changepoint()` \| Descriptive compositional mean-change scan

**Interface (reference, not a call):**

\
[`coda_changepoint`](https://wep69.github.io/agriCoDA/reference/coda_changepoint.md)`(``x``, min_size ``=`` ``5``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros. |
| `min_size` | Minimum segment size for change scan. |

**What comes back.** Selected index, time and score table.

**Interpretation and restrictions.** Maximizes weighted squared distance
between segment ILR means. No significance test; serial dependence can
create large scores.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``96``)``)``, ``32``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`s`` ``<-`` `[`coda_ts`](https://wep69.github.io/agriCoDA/reference/coda_ts.md)`(``x``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``32``)``)`\
[`coda_changepoint`](https://wep69.github.io/agriCoDA/reference/coda_changepoint.md)`(``s``)``$``index`

### `coda_cokriging()` \| Collocated separable compositional cokriging

**Interface (reference, not a call):**

\
[`coda_cokriging`](https://wep69.github.io/agriCoDA/reference/coda_cokriging.md)`(``x``, ``coords``, ``range``, nugget ``=`` ``0.05``, shrinkage ``=`` ``0``, basis ``=`` ``NULL``, total ``=`` ``1``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros. |
| `coords` | Two-column matrix of projected coordinates in a common distance unit; rows aligned to x. |
| `range` | Positive exponential e-folding distance, in coordinate units. |
| `nugget` | Nonnegative independent nugget-to-spatial variance ratio. |
| `shrinkage` | Isotropic covariance shrinkage fraction between zero and one. |
| `basis` | Named orthonormal ILR basis or NULL for default Helmert. |
| `total` | Positive closure total. |

**What comes back.** Spatial fit with common-weight cokriging label.

**Interpretation and restrictions.** Special case of joint prediction
with all coordinates observed at all sites and separable covariance. The
common weights coincide with ordinary kriging. Not a general linear
model of coregionalization.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``96``)``)``, ``32``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`xy`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``32``)``, `[`rep`](https://rdrr.io/r/base/rep.html)`(``0``,``32``)``)`\
[`coda_cokriging`](https://wep69.github.io/agriCoDA/reference/coda_cokriging.md)`(``x``, ``xy``, range ``=`` ``5``)``$``method`

### `coda_dynamic()` \| Vector autoregression in ILR

**Interface (reference, not a call):**

\
[`coda_dynamic`](https://wep69.github.io/agriCoDA/reference/coda_dynamic.md)`(``x``, lag ``=`` ``1``, lambda ``=`` ``0``, shrinkage ``=`` ``0``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros. |
| `lag` | Positive integer VAR order. |
| `lambda` | Nonnegative ridge penalty on lag coefficients (unscaled sum of squares). |
| `shrinkage` | Isotropic covariance shrinkage fraction between zero and one. |

**What comes back.** Dynamic model with coefficients, Sigma, residuals
and spectral radius.

**Interpretation and restrictions.** Joint VAR with common lags,
unpenalized intercept and optional ridge. Gaussian innovation covariance
estimated by residual ML-style divisor and optional isotropic shrinkage.
Warns for spectral radius at least one; no automatic stationarity
correction.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``96``)``)``, ``32``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`s`` ``<-`` `[`coda_ts`](https://wep69.github.io/agriCoDA/reference/coda_ts.md)`(``x``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``32``)``)`\
[`coda_dynamic`](https://wep69.github.io/agriCoDA/reference/coda_dynamic.md)`(``s``, lambda ``=`` ``1``)``$``spectral_radius`

### `coda_forecast()` \| Joint compositional forecasts

**Interface (reference, not a call):**

\
[`coda_forecast`](https://wep69.github.io/agriCoDA/reference/coda_forecast.md)`(``object``, h ``=`` ``1``, B ``=`` ``0``, level ``=`` ``0.95``, seed ``=`` ``NULL``)`

**Arguments.**

| Argument | Meaning in this interface                                       |
|----------|-----------------------------------------------------------------|
| `object` | Fitted object of the corresponding class.                       |
| `h`      | Forecast horizon in observation steps.                          |
| `B`      | Number of simulation draws (zero disables forecast simulation). |
| `level`  | Marginal prediction interval probability between zero and one.  |
| `seed`   | Optional random seed (sets R random state).                     |

**What comes back.** List with centers, ILR, times and optional draws
and marginal intervals.

**Interpretation and restrictions.** Recursive VAR forecasting; center
is inverse ILR of conditional mean. Simulated marginal intervals
incorporate Gaussian innovation uncertainty only, not coefficient
uncertainty.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``96``)``)``, ``32``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`s`` ``<-`` `[`coda_ts`](https://wep69.github.io/agriCoDA/reference/coda_ts.md)`(``x``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``32``)``)`\
[`coda_forecast`](https://wep69.github.io/agriCoDA/reference/coda_forecast.md)`(`[`coda_dynamic`](https://wep69.github.io/agriCoDA/reference/coda_dynamic.md)`(``s``, lambda ``=`` ``1``)``, h ``=`` ``3``, B ``=`` ``10``)``$``center`

### `coda_kriging()` \| Separable compositional ordinary kriging

**Interface (reference, not a call):**

\
[`coda_kriging`](https://wep69.github.io/agriCoDA/reference/coda_kriging.md)`(``x``, ``coords``, ``range``, nugget ``=`` ``0.05``, shrinkage ``=`` ``0``, basis ``=`` ``NULL``, total ``=`` ``1``)`\
[`predict`](https://rdrr.io/r/stats/predict.html)`(``object``, ``newdata``, target ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"latent"``, ``"observation"``)``, joint ``=`` ``FALSE``, ``...``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros. |
| `coords` | Two-column matrix of projected coordinates in a common distance unit; rows aligned to x. |
| `range` | Positive exponential e-folding distance, in coordinate units. |
| `nugget` | Nonnegative independent nugget-to-spatial variance ratio. |
| `shrinkage` | Isotropic covariance shrinkage fraction between zero and one. |
| `basis` | Named orthonormal ILR basis or NULL for default Helmert. |
| `total` | Positive closure total. |
| `object` | Fitted object of the corresponding class. |
| `newdata` | New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate. |
| `target` | Latent field or independent new observation including nugget. |
| `joint` | Whether to compute full cross-site prediction covariance. |
| `...` | Additional graphics or prediction arguments. |

**What comes back.** Spatial fit; predict returns center, ILR, variance
factor, covariance and weights.

**Interpretation and restrictions.** Exponential correlation
exp(-h/range) and independent nugget ratio; range and nugget fixed by
the user. GLS constant mean and plug-in coordinate covariance, isotropic
shrinkage optional. Prediction targets latent field or new observation.
Projected coordinates only; no anisotropy or automatic variogram
fitting.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``96``)``)``, ``32``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`xy`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``32``)``, `[`rep`](https://rdrr.io/r/base/rep.html)`(``0``,``32``)``)`\
`f`` ``<-`` `[`coda_kriging`](https://wep69.github.io/agriCoDA/reference/coda_kriging.md)`(``x``, ``xy``, range ``=`` ``5``)`\
[`predict`](https://rdrr.io/r/stats/predict.html)`(``f``, ``xy``[``1``:``2``, ``]``)``$``center`

### `coda_map()` \| Plot spatial compositional predictions

**Interface (reference, not a call):**

\
[`coda_map`](https://wep69.github.io/agriCoDA/reference/coda_map.md)`(``prediction``, ``part``, values ``=`` ``NULL``, ``...``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `prediction` | Spatial prediction list returned by predict. |
| `part` | Name of the part to display. |
| `values` | Optional numeric values per site to display instead of center. |
| `...` | Additional graphics or prediction arguments. |

**What comes back.** Invisibly, plotted values.

**Interpretation and restrictions.** Point map in projected coordinates.
Optional values allow plotting uncertainty summaries for the selected
part. No interpolation to raster or CRS conversion.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``96``)``)``, ``32``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`xy`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``32``)``, `[`rep`](https://rdrr.io/r/base/rep.html)`(``0``,``32``)``)`\
`f`` ``<-`` `[`coda_kriging`](https://wep69.github.io/agriCoDA/reference/coda_kriging.md)`(``x``, ``xy``, range ``=`` ``5``)`\
[`coda_map`](https://wep69.github.io/agriCoDA/reference/coda_map.md)`(`[`predict`](https://rdrr.io/r/stats/predict.html)`(``f``, ``xy``)``, ``"A"``)`

### `coda_spatial_cv()` \| Spatial hold-group-out validation

**Interface (reference, not a call):**

\
[`coda_spatial_cv`](https://wep69.github.io/agriCoDA/reference/coda_spatial_cv.md)`(``x``, ``coords``, ``group``, ``range``, nugget ``=`` ``0.05``, shrinkage ``=`` ``0``, basis ``=`` ``NULL``, total ``=`` ``1``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros. |
| `coords` | Two-column matrix of projected coordinates in a common distance unit; rows aligned to x. |
| `group` | Spatial group label per row; groups are held out whole. |
| `range` | Positive exponential e-folding distance, in coordinate units. |
| `nugget` | Nonnegative independent nugget-to-spatial variance ratio. |
| `shrinkage` | Isotropic covariance shrinkage fraction between zero and one. |
| `basis` | Named orthonormal ILR basis or NULL for default Helmert. |
| `total` | Positive closure total. |

**What comes back.** Predictions, Aitchison errors and RMSE.

**Interpretation and restrictions.** Groups must be defined
independently of response. All sites of each group held out. Range,
nugget and shrinkage fixed in advance; no buffered or nested tuning.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``96``)``)``, ``32``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`xy`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``32``)``, `[`rep`](https://rdrr.io/r/base/rep.html)`(``0``,``32``)``)`\
[`coda_spatial_cv`](https://wep69.github.io/agriCoDA/reference/coda_spatial_cv.md)`(``x``, ``xy``, `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``4``, each ``=`` ``8``)``, range ``=`` ``5``)``$``rmse`

### `coda_spatial_simulate()` \| Joint conditional spatial simulation

**Interface (reference, not a call):**

\
[`coda_spatial_simulate`](https://wep69.github.io/agriCoDA/reference/coda_spatial_simulate.md)`(``object``, ``newdata``, B ``=`` ``100``, target ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"latent"``, ``"observation"``)``, seed ``=`` ``NULL``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `object` | Fitted object of the corresponding class. |
| `newdata` | New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate. |
| `B` | Number of simulation draws (zero disables forecast simulation). |
| `target` | Latent field or independent new observation including nugget. |
| `seed` | Optional random seed (sets R random state). |

**What comes back.** Array B by prediction site by part.

**Interpretation and restrictions.** Joint Gaussian prediction-error
draws using separable site and coordinate covariance with unknown
constant mean correction. Fixed fitted parameters; not a posterior over
covariance parameters.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``96``)``)``, ``32``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`xy`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``32``)``, `[`rep`](https://rdrr.io/r/base/rep.html)`(``0``,``32``)``)`\
`f`` ``<-`` `[`coda_kriging`](https://wep69.github.io/agriCoDA/reference/coda_kriging.md)`(``x``, ``xy``, range ``=`` ``5``)`\
[`dim`](https://rdrr.io/r/base/dim.html)`(`[`coda_spatial_simulate`](https://wep69.github.io/agriCoDA/reference/coda_spatial_simulate.md)`(``f``, ``xy``[``1``:``2``, ``]``, B ``=`` ``5``)``)`

### `coda_temporal_cv()` \| Expanding-window compositional validation

**Interface (reference, not a call):**

\
[`coda_temporal_cv`](https://wep69.github.io/agriCoDA/reference/coda_temporal_cv.md)`(``x``, ``initial``, h ``=`` ``1``, step ``=`` ``1``, lag ``=`` ``1``, lambda ``=`` ``0``, shrinkage ``=`` ``0``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros. |
| `initial` | Initial training length. |
| `h` | Forecast horizon in observation steps. |
| `step` | Spacing between forecast origins, in rows. |
| `lag` | Positive integer VAR order. |
| `lambda` | Nonnegative ridge penalty on lag coefficients (unscaled sum of squares). |
| `shrinkage` | Isotropic covariance shrinkage fraction between zero and one. |

**What comes back.** Aitchison errors by origin and horizon,
horizon-specific RMSE.

**Interpretation and restrictions.** Fixed model settings; refit at each
origin using only earlier data. Overlapping horizons are not
independent.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``96``)``)``, ``32``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`s`` ``<-`` `[`coda_ts`](https://wep69.github.io/agriCoDA/reference/coda_ts.md)`(``x``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``32``)``)`\
[`coda_temporal_cv`](https://wep69.github.io/agriCoDA/reference/coda_temporal_cv.md)`(``s``, initial ``=`` ``20``, h ``=`` ``2``, lambda ``=`` ``1``)``$``rmse`

### `coda_ts()` \| Regular compositional time series

**Interface (reference, not a call):**

\
[`coda_ts`](https://wep69.github.io/agriCoDA/reference/coda_ts.md)`(``x``, ``time``, basis ``=`` ``NULL``, total ``=`` ``1``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros. |
| `time` | Strictly increasing regularly spaced numeric times or Date/POSIX times. |
| `basis` | Named orthonormal ILR basis or NULL for default Helmert. |
| `total` | Positive closure total. |

**What comes back.** Series object containing ILR, time and basis.

**Interpretation and restrictions.** Requires strictly increasing
equally spaced observations. Does not fill missing dates; numeric time,
Date or POSIX time supported.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``96``)``)``, ``32``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`s`` ``<-`` `[`coda_ts`](https://wep69.github.io/agriCoDA/reference/coda_ts.md)`(``x``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``32``)``)`\
`s``$``step`

### `coda_variogram()` \| Empirical ILR cross-variograms

**Interface (reference, not a call):**

\
[`coda_variogram`](https://wep69.github.io/agriCoDA/reference/coda_variogram.md)`(``x``, ``coords``, ``breaks``, basis ``=`` ``NULL``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros. |
| `coords` | Two-column matrix of projected coordinates in a common distance unit; rows aligned to x. |
| `breaks` | Strictly increasing nonnegative distance-bin boundaries. |
| `basis` | Named orthonormal ILR basis or NULL for default Helmert. |

**What comes back.** List with table, cross_variogram array and basis.

**Interpretation and restrictions.** Matrix-valued empirical
semivariograms by projected distance bin; trace is half the mean squared
Aitchison increment. Empty bins return NA.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``96``)``)``, ``32``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`xy`` ``<-`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``32``)``, `[`rep`](https://rdrr.io/r/base/rep.html)`(``0``,``32``)``)`\
[`coda_variogram`](https://wep69.github.io/agriCoDA/reference/coda_variogram.md)`(``x``, ``xy``, `[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``5``, ``10``, ``32``)``)``$``table`

### `coda_wavelet()` \| Multivariate Haar wavelet decomposition

**Interface (reference, not a call):**

\
[`coda_wavelet`](https://wep69.github.io/agriCoDA/reference/coda_wavelet.md)`(``x``, levels ``=`` ``NULL``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros. |
| `levels` | Number of dyadic Haar levels, or NULL for all levels. |

**What comes back.** Detail matrices, approximation, scale energy and
total energy.

**Interpretation and restrictions.** Orthonormal dyadic Haar DWT of ILR
coordinates; sum of squared coefficients is energy, invariant to
orthonormal ILR rotations. No padding, coherence, significance or
continuous Morlet analysis.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``96``)``)``, ``32``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`s`` ``<-`` `[`coda_ts`](https://wep69.github.io/agriCoDA/reference/coda_ts.md)`(``x``, `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``32``)``)`\
[`coda_wavelet`](https://wep69.github.io/agriCoDA/reference/coda_wavelet.md)`(``s``)``$``energy`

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

### `coda_block_bootstrap()` \| Circular moving-block bootstrap

**Cross-module recipe.** Primary treatment:
[uncertainty](https://wep69.github.io/agriCoDA/articles/uncertainty.md).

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

### `coda_uncertainty()` \| Summarize uncertainty draws

**Cross-module recipe.** Primary treatment:
[uncertainty](https://wep69.github.io/agriCoDA/articles/uncertainty.md).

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

- Egozcue, J. J., et al. (2003). Isometric Logratio Transformations for
  Compositional Data Analysis. *Mathematical Geology*, 35(3), 279–300.
  <https://doi.org/10.1023/A:1023818214614>
- waveslim documentation: Discrete Wavelet Transform.
  <https://search.r-project.org/CRAN/refmans/waveslim/html/dwt.html>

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
· [Multiblock analysis, size-shape and mixture
experiments](https://wep69.github.io/agriCoDA/articles/multiblock-mixtures.md)
· [Real-data case studies: botanical morphometry and agricultural
soils](https://wep69.github.io/agriCoDA/articles/real-cases.md) ·
[Scientific validation, diagnostics and reproducible
reporting](https://wep69.github.io/agriCoDA/articles/release-validation.md)
