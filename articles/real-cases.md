# Real-data case studies: botanical morphometry and agricultural soils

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

- Use traceable real observations without confusing description and
  experiment.
- Separate geometric size and relative shape in Iris.
- Reproduce independent references and audit an external GEMAS workflow.
- Report data limitations and identify requirements for further real
  cases.

## 1. Separate a software example from empirical evidence

Real data can make a tutorial scientifically meaningful, but only when
the provenance and the interpretation of the measurements are clear. The
package’s independent validation study used Iris, a well-known botanical
morphometry dataset. A second example for European agricultural soils,
GEMAS, is conditional on the optional `robCompositions` package and was
executed during 1.0.0 validation. This vignette preserves the
distinction between independent Python reference calculations and the R
workflow: figures remain independent numerical illustrations or frozen
reference results, and the code below is provided for local reproduction
and extension.

A real dataset is not automatically an appropriate experiment. Iris is a
cross-sectional dataset with species labels, not a randomized treatment
study. GEMAS is a soil survey with a spatial sampling design, not a
collection of independent treatment replicates. For both cases, identify
the scientific unit and measurement process. A descriptive result can be
valuable without claiming causal inference. If a future study adds a
hypothesis test, design and sampling assumptions must be considered
separately.

## 2. Case A: botanical size and shape in Iris

The Iris dataset contains 150 flowers, 50 in each of three species, with
four positive measurements in centimetres: sepal length, sepal width,
petal length and petal width. These are commensurable linear dimensions,
not mutually exclusive or exhaustive material parts. Closing them to one
defines relative shape; it does not represent the distribution of
physical mass or area. A geometric mean provides a common size index.
The shape coordinates remove this common multiplicative size. The same
observations can therefore be investigated using ordinary measurement
geometry, relative shape geometry and size-shape relationships.

``` r

library(agriCoDA)
d <- datasets::iris
print(dim(d))
print(table(d$Species))
x <- as.matrix(d[,1:4])
stopifnot(all(is.finite(x)&x>0))
print(coda_audit(x))
s <- coda_size_shape(x)
size_tab <- data.frame(Species=levels(d$Species),n=as.integer(table(d$Species)),geometric_mean_size_cm=as.numeric(tapply(s$size,d$Species,function(v)exp(mean(log(v))))))
print(size_tab)
```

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

![Figure 1. Real Iris observations from scikit-learn, geometric size in
centimetres and independent covariance PCA of CLR shape. Species are
observational labels, not treatments.](figures/10-iris.png)

Figure 1. Real Iris observations from scikit-learn, geometric size in
centimetres and independent covariance PCA of CLR shape. Species are
observational labels, not treatments.

## 3. Relative shape PCA and interpretation

PCA on unscaled ILR coordinates summarizes covariance in relative
shapes, whereas a PCA on raw centimetres emphasizes absolute measurement
variation. Comparing them can be instructive when the scientific
question is whether differences among species are primarily size, shape
or both. An ILR covariance PCA has three nonredundant dimensions here,
because four measurements yield three logratio coordinates. The earlier
independent analysis found 96.7993%, 2.7346% and 0.4662% of relative
covariance variation in its three axes. Axis signs can differ, and exact
eigenvalues depend on the dataset version. The dominant first axis
should be interpreted through part contrast loadings rather than
assigning it a biological name in advance.

``` r

p <- coda_pca(x)
print(p$variance_fraction)
print(p$part_loadings)
coda_biplot(p,group=d$Species)
centers <- t(vapply(levels(d$Species),function(k) as.numeric(coda_center(x[d$Species==k,,drop=FALSE])),numeric(4)))
colnames(centers)<-colnames(x);rownames(centers)<-levels(d$Species)
print(centers)
print(as.matrix(coda_dist(centers)))
```

The distribution of individual observations is more informative than a
plot of group centers alone. A high percentage of variance on PC1 does
not prove the model has high classification accuracy. If the scientific
goal is classification of future flowers, use a prespecified validation
design and account for any shared collection location or measurement
batch if available. This historical teaching dataset does not document
all dependencies needed for a field generalization claim. Use class
labels to annotate the ordination, not to choose an axis and then
present the selected separation as an independent test.

