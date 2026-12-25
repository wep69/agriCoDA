# agriCoDA: From Compositional Data Foundations to Advanced Statistical Workflows in Agricultural and Environmental Sciences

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

### 1. Why this tutorial exists

Compositional data analysis becomes difficult when several decisions are
introduced at the same time: what constitutes a whole, which information
is relative or absolute, how zeros arise, what coordinate system
represents the scientific question, whether observations are
independent, whether a model is estimable, how prediction is validated,
and how uncertainty is communicated. This tutorial is the recommended
entry point to agriCoDA. It follows the pedagogical organization of the
supplied mixedFlowR integrative tutorial, adapted to the geometry of
compositional data. The intention is not to teach 147 unrelated
commands, but to make visible a sequence of scientific decisions.

**Begin with the scientific whole, measurement scale and experimental
unit. Audit the data. Choose the geometry and model that answer the
question. Diagnose, validate and quantify uncertainty before
interpreting the result.**

The same rule applies when a researcher compares soil texture, studies
relative biomass allocation, analyzes a microbial profile or predicts
changes in land cover. A sophisticated model is useful only when its
additional structure addresses a scientific need. In particular, an
estimator designed for independent positive compositions cannot be
transferred automatically to structural zeros, repeated observations, or
a spatial survey. A method may be mathematically valid under its
assumptions and still be inappropriate for a particular experiment.

#### Learning objectives

After this tutorial the reader should be able to:

1.  identify the scientific whole and preserve original totals and
    metadata;
2.  distinguish a composition, a subcomposition, an amalgamation and a
    vector of commensurable morphometric dimensions;
3.  derive closure, the geometric mean, CLR and ILR coordinates and
    Aitchison distance;
4.  classify zero and missing-value mechanisms and document the
    consequences of deterministic preprocessing;
5.  select a coordinate system or alternative geometry and freeze the
    training specification for new data;
6.  compare distributions, ordination, grouping and supervised methods
    without confusing their estimands;
7.  encode a supported agricultural design, fit a joint compositional
    response model and interpret adjusted centers and contrasts;
8.  distinguish confidence, credible and predictive intervals, relevance
    and equivalence;
9.  select components and balances, fit constrained log-contrasts and
    assess predictive performance without leakage;
10. analyze relative omics contrasts and descriptive networks without
    claiming absolute abundance or causality;
11. fit spatial and temporal models within their actual scope, and use
    appropriate validation units;
12. integrate multiple simplexes, separate size and shape and design
    mixture experiments;
13. report reproducible outputs and navigate every exported function
    through the focused reference cards.

### 2. Package map and a first inspection

