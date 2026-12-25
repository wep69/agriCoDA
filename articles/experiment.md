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

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`agriCoDA`](https://wep69.github.io/agriCoDA/)`)`\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``260818``)`\
`f`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"extdata"``,``"reference_060.csv"``,package``=``"agriCoDA"``)``)`\
`x`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``f``[`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``,``"D"``,``"E"``)``]``)``; ``y`` ``<-`` ``f``$``y`\
`lc`` ``<-`` `[`coda_logcontrast`](https://wep69.github.io/agriCoDA/reference/coda_logcontrast.md)`(``x``,``y``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``lc``$``part_coefficients``)`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(`[`sum`](https://rdrr.io/r/base/sum.html)`(``lc``$``part_coefficients``)``)``<``1e-8``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_predict`](https://wep69.github.io/agriCoDA/reference/coda_predict.md)`(``lc``,``x``[``1``:``4``,,drop``=``FALSE``]``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_model_diagnostics`](https://wep69.github.io/agriCoDA/reference/coda_model_diagnostics.md)`(``lc``)``)`\
`# Synthetic binary outcome for demonstrating a link, not a disease study.`\
`yb`` ``<-`` `[`rbinom`](https://rdrr.io/r/stats/Binomial.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``x``)``,``1``,`[`plogis`](https://rdrr.io/r/stats/Logistic.html)`(`[`log`](https://rdrr.io/r/base/Log.html)`(``x``[``,``"A"``]``/``x``[``,``"B"``]``)``)``)`\
`gl`` ``<-`` `[`coda_glm`](https://wep69.github.io/agriCoDA/reference/coda_glm.md)`(``x``,``yb``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(`[`predict`](https://rdrr.io/r/stats/predict.html)`(``gl``,``x``)``)``)`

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

\
`f`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"extdata"``,``"reference_040.csv"``,package``=``"agriCoDA"``)``)`\
`x`` ``<-`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``f``[`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``]``)``; ``dat`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group``=`[`factor`](https://rdrr.io/r/base/factor.html)`(``f``$``group``)``)`\
`fit`` ``<-`` `[`coda_logistic_regression`](https://wep69.github.io/agriCoDA/reference/coda_logistic_regression.md)`(``x``,``dat``,``~``group``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_manova`](https://wep69.github.io/agriCoDA/reference/coda_manova.md)`(``fit``)``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"DirichletReg"``,quietly``=``TRUE``)``)`` ``{`\
`  ``dr`` ``<-`` `[`coda_dirichlet_regression`](https://wep69.github.io/agriCoDA/reference/coda_dirichlet_regression.md)`(``x``,``dat``,``~``group``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(`[`predict`](https://rdrr.io/r/stats/predict.html)`(``dr``,``dat``)``)``)`\
`}`` ``else`` `[`message`](https://rdrr.io/r/base/message.html)`(``"SKIP: DirichletReg unavailable"``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"nnet"``,quietly``=``TRUE``)``)`` ``{`\
`  ``counts`` ``<-`` `[`t`](https://rdrr.io/r/base/t.html)`(`[`vapply`](https://rdrr.io/r/base/lapply.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``x``)``)``,``function``(``i``)`` `[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`rmultinom`](https://rdrr.io/r/stats/Multinom.html)`(``1``,``100``,``x``[``i``,``]``)``)``,`[`numeric`](https://rdrr.io/r/base/numeric.html)`(``3``)``)``)`\
`  `[`colnames`](https://rdrr.io/r/base/colnames.html)`(``counts``)``<-`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``x``)`\
`  ``mn`` ``<-`` `[`coda_multinomial`](https://wep69.github.io/agriCoDA/reference/coda_multinomial.md)`(``counts``,``dat``,``~``group``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`head`](https://rdrr.io/r/utils/head.html)`(`[`predict`](https://rdrr.io/r/stats/predict.html)`(``mn``,``dat``)``)``)`\
`}`` ``else`` `[`message`](https://rdrr.io/r/base/message.html)`(``"SKIP: nnet unavailable"``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`V`` ``<-`` `[`coda_basis`](https://wep69.github.io/agriCoDA/reference/coda_basis.md)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"leaf"``,``"stem"``,``"root"``)``)`\
`d`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(``trt``=`[`factor`](https://rdrr.io/r/base/factor.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``,``"C"``)``)``,block``=`[`factor`](https://rdrr.io/r/base/factor.html)`(``1``:``20``)``)`\
`d``$``id`` ``<-`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``d``)``)`\
`z`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``d``)``*``2``,sd``=``.5``)``,`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``d``)``,``2``,dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``V``)``)``)`\
`z``[``,``1``]`` ``<-`` ``z``[``,``1``]``+``.5``*`[`as.integer`](https://rdrr.io/r/base/integer.html)`(``d``$``trt``)`\
`Y`` ``<-`` `[`coda_ilr_inv`](https://wep69.github.io/agriCoDA/reference/coda_ilr_inv.md)`(``z``,``V``,total``=``100``)`\
`spec`` ``<-`` `[`coda_design`](https://wep69.github.io/agriCoDA/reference/coda_design.md)`(``d``,``"DBC"``,``"trt"``,``"id"``,block``=``"block"``)`\
`m`` ``<-`` `[`coda_experiment`](https://wep69.github.io/agriCoDA/reference/coda_experiment.md)`(``Y``,``spec``,total``=``100``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_manova`](https://wep69.github.io/agriCoDA/reference/coda_manova.md)`(``m``,test``=``"Pillai"``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_anova`](https://wep69.github.io/agriCoDA/reference/coda_anova.md)`(``m``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_model_diagnostics`](https://wep69.github.io/agriCoDA/reference/coda_model_diagnostics.md)`(``m``)``)`

\
`sq`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(``row``=``1``:``4``,col``=``1``:``4``)`\
`sq``$``trt`` ``<-`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``(``sq``$``row``+``sq``$``col``-``2``)`[`%%`](https://rdrr.io/r/base/Arithmetic.html)`4``)`\
`sq``$``id`` ``<-`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``sq``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_design`](https://wep69.github.io/agriCoDA/reference/coda_design.md)`(``sq``,``"DQL"``,``"trt"``,``"id"``,row``=``"row"``,column``=``"col"``)``)`\
`fac`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(``a``=`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``)``,b``=`[`c`](https://rdrr.io/r/base/c.html)`(``"C"``,``"D"``)``,block``=``1``:``4``)`\
`fac``$``id`` ``<-`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``fac``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_design`](https://wep69.github.io/agriCoDA/reference/coda_design.md)`(``fac``,``"factorial"``,`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``,``"b"``)``,``"id"``,block``=``"block"``)``)`\
`if``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"nlme"``,quietly``=``TRUE``)``)`` ``{`\
`  ``sp`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(``sub``=`[`c`](https://rdrr.io/r/base/c.html)`(``"L"``,``"H"``)``,main``=`[`c`](https://rdrr.io/r/base/c.html)`(``"A"``,``"B"``)``,block``=``1``:``12``)`\
`  ``sp``$``whole`` ``<-`` `[`interaction`](https://rdrr.io/r/base/interaction.html)`(``sp``$``block``,``sp``$``main``)``; ``sp``$``id``<-`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``sp``)``)`\
`  ``ds`` ``<-`` `[`coda_design`](https://wep69.github.io/agriCoDA/reference/coda_design.md)`(``sp``,``"splitplot"``,`[`c`](https://rdrr.io/r/base/c.html)`(``"main"``,``"sub"``)``,``"id"``,block``=``"block"``,wholeplot``=``"whole"``)`\
`  ``zs`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``sp``)``*``2``)``,ncol``=``2``,dimnames``=`[`list`](https://rdrr.io/r/base/list.html)`(``NULL``,`[`colnames`](https://rdrr.io/r/base/colnames.html)`(``V``)``)``)`\
`  ``zs`` ``<-`` ``zs``+`[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(`[`nlevels`](https://rdrr.io/r/base/nlevels.html)`(``sp``$``whole``)``*``2``)``,ncol``=``2``)``[`[`as.integer`](https://rdrr.io/r/base/integer.html)`(``sp``$``whole``)``,``]`\
`  ``ms`` ``<-`` `[`coda_experiment`](https://wep69.github.io/agriCoDA/reference/coda_experiment.md)`(`[`coda_ilr_inv`](https://wep69.github.io/agriCoDA/reference/coda_ilr_inv.md)`(``zs``,``V``)``,``ds``)`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_anova`](https://wep69.github.io/agriCoDA/reference/coda_anova.md)`(``ms``)``)`\
`}`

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

\
`red`` ``<-`` `[`coda_logistic_regression`](https://wep69.github.io/agriCoDA/reference/coda_logistic_regression.md)`(``Y``,``spec``$``data``,``~``block``,total``=``100``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_model_compare`](https://wep69.github.io/agriCoDA/reference/coda_model_compare.md)`(``red``,``m``,test``=``"Pillai"``)``)`\
`means`` ``<-`` `[`coda_emmeans`](https://wep69.github.io/agriCoDA/reference/coda_emmeans.md)`(``m``,``spec``$``data``,group``=``spec``$``data``$``trt``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``means``$``centers``)`\
`cc`` ``<-`` `[`coda_contrasts`](https://wep69.github.io/agriCoDA/reference/coda_contrasts.md)`(``means``,adjust``=``"holm"``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``cc``$``table``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``cc``$``clr_difference``)`\
[`print`](https://rdrr.io/r/base/print.html)`(``cc``$``perturbation``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_effect_size`](https://wep69.github.io/agriCoDA/reference/coda_effect_size.md)`(``means``$``centers``,``means``$``centers``)``)`\
[`print`](https://rdrr.io/r/base/print.html)`(`[`coda_relevance`](https://wep69.github.io/agriCoDA/reference/coda_relevance.md)`(``means``$``centers``,``means``$``centers``,threshold``=``.3``)``)`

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

\
[`coda_anova`](https://wep69.github.io/agriCoDA/reference/coda_anova.md)`(``object``, test ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Pillai"``, ``"Wilks"``, ``"Hotelling-Lawley"``, ``"Roy"``)``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``, ``"b"``)``, each ``=`` ``15``)``)``,`\
`                dose ``=`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``30``)``, id ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``30``)``)`\
`m`` ``<-`` `[`coda_logistic_regression`](https://wep69.github.io/agriCoDA/reference/coda_logistic_regression.md)`(``x``, ``d``, ``~``group``)`\
[`coda_anova`](https://wep69.github.io/agriCoDA/reference/coda_anova.md)`(``m``)`

### `coda_contrasts()` \| Joint compositional contrasts

**Interface (reference, not a call):**

\
[`coda_contrasts`](https://wep69.github.io/agriCoDA/reference/coda_contrasts.md)`(``object``, contrasts ``=`` ``NULL``, adjust ``=`` ``"holm"``, level ``=`` ``0.95``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``, ``"b"``)``, each ``=`` ``15``)``)``,`\
`                dose ``=`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``30``)``, id ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``30``)``)`\
`m`` ``<-`` `[`coda_logistic_regression`](https://wep69.github.io/agriCoDA/reference/coda_logistic_regression.md)`(``x``, ``d``, ``~``group``)`\
[`coda_contrasts`](https://wep69.github.io/agriCoDA/reference/coda_contrasts.md)`(`[`coda_emmeans`](https://wep69.github.io/agriCoDA/reference/coda_emmeans.md)`(``m``, ``d``, group ``=`` ``d``$``group``)``)`

### `coda_design()` \| Specify and validate an agricultural experimental design

**Interface (reference, not a call):**

\
[`coda_design`](https://wep69.github.io/agriCoDA/reference/coda_design.md)`(``data``, type ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"DIC"``, ``"DBC"``, ``"DQL"``, ``"factorial"``, ``"splitplot"``, ``"repeated"``)``, ``treatment``, ``unit``, block ``=`` ``NULL``, row ``=`` ``NULL``, column ``=`` ``NULL``, wholeplot ``=`` ``NULL``, time ``=`` ``NULL``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``, ``"b"``)``, each ``=`` ``15``)``)``,`\
`                dose ``=`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``30``)``, id ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``30``)``)`\
[`coda_design`](https://wep69.github.io/agriCoDA/reference/coda_design.md)`(``d``, ``"DIC"``, ``"group"``, ``"id"``)`

### `coda_dirichlet_regression()` \| Dirichlet regression

**Interface (reference, not a call):**

\
[`coda_dirichlet_regression`](https://wep69.github.io/agriCoDA/reference/coda_dirichlet_regression.md)`(``y``, ``data``, rhs ``=`` ``~``1``, total ``=`` ``1``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``, ``"b"``)``, each ``=`` ``15``)``)``,`\
`                dose ``=`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``30``)``, id ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``30``)``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"DirichletReg"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``m`` ``<-`` `[`coda_dirichlet_regression`](https://wep69.github.io/agriCoDA/reference/coda_dirichlet_regression.md)`(``x``, ``d``, ``~``dose``)`\
`  `[`predict`](https://rdrr.io/r/stats/predict.html)`(``m``, ``d``)`\
`}`

### `coda_effect_size()` \| Aitchison effect size between compositions

**Interface (reference, not a call):**

\
[`coda_effect_size`](https://wep69.github.io/agriCoDA/reference/coda_effect_size.md)`(``x``, ``y``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``, ``"b"``)``, each ``=`` ``15``)``)``,`\
`                dose ``=`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``30``)``, id ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``30``)``)`\
[`coda_effect_size`](https://wep69.github.io/agriCoDA/reference/coda_effect_size.md)`(``x``[``1``:``2``, ``]``, ``x``[``3``:``4``, ``]``)`

### `coda_emmeans()` \| Adjusted compositional centers on an explicit reference grid

**Interface (reference, not a call):**

\
[`coda_emmeans`](https://wep69.github.io/agriCoDA/reference/coda_emmeans.md)`(``object``, ``grid``, group ``=`` ``NULL``, weights ``=`` ``NULL``, level ``=`` ``0.95``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``, ``"b"``)``, each ``=`` ``15``)``)``,`\
`                dose ``=`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``30``)``, id ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``30``)``)`\
`m`` ``<-`` `[`coda_logistic_regression`](https://wep69.github.io/agriCoDA/reference/coda_logistic_regression.md)`(``x``, ``d``, ``~``group``)`\
[`coda_emmeans`](https://wep69.github.io/agriCoDA/reference/coda_emmeans.md)`(``m``, ``d``, group ``=`` ``d``$``group``)`

### `coda_experiment()` \| Fit a model respecting the specified experimental design

**Interface (reference, not a call):**

\
[`coda_experiment`](https://wep69.github.io/agriCoDA/reference/coda_experiment.md)`(``y``, ``design``, basis ``=`` ``NULL``, total ``=`` ``1``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``, ``"b"``)``, each ``=`` ``15``)``)``,`\
`                dose ``=`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``30``)``, id ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``30``)``)`\
`s`` ``<-`` `[`coda_design`](https://wep69.github.io/agriCoDA/reference/coda_design.md)`(``d``, ``"DIC"``, ``"group"``, ``"id"``)`\
`m`` ``<-`` `[`coda_experiment`](https://wep69.github.io/agriCoDA/reference/coda_experiment.md)`(``x``, ``s``)`\
[`coda_anova`](https://wep69.github.io/agriCoDA/reference/coda_anova.md)`(``m``)`

### `coda_glm()` \| Generalized log-contrast regression

**Interface (reference, not a call):**

\
[`coda_glm`](https://wep69.github.io/agriCoDA/reference/coda_glm.md)`(``x``, ``y``, family ``=`` ``stats``::`[`binomial`](https://rdrr.io/r/stats/family.html)`(``)``, data ``=`` ``NULL``, rhs ``=`` ``~``1``, basis ``=`` ``NULL``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``, ``"b"``)``, each ``=`` ``15``)``)``,`\
`                dose ``=`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``30``)``, id ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``30``)``)`\
[`coda_glm`](https://wep69.github.io/agriCoDA/reference/coda_glm.md)`(``x``, `[`rep`](https://rdrr.io/r/base/rep.html)`(``0``:``1``, ``15``)``, data ``=`` ``d``, rhs ``=`` ``~``dose``)`

### `coda_lm()` \| Linear log-contrast regression

**Interface (reference, not a call):**

\
[`coda_lm`](https://wep69.github.io/agriCoDA/reference/coda_lm.md)`(``x``, ``y``, data ``=`` ``NULL``, rhs ``=`` ``~``1``, basis ``=`` ``NULL``)`\
[`predict`](https://rdrr.io/r/stats/predict.html)`(``object``, ``newdata``, data ``=`` ``NULL``, type ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"response"``, ``"link"``)``, ``...``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``, ``"b"``)``, each ``=`` ``15``)``)``,`\
`                dose ``=`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``30``)``, id ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``30``)``)`\
[`coda_lm`](https://wep69.github.io/agriCoDA/reference/coda_lm.md)`(``x``, `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``, ``d``, ``~``dose``)`

### `coda_logcontrast()` \| Log-contrast regression

**Interface (reference, not a call):**

\
[`coda_logcontrast`](https://wep69.github.io/agriCoDA/reference/coda_logcontrast.md)`(``x``, ``y``, data ``=`` ``NULL``, rhs ``=`` ``~``1``, basis ``=`` ``NULL``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``, ``"b"``)``, each ``=`` ``15``)``)``,`\
`                dose ``=`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``30``)``, id ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``30``)``)`\
[`coda_logcontrast`](https://wep69.github.io/agriCoDA/reference/coda_logcontrast.md)`(``x``, `[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``30``)``, ``d``, ``~``dose``)`

### `coda_logistic_regression()` \| Joint logistic-normal linear regression

**Interface (reference, not a call):**

\
[`coda_logistic_regression`](https://wep69.github.io/agriCoDA/reference/coda_logistic_regression.md)`(``y``, ``data``, rhs ``=`` ``~``1``, basis ``=`` ``NULL``, total ``=`` ``1``)`\
[`predict`](https://rdrr.io/r/stats/predict.html)`(``object``, ``newdata``, type ``=`` ``NULL``, ``...``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``, ``"b"``)``, each ``=`` ``15``)``)``,`\
`                dose ``=`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``30``)``, id ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``30``)``)`\
`m`` ``<-`` `[`coda_logistic_regression`](https://wep69.github.io/agriCoDA/reference/coda_logistic_regression.md)`(``x``, ``d``, ``~``group`` ``+`` ``dose``)`\
[`predict`](https://rdrr.io/r/stats/predict.html)`(``m``, ``d``)`

### `coda_manova()` \| Joint tests for multivariate linear models

**Interface (reference, not a call):**

\
[`coda_manova`](https://wep69.github.io/agriCoDA/reference/coda_manova.md)`(``object``, test ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Pillai"``, ``"Wilks"``, ``"Hotelling-Lawley"``, ``"Roy"``)``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``, ``"b"``)``, each ``=`` ``15``)``)``,`\
`                dose ``=`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``30``)``, id ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``30``)``)`\
`m`` ``<-`` `[`coda_logistic_regression`](https://wep69.github.io/agriCoDA/reference/coda_logistic_regression.md)`(``x``, ``d``, ``~``group``)`\
[`coda_manova`](https://wep69.github.io/agriCoDA/reference/coda_manova.md)`(``m``)`

### `coda_mixed()` \| Coordinate-wise Gaussian mixed models

**Interface (reference, not a call):**

\
[`coda_mixed`](https://wep69.github.io/agriCoDA/reference/coda_mixed.md)`(``y``, ``data``, ``rhs``, ``random``, correlation ``=`` ``NULL``, basis ``=`` ``NULL``, total ``=`` ``1``, method ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"REML"``, ``"ML"``)``)`\
[`predict`](https://rdrr.io/r/stats/predict.html)`(``object``, ``newdata``, type ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"center"``, ``"ilr"``)``, ``...``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``, ``"b"``)``, each ``=`` ``15``)``)``,`\
`                dose ``=`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``30``)``, id ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``30``)``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"nlme"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``dd`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``unit ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(``1``:``10``, each ``=`` ``3``)``)``,`\
`                   time ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``0``:``2``, ``10``)``)`\
`  ``m`` ``<-`` `[`coda_mixed`](https://wep69.github.io/agriCoDA/reference/coda_mixed.md)`(``x``, ``dd``, ``~``time``, ``~``1`` ``|`` ``unit``)`\
`  `[`predict`](https://rdrr.io/r/stats/predict.html)`(``m``, ``dd``)`\
`}`

### `coda_model_compare()` \| Compare nested compositional linear models

**Interface (reference, not a call):**

\
[`coda_model_compare`](https://wep69.github.io/agriCoDA/reference/coda_model_compare.md)`(``reduced``, ``full``, test ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Pillai"``, ``"Wilks"``, ``"Hotelling-Lawley"``, ``"Roy"``)``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``, ``"b"``)``, each ``=`` ``15``)``)``,`\
`                dose ``=`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``30``)``, id ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``30``)``)`\
`a`` ``<-`` `[`coda_logistic_regression`](https://wep69.github.io/agriCoDA/reference/coda_logistic_regression.md)`(``x``, ``d``, ``~``1``)`\
`b`` ``<-`` `[`coda_logistic_regression`](https://wep69.github.io/agriCoDA/reference/coda_logistic_regression.md)`(``x``, ``d``, ``~``group``)`\
[`coda_model_compare`](https://wep69.github.io/agriCoDA/reference/coda_model_compare.md)`(``a``, ``b``)`

### `coda_model_diagnostics()` \| Exploratory model diagnostics

**Interface (reference, not a call):**

\
[`coda_model_diagnostics`](https://wep69.github.io/agriCoDA/reference/coda_model_diagnostics.md)`(``object``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``, ``"b"``)``, each ``=`` ``15``)``)``,`\
`                dose ``=`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``30``)``, id ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``30``)``)`\
`m`` ``<-`` `[`coda_logistic_regression`](https://wep69.github.io/agriCoDA/reference/coda_logistic_regression.md)`(``x``, ``d``, ``~``group``)`\
[`coda_model_diagnostics`](https://wep69.github.io/agriCoDA/reference/coda_model_diagnostics.md)`(``m``)`

### `coda_multinomial()` \| Multinomial regression for compositional counts

**Interface (reference, not a call):**

\
[`coda_multinomial`](https://wep69.github.io/agriCoDA/reference/coda_multinomial.md)`(``y``, ``data``, rhs ``=`` ``~``1``, total ``=`` ``1``, maxit ``=`` ``200L``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``, ``"b"``)``, each ``=`` ``15``)``)``,`\
`                dose ``=`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``30``)``, id ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``30``)``)`\
`if`` ``(`[`requireNamespace`](https://rdrr.io/r/base/ns-load.html)`(``"nnet"``, quietly ``=`` ``TRUE``)``)`` ``{`\
`  ``counts`` ``<-`` `[`round`](https://rdrr.io/r/base/Round.html)`(``x`` ``*`` ``10``)`\
`  ``m`` ``<-`` `[`coda_multinomial`](https://wep69.github.io/agriCoDA/reference/coda_multinomial.md)`(``counts``, ``d``, ``~``dose``)`\
`  `[`predict`](https://rdrr.io/r/stats/predict.html)`(``m``, ``d``)`\
`}`

### `coda_predict()` \| Predict using a fitted compositional model

**Interface (reference, not a call):**

\
[`coda_predict`](https://wep69.github.io/agriCoDA/reference/coda_predict.md)`(``object``, ``newdata``, ``...``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``, ``"b"``)``, each ``=`` ``15``)``)``,`\
`                dose ``=`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``30``)``, id ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``30``)``)`\
`m`` ``<-`` `[`coda_logistic_regression`](https://wep69.github.io/agriCoDA/reference/coda_logistic_regression.md)`(``x``, ``d``, ``~``group``)`\
[`coda_predict`](https://wep69.github.io/agriCoDA/reference/coda_predict.md)`(``m``, ``d``)`

### `coda_relevance()` \| Assess point-estimate agronomic relevance

**Interface (reference, not a call):**

\
[`coda_relevance`](https://wep69.github.io/agriCoDA/reference/coda_relevance.md)`(``x``, ``y``, ``threshold``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``, ``"b"``)``, each ``=`` ``15``)``)``,`\
`                dose ``=`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``30``)``, id ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``30``)``)`\
[`coda_relevance`](https://wep69.github.io/agriCoDA/reference/coda_relevance.md)`(``x``[``1``:``2``, ``]``, ``x``[``3``:``4``, ``]``, threshold ``=`` ``0.5``)`

### `coda_residuals()` \| Extract model residuals

**Interface (reference, not a call):**

\
[`coda_residuals`](https://wep69.github.io/agriCoDA/reference/coda_residuals.md)`(``object``)`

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

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``404``)`\
`x`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`rnorm`](https://rdrr.io/r/stats/Normal.html)`(``90``)``)``, ``30``, ``3``,`\
`            dimnames ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``NULL``, `[`c`](https://rdrr.io/r/base/c.html)`(``"A"``, ``"B"``, ``"C"``)``)``)`\
`d`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``group ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"a"``, ``"b"``)``, each ``=`` ``15``)``)``,`\
`                dose ``=`` `[`runif`](https://rdrr.io/r/stats/Uniform.html)`(``30``)``, id ``=`` `[`seq_len`](https://rdrr.io/r/base/seq.html)`(``30``)``)`\
`m`` ``<-`` `[`coda_logistic_regression`](https://wep69.github.io/agriCoDA/reference/coda_logistic_regression.md)`(``x``, ``d``, ``~``group``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(`[`coda_residuals`](https://wep69.github.io/agriCoDA/reference/coda_residuals.md)`(``m``)``)`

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

### `coda_clustered_bootstrap()` \| Whole-cluster compositional bootstrap

**Cross-module recipe.** Primary treatment:
[uncertainty](https://wep69.github.io/agriCoDA/articles/uncertainty.md).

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

**Cross-module recipe.** Primary treatment:
[uncertainty](https://wep69.github.io/agriCoDA/articles/uncertainty.md).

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