## 4. Allometry as a descriptive relationship

For $`g_i=\exp(\overline{\log x_i})`$, let
$`z_i=\operatorname{ilr}(x_i)`$. The native allometry fits
$`z_i=a+b\log g_i+e_i`$. Its part-space slopes are $`Vb`$ and the
implied absolute log slopes are $`1+Vb`$. They sum to four. The
independent reference slopes are 0.3030, -0.1295, 1.4292 and 2.3973 for
sepal length, sepal width, petal length and petal width respectively.
They are pooled cross-sectional descriptors; the negative sepal-width
slope does not mean individual sepals shrink as flowers develop. The
pooled slope can reflect differences among species instead of
within-species growth. This is an example of why a regression can be
mathematically well defined but biologically inappropriate for a causal
interpretation.

``` r

fit <- coda_allometry(x)
print(fit$absolute_log_slopes)
print(fit$shape_slopes)
stopifnot(abs(sum(fit$absolute_log_slopes)-ncol(x))<1e-8)
for(k in levels(d$Species)) {
  xi <- x[d$Species==k,,drop=FALSE]
  cat("Species:",k,"\n")
  print(coda_allometry(xi)$absolute_log_slopes)
}
```

Comparing the pooled slopes with within-species slopes is a descriptive
sensitivity analysis. Differences can reflect different ranges of
observed size, measurement error and within-group covariance. Do not
convert this demonstration into a multiple hypothesis-testing exercise
without an explicit model for the sampling process and a scientific
question about slope differences. For causal growth analysis, follow
individual plants longitudinally, preserve their identifiers and model
measurement dependence and developmental stage. The native allometry
does not provide that hierarchical model.

## 5. Case B: GEMAS, a prepared agricultural soil survey analysis

The European GEMAS dataset is distributed by the optional
`robCompositions` package. It is not redistributed in this update. The
package documentation identifies a soil dataset with sand, silt and clay
measurements; verify the actual loaded schema and metadata locally
before use. The purpose here is to demonstrate an auditable descriptive
texture workflow. The original survey’s documentation is needed to
establish sampling frame, laboratory protocols, units, geographic
coverage and interpretation of missing or censored values. During 1.0.0
validation the GEMAS workflow ran conditionally with `robCompositions`
installed and generated the descriptive report (see
`case-studies/gemas.R` and the validation logs).

``` r

if(requireNamespace("robCompositions",quietly=TRUE)) {
  e <- new.env()
  utils::data("gemas",package="robCompositions",envir=e)
  if(!exists("gemas",envir=e,inherits=FALSE)) stop("Dataset not loaded; inspect installed documentation.")
  g <- as.data.frame(e$gemas)
  nm <- tolower(names(g)); idx <- match(c("sand","silt","clay"),nm)
  if(anyNA(idx)) stop("Inspect the actual dataset schema; no guessed columns.")
  gx <- as.matrix(g[,idx]); colnames(gx)<-c("sand","silt","clay")
  if(!is.numeric(gx)) stop("Inspect non-numeric texture fields.")
  print(coda_audit(gx))
  keep <- apply(gx,1,function(v)all(is.finite(v)&v>0))
  print(c(total=nrow(gx),retained=sum(keep),excluded=sum(!keep)))
  if(sum(keep)<3) stop("Insufficient positive complete rows.")
  gg <- gx[keep,,drop=FALSE]
  ed <- coda_eda(gg,total=100); print(ed$center);print(ed$variation)
  gp <- coda_pca(gg); print(gp$variance_fraction)
  coda_ternary(gg,main="GEMAS: positive complete subset")
  coda_biplot(gp)
} else message("SKIP: robCompositions unavailable; no GEMAS result produced.")
```

This example follows the existing `case-studies/gemas.R` script. A
positive-complete subset is used solely to demonstrate the logratio
analysis; it is not a general solution for missing observations or
zeros. The subset may be biased, and its composition center may differ
from that of the full survey. A scientific analysis should investigate
whether excluded rows cluster geographically or by soil type, whether
they reflect detection limits, and whether an alternative model or
justified preprocessing is needed. If the source table contains
components reported in different units, convert or clarify them before
proceeding. If the dataset does not satisfy the expected schema, stop
rather than substitute similarly named variables without evidence.

