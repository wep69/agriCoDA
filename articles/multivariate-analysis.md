# Distributions, ordination and multivariate structure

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

- Compare logistic-normal and Dirichlet assumptions.
- Use covariance PCA, PCoA, biplots and cluster stability.
- Separate supervised classification, inference and descriptive
  association.
- Check rank, dispersion, exchangeability and optional backend
  requirements.

## 1. From relative variability to multivariate structure

Once the scientific whole and the handling of zeros are established, a
multivariate analysis can ask three different questions: what patterns
explain variation, which observations form groups, and whether an
externally defined treatment or response is related to the composition.
PCA, clustering and regression answer different questions. Treating a
plot with apparent groups as a hypothesis test confuses an exploratory
pattern with sampling uncertainty. Treating a group difference as a
useful classifier also confuses inference with out-of-sample prediction.

Use a positive synthetic fixture from the package. The first four
columns are parts; the remaining columns are independent reference
quantities, not predictors. The row is an illustrative sample, not a
repeated measurement or a field plot. The teaching example uses a
four-part composition so that three independent ILR coordinates exist.
The source fixture was generated for numerical checks, not biological
evidence.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`agriCoDA`](https://wep69.github.io/agriCoDA/)`)`\
`f`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"extdata"``,``"reference_030.csv"``,package``=``"agriCoDA"``)``)`\
`x`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``f``[`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``,``"D"``)``]``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_audit`](https://wep69.github.io/agriCoDA/reference/coda_audit.md)`(``x``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_variation`](https://wep69.github.io/agriCoDA/reference/coda_variation.md)`(``x``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_total_variation`](https://wep69.github.io/agriCoDA/reference/coda_total_variation.md)`(``x``)``)`

## 2. Two distribution families with different implications

For positive unit-sum proportions $`p`$, the Dirichlet distribution has
density

``` math
f(p)=\frac{\Gamma(\sum_j\alpha_j)}{\prod_j\Gamma(\alpha_j)}\prod_j p_j^{\alpha_j-1},\quad \alpha_j>0.
```

Its mean is $`\alpha_j/\alpha_0`$, where $`\alpha_0=\sum_j\alpha_j`$,
and its pairwise covariance is $`-\mu_j\mu_k/(\alpha_0+1)`$ for distinct
parts. Increasing precision while holding the mean fixed reduces
variance. For (2,4,6), the mean is (1/6,1/3,1/2) and precision is 12. A
concentration parameter is not a physical amount. Fitting the
distribution with maximum likelihood estimates these shape parameters
from positive observations; convergence and the score must be checked.
This native distribution routine does not include covariates or
confidence intervals. Dirichlet regression belongs in the next vignette.

The logistic-normal distribution assumes
$`Z=\operatorname{ilr}(X)\sim N_q(\mu,\Sigma)`$, where $`q=D-1`$. This
covariance is flexible in relative coordinates and can support
dependence that a simple Dirichlet cannot represent. The native estimate
of covariance uses divisor $`n`$; optional isotropic shrinkage can
improve numerical conditioning but is not an automatically optimal
estimator. Inverse-transforming $`\mu`$ gives the compositional center,
not in general the arithmetic mean of proportions. The density on the
first $`D-1`$ unit proportions includes the Jacobian
$`1/(\sqrt D\prod_j p_j)`$. Comparing a normal density in ILR directly
with a Dirichlet density on proportions is invalid because the measures
differ. The native density interface uses a common proportion measure
for these families.

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``260818``)`\
`df`` ``<-`` `[`coda_dirichlet`](https://wep69.github.io/agriCoDA/reference/coda_dirichlet.md)`(``x``)`\
`ln`` ``<-`` `[`coda_logistic_normal`](https://wep69.github.io/agriCoDA/reference/coda_logistic_normal.md)`(``x``, shrinkage``=``.05``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``df``$``alpha``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``ln``$``mean``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(`[`coda_density`](https://wep69.github.io/agriCoDA/reference/coda_density.md)`(``df``,``x``,log``=``TRUE``)``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(`[`coda_density`](https://wep69.github.io/agriCoDA/reference/coda_density.md)`(``ln``,``x``,log``=``TRUE``)``)``)`\
`sim`` ``<-`` `[`coda_simulate`](https://wep69.github.io/agriCoDA/reference/coda_simulate.md)`(``ln``,n``=``100``,total``=``1``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`all`](https://rdrr.io/r/base/all.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`rowSums`](https://rdrr.io/r/base/colSums.html)`(``sim``)``-``1``)``<``1e-10``)``)`

When assessing fit, compare replicated distributions of scientifically
important ratios, tail behavior and overall variability, rather than
just the fitted mean. Simulation from the fitted distribution conditions
on estimated parameters. It is not a posterior predictive distribution
and does not include their estimation uncertainty. Use a parametric
bootstrap to investigate estimation uncertainty under a stated model.

## 3. Covariance PCA and principal coordinates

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

\
`p`` ``<-`` `[`coda_pca`](https://wep69.github.io/agriCoDA/reference/coda_pca.md)`(``x``,ncomp``=``2``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``p``$``variance_fraction``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``p``$``part_loadings``)`\
[`coda_biplot`](https://wep69.github.io/agriCoDA/reference/coda_biplot.md)`(``p``)`\
`full`` ``<-`` `[`coda_pca`](https://wep69.github.io/agriCoDA/reference/coda_pca.md)`(``x``)`\
`q`` ``<-`` `[`coda_pcoa`](https://wep69.github.io/agriCoDA/reference/coda_pcoa.md)`(``x``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``full``$``scores``)``)``,`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(`[`coda_dist`](https://wep69.github.io/agriCoDA/reference/coda_dist.md)`(``x``)``)``,check.attributes``=``FALSE``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(`[`dist`](https://rdrr.io/r/stats/dist.html)`(``q``$``points``)``)``,`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(`[`coda_dist`](https://wep69.github.io/agriCoDA/reference/coda_dist.md)`(``x``)``)``,check.attributes``=``FALSE``)``)`

![Figure 1. Independent covariance PCA of a positive synthetic reference
fixture. Axis signs are arbitrary; this is not a package runtime
result.](figures/03-pca.png)

Figure 1. Independent covariance PCA of a positive synthetic reference
fixture. Axis signs are arbitrary; this is not a package runtime result.

## 4. Resistant and sparse alternatives

Mahalanobis distance measures multivariate deviation after accounting
for covariance. It can identify observations that are unusual jointly
even if each marginal measurement seems ordinary. A chi-square cutoff
used as an exploratory flag does not constitute a calibrated test of
data error, especially when parameters are fitted on the same sample.
Investigate provenance, measurement quality, design and possible genuine
biological heterogeneity before excluding a point.

[`coda_robust_pca()`](https://wep69.github.io/agriCoDA/reference/coda_robust_pca.md)
uses PCA of an MCD covariance estimate via MASS, not the full ROBPCA
algorithm. The retained subset size, sample rank and dimensionality
constrain whether the estimate is feasible. In a high-dimensional
problem with few observations, estimating the full covariance may be
impossible. Sparse PCA via elasticnet selects nonzero loadings in a
particular ILR basis. Its coordinates, sparsity and reported backend
explained variation do not have the simple additive eigenvalue
interpretation of ordinary PCA. It is often useful for summarizing
relative variation, but interpretability depends on the chosen basis and
on stability. A sparse coordinate is not automatically a selected
original component.

\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_outliers`](https://wep69.github.io/agriCoDA/reference/coda_outliers.md)`(``x``)``$``flag``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"MASS"``,quietly``=``TRUE``)``)`` ``{`\
`  ``rp`` ``<-`` `[`coda_robust_pca`](https://wep69.github.io/agriCoDA/reference/coda_robust_pca.md)`(``x``,ncomp``=``2``,seed``=``260818``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``rp``$``variance_fraction``)`\
`}`` ``else`` `[`message`](https://rdrr.io/r/base/message.html)`(``"SKIP: MASS unavailable"``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"elasticnet"``,quietly``=``TRUE``)``)`` ``{`\
`  ``sp`` ``<-`` `[`coda_sparse_pca`](https://wep69.github.io/agriCoDA/reference/coda_sparse_pca.md)`(``x``,ncomp``=``2``,nonzero``=``2``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``sp``)`\
`}`` ``else`` `[`message`](https://rdrr.io/r/base/message.html)`(``"SKIP: elasticnet unavailable"``)`

## 5. Clustering, stability and mixtures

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

\
`cl`` ``<-`` `[`coda_cluster`](https://wep69.github.io/agriCoDA/reference/coda_cluster.md)`(``x``,k``=``2``,method``=``"ward"``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``cl``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``cl``$``silhouette``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_cluster_stability`](https://wep69.github.io/agriCoDA/reference/coda_cluster_stability.md)`(``cl``,B``=``20``,seed``=``42``)``$``summary``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_cluster_bootstrap`](https://wep69.github.io/agriCoDA/reference/coda_cluster_bootstrap.md)`(``cl``,B``=``20``,seed``=``42``)``$``summary``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"mclust"``,quietly``=``TRUE``)``)`` ``{`\
`  ``gm`` ``<-`` `[`coda_mixture`](https://wep69.github.io/agriCoDA/reference/coda_mixture.md)`(``x``,G``=``1``:``2``,seed``=``42``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``gm``)`\
`}`` ``else`` `[`message`](https://rdrr.io/r/base/message.html)`(``"SKIP: mclust unavailable"``)`

## 6. Association with externally defined groups and responses

PERMANOVA compares between- and within-group distances through a
pseudo-F statistic. Its permutation distribution is valid under a
justified exchangeability scheme. The native routine supports
independent units or a complete randomized block design with one
observation per group and block, adjusting for blocks and restricting
permutations within them. It is not an automatic solution for split
plots or repeated observations. Differences in dispersion can affect the
test, so inspect group dispersion with a compatible analysis; the native
dispersion routine has no automatic block adjustment. The two tests
answer different questions and should not be combined into a simplistic
decision rule.

PLS is a supervised dimension-reduction method that constructs
components related to a numeric response. It is useful when many
relative features covary, but choosing component number on the same data
used to report prediction error is optimistic. LDA and QDA assume
class-conditional structures and need estimable within-class
covariances. QDA requires covariance estimation separately by class; LDA
uses a pooled covariance. Priors affect classification probabilities.
Both need external or properly nested validation before their accuracy
is described. The examples below use new simulated independent groups,
not clusters discovered by PCA. This avoids presenting a circular test
as evidence of group separation.

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``260818``)`\
`V`` ``<-`` `[`coda_basis`](https://wep69.github.io/agriCoDA/reference/coda_basis.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)`\
`g`` ``<-`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"Control"``,``"Treatment"``)``,each``=``30``)``)`\
`z`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``120``,sd``=``.5``)``,``60``,``2``,dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``V``)``)``)`\
`z``[``,``1``]`` ``<-`` ``z``[``,``1``]``+``.7``*``(``g``==``"Treatment"``)`\
`xx`` ``<-`` `[`coda_ilr_inv`](https://wep69.github.io/agriCoDA/reference/coda_ilr_inv.md)`(``z``,``V``)`\
`y`` ``<-`` ``z``[``,``1``]`` ``+`` `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``60``,sd``=``.4``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"vegan"``,quietly``=``TRUE``)``)`` ``{`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_permanova`](https://wep69.github.io/agriCoDA/reference/coda_permanova.md)`(``xx``,``g``,permutations``=``99``,seed``=``11``)``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_dispersion`](https://wep69.github.io/agriCoDA/reference/coda_dispersion.md)`(``xx``,``g``,permutations``=``99``,seed``=``11``)``)`\
`}`` ``else`` `[`message`](https://rdrr.io/r/base/message.html)`(``"SKIP: vegan unavailable"``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"pls"``,quietly``=``TRUE``)``)`` `[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_pls`](https://wep69.github.io/agriCoDA/reference/coda_pls.md)`(``xx``,``y``,ncomp``=``1``)``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"MASS"``,quietly``=``TRUE``)``)`` `[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_discriminant`](https://wep69.github.io/agriCoDA/reference/coda_discriminant.md)`(``xx``,``g``,method``=``"lda"``)``)`

## 7. Proportionality and interpretation

A variation matrix summarizes stability of pairwise logratios. The CLR
proportionality coefficient is
$`\rho_{jk}=2\operatorname{Cov}(c_j,c_k)/(\operatorname{Var}(c_j)+\operatorname{Var}(c_k))`$.
It equals one when the two centered log profiles differ by a constant
and have nonzero common variation. It is undefined if both variances
vanish. It depends on the set of parts in the CLR reference, whereas the
pairwise logratio variance does not depend on the remaining parts. A
heatmap is a useful display but does not provide a significance test. A
network constructed from thresholded associations is not a causal or
conditional-dependence network.

\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_proportionality`](https://wep69.github.io/agriCoDA/reference/coda_proportionality.md)`(``xx``,method``=``"variation"``)``)`\
[`coda_heatmap`](https://wep69.github.io/agriCoDA/reference/coda_heatmap.md)`(``xx``,method``=``"rho"``)`

**Exercise 1.** Show why the Dirichlet mean does not depend on precision
if all concentration parameters are multiplied by the same factor. Then
explain how the variance changes. **Answer:** numerator and denominator
scale together; variance falls as precision rises.

**Exercise 2.** Explain why a PCA biplot with 50% retained variation
cannot faithfully represent every distance. **Answer:** omitted
dimensions contain the remaining half of covariance variation; apparent
proximity in two axes may be misleading.

**Exercise 3.** Fit the same hierarchical clustering after a valid
rotation of ILR coordinates. Compare membership equivalence matrices
rather than labels. If a tie causes a different partition, investigate
the tie instead of asserting an algorithmic contradiction.

**Exercise 4.** If two groups differ only in variability, why might
PERMANOVA reject? Dispersion can influence distance-based separation.
Inspect spread, location, sample balance and the correct permutation
scheme. Non-rejection by the dispersion test does not prove equal
dispersion.

**Exercise 5.** Develop a classifier for a new field site. Specify the
grouping unit before fitting, then use nested group validation as
described in the prediction vignette. Do not report the apparent
training accuracy of the illustrative LDA fit as generalization
performance.

## Function reference and independent practice recipes

The reference cards reproduce the actual 1.0.0 interfaces, documented
returns, and restrictions. Each example is independent; reference
signatures are not calls, and all 441 contrasting help examples were
executed during validation. Cross-module recipes are identified
explicitly.

### `coda_biplot()` \| Compositional covariance biplot

**Interface (reference, not a call):**

\
[`coda_biplot`](https://wep69.github.io/agriCoDA/reference/coda_biplot.md)`(``object``, axes ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1L``, ``2L``)``, scaling ``=`` ``0.5``,`\
`  group ``=`` ``NULL``, labels ``=`` ``TRUE``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``17``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
[`coda_biplot`](https://wep69.github.io/agriCoDA/reference/coda_biplot.md)`(`[`coda_pca`](https://wep69.github.io/agriCoDA/reference/coda_pca.md)`(``x``)``)`

### `coda_cluster()` \| Clustering in Aitchison geometry

**Interface (reference, not a call):**

\
[`coda_cluster`](https://wep69.github.io/agriCoDA/reference/coda_cluster.md)`(``x``, k ``=`` ``2L``, method ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"ward"``, ``"kmeans"``, ``"pam"``,`\
`  ``"complete"``, ``"average"``)``, basis ``=`` ``NULL``, nstart ``=`` ``25L``,`\
`  seed ``=`` ``NULL``, silhouette ``=`` ``TRUE``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``x``, ``...``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``17``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
[`coda_cluster`](https://wep69.github.io/agriCoDA/reference/coda_cluster.md)`(``x``, k ``=`` ``3``)`

### `coda_cluster_bootstrap()` \| Bootstrap stability of clusters

**Interface (reference, not a call):**

\
[`coda_cluster_bootstrap`](https://wep69.github.io/agriCoDA/reference/coda_cluster_bootstrap.md)`(``object``, B ``=`` ``100L``, seed ``=`` ``NULL``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `object` | Fitted object returned by the indicated fitting function. |
| `B` | Number of independent resampling replicates. |
| `seed` | Optional integer seed; a supplied seed preserves the caller RNG state. |

**What comes back.** Clusterwise Jaccard summaries and individual
replicate status.

**Interpretation and restrictions.** IID in-bag row bootstrap,
duplicates contribute to refitting but overlap uses unique sampled rows.
Ambiguous duplicate assignment is a failed replicate. Not out-of-bag
prediction or confidence intervals.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``17``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
[`coda_cluster_bootstrap`](https://wep69.github.io/agriCoDA/reference/coda_cluster_bootstrap.md)`(`[`coda_cluster`](https://wep69.github.io/agriCoDA/reference/coda_cluster.md)`(``x``)``, B ``=`` ``5``, seed ``=`` ``42``)`

### `coda_cluster_stability()` \| Subsampling stability of clusters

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

### `coda_density()` \| Evaluate fitted compositional density

**Interface (reference, not a call):**

\
[`coda_density`](https://wep69.github.io/agriCoDA/reference/coda_density.md)`(``object``, ``x``, log ``=`` ``FALSE``)`

**Arguments.**

| Argument | Meaning in this interface                         |
|----------|---------------------------------------------------|
| `object` | Fitted logistic-normal or Dirichlet distribution. |
| `x`      | Positive compositions in fitted part order.       |
| `log`    | Logical; return log density when TRUE.            |

**What comes back.** Numeric vector of densities or log densities.

**Interpretation and restrictions.** Input is closed to one. Density is
with respect to Lebesgue measure in first D-1 proportions;
logistic-normal includes Jacobian 1/(sqrt(D) times product of
proportions).

**Standalone help example (executed during validation).**

\
`x`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``3``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``3``,``1``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``4``,``2``,``3``)``)`\
[`coda_density`](https://wep69.github.io/agriCoDA/reference/coda_density.md)`(`[`coda_logistic_normal`](https://wep69.github.io/agriCoDA/reference/coda_logistic_normal.md)`(``x``,``.1``)``,``x``,``TRUE``)`

### `coda_dirichlet()` \| Fit a Dirichlet distribution by maximum likelihood

**Interface (reference, not a call):**

\
[`coda_dirichlet`](https://wep69.github.io/agriCoDA/reference/coda_dirichlet.md)`(``x``, maxit ``=`` ``1000L``)`

**Arguments.**

| Argument | Meaning in this interface                      |
|----------|------------------------------------------------|
| `x`      | Strictly positive nonconstant compositions.    |
| `maxit`  | Positive integer maximum optimizer iterations. |

**What comes back.** agri_coda_distribution object with concentration
parameters, mean and log likelihood.

**Interpretation and restrictions.** Optimizes log concentrations with
numerical bounds and verifies convergence and score. No zeros or
covariates; no confidence intervals in this release.

**Standalone help example (executed during validation).**

\
`x`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``3``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``3``,``1``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``4``,``2``,``3``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``3``,``1``,``5``)``)`\
[`coda_dirichlet`](https://wep69.github.io/agriCoDA/reference/coda_dirichlet.md)`(``x``)`

### `coda_discriminant()` \| Discriminant analysis of compositions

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

### `coda_dispersion()` \| Multivariate group dispersion

**Interface (reference, not a call):**

\
[`coda_dispersion`](https://wep69.github.io/agriCoDA/reference/coda_dispersion.md)`(``x``, ``group``, permutations ``=`` ``999L``, basis ``=`` ``NULL``,`\
`  seed ``=`` ``NULL``, type ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"median"``, ``"centroid"``)``, bias_adjust ``=`` ``TRUE``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly. |
| `group` | Group labels aligned with rows; missing labels are not permitted. |
| `permutations` | Positive integer for random permutations, or a matrix with one complete permutation of observation indices per row. Scientific exchangeability must be justified. |
| `basis` | Named orthonormal ILR basis, or NULL for the default Helmert basis. |
| `seed` | Optional integer seed; a supplied seed preserves the caller RNG state. |
| `type` | Spatial median or centroid. |
| `bias_adjust` | Apply the backend small-sample adjustment. |

**What comes back.** Distances to group centers, permutation test,
table, backend and permutation matrix.

**Interpretation and restrictions.** Requires vegan. Uses betadisper and
residual permutation test. No automatic block adjustment; supplied
permutation schemes require scientific justification.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``17``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"vegan"``, quietly ``=`` ``TRUE``)``)`` `[`coda_dispersion`](https://wep69.github.io/agriCoDA/reference/coda_dispersion.md)`(``x``, `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, each ``=`` ``10``)``, ``19``, seed ``=`` ``42``)`

### `coda_heatmap()` \| Heatmap of compositional variation or coordinates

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

### `coda_logistic_normal()` \| Fit a logistic-normal composition distribution

**Interface (reference, not a call):**

\
[`coda_logistic_normal`](https://wep69.github.io/agriCoDA/reference/coda_logistic_normal.md)`(``x``, shrinkage ``=`` ``0``)`

**Arguments.**

| Argument    | Meaning in this interface                                     |
|-------------|---------------------------------------------------------------|
| `x`         | Strictly positive compositions.                               |
| `shrinkage` | Fixed covariance shrinkage toward scalar identity in \[0,1\]. |

**What comes back.** agri_coda_distribution object with fitted ILR mean
and covariance.

**Interpretation and restrictions.** Uses maximum-likelihood covariance
divided by n, then optional shrinkage. Singular fits fail unless
regularization makes the covariance positive definite.

**Standalone help example (executed during validation).**

\
`x`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``3``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``3``,``1``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``4``,``2``,``3``)``)`\
[`coda_logistic_normal`](https://wep69.github.io/agriCoDA/reference/coda_logistic_normal.md)`(``x``,``.1``)`

### `coda_mixture()` \| Logistic-normal mixture clustering

**Interface (reference, not a call):**

\
[`coda_mixture`](https://wep69.github.io/agriCoDA/reference/coda_mixture.md)`(``x``, G ``=`` ``1``:``3``, basis ``=`` ``NULL``,`\
`  modelNames ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"EII"``, ``"VII"``)``, seed ``=`` ``NULL``)`\
[`predict`](https://rdrr.io/r/stats/predict.html)`(``object``, ``newdata``, ``...``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `newdata` | New positive compositions with matching part names and order. |
| `...` | Additional backend arguments, where supported. |
| `object` | Fitted object. |
| `x` | Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly. |
| `G` | Candidate numbers of mixture components. |
| `basis` | Named orthonormal ILR basis, or NULL for the default Helmert basis. |
| `modelNames` | Covariance models supported by mclust; default spherical models, or E and V for one ILR dimension. |
| `seed` | Optional integer seed; a supplied seed preserves the caller RNG state. |

**What comes back.** An agri_coda_mixture object with labels, posterior
membership, uncertainty, BIC, transform and backend.

**Interpretation and restrictions.** Requires mclust. Gaussian mixtures
in ILR imply logistic-normal mixtures on the simplex. BIC compares
candidate models on the same coordinate data. Mixtures are not evidence
of distinct biological populations. Singular fits may fail. Predict on
new positive compositions using predict.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``17``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"mclust"``, quietly ``=`` ``TRUE``)``)`` `[`coda_mixture`](https://wep69.github.io/agriCoDA/reference/coda_mixture.md)`(``x``, G ``=`` ``1``:``2``, seed ``=`` ``42``)`

### `coda_outliers()` \| Exploratory compositional outlier flags

**Interface (reference, not a call):**

\
[`coda_outliers`](https://wep69.github.io/agriCoDA/reference/coda_outliers.md)`(``x``, probability ``=`` ``0.975``, shrinkage ``=`` ``0``,`\
`  method ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"classical"``,``"mcd"``)``)`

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

\
`x`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``3``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``3``,``1``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``4``,``2``,``3``)``)`\
[`coda_outliers`](https://wep69.github.io/agriCoDA/reference/coda_outliers.md)`(``x``,shrinkage``=``.1``)`

### `coda_pca()` \| Principal component analysis in Aitchison geometry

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

### `coda_pcoa()` \| Classical principal coordinates analysis

**Interface (reference, not a call):**

\
[`coda_pcoa`](https://wep69.github.io/agriCoDA/reference/coda_pcoa.md)`(``x``, ncomp ``=`` ``NULL``, basis ``=`` ``NULL``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly. |
| `ncomp` | Number of retained components; NULL selects the positive numerical rank where supported. |
| `basis` | Named orthonormal ILR basis, or NULL for the default Helmert basis. |

**What comes back.** An agri_coda_pcoa object with points, eigenvalues,
distances and retained variance fractions.

**Interpretation and restrictions.** Classical scaling of Aitchison
distances. Requires quadratic memory in sample size. Positive rank
limits the number of axes.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``17``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
[`coda_pcoa`](https://wep69.github.io/agriCoDA/reference/coda_pcoa.md)`(``x``)`

### `coda_permanova()` \| Permutational multivariate analysis of variance

**Interface (reference, not a call):**

\
[`coda_permanova`](https://wep69.github.io/agriCoDA/reference/coda_permanova.md)`(``x``, ``group``, permutations ``=`` ``999L``, basis ``=`` ``NULL``,`\
`  seed ``=`` ``NULL``, block ``=`` ``NULL``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly. |
| `group` | Group labels aligned with rows; missing labels are not permitted. |
| `permutations` | Positive integer for random permutations, or a matrix with one complete permutation of observation indices per row. Scientific exchangeability must be justified. |
| `basis` | Named orthonormal ILR basis, or NULL for the default Helmert basis. |
| `seed` | Optional integer seed; a supplied seed preserves the caller RNG state. |
| `block` | Optional complete randomized block labels, exactly one observation per treatment per block. |

**What comes back.** Permutation test table, scheme, permutation matrix,
transform and seed.

**Interpretation and restrictions.** Requires vegan. One-way test for
independent exchangeable units; complete randomized blocks use a
marginal treatment test adjusting for block with within-block
permutations. Block p-values are not returned. Arbitrary repeated or
split-plot designs are unsupported. Check differences in group
dispersion.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``17``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"vegan"``, quietly ``=`` ``TRUE``)``)`` `[`coda_permanova`](https://wep69.github.io/agriCoDA/reference/coda_permanova.md)`(``x``, `[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``3``, each ``=`` ``10``)``, ``19``, seed ``=`` ``42``)`

### `coda_pls()` \| Partial least squares with compositional predictors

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

### `coda_proportionality()` \| Logratio variation or symmetric proportionality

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

### `coda_robust_pca()` \| MCD covariance principal component analysis

**Interface (reference, not a call):**

\
[`coda_robust_pca`](https://wep69.github.io/agriCoDA/reference/coda_robust_pca.md)`(``x``, ncomp ``=`` ``2L``, basis ``=`` ``NULL``, alpha ``=`` ``0.75``,`\
`  seed ``=`` ``NULL``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``17``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"MASS"``, quietly ``=`` ``TRUE``)``)`` `[`coda_robust_pca`](https://wep69.github.io/agriCoDA/reference/coda_robust_pca.md)`(``x``, seed ``=`` ``42``)`

### `coda_simulate()` \| Generate compositions from a fitted distribution

**Interface (reference, not a call):**

\
[`coda_simulate`](https://wep69.github.io/agriCoDA/reference/coda_simulate.md)`(``object``, n ``=`` ``100L``, total ``=`` ``1``)`

**Arguments.**

| Argument | Meaning in this interface           |
|----------|-------------------------------------|
| `object` | Fitted distribution.                |
| `n`      | Positive integer number of samples. |
| `total`  | Closure constant.                   |

**What comes back.** Simulated composition matrix.

**Interpretation and restrictions.** Uses current R RNG state; set.seed
explicitly for reproducibility. Fails on unrepresentable values rather
than adding pseudocounts.

**Standalone help example (executed during validation).**

\
`x`` ``<-`` `[`rbind`](https://rdrr.io/r/base/cbind.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``,``2``,``3``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``2``,``3``,``1``)``,`[`c`](https://rdrr.io/r/base/c.html)`(``4``,``2``,``3``)``)`\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``1``)`\
[`coda_simulate`](https://wep69.github.io/agriCoDA/reference/coda_simulate.md)`(`[`coda_logistic_normal`](https://wep69.github.io/agriCoDA/reference/coda_logistic_normal.md)`(``x``,``.1``)``,``5``)`

### `coda_sparse_pca()` \| Sparse PCA of ILR coordinates

**Interface (reference, not a call):**

\
[`coda_sparse_pca`](https://wep69.github.io/agriCoDA/reference/coda_sparse_pca.md)`(``x``, ncomp ``=`` ``2L``, nonzero ``=`` ``2L``, basis ``=`` ``NULL``)`

**Arguments.**

| Argument | Meaning in this interface |
|----|----|
| `x` | Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly. |
| `ncomp` | Number of retained components; NULL selects the positive numerical rank where supported. |
| `nonzero` | Target number of nonzero loadings per ILR component, scalar or vector of length ncomp. |
| `basis` | Named orthonormal ILR basis, or NULL for the default Helmert basis. |

**What comes back.** A fitted agri_coda_pca object with sparse ILR
rotation, scores, actual nonzero counts and backend explained-variance
summary.

**Interpretation and restrictions.** Requires elasticnet. Sparsity is
relative to the chosen ILR basis, not necessarily to original parts.
Scores need not be orthogonal. No classical additive variance fractions
are reported.

**Standalone help example (executed during validation).**

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``17``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"elasticnet"``, quietly ``=`` ``TRUE``)``)`` `[`coda_sparse_pca`](https://wep69.github.io/agriCoDA/reference/coda_sparse_pca.md)`(``x``, ``1L``, ``1L``)`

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

### `coda_variation()` \| Logratio variation matrix

**Cross-module recipe.** Primary treatment:
[fundamentals](https://wep69.github.io/agriCoDA/articles/fundamentals.md).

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

### `coda_total_variation()` \| Total compositional variation

**Cross-module recipe.** Primary treatment:
[fundamentals](https://wep69.github.io/agriCoDA/articles/fundamentals.md).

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
- robCompositions package reference manual, including external GEMAS
  data. <https://CRAN.R-project.org/package=robCompositions>

## Where to go next

[Main
tutorial](https://wep69.github.io/agriCoDA/articles/foundations-to-advanced-tutorial.md)
· [Foundations and Aitchison
geometry](https://wep69.github.io/agriCoDA/articles/fundamentals.md) ·
[Zeros, censoring, logratios and alternative
geometry](https://wep69.github.io/agriCoDA/articles/preprocessing-transformations.md)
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