| Scientific stage | Main question | Start with | Continue in |
|----|----|----|----|
| Foundations | What information is relative? | [`coda_data()`](https://wep69.github.io/agriCoDA/reference/coda_data.md), [`coda_audit()`](https://wep69.github.io/agriCoDA/reference/coda_audit.md), [`coda_close()`](https://wep69.github.io/agriCoDA/reference/coda_close.md) | Foundations |
| Representation | Are zeros, metrics or balances consequential? | [`coda_zero_audit()`](https://wep69.github.io/agriCoDA/reference/coda_zero_audit.md), [`coda_transform()`](https://wep69.github.io/agriCoDA/reference/coda_transform.md) | Transformations |
| Exploration | What relative patterns occur? | [`coda_variation()`](https://wep69.github.io/agriCoDA/reference/coda_variation.md), [`coda_pca()`](https://wep69.github.io/agriCoDA/reference/coda_pca.md) | Multivariate analysis |
| Inference | Do designed treatments change a composition? | [`coda_design()`](https://wep69.github.io/agriCoDA/reference/coda_design.md), [`coda_experiment()`](https://wep69.github.io/agriCoDA/reference/coda_experiment.md) | Experimentation |
| Uncertainty | How precise or practically important is the contrast? | [`coda_bootstrap()`](https://wep69.github.io/agriCoDA/reference/coda_bootstrap.md), [`coda_bayes_regression()`](https://wep69.github.io/agriCoDA/reference/coda_bayes_regression.md) | Uncertainty |
| Prediction | Which relative predictors generalize? | [`coda_ml()`](https://wep69.github.io/agriCoDA/reference/coda_ml.md), [`coda_nested_cv()`](https://wep69.github.io/agriCoDA/reference/coda_nested_cv.md) | Prediction |
| Omics | What changes relative to a reference? | [`coda_omics()`](https://wep69.github.io/agriCoDA/reference/coda_omics.md), [`coda_differential()`](https://wep69.github.io/agriCoDA/reference/coda_differential.md) | Omics |
| Space and time | Where or when can we predict? | [`coda_kriging()`](https://wep69.github.io/agriCoDA/reference/coda_kriging.md), [`coda_dynamic()`](https://wep69.github.io/agriCoDA/reference/coda_dynamic.md) | Spatial and temporal |
| Integration | How are distinct simplexes or ingredients related? | [`coda_multiblock()`](https://wep69.github.io/agriCoDA/reference/coda_multiblock.md), [`coda_mixture_regression()`](https://wep69.github.io/agriCoDA/reference/coda_mixture_regression.md) | Multiblock and mixtures |
| Real data | Does the workflow match the measurement and sampling process? | [`coda_size_shape()`](https://wep69.github.io/agriCoDA/reference/coda_size_shape.md), [`coda_eda()`](https://wep69.github.io/agriCoDA/reference/coda_eda.md) | Case studies |
| Reproduction | What evidence supports this result? | [`coda_assumption_audit()`](https://wep69.github.io/agriCoDA/reference/coda_assumption_audit.md), [`coda_report()`](https://wep69.github.io/agriCoDA/reference/coda_report.md) | Validation |

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`agriCoDA`](https://wep69.github.io/agriCoDA/)`)`\
[`packageVersion`](https://rdrr.io/r/utils/packageDescription.html)`(``"agriCoDA"``)`\
`registry`` ``<-`` `[`coda_methods`](https://wep69.github.io/agriCoDA/reference/coda_methods.md)`(``)`\
[`table`](https://rdrr.io/r/base/table.html)`(``registry``$``module``)`\
[`coda_methods`](https://wep69.github.io/agriCoDA/reference/coda_methods.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"geometry"``, ``"transformations"``)``)`

Optional methods delegate estimation to packages such as MASS, vegan,
pls, DirichletReg, nnet, nlme, posterior, ranger, xgboost and e1071.
Check an optional engine with
[`requireNamespace("package", quietly=TRUE)`](https://rdrr.io/r/base/ns-load.html)
before fitting. The native core does not require these suggested
packages for its elementary geometric operations. The method registry is
a static inventory, not an automatic capability or correctness test. To
list installed optional packages, inspect
`packageDescription("agriCoDA")$Suggests` and use
[`requireNamespace()`](https://rdrr.io/r/base/ns-load.html)
individually. An unavailable backend must be reported explicitly, not
silently replaced with a different estimator.

#### Data used in the tutorial

| File or dataset | Status | Scientific role |
|----|----|----|
| `soil_texture_example.csv` | Frozen synthetic, packaged | Closure, ternary display, basic geometry |
| `reference_020.csv` | Frozen synthetic, packaged | Power and weighted transformations |
| `reference_030.csv` | Frozen synthetic, packaged | Covariance PCA and multivariate calculations |
| `reference_040.csv` and expected file | Frozen synthetic, packaged | Two-group joint contrast |
| `reference_050.csv` and expected file | Frozen synthetic, packaged | Conjugate Bayesian calculation |
| `reference_060.csv` and expected file | Frozen synthetic, packaged | Sparse Gaussian log-contrast |
| `reference_070.csv` and expected file | Frozen synthetic, packaged | Collocated spatial prediction |
| [`datasets::iris`](https://rdrr.io/r/datasets/iris.html) / scikit-learn Iris | Real observations | Morphometric size and shape; independent reference |
| [`robCompositions::gemas`](https://rdrr.io/pkg/robCompositions/man/gemas.html) | External; not executed here | Agricultural soil survey; conditional local script |
| Deterministic and seeded examples | Simulated or formula-defined | Design, dynamics, mixing and validation practice |

The fixtures were originally prepared for numerical validation. Their
numbers are not field estimates. When the examples introduce treatment
labels or group IDs, the labels are didactic. Some additional
simulations use the seed 260818 for continuity with the pedagogical
model, while established package test seeds are retained where they are
informative. The same code and fixture should be retained across methods
when comparing representations, rather than regenerating an unrelated
dataset for each comparison.

The following chapters provide the conceptual path and short examples.
They are reading examples; the five self-contained workflows later in
the tutorial are the executable teaching chunks. Each focused vignette
includes the detailed function interfaces, isolated help recipes,
further diagnostics and exercises. For a class, begin with closure and
geometric interpretation before introducing a complex estimator. For
research, choose the chapter by the scientific estimand, then follow the
applicable diagnostic and validation steps.

## Part I. Foundations and Aitchison geometry

Read the [focused
vignette](https://wep69.github.io/agriCoDA/articles/fundamentals.md) for
complete setup, detailed examples, diagnostic questions and the
function-level reference. The following extracts provide a conceptual
path; example code requiring prior objects is displayed rather than
evaluated here.

### Start with a scientific whole, not a column sum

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

### A small reproducible soil example

The four rows distributed as `soil_texture_example.csv` are synthetic
and intended for demonstration, not a sample of a particular farm. The
`site` identifier is not a part. Keep it as metadata. Read the file
using [`system.file()`](https://rdrr.io/r/base/system.file.html) so that
the script can be run from an arbitrary working directory after
installation.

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

### Derive logratios by hand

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

## Part II. Zeros, censoring, logratios and alternative geometry

Read the [focused
vignette](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md)
for complete setup, detailed examples, diagnostic questions and the
function-level reference. The following extracts provide a conceptual
path; example code requiring prior objects is displayed rather than
evaluated here.

### Multiplicative replacement and sensitivity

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

![Figure 2. Exact logratio sensitivity under multiplicative replacement
for (2,0,3). Calculated independently from the formula, not from an R
fit.](figures/02-zero-sensitivity.png)

Figure 2. Exact logratio sensitivity under multiplicative replacement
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

### Four ways to represent relative information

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

## Part III. Distributions, ordination and multivariate structure

Read the [focused
vignette](https://wep69.github.io/agriCoDA/articles/multivariate-analysis.md)
for complete setup, detailed examples, diagnostic questions and the
function-level reference. The following extracts provide a conceptual
path; example code requiring prior objects is displayed rather than
evaluated here.

### Covariance PCA and principal coordinates

Let $`Z`$ be an $`n\times q`$ ILR matrix and $`Z_c`$ its column-centered
version. Covariance PCA diagonalizes
$`S=Z_c^\top Z_c/(n-1)=U\Lambda U^\top`$. Scores are $`Z_cU`$, and the
proportion of total variation explained by component $`j`$ is
$`\lambda_j/\sum_k\lambda_k`$. The sum of eigenvalues equals total
Aitchison variation. The original part-space contrast loadings are
obtained from $`VU`$. Since each column sums to zero, an axis reflects
an opposition among parts. Do not interpret a large loading as an
independent amount effect. Reversing the sign of a score and its
loadings leaves the analysis unchanged.

Covariance PCA in the full ILR space is invariant to a change of
orthonormal basis, up to numerical and eigenspace ambiguities.
Standardizing each ILR coordinate to unit variance changes that
property. When two eigenvalues are equal, axes within their eigenspace
can rotate without changing fitted geometry. Therefore a backend
benchmark should compare eigenvalues, distances or reconstructed
subspaces rather than requiring identical score signs. In
two-dimensional displays, compare the retained fraction of variation
before interpreting apparent distances.

PCoA starts from pairwise distances rather than from a covariance
matrix. On Euclidean ILR distances it gives the same full-dimensional
geometry as covariance PCA, up to orientation. Use the distance matrix
as a common object for checking implementation rather than forcing its
axes to agree with PCA. A biplot with singular-value allocation $`a`$
represents row scores and part contrast directions jointly. If all axes
are retained, their product reconstructs centered CLR; a two-axis biplot
is an approximation. Arrow scaling and visual aspect ratios must be
documented because arbitrary rescaling changes graphical interpretation.

![Figure 3. Independent covariance PCA of a positive synthetic reference
fixture. Axis signs are arbitrary; this is not a package runtime
result.](figures/03-pca.png)

Figure 3. Independent covariance PCA of a positive synthetic reference
fixture. Axis signs are arbitrary; this is not a package runtime result.

### Clustering, stability and mixtures

Ward’s hierarchical method merges clusters to minimize the increase in
within-cluster squared Euclidean dispersion; because ILR is isometric,
this is an Aitchison clustering criterion. K-means minimizes squared
distances to centers. PAM chooses observed medoids but the package also
reports Aitchison centers; the backend stores medoids. Complete and
average linkage use different definitions of intergroup distance. They
can give different partitions even on the same distance matrix. Neither
a dendrogram cut nor an apparently separated cloud proves that a true
biological class exists.

For sample $`i`$, let $`a_i`$ be average within-cluster distance and
$`b_i`$ the smallest average distance to another cluster. The silhouette
$`(b_i-a_i)/\max(a_i,b_i)`$ expresses local separation; singleton
silhouettes are set to zero in the native implementation. Low or
negative values suggest ambiguous membership. Stability resampling
refits the clustering and compares original clusters with the
best-matched refitted clusters through Jaccard overlap. Label numbers
have no identity across fits. A best match is not necessarily
one-to-one, and the overlap is assessed only on available distinct
observations. Missing or failed replicates should be retained in the
record, not quietly discarded. These procedures assume the resampling
units are appropriate. A mixture of Gaussian components in ILR yields a
mixture of logistic-normal populations. Its BIC and posterior membership
uncertainty describe a fitted mixture, not a proof of ecological types.
Mixture fitting can fail when dimensions or small groups do not support
the requested covariance model.

## Part IV. Regression and agricultural experimental design

Read the [focused
vignette](https://wep69.github.io/agriCoDA/articles/experiment.md) for
complete setup, detailed examples, diagnostic questions and the
function-level reference. The following extracts provide a conceptual
path; example code requiring prior objects is displayed rather than
evaluated here.

### Distinguish the predictor from the response

An agronomic experiment can involve composition on either side of a
model. Suppose yield is measured in tonnes per hectare and soil texture
is the predictor. The response is scalar, and the relationship to
relative soil fractions can be represented by a log-contrast. In a
second study, the measured response is the distribution of dry biomass
among leaves, stems and roots. Treatment, blocks and covariates explain
a vector of proportions. The response belongs to the simplex; fitting a
separate ordinary ANOVA to each percentage neither respects the
covariance nor supplies a joint compositional estimand. A third
possibility is a set of counts, such as the number of individuals in
each species category. Counts retain sampling totals and may require a
multinomial distribution rather than a continuous logistic-normal model.

The experimental unit is the unit randomized to a treatment. The sampled
leaf, sequenced aliquot or repeated harvest may be a subsample, not an
independent replicate. A composition is a vector associated with one
observational unit; its $`D`$ parts are not $`D`$ replicates. Before
choosing a model, identify blocks, treatment factors, whole plots and
measurement occasions. The design interface validates supported
structures but cannot reconstruct actual randomization from a
rectangular table. Keep the original field book and protocol. This
principle is adapted from the design-first teaching strategy in the
supplied mixedFlowR tutorial.

### From the omnibus test to adjusted centers and contrasts

A MANOVA tests whether the vector of effects is zero. Pillai’s trace is
the default criterion; Wilks, Hotelling-Lawley and Roy provide
alternative summaries. Sequential type I tests depend on term order when
the design is nonorthogonal. An explicit reduced-versus-full nested
comparison provides a more targeted hypothesis using identical responses
and bases. Do not treat a univariate F test for a two-part composition
as if it were a higher-dimensional MANOVA.

For adjusted treatment centers, create a reference grid with the same
covariate levels or scientifically meaningful weights for each
treatment. Average the linear predictors in ILR, then return to the
simplex. If $`L`$ is a one-row contrast of the design matrix,
$`\widehat d=L\widehat B`$ and $`C=h\widehat\Sigma`$ with
$`h=L(X^\top X)^{-1}L^\top`$. The joint statistic is
$`T^2=\widehat d C^{-1}\widehat d^\top`$ and $`F=(\nu-q+1)T^2/(q\nu)`$
under the stated Gaussian fixed-model assumptions. A global contrast
p-value is adjusted across the chosen family, Holm by default. Pointwise
ILR intervals are not simultaneous confidence regions for all parts.
Back-transforming endpoints individually does not produce a valid joint
simplex interval.

The Aitchison effect size is the norm of the difference of centers in
ILR space. A global distance loses directional information, so report
the actual CLR differences or selected scientific ratios alongside it.
The relevance threshold must be defined in the correct metric and
justified independently. A point estimate above a threshold is not a
probability statement; use the uncertainty tools for that distinction. A
nonsignificant test does not establish equivalence.

## Part V. Bootstrap, Bayesian inference, uncertainty and sensitivity

Read the [focused
vignette](https://wep69.github.io/agriCoDA/articles/uncertainty.md) for
complete setup, detailed examples, diagnostic questions and the
function-level reference. The following extracts provide a conceptual
path; example code requiring prior objects is displayed rather than
evaluated here.

### Conjugate Bayesian regression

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

![Figure 4. Independent univariate Gaussian conjugate illustration with
known variance, not the multivariate MNIW model
fit.](figures/05b-posterior.png)

Figure 4. Independent univariate Gaussian conjugate illustration with
known variance, not the multivariate MNIW model fit.

For `type="center"`, each draw gives the inverse ILR fixed linear
predictor. For `type="predictive"`, add a residual vector before
inversion. In a mixed model this also includes a new group intercept
when requested. The array has dimensions draw by row by part; the same
draw across prediction rows shares the same parameters. Never
independently shuffle the posterior samples of two treatments when
estimating their difference. That would discard posterior covariance.
Coordinatewise or partwise quantile summaries are marginal, not a
jointly calibrated set of possible compositions.

### Practical relevance and equivalence

For paired posterior composition draws $`x_s,y_s`$, calculate
$`d_s=d_A(x_s,y_s)`$. The fraction with $`d_s\ge\delta`$ estimates
posterior probability of exceeding the scientific threshold if the draws
are posterior draws. The same calculation from bootstrap draws is a
bootstrap frequency, not a posterior probability or a p-value. An
independent-draw MCSE is appropriate only for independent draws, not an
autocorrelated Gibbs chain. The threshold must be justified for the
particular parts and metric; there is no universal agronomic cutoff.

Scalar TOST tests both sides of a prespecified interval
$`(-\delta,\delta)`$; equivalence requires rejection of both nulls. For
a vector of ILR effects, the package uses a conservative upper bound
$`U=\|\widehat d\|+\sqrt{r^2\lambda_{\max}(C)}`$, where $`C`$ is the
contrast covariance and $`r^2=q\nu F_{q,\nu-q+1;1-\alpha}/(\nu-q+1)`$.
If $`U<\delta`$, the entire confidence ellipsoid is within the
equivalence ball. Failure to establish equivalence is inconclusive; it
does not prove an important difference. With many dimensions and small
samples the bound may be very wide.

![Figure 5. Independent frozen equivalence simulation, true distance
0.25, margin 0.50. Error bars are Wilson intervals for the simulated
declaration rate.](figures/05-equivalence.png)

Figure 5. Independent frozen equivalence simulation, true distance 0.25,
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

## Part VI. Selection, balances and compositional machine learning

Read the [focused
vignette](https://wep69.github.io/agriCoDA/articles/prediction.md) for
complete setup, detailed examples, diagnostic questions and the
function-level reference. The following extracts provide a conceptual
path; example code requiring prior objects is displayed rather than
evaluated here.

### Sparse log-contrast regression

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

![Figure 6. Synthetic observations and the sparse independent reference
line, not a package fit.](figures/06-sparse.png)

Figure 6. Synthetic observations and the sparse independent reference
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

### Nested grouped cross-validation: the core evaluation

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

![Figure 7. Explicit illustrative outer fold allocation for 12
independent groups. This is a schematic assignment, not a fitted R
result.](figures/06b-folds.png)

Figure 7. Explicit illustrative outer fold allocation for 12 independent
groups. This is a schematic assignment, not a fitted R result.

Group folds keep all rows of a group together. The grouping algorithm
balances row counts and is not class-stratified; a binary training fold
without both classes fails. That failure must be reported. The candidate
grid below is fixed before evaluation. It uses synthetic group
assignments for illustrating the logic; they are not real farms. The
sparse reference fixture contains 48 rows, so 12 groups of four are
compatible with the package tests.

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

## Part VII. Omics, relative differential analysis and interpretability

Read the [focused
vignette](https://wep69.github.io/agriCoDA/articles/omics-interpretability.md)
for complete setup, detailed examples, diagnostic questions and the
function-level reference. The following extracts provide a conceptual
path; example code requiring prior objects is displayed rather than
evaluated here.

### Differential analysis with a reference set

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

### Interpret predictive models without violating closure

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

For scenario explanation, multiply one part by factor f and close again.
All ratios among the unchanged parts are preserved. If the model is a
linear log-contrast, the predicted change is $`\beta_j\log f`$. This
supplies a transparent interpretation check. For a nonlinear model, the
same perturbation can yield different changes depending on the starting
composition. Do not extrapolate to implausible compositions or claim the
calculation is a treatment intervention. Examine whether a feasible
biological action could produce the proposed relative change and whether
the model has support in that region.

## Part VIII. Spatial and temporal compositional workflows

Read the [focused
vignette](https://wep69.github.io/agriCoDA/articles/spatial-temporal.md)
for complete setup, detailed examples, diagnostic questions and the
function-level reference. The following extracts provide a conceptual
path; example code requiring prior objects is displayed rather than
evaluated here.

### Ordinary compositional kriging and its restricted cokriging counterpart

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

![Figure 8. Observed synthetic sites (circles) and frozen independent
spatial reference predictions (squares); the color scale is the fraction
of C.](figures/08-spatial.png)

Figure 8. Observed synthetic sites (circles) and frozen independent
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

### Temporal compositions and VAR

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

![Figure 9. Deterministic regular teaching series with relative
allocation, computed directly from the stated formula. Not a
forecast.](figures/08b-temporal.png)

Figure 9. Deterministic regular teaching series with relative
allocation, computed directly from the stated formula. Not a forecast.

For a stable stochastic teaching example, generate ILR innovations and a
modest autoregressive coefficient. This separates the process used for
forecast practice from the deliberate change in the first example.

Forecasts simulate joint innovations and recurse through time,
preserving closure for each trajectory. Parameter uncertainty is not
included. Temporal CV expands the training window, refitting at each
origin and predicting future observations only. Report error by horizon
because a one-step forecast and a six-step forecast are different tasks.
Overlapping forecast origins have dependent errors, so ordinary
independent-sample confidence intervals for their performance are not
automatically justified.

## Part IX. Multiblock analysis, size-shape and mixture experiments

Read the [focused
vignette](https://wep69.github.io/agriCoDA/articles/multiblock-mixtures.md)
for complete setup, detailed examples, diagnostic questions and the
function-level reference. The following extracts provide a conceptual
path; example code requiring prior objects is displayed rather than
evaluated here.

### More than one simplex can describe one agricultural unit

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

### Mixture experiments are not ordinary factorial experiments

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

![Figure 10. Exact hypothetical Scheffé response on a finite
simplex-lattice grid. The ring identifies the highest evaluated
response; not field data or a continuous
optimum.](figures/09-mixture.png)

Figure 10. Exact hypothetical Scheffé response on a finite
simplex-lattice grid. The ring identifies the highest evaluated
response; not field data or a continuous optimum.

Because the response was constructed by the exact model, this is a
mathematical recovery exercise. No residual error was simulated, so the
perfect fit is not evidence of predictive adequacy in a laboratory. The
finite optimum may be slightly below the continuous maximum; increasing
the grid resolution can improve the discretization but not correct model
error. Extrapolating to an ingredient proportion absent from the actual
feasible region is not a useful recommendation.

## Part X. Real-data case studies: botanical morphometry and agricultural soils

Read the [focused
vignette](https://wep69.github.io/agriCoDA/articles/real-cases.md) for
complete setup, detailed examples, diagnostic questions and the
function-level reference. The following extracts provide a conceptual
path; example code requiring prior objects is displayed rather than
evaluated here.

### Case A: botanical size and shape in Iris

The Iris dataset contains 150 flowers, 50 in each of three species, with
four positive measurements in centimetres: sepal length, sepal width,
petal length and petal width. These are commensurable linear dimensions,
not mutually exclusive or exhaustive material parts. Closing them to one
defines relative shape; it does not represent the distribution of
physical mass or area. A geometric mean provides a common size index.
The shape coordinates remove this common multiplicative size. The same
observations can therefore be investigated using ordinary measurement
geometry, relative shape geometry and size-shape relationships.

The independently calculated geometric mean of the individual size
indices is 1.538092 cm for *Iris setosa*, 3.082886 cm for *Iris
versicolor* and 3.829568 cm for *Iris virginica*. The earlier reference
used `scikit-learn::load_iris` in Python; the R dataset corresponds to
this widely distributed example, but compare the actual values and
versions rather than assuming exact identity. The point summaries are
descriptive; no inference about population size or ecological adaptation
is made here.

| Species | n | Geometric mean size (cm) | Sepal length share | Sepal width share | Petal length share | Petal width share |
|----|---:|---:|---:|---:|---:|---:|
| setosa | 50 | 1.5381 | 0.49546 | 0.33803 | 0.14403 | 0.02248 |
| versicolor | 50 | 3.0829 | 0.41618 | 0.19366 | 0.29789 | 0.09227 |
| virginica | 50 | 3.8296 | 0.38467 | 0.17345 | 0.32413 | 0.11774 |

The last four columns are independently calculated closed geometric
centers of the relative shapes, not shares of floral area. Each species
center sums to one up to rounding. The relative petal dimensions
increase across the displayed species sequence, while relative sepal
dimensions decrease. That pattern does not mean individual flowers
change from one species into another as they grow. It illustrates how
relative shape can distinguish measured groups even after common size is
removed.

![Figure 11. Real Iris observations from scikit-learn, geometric size in
centimetres and independent covariance PCA of CLR shape. Species are
observational labels, not treatments.](figures/10-iris.png)

Figure 11. Real Iris observations from scikit-learn, geometric size in
centimetres and independent covariance PCA of CLR shape. Species are
observational labels, not treatments.

## Part XI. Scientific validation, diagnostics and reproducible reporting

Read the [focused
vignette](https://wep69.github.io/agriCoDA/articles/release-validation.md)
for complete setup, detailed examples, diagnostic questions and the
function-level reference. The following extracts provide a conceptual
path; example code requiring prior objects is displayed rather than
evaluated here.

### Statistical calibration is a different experiment

The joint Gaussian contrast statistic follows an F law under independent
multivariate normal errors, common covariance and estimable parameters.
The validation simulation varied total sample size n=24,60,120, parts
D=3,6, Gaussian or rescaled t with five degrees of freedom, and effect 0
or 0.5 on the first ILR coordinate. There were 400 replications per cell
and 24 cells, or 9,600 replications. For a rejection count k out of R,
$`\widehat p=k/R`$ and Monte Carlo standard error is
$`\sqrt{\widehat p(1-\widehat p)/R}`$. A Wilson interval is useful even
for zero counts. These intervals describe uncertainty about the
simulated rejection frequency, not uncertainty about a particular
composition or field treatment.

![Figure 12. Independently simulated Gaussian null rejection rates from
the frozen 0.9.0 table, with 95% Wilson intervals. The dotted line is
the nominal 5% rate.](figures/11-calibration.png)

Figure 12. Independently simulated Gaussian null rejection rates from
the frozen 0.9.0 table, with 95% Wilson intervals. The dotted line is
the nominal 5% rate.

Under Gaussian errors the simulated null rejection rates ranged from
3.0% to 6.75%. Under t errors they ranged from 4.0% to 7.25%. These
variations reflect Monte Carlo error and possible departure from exact
calibration under non-Gaussian errors. The result does not demonstrate
uniform calibration for every covariance, sample size, dimension or
design. With D=3 and n=24 under t errors, 29 out of 400 null datasets
were rejected, 7.25%, with Wilson bounds about 5.10% and 10.22%. A
larger simulation and a wider range of plausible data-generating
mechanisms are needed before making general performance claims. The
1.0.0 equivalence study further shows the conservative behavior
discussed in the uncertainty vignette. Neither study substitutes for
running the R implementation on the corresponding scenarios.

### Connecting the remaining scientific decisions

The basic Aitchison distance is the Euclidean norm in ILR coordinates;
the center is the closed vector of componentwise geometric means.
Variation is the sample variance of each pairwise logratio. The focused
foundations chapter derives these properties and contrasts
subcomposition with amalgamation. Weighted geometry changes the metric;
alpha and ChiPower offer power-based alternatives, while positive parts
remain required for ordinary logratios. Learn and freeze all
data-derived preprocessing within training. For independent probability
modeling, the Dirichlet has a restricted covariance structure and the
logistic-normal allows a joint Gaussian covariance in ILR. Choose the
family from the observation process, not a visual fit alone.

The scalar regression uses a sum-zero log-contrast; the joint response
model uses ILR as the multivariate dependent variable. In a split-plot
or repeated design, the native frequentist mixed models fit coordinates
separately. The Bayesian hierarchical extension estimates joint
covariance for one random-intercept level only. Bootstrap whole groups
when groups are the independent sampling units, and preserve paired
posterior draws for a contrast. No native procedure guarantees
calibration under arbitrary dependence. Relative omics associations
depend on the reference set, and interpretation of pivot permutations is
predictive rather than causal. See the corresponding focused chapters
for details and worked examples.

For complete exhaustive compositions with true zeros, Hellinger distance
offers a different geometry. Retain total and relative information
separately; for positive morphometric dimensions, geometric mean size
and CLR shape exactly reconstruct log measurements. The mixture
optimizer operates on finite feasible candidates, and a Pareto set
requires a separate preference criterion. In temporal analysis, Haar
energy and mean-change candidates are descriptive, not tests of
coherence or regime significance. The joint spatial covariance is
separable and parameters are treated as fixed; parameter uncertainty is
not propagated.

#### Selected companion figures

![Figure 13. Exact closure after multiplying the sand part by a factor.
The silt/clay ratio stays constant.](figures/01b-perturbation.png)

Figure 13. Exact closure after multiplying the sand part by a factor.
The silt/clay ratio stays constant.

![Figure 14. Observed points in the frozen synthetic two-group fixture,
with independently calculated ILR means (crosses). Groups are teaching
labels.](figures/04-experiment.png)

Figure 14. Observed points in the frozen synthetic two-group fixture,
with independently calculated ILR means (crosses). Groups are teaching
labels.

![Figure 15. Independently computed CLR proportionality matrix from the
frozen five-part synthetic fixture. This is a descriptive numerical
display, not a significant network.](figures/07-proportionality.png)

Figure 15. Independently computed CLR proportionality matrix from the
frozen five-part synthetic fixture. This is a descriptive numerical
display, not a significant network.

![Figure 16. Independently calculated Haar detail and approximation
energy of the deterministic series shown in the temporal
chapter.](figures/08c-haar.png)

Figure 16. Independently calculated Haar detail and approximation energy
of the deterministic series shown in the temporal chapter.

![Figure 17. Independently evaluated finite-grid Pareto set for the
hypothetical response and costs.](figures/09b-pareto.png)

Figure 17. Independently evaluated finite-grid Pareto set for the
hypothetical response and costs.

## Part XII. Five integrated workflows

Each of the following scripts begins with its own inputs and can be
extracted into an independent R file. The five illustrate progressively
different scientific targets rather than five competing algorithms. No R
results from these scripts have been produced in the preparation
environment. When an optional engine is needed it is checked explicitly.
Work in a fresh session and retain printed diagnostics. If any fit
fails, do not proceed to report its estimates until the problem is
understood.

### Workflow A. From soil texture audit to descriptive geometry and report

The question is how the relative distribution of texture differs among
four teaching sites. The whole is the measured texture fraction; the row
is a sample and the site identifier is metadata. No randomized treatment
or inferential population is asserted. Because the packaged values are
positive, no imputation is needed. Aitchison distances and covariance
PCA are appropriate for descriptive logratio structure. The example also
creates a deliberately modified copy to investigate what a rounded zero
would do; it must not be represented as the original dataset.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`agriCoDA`](https://wep69.github.io/agriCoDA/)`)`\
`soil`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"extdata"``,``"soil_texture_example.csv"``,package``=``"agriCoDA"``)``)`\
`parts`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"sand"``,``"silt"``,``"clay"``)`\
`x`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``soil``[``parts``]``)``; `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``x``)`` ``<-`` ``soil``$``site`\
`obj`` ``<-`` `[`coda_data`](https://wep69.github.io/agriCoDA/reference/coda_data.md)`(``soil``,parts``=``parts``,total``=``100``,units``=``"%"``)`\
`audit`` ``<-`` `[`coda_audit`](https://wep69.github.io/agriCoDA/reference/coda_audit.md)`(``obj``)``;`[`print`](https://rdrr.io/r/base/print.html)`(``audit``)`\
`ed`` ``<-`` `[`coda_eda`](https://wep69.github.io/agriCoDA/reference/coda_eda.md)`(``x``,total``=``100``)``;`[`print`](https://rdrr.io/r/base/print.html)`(``ed``$``center``)``;`[`print`](https://rdrr.io/r/base/print.html)`(``ed``$``variation``)`\
`z`` ``<-`` `[`coda_ilr`](https://wep69.github.io/agriCoDA/reference/coda_ilr.md)`(``x``)``;`[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(`[`coda_ilr_inv`](https://wep69.github.io/agriCoDA/reference/coda_ilr_inv.md)`(``z``,total``=``100``)``)``-``100``)``<``1e-10``)``)`\
`p`` ``<-`` `[`coda_pca`](https://wep69.github.io/agriCoDA/reference/coda_pca.md)`(``x``,ncomp``=``2``)``;`[`print`](https://rdrr.io/r/base/print.html)`(``p``$``variance_fraction``)`\
[`coda_ternary`](https://wep69.github.io/agriCoDA/reference/coda_ternary.md)`(``x``,main``=``"Synthetic texture samples"``)`\
[`coda_biplot`](https://wep69.github.io/agriCoDA/reference/coda_biplot.md)`(``p``)`\
`cl`` ``<-`` `[`coda_cluster`](https://wep69.github.io/agriCoDA/reference/coda_cluster.md)`(``x``,k``=``2``,method``=``"ward"``)``;`[`print`](https://rdrr.io/r/base/print.html)`(``cl``$``centers``)`\
`raw`` ``<-`` ``x``;``raw``[``1``,``"clay"``]`` ``<-`` ``0`\
`zs`` ``<-`` `[`coda_zero_sensitivity`](https://wep69.github.io/agriCoDA/reference/coda_zero_sensitivity.md)`(``raw``,`[`c`](https://rdrr.io/r/base/c.html)`(``.001``,``.01``,``.03``)``,``"rounded"``)``;`[`print`](https://rdrr.io/r/base/print.html)`(``zs``$``summary``)`\
`path`` ``<-`` `[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext``=``".html"``)`\
[`coda_report`](https://wep69.github.io/agriCoDA/reference/coda_report.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``Question``=``"Relative texture, descriptive synthetic example"``,Audit``=``audit``,Center``=``ed``$``center``,Variation``=``ed``$``variation``,PCA``=``p``$``variance_fraction``,Cluster_centers``=``cl``$``centers``,Zero_sensitivity``=``zs``$``summary``)``,``path``,title``=``"Soil texture workflow"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``path``)`

Interpret the center and variation in terms of ratios. A four-row
teaching dataset does not support a claim of a stable soil typology; the
clustering is illustrative. The zero sensitivity concerns a modified
copy, not an observed censored sample. A field report would specify
sample depth, laboratory method, location, units, and spatial sampling
design. If zeros were genuinely present, classification and
preprocessing would precede any logratio model. Keep the exact raw
table, the processed data and the diagnostic outputs separate.

### Workflow B. A randomized complete block experiment on biomass allocation

The scientific question is whether three treatments affect the
distribution of biomass among leaves, stems and roots in a complete
block design. Each plot is independently randomized within its block.
The row is a plot, not an organ or a subsample. The simulated data
include a change in the first ILR coordinate and random variation; the
code is not a field experiment. The primary estimand is the adjusted
compositional center difference. A full joint Gaussian fixed model is
appropriate under independent residual vectors conditional on blocks and
common residual covariance. Compare the reduced block-only model with
the full treatment model, then examine planned pairwise contrasts and a
separately justified relevance margin.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`agriCoDA`](https://wep69.github.io/agriCoDA/)`)`\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`d`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(``trt``=`[`factor`](https://rdrr.io/r/base/factor.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``,block``=`[`factor`](https://rdrr.io/r/base/factor.html)`(``1``:``20``)``)``;``d``$``id``<-`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``d``)``)`\
`V`` ``<-`` `[`coda_basis`](https://wep69.github.io/agriCoDA/reference/coda_basis.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"leaf"``,``"stem"``,``"root"``)``)`\
`z`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``d``)``*``2``,sd``=``.5``)``,`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``d``)``,``2``,dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``V``)``)``)`\
`z``[``,``1``]`` ``<-`` ``z``[``,``1``]``+``.5``*`[`as.integer`](https://rdrr.io/r/base/integer.html)`(``d``$``trt``)`\
`Y`` ``<-`` `[`coda_ilr_inv`](https://wep69.github.io/agriCoDA/reference/coda_ilr_inv.md)`(``z``,``V``,total``=``100``)`\
`spec`` ``<-`` `[`coda_design`](https://wep69.github.io/agriCoDA/reference/coda_design.md)`(``d``,``"DBC"``,``"trt"``,``"id"``,block``=``"block"``)`\
`fit`` ``<-`` `[`coda_experiment`](https://wep69.github.io/agriCoDA/reference/coda_experiment.md)`(``Y``,``spec``,total``=``100``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_assumption_audit`](https://wep69.github.io/agriCoDA/reference/coda_assumption_audit.md)`(``Y``,design``=``spec``)``)``;`[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_model_diagnostics`](https://wep69.github.io/agriCoDA/reference/coda_model_diagnostics.md)`(``fit``)``)`\
`red`` ``<-`` `[`coda_logistic_regression`](https://wep69.github.io/agriCoDA/reference/coda_logistic_regression.md)`(``Y``,``spec``$``data``,``~``block``,total``=``100``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_model_compare`](https://wep69.github.io/agriCoDA/reference/coda_model_compare.md)`(``red``,``fit``,test``=``"Pillai"``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_manova`](https://wep69.github.io/agriCoDA/reference/coda_manova.md)`(``fit``,test``=``"Pillai"``)``)`\
`means`` ``<-`` `[`coda_emmeans`](https://wep69.github.io/agriCoDA/reference/coda_emmeans.md)`(``fit``,``spec``$``data``,group``=``spec``$``data``$``trt``)`\
`cc`` ``<-`` `[`coda_contrasts`](https://wep69.github.io/agriCoDA/reference/coda_contrasts.md)`(``means``,adjust``=``"holm"``)``;`[`print`](https://rdrr.io/r/base/print.html)`(``means``$``centers``)``;`[`print`](https://rdrr.io/r/base/print.html)`(``cc``$``table``)``;`[`print`](https://rdrr.io/r/base/print.html)`(``cc``$``clr_difference``)`\
`pa`` ``<-`` ``means``$``centers``[``1``,,drop``=``FALSE``]``; ``pb`` ``<-`` ``means``$``centers``[``2``,,drop``=``FALSE``]``; `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``pb``)`` ``<-`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``pa``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_relevance`](https://wep69.github.io/agriCoDA/reference/coda_relevance.md)`(``pa``,``pb``,threshold``=``.3``)``)`\
[`coda_ternary`](https://wep69.github.io/agriCoDA/reference/coda_ternary.md)`(``Y``,col``=`[`as.integer`](https://rdrr.io/r/base/integer.html)`(``d``$``trt``)``,main``=``"Synthetic randomized block allocation"``)`\
`# A scalar equivalence illustration, distinct from the joint contrast above.`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_equivalence`](https://wep69.github.io/agriCoDA/reference/coda_equivalence.md)`(``.15``,``.5``,se``=``.1``,df``=``30``)``)`\
`path``<-`[`tempfile`](https://rdrr.io/r/base/tempfile.html)`(``fileext``=``".html"``)`\
[`coda_report`](https://wep69.github.io/agriCoDA/reference/coda_report.md)`(`[`list`](https://rdrr.io/r/base/list.html)`(``Design``=``"Synthetic complete blocks"``,Diagnostics``=`[`coda_model_diagnostics`](https://wep69.github.io/agriCoDA/reference/coda_model_diagnostics.md)`(``fit``)``,Centers``=``means``$``centers``,Contrasts``=``cc``$``table``,Limits``=``"Relative allocation only; independent Gaussian fixed model assumed."``)``,``path``,title``=``"Biomass allocation experiment"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``path``)`

The scalar equivalence example has hypothetical inputs and is not an
equivalence result for the fitted experiment. For joint equivalence, use
an estimated contrast vector, its valid covariance matrix and residual
degrees of freedom under the appropriate joint Gaussian model. Do not
apply the scalar test to a distance as if that distance were normally
distributed with a supplied standard error. Interpret pairwise
differences in both magnitude and direction. The design validation
ensures a complete declared block structure, not that the field
randomization actually occurred. If the observed data came from split
plots, the native coordinate-wise mixed model or another suitable
hierarchical method is required; do not reuse this fixed-model joint
test without accounting for the new dependence.

### Workflow C. Predict a scalar response from relative features with grouped evaluation

The frozen five-part fixture contains a synthetic response and positive
proportions. We assign teaching groups of four rows only to illustrate
group-isolated evaluation. In an actual farm study, group labels must
identify independent farms or another prespecified generalization unit.
The candidate configurations are defined before looking at the outer
predictions. All preprocessing and model selection is performed within
the training data by the native nested interface. We report pooled
out-of-fold errors, not the training fit of the final model.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`agriCoDA`](https://wep69.github.io/agriCoDA/)`)`\
`f`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"extdata"``,``"reference_060.csv"``,package``=``"agriCoDA"``)``)`\
`x`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``f``[`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``,``"D"``,``"E"``)``]``)``;``y``<-``f``$``y`\
`g`` ``<-`` `[`rep`](https://rdrr.io/r/base/rep.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``x``)``/``4``)``,each``=``4``)`\
`folds`` ``<-`` `[`coda_grouped_cv`](https://wep69.github.io/agriCoDA/reference/coda_grouped_cv.md)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``x``)``,``g``,k``=``3``,seed``=``17``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`vapply`](https://rdrr.io/r/base/lapply.html)`(``folds``,``function``(``k``)`[`length`](https://rdrr.io/r/base/length.html)`(`[`intersect`](https://rdrr.io/r/base/sets.html)`(``g``[``k``$``train``]``,``g``[``k``$``test``]``)``)``==``0L``,`[`logical`](https://rdrr.io/r/base/logical.html)`(``1``)``)``)``)`\
`models`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``ridge``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"ridge"``,params``=`[`list`](https://rdrr.io/r/base/list.html)`(``lambda``=``.1``)``)``,elastic``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"logcontrast"``,params``=`[`list`](https://rdrr.io/r/base/list.html)`(``lambda``=``.08``,alpha``=``.5``)``)``,balance``=`[`list`](https://rdrr.io/r/base/list.html)`(``method``=``"balance"``,params``=`[`list`](https://rdrr.io/r/base/list.html)`(``max_size``=``3``,complexity``=``.02``)``)``)`\
`cv`` ``<-`` `[`coda_nested_cv`](https://wep69.github.io/agriCoDA/reference/coda_nested_cv.md)`(``x``,``y``,``models``,group``=``g``,outer_folds``=``folds``,inner_k``=``2``,refit``=``TRUE``,seed``=``19``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``cv``$``metrics``)``;`[`print`](https://rdrr.io/r/base/print.html)`(``cv``$``chosen``)``;`[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(``cv``$``predictions``)``)``;`[`print`](https://rdrr.io/r/base/print.html)`(``cv``$``history``[[``1``]``]``$``selected_parts``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``cv``$``predictions``$``observed``,``cv``$``predictions``$``predicted``,xlab``=``"Synthetic observed response"``,ylab``=``"Out-of-fold prediction"``,pch``=``19``)``;`[`abline`](https://rdrr.io/r/graphics/abline.html)`(``0``,``1``,lty``=``2``)`\
`# A relative scenario on the final refit, not causal evidence.`\
`if``(`[`inherits`](https://rdrr.io/r/base/class.html)`(``cv``$``final_model``,``"agri_coda_ml"``)``)`` ``{`\
`  ``selected`` ``<-`` ``cv``$``final_model``$``recipe``$``parts``[``1``]`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(`[`coda_model_explain`](https://wep69.github.io/agriCoDA/reference/coda_model_explain.md)`(``cv``$``final_model``,``x``[``1``:``4``,,drop``=``FALSE``]``,``selected``)``$``table``)``)`\
`}`

The out-of-fold predictions are the appropriate data for estimating the
performance of the complete selection procedure. A new observation may
be outside training support; report this limitation rather than changing
the model after observing it. Scenario explanations are not causal
changes in yield. An external benchmark comparing strategies can be
informative, but selecting a winning strategy from outer scores needs a
new assessment. For new groups with unequal numbers of observations,
decide whether row-weighted or group-weighted error is the desired
estimand. The default native metric weights rows equally.

### Workflow D. Spatial and temporal analysis as two separate environmental problems

The spatial branch uses a frozen set of synthetic projected locations
and compositions, with covariance parameters specified before
validation. The temporal branch constructs a separate regular
stationary-like stochastic process in ILR coordinates. Spatial and
temporal rows are not aligned and do not represent a joint
spatiotemporal dataset. This distinction prevents an apparent
integration of two unrelated sampling processes. The scientific goals
are interpolation to specified locations and forecasting future regular
time steps. Each is evaluated in a matching geometry and validation
scheme.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`agriCoDA`](https://wep69.github.io/agriCoDA/)`)`\
`f`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"extdata"``,``"reference_070.csv"``,package``=``"agriCoDA"``)``)``;``x``<-`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``f``[`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``]``)``;``xy``<-`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``f``[`[`c`](https://rdrr.io/r/base/c.html)`(``"x"``,``"y"``)``]``)`\
`e`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"extdata"``,``"reference_070_expected.csv"``,package``=``"agriCoDA"``)``)``;``targets``<-`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``e``[`[`c`](https://rdrr.io/r/base/c.html)`(``"x"``,``"y"``)``]``)`\
`vg`` ``<-`` `[`coda_variogram`](https://wep69.github.io/agriCoDA/reference/coda_variogram.md)`(``x``,``xy``,breaks``=`[`seq`](https://rdrr.io/r/base/seq.html)`(``0``,``15``,by``=``2.5``)``)``;`[`print`](https://rdrr.io/r/base/print.html)`(``vg``$``table``)`\
`sp`` ``<-`` `[`coda_kriging`](https://wep69.github.io/agriCoDA/reference/coda_kriging.md)`(``x``,``xy``,range``=``3``,nugget``=``.1``)``;``pr``<-`[`predict`](https://rdrr.io/r/stats/predict.html)`(``sp``,``targets``,joint``=``TRUE``)``;`[`print`](https://rdrr.io/r/base/print.html)`(``pr``$``center``)``;`[`coda_map`](https://wep69.github.io/agriCoDA/reference/coda_map.md)`(``pr``,``"C"``)`\
`ss`` ``<-`` `[`coda_spatial_simulate`](https://wep69.github.io/agriCoDA/reference/coda_spatial_simulate.md)`(``sp``,``targets``,B``=``100``,seed``=``707``)``;`[`print`](https://rdrr.io/r/base/print.html)`(`[`apply`](https://rdrr.io/r/base/apply.html)`(``ss``[``,,``"C"``]``,``2``,``quantile``,`[`c`](https://rdrr.io/r/base/c.html)`(``.025``,``.975``)``)``)`\
`g`` ``<-`` `[`cut`](https://rdrr.io/r/base/cut.html)`(``xy``[``,``1``]``,`[`quantile`](https://rdrr.io/r/stats/quantile.html)`(``xy``[``,``1``]``,`[`seq`](https://rdrr.io/r/base/seq.html)`(``0``,``1``,length.out``=``4``)``)``,include.lowest``=``TRUE``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_spatial_cv`](https://wep69.github.io/agriCoDA/reference/coda_spatial_cv.md)`(``x``,``xy``,``g``,range``=``3``,nugget``=``.1``)``$``rmse``)`\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``707``)``;``V``<-`[`coda_basis`](https://wep69.github.io/agriCoDA/reference/coda_basis.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``;``z``<-`[`matrix`](https://rdrr.io/r/base/matrix.html)`(``0``,``64``,``2``,dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``V``)``)``)`\
`for``(``i`` ``in`` ``2``:``64``)``z``[``i``,``]``<-``.5``*``z``[``i``-``1``,``]``+`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``2``,sd``=``.3``)`\
`ts`` ``<-`` `[`coda_ts`](https://wep69.github.io/agriCoDA/reference/coda_ts.md)`(`[`coda_ilr_inv`](https://wep69.github.io/agriCoDA/reference/coda_ilr_inv.md)`(``z``,``V``)``,``1``:``64``)``;``varfit``<-`[`coda_dynamic`](https://wep69.github.io/agriCoDA/reference/coda_dynamic.md)`(``ts``,lag``=``2``,lambda``=``1``,shrinkage``=``.1``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``varfit``$``spectral_radius``)``;``fc``<-`[`coda_forecast`](https://wep69.github.io/agriCoDA/reference/coda_forecast.md)`(``varfit``,h``=``6``,B``=``100``,seed``=``707``)``;`[`print`](https://rdrr.io/r/base/print.html)`(``fc``$``center``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_temporal_cv`](https://wep69.github.io/agriCoDA/reference/coda_temporal_cv.md)`(``ts``,initial``=``32``,h``=``2``,lag``=``2``,lambda``=``1``)``$``rmse``)`\
`w``<-`[`coda_wavelet`](https://wep69.github.io/agriCoDA/reference/coda_wavelet.md)`(``ts``)``;`[`print`](https://rdrr.io/r/base/print.html)`(``w``$``energy``)``;`[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``w``$``energy``)``+``w``$``approximation_energy``-``w``$``total_energy``)``<``1e-8``)`

For a real site survey, justify the coordinate projection, variogram
model and range, and use an external or nested fit if range is
estimated. The displayed predictions are centers and their simulations
condition on fitted and fixed covariance quantities. For time series,
evaluate residual dependence, spectral radius, stationarity and
horizon-specific error. Haar detail energy is a descriptive measure, not
a significance test for an oscillation. The workflow is intentionally
not a space-time model; it shows how the scientific unit of validation
changes with the problem.

### Workflow E. Design and optimize a constrained substrate mixture

A mixture has nonnegative ingredient proportions that sum to one. The
design admits pure ingredients, so structural zeros are meaningful. The
scientific objective is an illustrative response and a cost tradeoff.
The generated response is exactly a quadratic Scheffé function; this
allows a mathematical recovery check rather than inference about a real
greenhouse experiment. To turn it into an experiment, randomize runs,
include independent replicates and record process variables, batch and
observed response units. The final optimization is a finite grid, not
proof of a continuous global optimum.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`agriCoDA`](https://wep69.github.io/agriCoDA/)`)`\
`g`` ``<-`` `[`coda_mixture_design`](https://wep69.github.io/agriCoDA/reference/coda_mixture_design.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"Compost"``,``"Soil"``,``"Sand"``)``,degree``=``4``)`\
`y`` ``<-`` `[`drop`](https://rdrr.io/r/base/drop.html)`(``g`[`%*%`](https://rdrr.io/r/base/matmult.html)[`c`](https://rdrr.io/r/base/c.html)`(``2``,``3``,``4``)``)``+``8``*``g``[``,``"Compost"``]``*``g``[``,``"Soil"``]`\
`m`` ``<-`` `[`coda_mixture_regression`](https://wep69.github.io/agriCoDA/reference/coda_mixture_regression.md)`(``g``,``y``,degree``=``2``)``;`[`print`](https://rdrr.io/r/base/print.html)`(``m``$``coefficients``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`predict`](https://rdrr.io/r/stats/predict.html)`(``m``,``g``)``-``y``)``)``<``1e-8``)`\
`cand`` ``<-`` `[`coda_mixture_design`](https://wep69.github.io/agriCoDA/reference/coda_mixture_design.md)`(`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``g``)``,degree``=``30``,lower``=`[`c`](https://rdrr.io/r/base/c.html)`(``0``,``.1``,``.1``)``,upper``=`[`c`](https://rdrr.io/r/base/c.html)`(``.8``,``.9``,``.9``)``)`\
`best`` ``<-`` `[`coda_optimize`](https://wep69.github.io/agriCoDA/reference/coda_optimize.md)`(``m``,``cand``,direction``=``"max"``)``;`[`print`](https://rdrr.io/r/base/print.html)`(``best``$``composition``)``;`[`print`](https://rdrr.io/r/base/print.html)`(``best``$``value``)`\
`response``<-`[`predict`](https://rdrr.io/r/stats/predict.html)`(``m``,``cand``)``;``cost``<-`[`drop`](https://rdrr.io/r/base/drop.html)`(``cand`[`%*%`](https://rdrr.io/r/base/matmult.html)[`c`](https://rdrr.io/r/base/c.html)`(``600``,``300``,``150``)``)`\
`front``<-`[`coda_pareto`](https://wep69.github.io/agriCoDA/reference/coda_pareto.md)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``Response``=``response``,Cost``=``cost``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``"max"``,``"min"``)``)``;`[`print`](https://rdrr.io/r/base/print.html)`(``front``$``objectives``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``cost``,``response``,pch``=``16``,xlab``=``"Hypothetical cost"``,ylab``=``"Hypothetical response"``)``;`[`points`](https://rdrr.io/r/graphics/points.html)`(``cost``[``front``$``index``]``,``response``[``front``$``index``]``,pch``=``1``,cex``=``1.5``)`

The lower and upper bounds are hypothetical. A real formulation may
require minimum porosity, water retention, nutrient constraints, pH
limits and cost uncertainty. The current optimization operates on point
predictions and does not propagate coefficient uncertainty. A Pareto
point becomes a recommendation only after a preference criterion and
independent empirical validation are defined. A perfect recovery of a
deliberately exact polynomial is a software check, not evidence of
predictive success on real mixtures.

## Part XIII. Teaching and common mistakes

| Mistake | Why it matters | A defensible correction |
|----|----|----|
| Close arbitrary variables with different physical units | Creates a meaningless denominator | Define a scientific whole, use [`coda_audit()`](https://wep69.github.io/agriCoDA/reference/coda_audit.md) and retain original totals |
| Treat a zero as a tiny positive observation by default | Conflates structural absence, censoring and sampling | Classify the mechanism; use [`coda_zero_audit()`](https://wep69.github.io/agriCoDA/reference/coda_zero_audit.md) and sensitivity scenarios |
| Invert a full CLR covariance matrix | CLR has a deterministic zero-sum constraint | Use a valid full ILR basis or a justified regularized method |
| Interpret biplot proximity as a hypothesis test | Low-dimensional projection can hide variation | Report retained variation and a design-appropriate inference |
| Analyze every percentage as an independent replicate | Parts within a row are not experimental units | Specify the design before modeling |
| Call a coordinate-wise mixed fit a joint multivariate model | Cross-coordinate covariance is not jointly estimated | State the actual scope of [`coda_mixed()`](https://wep69.github.io/agriCoDA/reference/coda_mixed.md); assess the appropriate hierarchy |
| Interpret a nonsignificant p-value as equivalence | Lack of evidence is not proof of closeness | Prespecify a relevance/equivalence margin and use a valid test |
| Learn filters and balances on all rows before validation | Test information influences training | Fit the entire recipe inside nested grouped folds |
| Treat a relative microbial change as an absolute fold change | The reference and total determine interpretation | State the target-to-reference ratio and obtain independent absolute measurements |
| Fit spatial range on a held-out region | Optimizes evaluation data | Prespecify or tune within training only |
| Use future time observations in training | Violates prospective prediction | Use expanding-window origin evaluation |
| Call a Haar energy peak a significant wavelet coherence | The method is a descriptive discrete transform | Report energy and seek a separate valid inferential procedure |
| Close soil and plant blocks together | Combines incompatible totals | Retain a simplex per block and apply explicit weighting |
| Recommend the maximum on a hypothetical mixture grid | Disregards uncertainty and feasibility | Validate the fitted response on independent runs and state constraints |

### Suggested teaching progression

Class 1: define the whole and measurement unit; derive closure and
demonstrate that two plants can have identical shape but different mass.
Class 2: calculate CLR, ILR and Aitchison distance by hand, then
reproduce in R. Class 3: compare zero mechanisms and transformation
sensitivity, including a genuine boundary example. Class 4: covariance
PCA, biplot interpretation and descriptive clusters. Class 5: identify
the experimental unit and contrast a scalar log-contrast with a joint
compositional response. Class 6: bootstrap, Bayesian prediction and
equivalence. Class 7: learn a balance and compare constrained
regularization with grouped prediction. Class 8: interpret relative
omics associations without causal claims. Class 9: spatial
interpolation, temporal forecast and Haar decomposition. Class 10:
multiblock data, morphometry and mixture optimization. Class 11:
complete one integrated workflow and produce an audit-ready report.

For assessment, require students to identify the estimand, justify the
geometry, explain the appropriate validation unit and interpret an
output in scientific units. Merely reproducing a code listing is not
sufficient. A short numerical exercise can be checked by a hand
calculation, while an advanced assignment should include a sensitivity
analysis and limitations. The focused vignettes provide exercises and
independent help recipes for extension.

## Part XIV. Compact decision guide and minimum reporting checklist

| Scientific question | Begin with | Escalate only when necessary |
|----|----|----|
| Are the parts scientifically comparable? | [`coda_data()`](https://wep69.github.io/agriCoDA/reference/coda_data.md), [`coda_audit()`](https://wep69.github.io/agriCoDA/reference/coda_audit.md) | Clarify whole, units and measurement process |
| What does a zero mean? | [`coda_zero_audit()`](https://wep69.github.io/agriCoDA/reference/coda_zero_audit.md) | Explicit replacement, censoring, alternative complete geometry |
| Is the transformation geometrically adequate? | [`coda_transform()`](https://wep69.github.io/agriCoDA/reference/coda_transform.md) | [`coda_isometry()`](https://wep69.github.io/agriCoDA/reference/coda_isometry.md), [`coda_transform_benchmark()`](https://wep69.github.io/agriCoDA/reference/coda_transform_benchmark.md) |
| Which ratios vary? | [`coda_variation()`](https://wep69.github.io/agriCoDA/reference/coda_variation.md) | [`coda_proportionality()`](https://wep69.github.io/agriCoDA/reference/coda_proportionality.md), [`coda_heatmap()`](https://wep69.github.io/agriCoDA/reference/coda_heatmap.md) |
| What structures dominate relative variation? | [`coda_pca()`](https://wep69.github.io/agriCoDA/reference/coda_pca.md) | Resistant/sparse PCA, PCoA and cluster stability |
| Does a treatment affect allocation? | [`coda_design()`](https://wep69.github.io/agriCoDA/reference/coda_design.md), [`coda_experiment()`](https://wep69.github.io/agriCoDA/reference/coda_experiment.md) | [`coda_manova()`](https://wep69.github.io/agriCoDA/reference/coda_manova.md), adjusted centers, planned contrasts |
| Can the difference be considered practically small? | [`coda_effect_size()`](https://wep69.github.io/agriCoDA/reference/coda_effect_size.md), [`coda_equivalence()`](https://wep69.github.io/agriCoDA/reference/coda_equivalence.md) | Relevance probability and sensitivity |
| Can a model generalize to new farms? | [`coda_grouped_cv()`](https://wep69.github.io/agriCoDA/reference/coda_grouped_cv.md), [`coda_nested_cv()`](https://wep69.github.io/agriCoDA/reference/coda_nested_cv.md) | External validation |
| How does relative abundance change? | [`coda_differential()`](https://wep69.github.io/agriCoDA/reference/coda_differential.md) | Reference and dependence sensitivity |
| Can I predict new sites or times? | [`coda_kriging()`](https://wep69.github.io/agriCoDA/reference/coda_kriging.md), [`coda_dynamic()`](https://wep69.github.io/agriCoDA/reference/coda_dynamic.md) | Spatial/temporal validation and predictive draws |
| How do different simplexes relate? | [`coda_multiblock()`](https://wep69.github.io/agriCoDA/reference/coda_multiblock.md) | PCA, PLS and descriptive RV |
| Does size explain relative shape? | [`coda_size_shape()`](https://wep69.github.io/agriCoDA/reference/coda_size_shape.md) | [`coda_allometry()`](https://wep69.github.io/agriCoDA/reference/coda_allometry.md) and study-specific models |
| Which mixture is preferable? | [`coda_mixture_regression()`](https://wep69.github.io/agriCoDA/reference/coda_mixture_regression.md) | [`coda_optimize()`](https://wep69.github.io/agriCoDA/reference/coda_optimize.md), [`coda_pareto()`](https://wep69.github.io/agriCoDA/reference/coda_pareto.md) and validation trials |
| How do I document results? | [`coda_report()`](https://wep69.github.io/agriCoDA/reference/coda_report.md) | Full scientific and runtime audit |

Before releasing a result, document the following. These checks are not
interchangeable: an excellent fit cannot repair an invalid experimental
unit, and a good diagnostic cannot restore lost original magnitude.

- [ ] Scientific definition of the whole, parts and units; original
  totals preserved.
- [ ] Unit of observation, randomization, sampling frame and dependence.
- [ ] Mechanism for zeros, censoring and missing values; decisions and
  exclusions recorded.
- [ ] Geometry, closure constant, basis, weights and reference;
  applicability of inverse.
- [ ] Estimand, likelihood or loss, model structure, covariance and
  identifiability.
- [ ] Diagnostics, convergence and failure records; no undocumented
  deletion.
- [ ] Effect direction, magnitude, interval type and multiplicity family
  where applicable.
- [ ] Resampling unit, seeds, replicate counts and Monte Carlo accuracy.
- [ ] Training-only preprocessing, tuning and independent evaluation
  target.
- [ ] Parameter versus future-observation uncertainty distinguished.
- [ ] Scientific justification for equivalence, relevance and
  optimization thresholds.
- [ ] Provenance of data, figures and numerical outputs; simulated and
  observed values identified.
- [ ] Package/backend versions, code, session information and
  reproducible report.
- [ ] Explicit limitations on interpretation, transport, causality and
  extrapolation.

The package’s native report provides a convenient portable container,
but cannot write a scientifically defensible conclusion automatically.
The analyst is responsible for choosing the outputs and explaining their
assumptions. The local release validator and external benchmark scripts
are discussed in the final focused vignette. Do not interpret
documentation volume as a substitute for the validation evidence
reported for version 1.0.0.

## Appendix A. Complete public function register

The following grouped register contains all 147 exports and links to the
primary focused vignette. Every name has a full reference card there.
The accompanying function coverage CSV provides one row per export,
including the source module and documented title.

| Primary vignette | Public functions |
|----|----|
| [fundamentals](https://wep69.github.io/agriCoDA/articles/fundamentals.md) | [`coda_amalgamation()`](https://wep69.github.io/agriCoDA/reference/coda_amalgamation.md), [`coda_audit()`](https://wep69.github.io/agriCoDA/reference/coda_audit.md), [`coda_center()`](https://wep69.github.io/agriCoDA/reference/coda_center.md), [`coda_close()`](https://wep69.github.io/agriCoDA/reference/coda_close.md), [`coda_clr()`](https://wep69.github.io/agriCoDA/reference/coda_clr.md), [`coda_clr_inv()`](https://wep69.github.io/agriCoDA/reference/coda_clr_inv.md), [`coda_data()`](https://wep69.github.io/agriCoDA/reference/coda_data.md), [`coda_dist()`](https://wep69.github.io/agriCoDA/reference/coda_dist.md), [`coda_eda()`](https://wep69.github.io/agriCoDA/reference/coda_eda.md), [`coda_perturb()`](https://wep69.github.io/agriCoDA/reference/coda_perturb.md), [`coda_power()`](https://wep69.github.io/agriCoDA/reference/coda_power.md), [`coda_subcomposition()`](https://wep69.github.io/agriCoDA/reference/coda_subcomposition.md), [`coda_ternary()`](https://wep69.github.io/agriCoDA/reference/coda_ternary.md), [`coda_total_variation()`](https://wep69.github.io/agriCoDA/reference/coda_total_variation.md), [`coda_variation()`](https://wep69.github.io/agriCoDA/reference/coda_variation.md) |
| [preprocessing-transformations](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md) | [`coda_alpha()`](https://wep69.github.io/agriCoDA/reference/coda_alpha.md), [`coda_alpha_inv()`](https://wep69.github.io/agriCoDA/reference/coda_alpha_inv.md), [`coda_alr()`](https://wep69.github.io/agriCoDA/reference/coda_alr.md), [`coda_alr_inv()`](https://wep69.github.io/agriCoDA/reference/coda_alr_inv.md), [`coda_balance()`](https://wep69.github.io/agriCoDA/reference/coda_balance.md), [`coda_basis()`](https://wep69.github.io/agriCoDA/reference/coda_basis.md), [`coda_chipower()`](https://wep69.github.io/agriCoDA/reference/coda_chipower.md), [`coda_chipower_apply()`](https://wep69.github.io/agriCoDA/reference/coda_chipower_apply.md), [`coda_ilr()`](https://wep69.github.io/agriCoDA/reference/coda_ilr.md), [`coda_ilr_inv()`](https://wep69.github.io/agriCoDA/reference/coda_ilr_inv.md), [`coda_impute()`](https://wep69.github.io/agriCoDA/reference/coda_impute.md), [`coda_inverse()`](https://wep69.github.io/agriCoDA/reference/coda_inverse.md), [`coda_isometry()`](https://wep69.github.io/agriCoDA/reference/coda_isometry.md), [`coda_plr()`](https://wep69.github.io/agriCoDA/reference/coda_plr.md), [`coda_procrustes()`](https://wep69.github.io/agriCoDA/reference/coda_procrustes.md), [`coda_sbp()`](https://wep69.github.io/agriCoDA/reference/coda_sbp.md), [`coda_select_alr()`](https://wep69.github.io/agriCoDA/reference/coda_select_alr.md), [`coda_transform()`](https://wep69.github.io/agriCoDA/reference/coda_transform.md), [`coda_transform_apply()`](https://wep69.github.io/agriCoDA/reference/coda_transform_apply.md), [`coda_transform_benchmark()`](https://wep69.github.io/agriCoDA/reference/coda_transform_benchmark.md), [`coda_weighted_clr()`](https://wep69.github.io/agriCoDA/reference/coda_weighted_clr.md), [`coda_weighted_ilr()`](https://wep69.github.io/agriCoDA/reference/coda_weighted_ilr.md), [`coda_weighted_ilr_inv()`](https://wep69.github.io/agriCoDA/reference/coda_weighted_ilr_inv.md), [`coda_zero_audit()`](https://wep69.github.io/agriCoDA/reference/coda_zero_audit.md), [`coda_zero_censored()`](https://wep69.github.io/agriCoDA/reference/coda_zero_censored.md), [`coda_zero_replace()`](https://wep69.github.io/agriCoDA/reference/coda_zero_replace.md), [`coda_zero_sensitivity()`](https://wep69.github.io/agriCoDA/reference/coda_zero_sensitivity.md) |
| [multivariate-analysis](https://wep69.github.io/agriCoDA/articles/multivariate-analysis.md) | [`coda_biplot()`](https://wep69.github.io/agriCoDA/reference/coda_biplot.md), [`coda_cluster()`](https://wep69.github.io/agriCoDA/reference/coda_cluster.md), [`coda_cluster_bootstrap()`](https://wep69.github.io/agriCoDA/reference/coda_cluster_bootstrap.md), [`coda_cluster_stability()`](https://wep69.github.io/agriCoDA/reference/coda_cluster_stability.md), [`coda_density()`](https://wep69.github.io/agriCoDA/reference/coda_density.md), [`coda_dirichlet()`](https://wep69.github.io/agriCoDA/reference/coda_dirichlet.md), [`coda_discriminant()`](https://wep69.github.io/agriCoDA/reference/coda_discriminant.md), [`coda_dispersion()`](https://wep69.github.io/agriCoDA/reference/coda_dispersion.md), [`coda_heatmap()`](https://wep69.github.io/agriCoDA/reference/coda_heatmap.md), [`coda_logistic_normal()`](https://wep69.github.io/agriCoDA/reference/coda_logistic_normal.md), [`coda_mixture()`](https://wep69.github.io/agriCoDA/reference/coda_mixture.md), [`coda_outliers()`](https://wep69.github.io/agriCoDA/reference/coda_outliers.md), [`coda_pca()`](https://wep69.github.io/agriCoDA/reference/coda_pca.md), [`coda_pcoa()`](https://wep69.github.io/agriCoDA/reference/coda_pcoa.md), [`coda_permanova()`](https://wep69.github.io/agriCoDA/reference/coda_permanova.md), [`coda_pls()`](https://wep69.github.io/agriCoDA/reference/coda_pls.md), [`coda_proportionality()`](https://wep69.github.io/agriCoDA/reference/coda_proportionality.md), [`coda_robust_pca()`](https://wep69.github.io/agriCoDA/reference/coda_robust_pca.md), [`coda_simulate()`](https://wep69.github.io/agriCoDA/reference/coda_simulate.md), [`coda_sparse_pca()`](https://wep69.github.io/agriCoDA/reference/coda_sparse_pca.md) |
| [experiment](https://wep69.github.io/agriCoDA/articles/experiment.md) | [`coda_anova()`](https://wep69.github.io/agriCoDA/reference/coda_anova.md), [`coda_contrasts()`](https://wep69.github.io/agriCoDA/reference/coda_contrasts.md), [`coda_design()`](https://wep69.github.io/agriCoDA/reference/coda_design.md), [`coda_dirichlet_regression()`](https://wep69.github.io/agriCoDA/reference/coda_dirichlet_regression.md), [`coda_effect_size()`](https://wep69.github.io/agriCoDA/reference/coda_effect_size.md), [`coda_emmeans()`](https://wep69.github.io/agriCoDA/reference/coda_emmeans.md), [`coda_experiment()`](https://wep69.github.io/agriCoDA/reference/coda_experiment.md), [`coda_glm()`](https://wep69.github.io/agriCoDA/reference/coda_glm.md), [`coda_lm()`](https://wep69.github.io/agriCoDA/reference/coda_lm.md), [`coda_logcontrast()`](https://wep69.github.io/agriCoDA/reference/coda_logcontrast.md), [`coda_logistic_regression()`](https://wep69.github.io/agriCoDA/reference/coda_logistic_regression.md), [`coda_manova()`](https://wep69.github.io/agriCoDA/reference/coda_manova.md), [`coda_mixed()`](https://wep69.github.io/agriCoDA/reference/coda_mixed.md), [`coda_model_compare()`](https://wep69.github.io/agriCoDA/reference/coda_model_compare.md), [`coda_model_diagnostics()`](https://wep69.github.io/agriCoDA/reference/coda_model_diagnostics.md), [`coda_multinomial()`](https://wep69.github.io/agriCoDA/reference/coda_multinomial.md), [`coda_predict()`](https://wep69.github.io/agriCoDA/reference/coda_predict.md), [`coda_relevance()`](https://wep69.github.io/agriCoDA/reference/coda_relevance.md), [`coda_residuals()`](https://wep69.github.io/agriCoDA/reference/coda_residuals.md) |
| [uncertainty](https://wep69.github.io/agriCoDA/articles/uncertainty.md) | [`coda_assumption_audit()`](https://wep69.github.io/agriCoDA/reference/coda_assumption_audit.md), [`coda_bayes()`](https://wep69.github.io/agriCoDA/reference/coda_bayes.md), [`coda_bayes_diagnostics()`](https://wep69.github.io/agriCoDA/reference/coda_bayes_diagnostics.md), [`coda_bayes_mixed()`](https://wep69.github.io/agriCoDA/reference/coda_bayes_mixed.md), [`coda_bayes_regression()`](https://wep69.github.io/agriCoDA/reference/coda_bayes_regression.md), [`coda_block_bootstrap()`](https://wep69.github.io/agriCoDA/reference/coda_block_bootstrap.md), [`coda_bootstrap()`](https://wep69.github.io/agriCoDA/reference/coda_bootstrap.md), [`coda_bootstrap_ci()`](https://wep69.github.io/agriCoDA/reference/coda_bootstrap_ci.md), [`coda_clustered_bootstrap()`](https://wep69.github.io/agriCoDA/reference/coda_clustered_bootstrap.md), [`coda_equivalence()`](https://wep69.github.io/agriCoDA/reference/coda_equivalence.md), [`coda_multiverse()`](https://wep69.github.io/agriCoDA/reference/coda_multiverse.md), [`coda_parametric_bootstrap()`](https://wep69.github.io/agriCoDA/reference/coda_parametric_bootstrap.md), [`coda_posterior()`](https://wep69.github.io/agriCoDA/reference/coda_posterior.md), [`coda_posterior_predict()`](https://wep69.github.io/agriCoDA/reference/coda_posterior_predict.md), [`coda_prior_sensitivity()`](https://wep69.github.io/agriCoDA/reference/coda_prior_sensitivity.md), [`coda_probability_relevance()`](https://wep69.github.io/agriCoDA/reference/coda_probability_relevance.md), [`coda_sensitivity()`](https://wep69.github.io/agriCoDA/reference/coda_sensitivity.md), [`coda_uncertainty()`](https://wep69.github.io/agriCoDA/reference/coda_uncertainty.md), [`coda_uncertainty_propagate()`](https://wep69.github.io/agriCoDA/reference/coda_uncertainty_propagate.md) |
| [prediction](https://wep69.github.io/agriCoDA/articles/prediction.md) | [`coda_balance_learning()`](https://wep69.github.io/agriCoDA/reference/coda_balance_learning.md), [`coda_elasticnet()`](https://wep69.github.io/agriCoDA/reference/coda_elasticnet.md), [`coda_grouped_cv()`](https://wep69.github.io/agriCoDA/reference/coda_grouped_cv.md), [`coda_lasso()`](https://wep69.github.io/agriCoDA/reference/coda_lasso.md), [`coda_logcontrast_penalized()`](https://wep69.github.io/agriCoDA/reference/coda_logcontrast_penalized.md), [`coda_ml()`](https://wep69.github.io/agriCoDA/reference/coda_ml.md), [`coda_ml_unsupervised()`](https://wep69.github.io/agriCoDA/reference/coda_ml_unsupervised.md), [`coda_nested_cv()`](https://wep69.github.io/agriCoDA/reference/coda_nested_cv.md), [`coda_random_forest()`](https://wep69.github.io/agriCoDA/reference/coda_random_forest.md), [`coda_select_balances()`](https://wep69.github.io/agriCoDA/reference/coda_select_balances.md), [`coda_select_parts()`](https://wep69.github.io/agriCoDA/reference/coda_select_parts.md), [`coda_stability_selection()`](https://wep69.github.io/agriCoDA/reference/coda_stability_selection.md), [`coda_svm()`](https://wep69.github.io/agriCoDA/reference/coda_svm.md), [`coda_xgboost()`](https://wep69.github.io/agriCoDA/reference/coda_xgboost.md) |
| [omics-interpretability](https://wep69.github.io/agriCoDA/articles/omics-interpretability.md) | [`coda_differential()`](https://wep69.github.io/agriCoDA/reference/coda_differential.md), [`coda_feature_importance()`](https://wep69.github.io/agriCoDA/reference/coda_feature_importance.md), [`coda_highdim_benchmark()`](https://wep69.github.io/agriCoDA/reference/coda_highdim_benchmark.md), [`coda_model_explain()`](https://wep69.github.io/agriCoDA/reference/coda_model_explain.md), [`coda_network()`](https://wep69.github.io/agriCoDA/reference/coda_network.md), [`coda_omics()`](https://wep69.github.io/agriCoDA/reference/coda_omics.md), [`coda_omics_filter()`](https://wep69.github.io/agriCoDA/reference/coda_omics_filter.md) |
| [spatial-temporal](https://wep69.github.io/agriCoDA/articles/spatial-temporal.md) | [`coda_changepoint()`](https://wep69.github.io/agriCoDA/reference/coda_changepoint.md), [`coda_cokriging()`](https://wep69.github.io/agriCoDA/reference/coda_cokriging.md), [`coda_dynamic()`](https://wep69.github.io/agriCoDA/reference/coda_dynamic.md), [`coda_forecast()`](https://wep69.github.io/agriCoDA/reference/coda_forecast.md), [`coda_kriging()`](https://wep69.github.io/agriCoDA/reference/coda_kriging.md), [`coda_map()`](https://wep69.github.io/agriCoDA/reference/coda_map.md), [`coda_spatial_cv()`](https://wep69.github.io/agriCoDA/reference/coda_spatial_cv.md), [`coda_spatial_simulate()`](https://wep69.github.io/agriCoDA/reference/coda_spatial_simulate.md), [`coda_temporal_cv()`](https://wep69.github.io/agriCoDA/reference/coda_temporal_cv.md), [`coda_ts()`](https://wep69.github.io/agriCoDA/reference/coda_ts.md), [`coda_variogram()`](https://wep69.github.io/agriCoDA/reference/coda_variogram.md), [`coda_wavelet()`](https://wep69.github.io/agriCoDA/reference/coda_wavelet.md) |
| [multiblock-mixtures](https://wep69.github.io/agriCoDA/articles/multiblock-mixtures.md) | [`coda_allometry()`](https://wep69.github.io/agriCoDA/reference/coda_allometry.md), [`coda_complete_analysis()`](https://wep69.github.io/agriCoDA/reference/coda_complete_analysis.md), [`coda_joint_analysis()`](https://wep69.github.io/agriCoDA/reference/coda_joint_analysis.md), [`coda_mixture_design()`](https://wep69.github.io/agriCoDA/reference/coda_mixture_design.md), [`coda_mixture_regression()`](https://wep69.github.io/agriCoDA/reference/coda_mixture_regression.md), [`coda_multiblock()`](https://wep69.github.io/agriCoDA/reference/coda_multiblock.md), [`coda_multiblock_pca()`](https://wep69.github.io/agriCoDA/reference/coda_multiblock_pca.md), [`coda_multiblock_pls()`](https://wep69.github.io/agriCoDA/reference/coda_multiblock_pls.md), [`coda_optimize()`](https://wep69.github.io/agriCoDA/reference/coda_optimize.md), [`coda_pareto()`](https://wep69.github.io/agriCoDA/reference/coda_pareto.md), [`coda_size_shape()`](https://wep69.github.io/agriCoDA/reference/coda_size_shape.md), [`coda_total_relative()`](https://wep69.github.io/agriCoDA/reference/coda_total_relative.md) |
| [release-validation](https://wep69.github.io/agriCoDA/articles/release-validation.md) | [`coda_methods()`](https://wep69.github.io/agriCoDA/reference/coda_methods.md), [`coda_report()`](https://wep69.github.io/agriCoDA/reference/coda_report.md) |

## Appendix B. Reproduce the learning materials

Install the source package locally, then run the scripts under
`inst/examples/` in fresh R sessions. The static reading edition uses
the same text and reference figures but does not execute R. To knit the
opt-in teaching chunks, set `AGRICODA_RUN_VIGNETTES=true` in the
rendering session; help recipes and reference signatures remain
display-only. Consult the validation vignette before using results in a
publication. The five integrated workflows are also provided as separate
R files.

The 30 earlier Portuguese infographics are a separate companion
collection. They are not embedded as scientific evidence in this English
edition because their labels and API names require individual review and
some previously identified inaccuracies remain unresolved. The English
statistical figures included here use explicit formulas, frozen
reference values or real Iris observations. Their captions and data
catalogue identify provenance. No image generator is used to manufacture
statistical results.

### References and further reading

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
- Lin, W., Shi, P., Feng, R., & Li, H. (2014). Variable selection in
  regression with compositional covariates. *Biometrika*, 101(4),
  785–797. <https://doi.org/10.1093/biomet/asu031>
- Varma, S., & Simon, R. (2006). Bias in error estimation when using
  cross-validation for model selection. *BMC Bioinformatics*, 7, 91.
  <https://doi.org/10.1186/1471-2105-7-91>
- Gordon-Rodriguez, E., et al. (2022). Learning sparse log-ratios for
  high-throughput sequencing data. *Bioinformatics*, 38(1), 157–163.
  <https://doi.org/10.1093/bioinformatics/btab645>
- Tsagris, M., Preston, S., & Wood, A. T. (2011). A data-based power
  transformation for compositional data. Preprint.
  <https://arxiv.org/abs/1106.1451>
- NIST/SEMATECH. Two-sample Hotelling T-squared test (technical
  reference).
  <https://www.itl.nist.gov/div898/software/dataplot/refman2/auxillar/2samphot.htm>
- NIST/SEMATECH. Simplex-lattice designs (technical reference).
  <https://www.itl.nist.gov/div898/handbook/pri/section5/pri542.htm>
- R datasets documentation: Edgar Anderson’s Iris Data.
  <https://stat.ethz.ch/R-manual/R-devel/library/datasets/html/iris.html>
- scikit-learn documentation: load_iris.
  <https://scikit-learn.org/stable/modules/generated/sklearn.datasets.load_iris.html>
- robCompositions package reference manual, including external GEMAS
  data. <https://CRAN.R-project.org/package=robCompositions>
- zCompositions package documentation.
  <https://search.r-project.org/CRAN/refmans/zCompositions/html/00Index.html>
- CRAN. Repository policies.
  <https://cran.r-project.org/web/packages/policies.html>
- R Core Team. Writing R Extensions.
  <https://cran.r-project.org/doc/manuals/R-exts.html>
- CRAN. Submission checklist.
  <https://cran.r-project.org/web/packages/submission_checklist.html>
- waveslim documentation: Discrete Wavelet Transform.
  <https://search.r-project.org/CRAN/refmans/waveslim/html/dwt.html>
- multiblock package reference manual.
  <https://CRAN.R-project.org/package=multiblock>