## 6. From survey description to a spatial study

The GEMAS script is intentionally not a spatial model. A spatial
extension would require verified coordinates, projection, sample support
and survey weights if appropriate. Define the actual prediction region,
hold out geographically coherent regions and check whether spatial
correlation is isotropic. Fit or justify covariance parameters using
training sites only. The native separable kriging model assumes constant
mean, collocated composition observations and specified range/nugget, so
its use on a continent-scale heterogeneous soil survey would require
substantial scientific justification. It is not enough to use the same
parameters as the small synthetic spatial example. Consider regional
stratification or an external nonstationary model when needed.

For a manuscript, distinguish a description of the sampled soils from a
population-area weighted estimate. A regular-looking map does not imply
equal sampling inclusion probabilities. Record the sample support and
sampling weights if the target is an area-average composition. The
arithmetic mean of observed fractions, Aitchison center and
mass-weighted total describe different quantities. Use the estimand that
matches the intended statement.

## 7. Proposed future real cases: explicit admission criteria

A real soil microbiome case should have public raw or processed feature
counts, an accession, metadata at the biological-unit level, clear
license and a documented reference strategy. A land-cover series needs a
consistent classification scheme, defined study area, regular dates or
documented missing dates, and checks for changes in sensor or
classification method. A substrate mixture experiment should provide
proportions, observed response units, randomization, replication and
feasible bounds. None of these three datasets was independently acquired
or verified here. The synthetic workflows in the relevant vignettes
teach the methods without fabricating field evidence. Adding public data
requires a documented download and source verification process; a figure
from a search is not a dataset.

## 8. Reproducible interpretation and reporting

A report should contain source and version, unit of observation,
variables and measurement units, relative question, data audit,
preprocessing and exclusions, method and assumptions, descriptive or
inferential estimates and uncertainty when applicable, and restrictions
on extrapolation. Save the exact dataset hash where redistribution
permits, package versions, session information and code. Distinguish a
prior independent numerical reference from the current R output. In the
Iris study a figure can be reproduced with the base graphics code below
after checking the source version; it uses actual observations rather
than illustrative numbers.

``` r

op <- par(mfrow=c(1,2),mar=c(5,4,3,1))
boxplot(s$size~d$Species,ylab="Geometric size (cm)",xlab="Species",main="Size")
stripchart(s$size~d$Species,vertical=TRUE,method="jitter",add=TRUE,pch=16,col=adjustcolor("black",.4))
plot(p$scores[,1],p$scores[,2],col=as.integer(d$Species),pch=19,xlab="Shape PC1",ylab="Shape PC2",main="Relative shape")
legend("topright",levels(d$Species),col=seq_along(levels(d$Species)),pch=19,cex=.7)
par(op)
path <- tempfile(fileext=".html")
coda_report(list(Question="Cross-sectional botanical size and shape",Size=size_tab,Shape_centers=centers,PCA_variation=p$variance_fraction,Allometry=fit$absolute_log_slopes,Limits="Descriptive, not longitudinal or causal."),path,title="Iris size and shape",include_session=TRUE)
print(path)
```

**Exercises.** (1) Identify the scientific whole for Iris and GEMAS;
explain why they are not the same type of composition. (2) Compare a
pooled allometric slope with the three within-species slopes. Explain
how confounding can arise. (3) Determine whether the R Iris dataset
gives the frozen Python reference values to numerical precision;
document the version and any discrepancies, not merely a pass or fail.
(4) Audit the GEMAS exclusion rate and propose a sensitivity analysis
without assuming the missing mechanism. (5) Design a spatial validation
scheme that reflects the intended geographic generalization. (6) Propose
an independent biological absolute-load measurement for a microbiome
study, and explain how it would change the estimand. (7) Write a short
results paragraph for a descriptive study, carefully distinguishing the
group labels from randomized treatments.

