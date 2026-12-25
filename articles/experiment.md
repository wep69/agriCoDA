# Regression and agricultural experimental design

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

- Identify experimental units and the direction of regression.
- Fit scalar log-contrast and joint compositional response models.
- Encode DIC, DBC, DQL, factorial, split-plot and repeated designs
  within supported scope.
- Interpret adjusted compositional centers, global contrasts and
  uncertainty.

## 1. Distinguish the predictor from the response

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

## 2. Log-contrast regression with scalar responses

The model $`E(Y\mid x,w)=\beta_0+\sum_j\beta_j\log x_j+w^\top\eta`$ has
the constraint $`\sum_j\beta_j=0`$. If all parts are multiplied by
$`a>0`$, the predictor changes by $`\log(a)\sum_j\beta_j=0`$. The model
therefore depends on ratios, not on the arbitrary total. Fit the
regression using ILR coordinates, then recover coefficients in the part
space as $`\beta=V\gamma`$ and covariance as
$`V\operatorname{Cov}(\widehat\gamma)V^\top`$. A coefficient represents
a relative contrast; its sign cannot be interpreted as the marginal
effect of independently increasing a closed percentage.

For a model with coefficient vector (0.8,-0.5,-0.3), multiplying A by
two and reclosing changes the linear predictor by
$`0.8\log 2\approx0.555`$. The ratios between B and C remain unchanged.
In a GLM, this change occurs on the link scale, not necessarily the mean
scale. For logistic regression it multiplies the conditional odds by
$`\exp(0.555)`$, not the probability. The Gaussian
[`coda_lm()`](https://wep69.github.io/agriCoDA/reference/coda_lm.md) and
generalized
[`coda_glm()`](https://wep69.github.io/agriCoDA/reference/coda_glm.md)
interfaces use the base regression engines. They do not implement
offsets, weighted fits or grouped binomial responses in this version;
use a suitable external model if those features are essential.

``` r

library(agriCoDA)
set.seed(260818)
f <- read.csv(system.file("extdata","reference_060.csv",package="agriCoDA"))
x <- as.matrix(f[c("A","B","C","D","E")]); y <- f$y
lc <- coda_logcontrast(x,y)
print(lc$part_coefficients)
stopifnot(abs(sum(lc$part_coefficients))<1e-8)
print(coda_predict(lc,x[1:4,,drop=FALSE]))
print(coda_model_diagnostics(lc))
# Synthetic binary outcome for demonstrating a link, not a disease study.
yb <- rbinom(nrow(x),1,plogis(log(x[,"A"]/x[,"B"])))
gl <- coda_glm(x,yb)
print(head(predict(gl,x)))
```

## 3. Joint regression with a compositional response

The logistic-normal fixed model writes $`Z=XB+E`$, where each row of
$`Z`$ contains ILR coordinates. Under independent Gaussian residual
vectors with common covariance $`\Sigma`$, the multivariate
least-squares estimate is $`\widehat B=(X^\top X)^{-1}X^\top Z`$ when
the design has full column rank. Implementation uses QR. Let residual
degrees of freedom be $`\nu=n-p`$; the residual covariance estimate is
$`E^\top E/\nu`$. Inverse ILR applied to fitted linear predictors yields
conditional centers, not the arithmetic mean of the proportions. Joint
inference is possible when the residual covariance is estimable; too few
residual degrees of freedom relative to $`q=D-1`$ makes the joint test
impossible.

The alternative Dirichlet model estimates a mean composition and a
precision parameter through `DirichletReg`. This native adapter uses
constant precision and positive proportions; the Dirichlet covariance
structure is restricted. The multinomial adapter uses integer count
vectors and their totals through `nnet`. Boundary count zeros can occur
under multinomial sampling without an arbitrary positive replacement.
Overdispersed multinomial or clustered count models are not implemented
by this adapter. The estimands and measures differ across families, so
do not compare cross-family AIC values as if they were interchangeable
models of the same observations.

``` r

f <- read.csv(system.file("extdata","reference_040.csv",package="agriCoDA"))
x <- as.matrix(f[c("A","B","C")]); dat <- data.frame(group=factor(f$group))
fit <- coda_logistic_regression(x,dat,~group)
print(coda_manova(fit))
if(requireNamespace("DirichletReg",quietly=TRUE)) {
  dr <- coda_dirichlet_regression(x,dat,~group)
  print(head(predict(dr,dat)))
} else message("SKIP: DirichletReg unavailable")
if(requireNamespace("nnet",quietly=TRUE)) {
  counts <- t(vapply(seq_len(nrow(x)),function(i) as.numeric(rmultinom(1,100,x[i,])),numeric(3)))
  colnames(counts)<-colnames(x)
  mn <- coda_multinomial(counts,dat,~group)
  print(head(predict(mn,dat)))
} else message("SKIP: nnet unavailable")
```

![Figure 1. Observed points in the frozen synthetic two-group fixture,
with independently calculated ILR means (crosses). Groups are teaching
labels.](figures/04-experiment.png)

Figure 1. Observed points in the frozen synthetic two-group fixture,
with independently calculated ILR means (crosses). Groups are teaching
labels.

## 4. Agricultural designs: independent units, blocks and hierarchy

A completely randomized design assigns treatments independently to
units. A randomized complete block design contains each treatment once
per block in the supported native validation. The block effect adjusts
systematic differences among blocks. A Latin square uses row and column
strata; every treatment must appear once in each row and each column. A
factorial design distinguishes main effects from interactions. When
interactions matter, averaging over one factor can conceal treatment
differences that depend on another. Explicitly define the scientific
weighting of such averages.

For a split plot, a main treatment is randomized to a whole plot and a
subplot treatment is randomized within it. Treating every subplot as
independent evidence for the main treatment produces pseudoreplication.
For repeated measurements, multiple rows share one unit, and time
ordering can induce residual dependence. The frequentist
[`coda_mixed()`](https://wep69.github.io/agriCoDA/reference/coda_mixed.md)
fits one [`nlme::lme`](https://rdrr.io/pkg/nlme/man/lme.html) model per
ILR coordinate, including supported grouping and an optional AR1
formula. It does not estimate the cross-coordinate random or residual
covariance, and its coordinate-specific tests may depend on basis.
[`coda_manova()`](https://wep69.github.io/agriCoDA/reference/coda_manova.md)
deliberately does not provide a joint MANOVA for these separate fits.
The Bayesian mixed module in the uncertainty vignette estimates joint
covariance but has a narrower grouping structure. Choose the method that
actually matches the design rather than assuming a more elaborate label
implies greater validity.

``` r

set.seed(404)
V <- coda_basis(c("leaf","stem","root"))
d <- expand.grid(trt=factor(c("A","B","C")),block=factor(1:20))
d$id <- seq_len(nrow(d))
z <- matrix(rnorm(nrow(d)*2,sd=.5),nrow(d),2,dimnames=list(NULL,colnames(V)))
z[,1] <- z[,1]+.5*as.integer(d$trt)
Y <- coda_ilr_inv(z,V,total=100)
spec <- coda_design(d,"DBC","trt","id",block="block")
m <- coda_experiment(Y,spec,total=100)
print(coda_manova(m,test="Pillai"))
print(coda_anova(m))
print(coda_model_diagnostics(m))
```

``` r

sq <- expand.grid(row=1:4,col=1:4)
sq$trt <- factor((sq$row+sq$col-2)%%4)
sq$id <- seq_len(nrow(sq))
print(coda_design(sq,"DQL","trt","id",row="row",column="col"))
fac <- expand.grid(a=c("A","B"),b=c("C","D"),block=1:4)
fac$id <- seq_len(nrow(fac))
print(coda_design(fac,"factorial",c("a","b"),"id",block="block"))
if(requireNamespace("nlme",quietly=TRUE)) {
  sp <- expand.grid(sub=c("L","H"),main=c("A","B"),block=1:12)
  sp$whole <- interaction(sp$block,sp$main); sp$id<-seq_len(nrow(sp))
  ds <- coda_design(sp,"splitplot",c("main","sub"),"id",block="block",wholeplot="whole")
  zs <- matrix(rnorm(nrow(sp)*2),ncol=2,dimnames=list(NULL,colnames(V)))
  zs <- zs+matrix(rnorm(nlevels(sp$whole)*2),ncol=2)[as.integer(sp$whole),]
  ms <- coda_experiment(coda_ilr_inv(zs,V),ds)
  print(coda_anova(ms))
}
```

## 5. From the omnibus test to adjusted centers and contrasts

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

``` r

red <- coda_logistic_regression(Y,spec$data,~block,total=100)
print(coda_model_compare(red,m,test="Pillai"))
means <- coda_emmeans(m,spec$data,group=spec$data$trt)
print(means$centers)
cc <- coda_contrasts(means,adjust="holm")
print(cc$table)
print(cc$clr_difference)
print(cc$perturbation)
print(coda_effect_size(means$centers,means$centers))
print(coda_relevance(means$centers,means$centers,threshold=.3))
```

The Aitchison effect size is the norm of the difference of centers in
ILR space. A global distance loses directional information, so report
the actual CLR differences or selected scientific ratios alongside it.
The relevance threshold must be defined in the correct metric and
justified independently. A point estimate above a threshold is not a
probability statement; use the uncertainty tools for that distinction. A
nonsignificant test does not establish equivalence.

## 6. Diagnostics, decisions and a worked interpretation

Check the model matrix rank, residual degrees of freedom, residual
covariance, outliers and the match between fitted and observed designs
before interpreting a treatment test. Marginal Shapiro-Wilk tests, even
adjusted for multiplicity, cannot establish joint normality. Inspect
residuals along chosen balances and their joint geometry. A
coordinate-wise mixed-model fit requires inspection of its backend
variance components, convergence and residual correlation. Do not remove
unusual observations automatically. Inference must remain conditional on
the design, scientific population and observed support.

The independent reference fixture `reference_040_expected.csv` contains
a distance of approximately 1.036, global F of 14.206, and p about
0.00000987 for its particular two-group synthetic contrast. These are
independent Python reference results, not outputs of the R package. The
exact values are supplied as an equality target for local R
verification. An applied report would describe how the composition
changed, whether this magnitude matters, which assumptions were checked
and what cannot be concluded about absolute biomass or causal
mechanisms. A synthetic example cannot establish agronomic evidence.

**Exercise 1.** Why is a DBC not a DIC with extra observations? Blocks
encode restricted randomization and provide within-block comparisons.
Model and resampling must preserve the experimental unit. **Exercise
2.** Why does a model of percentages not automatically answer a question
about productivity? The total biomass is a separate variable. **Exercise
3.** Compare reduced and full fixed models. State the estimand before
reading p-values. **Exercise 4.** For an interaction, construct balanced
versus observed-frequency reference grids and describe how weighting
changes the marginal question. **Exercise 5.** Explain why separate
coordinate tests from a split-plot model cannot be labeled a joint
multivariate test. Cross-coordinate covariance and joint calibration are
absent. **Exercise 6.** Propose a biologically meaningful equivalence
margin and identify what data are needed to justify it.

## Function reference and independent practice recipes

The reference cards reproduce the actual 1.0.0 interfaces, documented
returns, and restrictions. Each example is independent; reference
signatures are not calls, and all 441 contrasting help examples were
executed during validation. Cross-module recipes are identified
explicitly.

### `coda_anova()` \| Analysis of variance or deviance for compositional models

**Interface (reference, not a call):**

``` r

coda_anova(object, test = c("Pillai", "Wilks", "Hotelling-Lawley", "Roy"))
```

**Arguments.**

| Argument | Meaning in this interface                             |
|----------|-------------------------------------------------------|
| `object` | Fitted object of the class required by this function. |
| `test`   | Multivariate test statistic; Pillai by default.       |

**What comes back.** List with test table or coordinate-specific tables.

**Interpretation and restrictions.** Fixed independent models use
sequential tests; coordinate-wise mixed models use approximate marginal
F with Holm adjustment across non-intercept terms and coordinates. No
joint mixed inference.

**Standalone help example (executed during validation).**

``` r

set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
m <- coda_logistic_regression(x, d, ~group)
coda_anova(m)
```

### `coda_contrasts()` \| Joint compositional contrasts

**Interface (reference, not a call):**

``` r

coda_contrasts(object, contrasts = NULL, adjust = "holm", level = 0.95)
```

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `object` | Fitted object of the class required by this function. |
| `contrasts` | Numeric contrast matrix with named columns matching groups and zero-sum rows, or NULL for all pairs. |
| `adjust` | Method passed to p.adjust for global contrast tests. |
| `level` | Pointwise confidence level between zero and one. |

**What comes back.** List with global F tests, adjusted p-values,
Aitchison distances, CLR differences, perturbation compositions and
pointwise ILR intervals.

**Interpretation and restrictions.** Uses rank-one multivariate general
linear hypotheses (Hotelling-type F). Independent Gaussian errors and
full covariance assumed. Pairwise contrasts default; custom named
zero-sum rows accepted. Multiplicity adjustment applies to global
p-values, not intervals.

**Standalone help example (executed during validation).**

``` r

set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
m <- coda_logistic_regression(x, d, ~group)
coda_contrasts(coda_emmeans(m, d, group = d$group))
```

### `coda_design()` \| Specify and validate an agricultural experimental design

**Interface (reference, not a call):**

``` r

coda_design(data, type = c("DIC", "DBC", "DQL", "factorial", "splitplot", "repeated"), treatment, unit, block = NULL, row = NULL, column = NULL, wholeplot = NULL, time = NULL)
```

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `data` | Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion. |
| `type` | Design type or prediction scale, depending on method. |
| `treatment` | Treatment column name(s) in scientific main/sub order where applicable. |
| `unit` | Column identifying experimental units; unique except for repeated observations. |
| `block` | Block column, where required or supported. |
| `row` | Latin-square row column. |
| `column` | Latin-square column column. |
| `wholeplot` | Globally unique wholeplot identifier column. |
| `time` | Integer time-index column. |

**What comes back.** agri_coda_design containing metadata, validated
factors and explicit formulas.

**Interpretation and restrictions.** DIC requires replication; DBC and
DQL require complete layouts; blocked factorial requires complete cells
once per block. Splitplot requires globally unique wholeplot identifiers
with a complete subplot factorial. Repeated design requires integer time
indices, constant treatment within unit and replicated units per
treatment. Layout checks do not prove randomization.

**Standalone help example (executed during validation).**

``` r

set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
coda_design(d, "DIC", "group", "id")
```

### `coda_dirichlet_regression()` \| Dirichlet regression

**Interface (reference, not a call):**

``` r

coda_dirichlet_regression(y, data, rhs = ~1, total = 1)
```

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `y` | Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition. |
| `data` | Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion. |
| `rhs` | Explicit one-sided formula using columns of data; no dot or offsets. |
| `total` | Positive closure total for returned compositions. |

**What comes back.** agri_coda_response with DirichletReg backend.

**Interpretation and restrictions.** Strictly positive response, closed
to one. Alternative mean/precision parametrization with constant
precision. No automatic zero replacement, random effects, or dispersion
formula. Inspect backend fit.

**Standalone help example (executed during validation).**

``` r

set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
if (requireNamespace("DirichletReg", quietly = TRUE)) {
  m <- coda_dirichlet_regression(x, d, ~dose)
  predict(m, d)
}
```

### `coda_effect_size()` \| Aitchison effect size between compositions

**Interface (reference, not a call):**

``` r

coda_effect_size(x, y)
```

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Positive named composition rows, except where the fitted function explicitly allows zeros. |
| `y` | Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition. |

**What comes back.** List with distances, CLR differences, centered
relative changes and unit-closed perturbations.

**Interpretation and restrictions.** Aligned strictly positive
compositions. Distance is a magnitude, not a signed or causal effect.
Relative change is centered by geometric mean; it is not raw partwise
fold change.

**Standalone help example (executed during validation).**

``` r

set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
coda_effect_size(x[1:2, ], x[3:4, ])
```

### `coda_emmeans()` \| Adjusted compositional centers on an explicit reference grid

**Interface (reference, not a call):**

``` r

coda_emmeans(object, grid, group = NULL, weights = NULL, level = 0.95)
```

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `object` | Fitted object of the class required by this function. |
| `grid` | Explicit metadata reference grid with valid factor levels. |
| `group` | Group labels for averaging grid rows, or NULL for a single center. |
| `weights` | Nonnegative weights per reference row, normalized within group. |
| `level` | Pointwise confidence level between zero and one. |

**What comes back.** agri_coda_emmeans with centers, ILR means, contrast
design rows and covariance/pointwise ILR intervals.

**Interpretation and restrictions.** Only for joint independent Gaussian
ILR model. Grid and scientific weights must be supplied; equal weights
within group by default. Inverse averaged linear predictor is not
arithmetic mean. Intervals are coordinate-wise, not simultaneous simplex
regions.

**Standalone help example (executed during validation).**

``` r

set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
m <- coda_logistic_regression(x, d, ~group)
coda_emmeans(m, d, group = d$group)
```

### `coda_experiment()` \| Fit a model respecting the specified experimental design

**Interface (reference, not a call):**

``` r

coda_experiment(y, design, basis = NULL, total = 1)
```

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `y` | Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition. |
| `design` | Validated agri_coda_design object. |
| `basis` | Named orthonormal ILR basis, or NULL for default Helmert basis. |
| `total` | Positive closure total for returned compositions. |

**What comes back.** Joint agri_coda_response for fixed designs or
agri_coda_mixed for splitplot and repeated.

**Interpretation and restrictions.** Fixed-effects designs fit Gaussian
ILR errors jointly; mixed designs fit coordinate-wise. No silent
simplification of strata.

**Standalone help example (executed during validation).**

``` r

set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
s <- coda_design(d, "DIC", "group", "id")
m <- coda_experiment(x, s)
coda_anova(m)
```

### `coda_glm()` \| Generalized log-contrast regression

**Interface (reference, not a call):**

``` r

coda_glm(x, y, family = stats::binomial(), data = NULL, rhs = ~1, basis = NULL)
```

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Positive named composition rows, except where the fitted function explicitly allows zeros. |
| `y` | Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition. |
| `family` | R family object for a supported scalar response. |
| `data` | Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion. |
| `rhs` | Explicit one-sided formula using columns of data; no dot or offsets. |
| `basis` | Named orthonormal ILR basis, or NULL for default Helmert basis. |

**What comes back.** Fitted agri_coda_reg with glm backend and
coefficients on the link scale.

**Interpretation and restrictions.** Independent scalar responses;
binary, Poisson, Gaussian, Gamma and quasi families. Binary response is
0/1; no grouped trials, offsets or weights. Check separation and
overdispersion.

**Standalone help example (executed during validation).**

``` r

set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
coda_glm(x, rep(0:1, 15), data = d, rhs = ~dose)
```

### `coda_lm()` \| Linear log-contrast regression

**Interface (reference, not a call):**

``` r

coda_lm(x, y, data = NULL, rhs = ~1, basis = NULL)
predict(object, newdata, data = NULL, type = c("response", "link"), ...)
```

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Positive named composition rows, except where the fitted function explicitly allows zeros. |
| `y` | Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition. |
| `data` | Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion. |
| `rhs` | Explicit one-sided formula using columns of data; no dot or offsets. |
| `basis` | Named orthonormal ILR basis, or NULL for default Helmert basis. |
| `object` | Fitted object of the class required by this function. |
| `newdata` | New positive compositions or metadata, depending on fitted class. |
| `type` | Design type or prediction scale, depending on method. |
| `...` | Arguments for the fitted predict method. |

**What comes back.** Fitted S3 agri_coda_reg with an lm backend, frozen
ILR transform, zero-sum part coefficients and covariance.

**Interpretation and restrictions.** Fits independent Gaussian errors
with a complete unscaled ILR block and additive ordinary covariates. No
imputation or variable selection.

**Standalone help example (executed during validation).**

``` r

set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
coda_lm(x, rnorm(30), d, ~dose)
```

### `coda_logcontrast()` \| Log-contrast regression

**Interface (reference, not a call):**

``` r

coda_logcontrast(x, y, data = NULL, rhs = ~1, basis = NULL)
```

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Positive named composition rows, except where the fitted function explicitly allows zeros. |
| `y` | Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition. |
| `data` | Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion. |
| `rhs` | Explicit one-sided formula using columns of data; no dot or offsets. |
| `basis` | Named orthonormal ILR basis, or NULL for default Helmert basis. |

**What comes back.** Same object as coda_lm.

**Interpretation and restrictions.** Alias for ordinary linear
log-contrast regression. Coefficients sum to zero and are invariant to
common positive rescaling.

**Standalone help example (executed during validation).**

``` r

set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
coda_logcontrast(x, rnorm(30), d, ~dose)
```

### `coda_logistic_regression()` \| Joint logistic-normal linear regression

**Interface (reference, not a call):**

``` r

coda_logistic_regression(y, data, rhs = ~1, basis = NULL, total = 1)
predict(object, newdata, type = NULL, ...)
```

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `y` | Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition. |
| `data` | Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion. |
| `rhs` | Explicit one-sided formula using columns of data; no dot or offsets. |
| `basis` | Named orthonormal ILR basis, or NULL for default Helmert basis. |
| `total` | Positive closure total for returned compositions. |
| `object` | Fitted object of the class required by this function. |
| `newdata` | New positive compositions or metadata, depending on fitted class. |
| `type` | Design type or prediction scale, depending on method. |
| `...` | Arguments for the fitted predict method. |

**What comes back.** agri_coda_response with lm/mlm backend, ILR
coefficients, residual covariance and frozen transform.

**Interpretation and restrictions.** Assumes independent Gaussian ILR
errors with common covariance. Requires full rank and nonsingular
residual covariance. Inverse mean in ILR gives the compositional center,
not the arithmetic mean. Two parts reduce to ordinary linear regression.

**Standalone help example (executed during validation).**

``` r

set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
m <- coda_logistic_regression(x, d, ~group + dose)
predict(m, d)
```

### `coda_manova()` \| Joint tests for multivariate linear models

**Interface (reference, not a call):**

``` r

coda_manova(object, test = c("Pillai", "Wilks", "Hotelling-Lawley", "Roy"))
```

**Arguments.**

| Argument | Meaning in this interface                             |
|----------|-------------------------------------------------------|
| `object` | Fitted object of the class required by this function. |
| `test`   | Multivariate test statistic; Pillai by default.       |

**What comes back.** List with sequential test table and test
description.

**Interpretation and restrictions.** Joint independent Gaussian ILR
model only. Type I tests are order dependent in nonorthogonal designs.
Two-part responses use ordinary F. Coordinate-wise mixed models are
refused.

**Standalone help example (executed during validation).**

``` r

set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
m <- coda_logistic_regression(x, d, ~group)
coda_manova(m)
```

### `coda_mixed()` \| Coordinate-wise Gaussian mixed models

**Interface (reference, not a call):**

``` r

coda_mixed(y, data, rhs, random, correlation = NULL, basis = NULL, total = 1, method = c("REML", "ML"))
predict(object, newdata, type = c("center", "ilr"), ...)
```

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `y` | Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition. |
| `data` | Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion. |
| `rhs` | Explicit one-sided formula using columns of data; no dot or offsets. |
| `random` | One-sided nlme random-effects formula with grouping. |
| `correlation` | Optional AR1 formula using time and grouping columns. |
| `basis` | Named orthonormal ILR basis, or NULL for default Helmert basis. |
| `total` | Positive closure total for returned compositions. |
| `method` | ML or REML for mixed models. |
| `object` | Fitted object of the class required by this function. |
| `newdata` | New positive compositions or metadata, depending on fitted class. |
| `type` | Design type or prediction scale, depending on method. |
| `...` | Arguments for the fitted predict method. |

**What comes back.** agri_coda_mixed with one nlme lme backend per ILR
coordinate.

**Interpretation and restrictions.** Separate fits do not model
cross-coordinate residual or random-effect covariance. Estimates and
tests may depend on basis. No joint MANOVA or global contrasts.
Correlation is an optional AR1 formula; prediction uses fixed effects
only. Inspect convergence and grouping.

**Standalone help example (executed during validation).**

``` r

set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
if (requireNamespace("nlme", quietly = TRUE)) {
  dd <- data.frame(unit = factor(rep(1:10, each = 3)),
                   time = rep(0:2, 10))
  m <- coda_mixed(x, dd, ~time, ~1 | unit)
  predict(m, dd)
}
```

### `coda_model_compare()` \| Compare nested compositional linear models

**Interface (reference, not a call):**

``` r

coda_model_compare(reduced, full, test = c("Pillai", "Wilks", "Hotelling-Lawley", "Roy"))
```

**Arguments.**

| Argument  | Meaning in this interface                       |
|-----------|-------------------------------------------------|
| `reduced` | Reduced fitted logistic-normal linear model.    |
| `full`    | Full fitted logistic-normal linear model.       |
| `test`    | Multivariate test statistic; Pillai by default. |

**What comes back.** List with nested F or multivariate test.

**Interpretation and restrictions.** Only joint Gaussian ILR fixed
models with identical data, response and basis. Reduced design must be
strictly nested. No cross-family AIC or REML comparison.

**Standalone help example (executed during validation).**

``` r

set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
a <- coda_logistic_regression(x, d, ~1)
b <- coda_logistic_regression(x, d, ~group)
coda_model_compare(a, b)
```

### `coda_model_diagnostics()` \| Exploratory model diagnostics

**Interface (reference, not a call):**

``` r

coda_model_diagnostics(object)
```

**Arguments.**

| Argument | Meaning in this interface                             |
|----------|-------------------------------------------------------|
| `object` | Fitted object of the class required by this function. |

**What comes back.** List with residuals and applicable marginal tests,
leverage, distance or dispersion diagnostics.

**Interpretation and restrictions.** Shapiro tests are marginal,
adjusted by Holm; they do not establish joint normality. GLM uses
Pearson dispersion, not Shapiro tests. Mixed-model covariance and
convergence require backend inspection.

**Standalone help example (executed during validation).**

``` r

set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
m <- coda_logistic_regression(x, d, ~group)
coda_model_diagnostics(m)
```

### `coda_multinomial()` \| Multinomial regression for compositional counts

**Interface (reference, not a call):**

``` r

coda_multinomial(y, data, rhs = ~1, total = 1, maxit = 200L)
```

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `y` | Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition. |
| `data` | Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion. |
| `rhs` | Explicit one-sided formula using columns of data; no dot or offsets. |
| `total` | Positive closure total for returned compositions. |
| `maxit` | Maximum multinomial optimization iterations. |

**What comes back.** agri_coda_response with nnet multinom backend.

**Interpretation and restrictions.** Nonnegative integer counts with
positive row totals; sampling zeros allowed. All categories observed in
training. Conditional multinomial likelihood, not Dirichlet-multinomial
or zero-inflated.

**Standalone help example (executed during validation).**

``` r

set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
if (requireNamespace("nnet", quietly = TRUE)) {
  counts <- round(x * 10)
  m <- coda_multinomial(counts, d, ~dose)
  predict(m, d)
}
```

### `coda_predict()` \| Predict using a fitted compositional model

**Interface (reference, not a call):**

``` r

coda_predict(object, newdata, ...)
```

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `object` | Fitted object of the class required by this function. |
| `newdata` | New positive compositions or metadata, depending on fitted class. |
| `...` | Arguments for the fitted predict method. |

**What comes back.** Prediction on the scale supported by the fitted
class.

**Interpretation and restrictions.** Scalar models receive new
compositions and optional ordinary covariates through data.
Composition-response models receive new metadata. Logistic-normal and
coordinate-wise mixed models return centers by default; Dirichlet and
multinomial return means.

**Standalone help example (executed during validation).**

``` r

set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
m <- coda_logistic_regression(x, d, ~group)
coda_predict(m, d)
```

### `coda_relevance()` \| Assess point-estimate agronomic relevance

**Interface (reference, not a call):**

``` r

coda_relevance(x, y, threshold)
```

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Positive named composition rows, except where the fitted function explicitly allows zeros. |
| `y` | Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition. |
| `threshold` | Positive pre-specified Aitchison distance threshold. |

**What comes back.** List with distances, supplied threshold and
indicators.

**Interpretation and restrictions.** Threshold must be scientifically
justified and specified before analysis. No uncertainty, equivalence
claim or causal interpretation.

**Standalone help example (executed during validation).**

``` r

set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
coda_relevance(x[1:2, ], x[3:4, ], threshold = 0.5)
```

### `coda_residuals()` \| Extract model residuals

**Interface (reference, not a call):**

``` r

coda_residuals(object)
```

**Arguments.**

| Argument | Meaning in this interface                             |
|----------|-------------------------------------------------------|
| `object` | Fitted object of the class required by this function. |

**What comes back.** Numeric vector or matrix of model residuals.

**Interpretation and restrictions.** Raw ILR residuals for joint
Gaussian model, normalized coordinate residuals for nlme, backend
default for scalar lm/glm. Dirichlet/count residuals not standardized
here.

**Standalone help example (executed during validation).**

``` r

set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
m <- coda_logistic_regression(x, d, ~group)
head(coda_residuals(m))
```

### `coda_basis()` \| Construct an orthonormal Helmert basis

**Cross-module recipe.** Primary treatment:
[preprocessing-transformations](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md).

**Interface (reference, not a call):**

``` r

coda_basis(parts)
```

**Arguments.**

| Argument | Meaning in this interface                           |
|----------|-----------------------------------------------------|
| `parts`  | Character vector of at least two unique part names. |

**What comes back.** Named D by (D-1) matrix.

**Interpretation and restrictions.** Column k contrasts the first k
parts positively against part k+1. Other orthonormal bases can be
supplied to ILR.

**Standalone help example (executed during validation).**

``` r

v <- coda_basis(c("A", "B", "C"))
crossprod(v)
```

### `coda_ilr_inv()` \| Inverse isometric logratio

**Cross-module recipe.** Primary treatment:
[preprocessing-transformations](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md).

**Interface (reference, not a call):**

``` r

coda_ilr_inv(z, basis = attr(z, "basis"), total = 1)
```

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

``` r

z <- coda_ilr(c(A = 2, B = 3, C = 5))
coda_ilr_inv(z)
```

### `coda_clustered_bootstrap()` \| Whole-cluster compositional bootstrap

**Cross-module recipe.** Primary treatment:
[uncertainty](https://wep69.github.io/agriCoDA/articles/uncertainty.md).

**Interface (reference, not a call):**

``` r

coda_clustered_bootstrap(x, cluster, statistic = .unc_default, data = NULL, B = 999L,
  strata = NULL, seed = NULL, min_success = 1, keep_indices = FALSE)
```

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

``` r

set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = rep(1:8, each = 3), dose = rep(1:3, 8))
coda_clustered_bootstrap(x, d$group, B = 20, seed = 1)
```

### `coda_equivalence()` \| Scalar and joint ILR equivalence

**Cross-module recipe.** Primary treatment:
[uncertainty](https://wep69.github.io/agriCoDA/articles/uncertainty.md).

**Interface (reference, not a call):**

``` r

coda_equivalence(estimate, margin, se = NULL, df = Inf, alpha = 0.05, covariance = NULL)
```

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

``` r

set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = rep(1:8, each = 3), dose = rep(1:3, 8))
coda_equivalence(c(0.01, 0.02), 0.5, covariance = diag(0.001, 2), df = 30)
```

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
· [Bootstrap, Bayesian inference, uncertainty and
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