## Function reference and independent practice recipes

The reference cards reproduce the actual 1.0.0 interfaces, documented
returns, and restrictions. Each example is independent; reference
signatures are not calls, and all 441 contrasting help examples were
executed during validation. Cross-module recipes are identified
explicitly.

### `coda_data()` \| Construct a compositional data object

**Cross-module recipe.** Primary treatment:
[fundamentals](https://wep69.github.io/agriCoDA/articles/fundamentals.md).

**Interface (reference, not a call):**

``` r

coda_data(data, parts = NULL, units = NULL, total = 1)
```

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

``` r

x <- coda_data(data.frame(site = c("A", "B"), sand = c(50, 40),
  silt = c(30, 35), clay = c(20, 25)),
  parts = c("sand", "silt", "clay"), units = "%", total = 100)
print(x)
```

### `coda_audit()` \| Audit compositional input

**Cross-module recipe.** Primary treatment:
[fundamentals](https://wep69.github.io/agriCoDA/articles/fundamentals.md).

**Interface (reference, not a call):**

``` r

coda_audit(x)
```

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

``` r

coda_audit(rbind(c(3, 0, 7), c(2, NA, 8)))
```

### `coda_size_shape()` \| Geometric mean size and logratio shape

**Cross-module recipe.** Primary treatment:
[multiblock-mixtures](https://wep69.github.io/agriCoDA/articles/multiblock-mixtures.md).

**Interface (reference, not a call):**

``` r

coda_size_shape(x, basis = NULL, total = 1)
```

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

``` r

set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
coda_size_shape(x)$size
```

### `coda_allometry()` \| Descriptive loglinear size-shape allometry

**Cross-module recipe.** Primary treatment:
[multiblock-mixtures](https://wep69.github.io/agriCoDA/articles/multiblock-mixtures.md).

**Interface (reference, not a call):**

``` r

coda_allometry(x, basis = NULL, total = 1)
predict(object, newdata, ...)
```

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

``` r

set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
f <- coda_allometry(x)
predict(f, c(1, 2))
```

### `coda_total_relative()` \| Separate total magnitude from relative composition

**Cross-module recipe.** Primary treatment:
[multiblock-mixtures](https://wep69.github.io/agriCoDA/articles/multiblock-mixtures.md).

**Interface (reference, not a call):**

``` r

coda_total_relative(x, measured_total = NULL, total = 1)
```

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

``` r

set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
coda_total_relative(x)$source
```

### `coda_center()` \| Aitchison center

**Cross-module recipe.** Primary treatment:
[fundamentals](https://wep69.github.io/agriCoDA/articles/fundamentals.md).

**Interface (reference, not a call):**

``` r

coda_center(x, total = 1)
```

**Arguments.**

| Argument | Meaning in this interface                                |
|----------|----------------------------------------------------------|
| `x`      | Strictly positive numeric input or compositional object. |
| `total`  | Positive closure constant.                               |

**What comes back.** Named numeric vector.

**Interpretation and restrictions.** Closed componentwise geometric
means, not arithmetic mean proportions.

**Standalone help example (executed during validation).**

``` r

coda_center(rbind(c(2, 3, 5), c(4, 3, 3)))
```

### `coda_variation()` \| Logratio variation matrix

**Cross-module recipe.** Primary treatment:
[fundamentals](https://wep69.github.io/agriCoDA/articles/fundamentals.md).

**Interface (reference, not a call):**

``` r

coda_variation(x)
```

**Arguments.**

| Argument | Meaning in this interface                                       |
|----------|-----------------------------------------------------------------|
| `x`      | Strictly positive numeric input with at least two observations. |

**What comes back.** Symmetric matrix of sample variances of pairwise
logratios.

**Interpretation and restrictions.** The diagonal is zero. Sample
variances use n-1.

**Standalone help example (executed during validation).**

``` r

coda_variation(rbind(c(2, 3, 5), c(4, 3, 3)))
```

### `coda_total_variation()` \| Total compositional variation

**Cross-module recipe.** Primary treatment:
[fundamentals](https://wep69.github.io/agriCoDA/articles/fundamentals.md).

**Interface (reference, not a call):**

``` r

coda_total_variation(x)
```

**Arguments.**

| Argument | Meaning in this interface                                       |
|----------|-----------------------------------------------------------------|
| `x`      | Strictly positive numeric input with at least two observations. |

**What comes back.** Scalar total sample variation.

**Interpretation and restrictions.** Equals the trace of the CLR
covariance and the sum of the variation matrix divided by twice the
number of parts.

**Standalone help example (executed during validation).**

``` r

coda_total_variation(rbind(c(2, 3, 5), c(4, 3, 3)))
```

### `coda_dist()` \| Aitchison distance

**Cross-module recipe.** Primary treatment:
[fundamentals](https://wep69.github.io/agriCoDA/articles/fundamentals.md).

**Interface (reference, not a call):**

``` r

coda_dist(x)
```

**Arguments.**

| Argument | Meaning in this interface                                |
|----------|----------------------------------------------------------|
| `x`      | Strictly positive numeric input or compositional object. |

**What comes back.** An object of class dist.

**Interpretation and restrictions.** Euclidean distances in CLR
coordinates equal Aitchison distances.

**Standalone help example (executed during validation).**

``` r

coda_dist(rbind(c(2, 3, 5), c(4, 3, 3)))
```

### `coda_eda()` \| Exploratory compositional summaries

**Cross-module recipe.** Primary treatment:
[fundamentals](https://wep69.github.io/agriCoDA/articles/fundamentals.md).

**Interface (reference, not a call):**

``` r

coda_eda(x, total = 1)
```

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

``` r

e <- coda_eda(rbind(c(2, 3, 5), c(4, 3, 3)))
e$center
```

### `coda_ternary()` \| Plot a three-part composition

**Cross-module recipe.** Primary treatment:
[fundamentals](https://wep69.github.io/agriCoDA/articles/fundamentals.md).

**Interface (reference, not a call):**

``` r

coda_ternary(x, col = "#246B52", pch = 19, main = "Ternary composition", ...)
```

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

``` r

coda_ternary(rbind(c(sand = 50, silt = 30, clay = 20),
  c(sand = 40, silt = 35, clay = 25)))
```

### `coda_pca()` \| Principal component analysis in Aitchison geometry

**Cross-module recipe.** Primary treatment:
[multivariate-analysis](https://wep69.github.io/agriCoDA/articles/multivariate-analysis.md).

**Interface (reference, not a call):**

``` r

coda_pca(x, ncomp = NULL, basis = NULL)
predict(object, newdata, ...)
```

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

``` r

set.seed(17)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
coda_pca(x)
```

### `coda_biplot()` \| Compositional covariance biplot

**Cross-module recipe.** Primary treatment:
[multivariate-analysis](https://wep69.github.io/agriCoDA/articles/multivariate-analysis.md).

**Interface (reference, not a call):**

``` r

coda_biplot(object, axes = c(1L, 2L), scaling = 0.5,
  group = NULL, labels = TRUE)
```

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `object` | Fitted object returned by the indicated fitting function. |
| `axes` | Two distinct retained principal axes. |
| `scaling` | Singular value allocation to row scores in \[0,1\]. |
| `group` | Group labels aligned with rows; missing labels are not permitted. |
| `labels` | Logical; draw part names. |

**What comes back.** Invisibly, the plotted scores and part vectors.

**Interpretation and restrictions.** Classical PCA only. Row and part
coordinates reconstruct the rank-two centered CLR matrix; differences
between part vectors describe logratio contrasts. Equal aspect ratio, no
arbitrary arrow magnification. Colors identify supplied groups in factor
order.

**Standalone help example (executed during validation).**

``` r

set.seed(17)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
coda_biplot(coda_pca(x))
```

### `coda_proportionality()` \| Logratio variation or symmetric proportionality

**Cross-module recipe.** Primary treatment:
[multivariate-analysis](https://wep69.github.io/agriCoDA/articles/multivariate-analysis.md).

**Interface (reference, not a call):**

``` r

coda_proportionality(x, method = c("rho", "variation"))
```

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

``` r

set.seed(17)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
coda_proportionality(x)
```

### `coda_outliers()` \| Exploratory compositional outlier flags

**Cross-module recipe.** Primary treatment:
[multivariate-analysis](https://wep69.github.io/agriCoDA/articles/multivariate-analysis.md).

**Interface (reference, not a call):**

``` r

coda_outliers(x, probability = 0.975, shrinkage = 0,
  method = c("classical","mcd"))
```

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Positive compositions. |
| `probability` | Chi-square reference probability strictly between zero and one. |
| `shrinkage` | Fixed covariance shrinkage for classical method only. |
| `method` | Classical or optional MASS MCD. |

**What comes back.** Squared distances, flags, cutoff, degrees of
freedom and interpretation.

**Interpretation and restrictions.** Exploratory in-sample flags, not
calibrated hypothesis tests. MCD requires optional MASS. No observations
removed.

**Standalone help example (executed during validation).**

``` r

x <- rbind(c(1,2,3),c(2,3,1),c(4,2,3))
coda_outliers(x,shrinkage=.1)
```

### `coda_cluster()` \| Clustering in Aitchison geometry

**Cross-module recipe.** Primary treatment:
[multivariate-analysis](https://wep69.github.io/agriCoDA/articles/multivariate-analysis.md).

**Interface (reference, not a call):**

``` r

coda_cluster(x, k = 2L, method = c("ward", "kmeans", "pam",
  "complete", "average"), basis = NULL, nstart = 25L,
  seed = NULL, silhouette = TRUE)
plot(x, ...)
```

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `...` | Additional arguments for dendrogram plot. |
| `x` | Positive numeric matrix, data frame or compositional object; for plot, a fitted cluster object. Rows are observations; named columns are parts. Zeros must be handled explicitly. |
| `k` | Number of clusters, at least two and less than the sample size. |
| `method` | Ward.D2, k-means, PAM, complete or average linkage. PAM requires cluster. |
| `basis` | Named orthonormal ILR basis, or NULL for the default Helmert basis. |
| `nstart` | Number of random k-means starts. |
| `seed` | Optional integer seed; a supplied seed preserves the caller RNG state. |
| `silhouette` | Logical; compute individual silhouette widths (quadratic memory). |

**What comes back.** An agri_coda_cluster object with labels, Aitchison
centers, optional silhouette, transform and backend.

**Interpretation and restrictions.** All distances are Euclidean on
unscaled ILR. Reported centers are Aitchison means even for PAM; medoids
remain in the backend. plot(object) draws a dendrogram for hierarchical
fits.

**Standalone help example (executed during validation).**

``` r

set.seed(17)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
coda_cluster(x, k = 3)
```

### `coda_transform_benchmark()` \| Compare candidate compositional transformations

**Cross-module recipe.** Primary treatment:
[preprocessing-transformations](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md).

**Interface (reference, not a call):**

``` r

coda_transform_benchmark(x, methods = c("ilr","clr","alr","alpha","chipower"),
  powers = c(0.25,0.5,1), weights = NULL, reference = NULL, denominator = NULL)
```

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

``` r

x <- rbind(c(1,2,3),c(2,3,1),c(4,2,3))
coda_transform_benchmark(x)$ranking
```

### `coda_report()` \| Export explicitly selected analytical results

**Cross-module recipe.** Primary treatment:
[release-validation](https://wep69.github.io/agriCoDA/articles/release-validation.md).

**Interface (reference, not a call):**

``` r

coda_report(sections, file, title = "agriCoDA analysis report",
  format = c("html", "md"), overwrite = FALSE, include_session = TRUE)
```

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

``` r

x <- rbind(c(A=1,B=2,C=3),c(A=2,B=3,C=4))
f <- tempfile(fileext=".html")
coda_report(list(Audit=coda_audit(x), Center=coda_center(x)), f)
unlink(f)
```

### `coda_assumption_audit()` \| Audit compositional assumptions

**Cross-module recipe.** Primary treatment:
[uncertainty](https://wep69.github.io/agriCoDA/articles/uncertainty.md).

**Interface (reference, not a call):**

``` r

coda_assumption_audit(x, data = NULL, design = NULL, sensitivity = NULL)
```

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

``` r

set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = rep(1:8, each = 3), dose = rep(1:3, 8))
coda_assumption_audit(x)
```

### `coda_transform()` \| Create a reusable transformation specification

**Cross-module recipe.** Primary treatment:
[preprocessing-transformations](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md).

**Interface (reference, not a call):**

``` r

coda_transform(x, method = c("ilr", "clr", "alr", "plr", "alpha", "chipower",
    "weighted_ilr", "weighted_clr"),
  basis = NULL, denominator = NULL, power = NULL, weights = NULL)
```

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

``` r

tr <- coda_transform(c(A = 2, B = 3, C = 5))
coda_inverse(tr)
```

### `coda_complete_analysis()` \| Hellinger analysis of complete compositions

**Cross-module recipe.** Primary treatment:
[multiblock-mixtures](https://wep69.github.io/agriCoDA/articles/multiblock-mixtures.md).

**Interface (reference, not a call):**

``` r

coda_complete_analysis(x, complete = FALSE)
```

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

``` r

set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
coda_complete_analysis(x, complete = TRUE)$arithmetic_center
```

### `coda_isometry()` \| Compare coordinate distance geometry

**Cross-module recipe.** Primary treatment:
[preprocessing-transformations](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md).

**Interface (reference, not a call):**

``` r

coda_isometry(reference, candidate)
```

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

``` r

x <- cbind(1:4,c(1,3,2,5))
coda_isometry(x,x*2)
```

### `coda_robust_pca()` \| MCD covariance principal component analysis

**Cross-module recipe.** Primary treatment:
[multivariate-analysis](https://wep69.github.io/agriCoDA/articles/multivariate-analysis.md).

**Interface (reference, not a call):**

``` r

coda_robust_pca(x, ncomp = 2L, basis = NULL, alpha = 0.75,
  seed = NULL)
```

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly. |
| `ncomp` | Number of retained components; NULL selects the positive numerical rank where supported. |
| `basis` | Named orthonormal ILR basis, or NULL for the default Helmert basis. |
| `alpha` | Fraction used to set the MCD subset size; must satisfy the full-rank MCD feasibility constraints. |
| `seed` | Optional integer seed; a supplied seed preserves the caller RNG state. |

**What comes back.** A fitted agri_coda_pca object with MCD center,
rotation, scores, robust eigenvalues and backend fit.

**Interpretation and restrictions.** Requires MASS. This is PCA of the
MCD covariance, not ROBPCA. For low to moderate dimensions with full
rank. Variance fractions refer to the robust covariance. No observations
are deleted from the returned scores.

**Standalone help example (executed during validation).**

``` r

set.seed(17)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
if (requireNamespace("MASS", quietly = TRUE)) coda_robust_pca(x, seed = 42)
```

## References and further reading

The bibliographic core is taken from the 1.0.0 release’s recorded
reference checks; technical documentation links are retained as sources
for verification. The entire historical bibliography has not been newly
audited for this documentation update.

- R datasets documentation for Edgar Anderson’s Iris Data:
  [`?datasets::iris`](https://rdrr.io/r/datasets/iris.html) in a local R
  session.
- scikit-learn documentation: load_iris.
  <https://scikit-learn.org/stable/modules/generated/sklearn.datasets.load_iris.html>
- robCompositions package reference manual, including external GEMAS
  data. <https://CRAN.R-project.org/package=robCompositions>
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
[Omics, relative differential analysis and
interpretability](https://wep69.github.io/agriCoDA/articles/omics-interpretability.md)
· [Spatial and temporal compositional
workflows](https://wep69.github.io/agriCoDA/articles/spatial-temporal.md)
· [Multiblock analysis, size-shape and mixture
experiments](https://wep69.github.io/agriCoDA/articles/multiblock-mixtures.md)
· [Scientific validation, diagnostics and reproducible
reporting](https://wep69.github.io/agriCoDA/articles/release-validation.md)
