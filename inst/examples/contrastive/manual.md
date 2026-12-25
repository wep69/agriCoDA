# agriCoDA 1.0.0 | Reference manual and contrastive worked examples

**Documentation update.** This English reference manual covers all 147 exported functions, not an estimate of which functions users call most frequently. It provides three distinct teaching cases for every function (441 cases). Examples are written against the existing R implementation. They illustrate how to call each function and what to inspect, not precomputed results. All 441 examples execute without errors or warnings with the installed package and the declared optional engines available. Optional engines are explicitly guarded. The estimator implementation has not been changed.

## Getting started

Install the accompanying source package first. Use the new tutorial collection for conceptual learning and this manual for function-level examples. Every numbered case can be run independently after loading the shared fixture; it is not necessary to run the previous numbered case. Within a case, assignments separated by semicolons are sequential R statements. For exact object structure, inspect `str()` and consult `help()`. The complete fixture is reproduced below. All input is synthetic except the explicitly named standard Iris dataset. The source package contains the identical fixture and case registry under `inst/examples/contrastive/`.

```r
library(agriCoDA)
source(system.file("examples", "contrastive", "fixture.R", package="agriCoDA"))
```

The common fixture is designed to make numerical comparisons meaningful across scenarios. It includes positive measurements (`x`, `x4`, `two`), rounded or sampling-zero illustrations (`xz`), missing observations (`xm`), counts, ordinary metadata (`d`), a separate grouped response (`xb`), repeated observations (`xr`, `dr`), a regular series (`xt`), projected locations (`xy`, `newxy`), aligned blocks, and finite mixture candidates. Labels A–D are abstract parts. The same simulated matrix is used in several unrelated teaching contexts; do not interpret it as a real soil survey or a real trial. The independent-row cases treat rows as independent for teaching purposes; grouped or blocked cases illustrate distinct assumptions. `g2` is a synthetic two-group label. The supplied treatment and grouping labels are not empirical evidence of an effect.

### How to execute and review the cases

- Copy the setup and the desired example into R, or run the packaged executor below. It starts every case in its own environment and captures warnings, errors and optional dependency skips.
- Review values and plots on their stated scales. Reduced bootstrap counts, permutations, short Gibbs chains and small model tuning grids demonstrate syntax, not publication-grade precision.
- Replace the teaching data with scientifically compatible data only after checking units, mechanisms of zeros, independence, alignment, rank, and the estimand. Do not infer causality from a fitted model or replace structural zeros automatically.
- `PASS` in the local executor means evaluation completed without a caught error; it is not proof of statistical correctness. `WARNING`, `FAIL`, and `SKIP_DEPENDENCY` must be reviewed, and no skip counts as a pass.

```r
# Run all cases from the installed package (may be computationally substantial).
source(system.file("examples", "contrastive", "run_examples.R", package="agriCoDA"))
```

Alternatively, from the source tree after installation:

```sh
Rscript inst/examples/contrastive/run_examples.R
Rscript inst/examples/contrastive/run_examples.R coda_ilr
```

The executor writes an audit CSV and per-case logs into a fresh directory in the current working directory. It requires an installed copy of the updated documentation package. No network downloads or automatic dependency installations occur.

## Method-selection guide

| Question | Start with | Important condition |
|---|---|---|
| Is the input a valid composition? | `coda_audit`, `coda_zero_audit` | Define a meaningful whole and identify zero mechanisms. |
| How should relative information be represented? | `coda_ilr`, `coda_transform_benchmark` | ILR requires positive parts; other geometries do not automatically preserve Aitchison distances. |
| Do treatments change the relative response? | `coda_design`, `coda_experiment`, `coda_manova` | Joint Gaussian ILR inference requires the appropriate experimental unit. |
| Is a difference sufficiently small? | `coda_equivalence` | Prespecify a scientific margin; nonsignificance is not equivalence. |
| Can a model predict new units? | `coda_nested_cv`, `coda_grouped_cv` | Learn every data-dependent step within training partitions. |
| What is the spatial or temporal uncertainty? | `coda_kriging`, `coda_forecast` | Plug-in covariance and model parameters do not incorporate all uncertainty. |
| How can a mixture be optimized? | `coda_mixture_regression`, `coda_pareto` | Finite candidate optima do not guarantee global continuous optima. |

## Shared fixture (complete source)


```r
# Shared synthetic teaching fixtures for the contrastive examples.
# A, B, C and D denote commensurable positive parts, not actual measured data.
# The Iris examples use the observed dataset from the standard datasets package.
set.seed(100147)
n <- 60L
d <- expand.grid(trt=factor(c("a","b","c")), block=factor(seq_len(20)))
d$id <- seq_len(n)
d$dose <- runif(n)
x <- matrix(exp(rnorm(n*3,sd=.6)), n, 3, dimnames=list(NULL,c("A","B","C")))
x[,1] <- x[,1]*exp(.25*(as.integer(d$trt)-1))
x4 <- cbind(x,D=exp(rnorm(n,sd=.6)))
xz <- x; xz[c(1,4,7),"B"] <- 0
xm <- x; xm[c(1,4,7),"B"] <- NA_real_
two <- cbind(A=c(1,2,3,20,22,25), B=c(20,22,25,1,2,3))
w <- c(A=1,B=4,C=2)
sbp <- cbind(first=c(1,1,-1),second=c(1,-1,0)); rownames(sbp)<-colnames(x)
y <- 5+1.2*log(x[,1]/x[,2])+.4*d$dose+rnorm(n,sd=.5)
binary <- rep(c(0,1),length.out=n)
# Binary teaching labels start with alternating classes and receive random flips.
# They are not observed disease responses or a calibrated classification benchmark.
flip <- sample.int(n,12); binary[flip] <- 1-binary[flip]
counts <- matrix(rpois(n*3,lambda=20),n,3,dimnames=list(NULL,colnames(x)))+1L
g2 <- factor(rep(c("control","treated"),each=30))
gamma_x <- matrix(rgamma(600,shape=rep(c(2,4,6),each=200)),200,3,dimnames=list(NULL,colnames(x)))
gamma_tight <- matrix(rgamma(600,shape=rep(c(10,20,30),each=200)),200,3,dimnames=list(NULL,colnames(x)))
# A separate positive response has block-level relative effects.
u <- matrix(rnorm(40,sd=.6),20,2)
xb <- x; xb[,1:2] <- xb[,1:2]*exp(u[as.integer(d$block),])
dfact <- expand.grid(a=factor(c("low","high")),b=factor(c("off","on")),block=factor(1:15)); dfact$id<-seq_len(nrow(dfact))
dr <- expand.grid(time=1:4,unit=factor(1:20)); dr$trt<-factor(ifelse(as.integer(dr$unit)<=10,"a","b"))
ur <- matrix(rnorm(40,sd=.7),20,2)
er <- matrix(0,nrow(dr),2)
for (j in 1:20) {
  ix <- which(as.integer(dr$unit)==j)
  for (k in 1:2) er[ix,k] <- as.numeric(stats::arima.sim(list(ar=.4),n=4,sd=.4))
}
xr <- cbind(A=exp(ur[as.integer(dr$unit),1]+er[,1]+.12*dr$time),B=exp(ur[as.integer(dr$unit),2]+er[,2]+.2*(dr$trt=="b")),C=rep(1,nrow(dr)))
# Equally spaced independent synthetic observations for geometry demonstrations.
# Temporal examples interpret them as one stationary series, not actual climate data.
xt <- x[1:32,,drop=FALSE]; xy<-cbind(seq_len(32),sin(seq_len(32)))
newxy<-rbind(c(3.5,0),c(8.5,0),c(20.5,0))
blocks <- list(soil=x,plant=cbind(leaf=exp(rnorm(n)),stem=exp(rnorm(n)),root=exp(rnorm(n))))
# Finite simplex-lattice built without requiring any package estimator.
mix <- as.matrix(expand.grid(A=0:4,B=0:4)); mix<-mix[rowSums(mix)<=4,,drop=FALSE]; mix<-cbind(mix,C=4-rowSums(mix))/4; rownames(mix)<-NULL
mix_y <- drop(mix %*% c(2,3,4))+8*mix[,1]*mix[,2]
balances <- list(ab=list(numerator="A",denominator="B"),ac=list(numerator="A",denominator="C"),ab_c=list(numerator=c("A","B"),denominator="C"))
candidates <- list(ridge=list(method="ridge",params=list(lambda=.1)),sparse=list(method="logcontrast",params=list(lambda=.1,alpha=.5)))
bincandidates <- list(ridge01=list(method="ridge",params=list(lambda=.1)),ridge1=list(method="ridge",params=list(lambda=1)))
strategies <- list(ridge=list(a=candidates$ridge),sparse=list(a=candidates$sparse))
```


## Function reference

The module sections reproduce the function interfaces and explanatory text from their original Rd files, followed by three newly curated examples. The primary function is called directly in every numbered case.


## Module: Alternative


### `coda_alpha()`

Alpha power transformation

Alpha power transformation.


**Usage**

```text
coda_alpha(x, alpha = 1, basis = NULL)
```


**Arguments (Rd reference)**

```text
\item{x}{Nonnegative compositions for positive alpha; strictly positive otherwise.}
  \item{alpha}{Finite real power; zero is the ILR limit.}
  \item{basis}{Optional named orthonormal CLR basis.}
```


**Value.** Coordinate matrix with basis attribute.

**Details.** Uses (D times closed powered composition minus one) divided by alpha, projected onto basis. Not generally Aitchison-isometric.


#### Example 1: Apply a positive power to boundary data


```r
print(head(coda_alpha(xz,.5)))
```


#### Example 2: Recover the ILR limit at alpha zero


```r
print(max(abs(coda_alpha(x,0)-coda_ilr(x))))
```


#### Example 3: Use a negative power on strictly positive input


```r
print(head(coda_alpha(x,-.5)))
```


### `coda_alpha_inv()`

Inverse alpha transformation

Inverse alpha transformation.


**Usage**

```text
coda_alpha_inv(z, alpha, basis, total = 1)
```


**Arguments (Rd reference)**

```text
\item{z}{Named coordinate matrix.}
  \item{alpha}{Power used in forward transform.}
  \item{basis}{Original named orthonormal basis.}
  \item{total}{Positive closure constant.}
```


**Value.** Composition matrix.

**Details.** Rejects coordinates outside the inverse domain rather than projecting predictions onto the simplex. Tiny roundoff at boundary is tolerated.


#### Example 1: Invert a positive alpha transform of positive data


```r
z <- coda_alpha(x,.5); print(head(coda_alpha_inv(z,.5,attr(z,"basis"))))
```


#### Example 2: Recover boundary observations


```r
z <- coda_alpha(xz,.5); print(head(coda_alpha_inv(z,.5,attr(z,"basis"),100)))
```


#### Example 3: Invert the ILR limiting case


```r
z <- coda_alpha(x,0); print(head(coda_alpha_inv(z,0,attr(z,"basis"))))
```


### `coda_chipower()`

Fit a reusable ChiPower transformation

Fit a reusable ChiPower transformation.


**Usage**

```text
coda_chipower(x, power = 0.5)
```


**Arguments (Rd reference)**

```text
\item{x}{Nonnegative composition matrix, each part observed in training.}
  \item{power}{Positive power at least 1e-7.}
```


**Value.** agri_coda_transform object with coordinates, column masses and translation.

**Details.** Power closure, chi-square column scaling and CLR-limit translation. Freeze masses and translation for prediction. No guarantee of exact isometry at nonzero power.


#### Example 1: Represent zeros without logratio replacement


```r
print(head(coda_chipower(xz,.5)$coordinates))
```


#### Example 2: Compare a unit power representation


```r
print(head(coda_chipower(x,1)$coordinates))
```


#### Example 3: Explore the logratio limiting behavior on positive data


```r
print(max(abs(coda_chipower(x,1e-5)$coordinates-coda_clr(x))))
```


### `coda_chipower_apply()`

Apply fitted ChiPower transformation

Apply fitted ChiPower transformation.


**Usage**

```text
coda_chipower_apply(object, newdata)
```


**Arguments (Rd reference)**

```text
\item{object}{Fitted ChiPower transformation.}
  \item{newdata}{Nonnegative compositions with identical part order.}
```


**Value.** Coordinate matrix.

**Details.** Uses training masses and translation; never recalculates from new observations.


#### Example 1: Transform a held-out sample with training masses


```r
f<-coda_chipower(x[1:40,],.5); print(head(coda_chipower_apply(f,x[41:60,])))
```


#### Example 2: Apply a zero-compatible transformation to boundary samples


```r
f<-coda_chipower(x,.5); print(head(coda_chipower_apply(f,xz)))
```


#### Example 3: Check the frozen mapping reproduces training coordinates


```r
f<-coda_chipower(x,1); print(max(abs(coda_chipower_apply(f,x)-f$coordinates)))
```


## Module: Bases


### `coda_balance()`

Compute a logratio balance

Compute a logratio balance.


**Usage**

```text
coda_balance(x, numerator, denominator)
```


**Arguments (Rd reference)**

```text
\item{x}{Strictly positive numeric input.}
  \item{numerator}{Nonempty character vector of numerator parts.}
  \item{denominator}{Nonempty character vector of disjoint denominator parts.}
```


**Value.** Numeric vector of balances, one per observation.

**Details.** Uses sqrt(r*s/(r+s)) times the difference of mean log parts of the two groups. A single balance does not itself define a full basis.


#### Example 1: Compare A against B


```r
print(head(coda_balance(x,"A","B")))
```


#### Example 2: Contrast two fractions against the third


```r
print(head(coda_balance(x,c("A","B"),"C")))
```


#### Example 3: Compare two disjoint groups of two parts


```r
print(head(coda_balance(x4,c("A","B"),c("C","D"))))
```


### `coda_basis()`

Construct an orthonormal Helmert basis

Construct an orthonormal Helmert basis.


**Usage**

```text
coda_basis(parts)
```


**Arguments (Rd reference)**

```text
\item{parts}{Character vector of at least two unique part names.}
```


**Value.** Named D by (D-1) matrix.

**Details.** Column k contrasts the first k parts positively against part k+1. Other orthonormal bases can be supplied to ILR.


#### Example 1: Construct a two-part orthonormal basis


```r
print(coda_basis(c("leaf","root")))
```


#### Example 2: Construct a three-part basis for soil


```r
print(coda_basis(colnames(x)))
```


#### Example 3: Verify orthonormality in four dimensions


```r
v <- coda_basis(colnames(x4)); print(crossprod(v)); print(colSums(v))
```


### `coda_sbp()`

Construct a basis from a signed partition matrix

Construct a basis from a signed partition matrix.


**Usage**

```text
coda_sbp(partition)
```


**Arguments (Rd reference)**

```text
\item{partition}{Numeric matrix with named rows and entries -1, 0 or 1; columns describe balance groups.}
```


**Value.** An orthonormal D by (D-1) basis matrix.

**Details.** Checks group presence, orthogonality and centering. Rejects incompatible partitions. Does not infer a hierarchical tree.


#### Example 1: Build a balance contrasting A and B against C


```r
print(coda_sbp(sbp))
```


#### Example 2: Build an alternative first partition


```r
p <- cbind(first=c(1,-1,-1),second=c(0,1,-1)); rownames(p)<-colnames(x); print(coda_sbp(p))
```


#### Example 3: Verify a balanced four-part partition


```r
p <- cbind(first=c(1,1,-1,-1),second=c(1,-1,0,0),third=c(0,0,1,-1)); rownames(p)<-colnames(x4); print(crossprod(coda_sbp(p)))
```


## Module: Bayesian


### `coda_bayes()`

Conjugate Bayesian compositional center model

Conjugate Bayesian compositional center model with explicit assumptions and reproducibility metadata.


**Usage**

```text
coda_bayes(y, basis = NULL, total = 1, prior = list(), draws = 1000L,
  chains = 4L, seed = NULL)
```


**Arguments (Rd reference)**

```text
\item{y}{Positive compositional responses aligned with metadata; for relevance, paired draws matched to x.}
\item{basis}{Optional named orthonormal ILR basis.}
\item{total}{Positive closure total for predictions.}
\item{prior}{Named list of M0 (p by q), V0 (p by p SPD), S0 (q by q SPD), nu0 (integer at least q+2), and for mixed models T0 and eta0 (same constraints as S0 and nu0).}
\item{draws}{Retained draws per chain for Bayesian fits; numeric draw matrix/array or supported result for uncertainty summaries.}
\item{chains}{Number of chains or independent direct-draw batches.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
```


**Value.** Bayesian fit with frozen design, prior, transform and posterior arrays.

**Details.** Intercept-only joint Gaussian ILR model using direct posterior draws. Inverse ILR of mean coordinates is a compositional center, not the arithmetic expectation.


#### Example 1: Estimate a population center with conjugate draws


```r
print(coda_posterior(coda_bayes(x,draws=40,chains=2,seed=12))$summary)
```


#### Example 2: Use an explicitly tighter prior on intercept


```r
print(coda_posterior(coda_bayes(x,prior=list(V0=matrix(.5,1,1)),draws=40,chains=2,seed=12))$summary)
```


#### Example 3: Fit a two-part population model


```r
print(coda_posterior(coda_bayes(two,draws=40,chains=2,seed=12))$summary)
```


### `coda_bayes_diagnostics()`

Bayesian sampling diagnostics

Bayesian sampling diagnostics with explicit assumptions and reproducibility metadata.


**Usage**

```text
coda_bayes_diagnostics(object)
```


**Arguments (Rd reference)**

```text
\item{object}{Compatible fitted model or bootstrap result, as described below.}
```


**Value.** List containing estimates, draws or scenario results and audit metadata.

**Details.** For Gibbs sampling, optional posterior package computes rank-normalized split Rhat, bulk/tail ESS and MCSE for stored parameters. Thresholds are screening only. Direct independent conjugate draws do not require MCMC convergence diagnostics. No automatic model adequacy or posterior predictive checks.


#### Example 1: Recognize direct independent posterior draws


```r
print(coda_bayes_diagnostics(coda_bayes(x,draws=40,chains=2,seed=12)))
```


#### Example 2: Inspect a short hierarchical chain diagnostic demonstration


Requires optional R package `posterior`; the guard reports its absence.


```r
if(requireNamespace("posterior",quietly=TRUE)) print(coda_bayes_diagnostics(coda_bayes_mixed(xb,d,"block",~trt,draws=100,chains=2,warmup=100,seed=12))) else message("Optional dependency unavailable: posterior")
```


#### Example 3: Inspect diagnostics with four chains and a different model


Requires optional R package `posterior`; the guard reports its absence.


```r
if(requireNamespace("posterior",quietly=TRUE)) print(coda_bayes_diagnostics(coda_bayes_mixed(xb,d,"block",~dose,draws=100,chains=4,warmup=100,seed=12))) else message("Optional dependency unavailable: posterior")
```


### `coda_bayes_mixed()`

Bayesian multivariate random-intercept model

Bayesian multivariate random-intercept model with explicit assumptions and reproducibility metadata.


**Usage**

```text
coda_bayes_mixed(y, data, group, rhs = ~1, basis = NULL, total = 1,
  prior = list(), draws = 1000L, chains = 4L, warmup = 1000L, seed = NULL)
```


**Arguments (Rd reference)**

```text
\item{y}{Positive compositional responses aligned with metadata; for relevance, paired draws matched to x.}
\item{data}{Complete aligned metadata data frame, or NULL when not needed.}
\item{group}{Name of one grouping column, or NULL for independent model.}
\item{rhs}{Explicit one-sided model formula referencing metadata columns.}
\item{basis}{Optional named orthonormal ILR basis.}
\item{total}{Positive closure total for predictions.}
\item{prior}{Named list of M0 (p by q), V0 (p by p SPD), S0 (q by q SPD), nu0 (integer at least q+2), and for mixed models T0 and eta0 (same constraints as S0 and nu0).}
\item{draws}{Retained draws per chain for Bayesian fits; numeric draw matrix/array or supported result for uncertainty summaries.}
\item{chains}{Number of chains or independent direct-draw batches.}
\item{warmup}{Discarded Gibbs iterations per chain.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
```


**Value.** Bayesian fit with posterior fixed coefficients, residual and group covariance arrays.

**Details.** One grouping level, joint Gaussian ILR random intercepts and residual covariance. Gibbs sampling with proper conjugate priors and separate inverse-Wishart scale T0 and df eta0 for group covariance. No crossed or nested effects, slopes, AR1, non-Gaussian likelihoods, or prediction conditional on existing group effects. At least three groups, each with two or more rows, are required. This minimum is not a sample-size recommendation.


#### Example 1: Estimate multivariate block intercepts


```r
print(coda_posterior(coda_bayes_mixed(xb,d,"block",~trt,draws=40,chains=2,warmup=50,seed=12))$summary)
```


#### Example 2: Estimate a continuous dose effect with grouped dependence


```r
print(coda_posterior(coda_bayes_mixed(xb,d,"block",~dose,draws=40,chains=2,warmup=50,seed=12))$summary)
```


#### Example 3: Predict new grouped observations


```r
f<-coda_bayes_mixed(xb,d,"block",~trt,draws=40,chains=2,warmup=50,seed=12); print(dim(coda_posterior_predict(f,d[1:3,],type="predictive",new_group=c("new1","new1","new2"),seed=12)))
```


### `coda_bayes_regression()`

Conjugate Bayesian joint logistic-normal regression

Conjugate Bayesian joint logistic-normal regression with explicit assumptions and reproducibility metadata.


**Usage**

```text
coda_bayes_regression(y, data = NULL, rhs = ~1, basis = NULL, total = 1,
  prior = list(), draws = 1000L, chains = 4L, seed = NULL)
```


**Arguments (Rd reference)**

```text
\item{y}{Positive compositional responses aligned with metadata; for relevance, paired draws matched to x.}
\item{data}{Complete aligned metadata data frame, or NULL when not needed.}
\item{rhs}{Explicit one-sided model formula referencing metadata columns.}
\item{basis}{Optional named orthonormal ILR basis.}
\item{total}{Positive closure total for predictions.}
\item{prior}{Named list of M0 (p by q), V0 (p by p SPD), S0 (q by q SPD), nu0 (integer at least q+2), and for mixed models T0 and eta0 (same constraints as S0 and nu0).}
\item{draws}{Retained draws per chain for Bayesian fits; numeric draw matrix/array or supported result for uncertainty summaries.}
\item{chains}{Number of chains or independent direct-draw batches.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
```


**Value.** Bayesian fit with frozen design, exact posterior parameters and posterior arrays.

**Details.** Gaussian multivariate regression in fixed ILR coordinates. Matrix-normal inverse-Wishart conjugate prior, independent direct posterior draws (not MCMC). Defaults M0=0, V0=10 I, S0=I, nu0=q+2. Priors are on the ILR scale and must be justified; for custom priors rotation requires consistent transformation. Full rank design required.


#### Example 1: Estimate group effects jointly


```r
print(coda_posterior(coda_bayes_regression(x,d,~trt,draws=40,chains=2,seed=12))$summary)
```


#### Example 2: Model a continuous dose


```r
print(coda_posterior(coda_bayes_regression(x,d,~dose,draws=40,chains=2,seed=12))$summary)
```


#### Example 3: Compare adjusted centers conditional on blocks


```r
f<-coda_bayes_regression(x,d,~block+trt,draws=40,chains=2,seed=12); print(dim(coda_posterior_predict(f,d[1:3,])))
```


### `coda_posterior()`

Summarize Bayesian parameter draws

Summarize Bayesian parameter draws with explicit assumptions and reproducibility metadata.


**Usage**

```text
coda_posterior(object, level = 0.95, keep_draws = FALSE)
```


**Arguments (Rd reference)**

```text
\item{object}{Compatible fitted model or bootstrap result, as described below.}
\item{level}{Marginal confidence or credible level strictly between zero and one.}
\item{keep_draws}{Return raw parameter draws in addition to summaries.}
```


**Value.** List with summary, optional draws, chain and iteration identifiers.

**Details.** Marginal equal-tail credible intervals, chain and iteration IDs. Includes fixed effects and lower triangles of residual and (if present) group covariance. Random intercepts are not retained.


#### Example 1: Summarize direct conjugate draws


```r
print(coda_posterior(coda_bayes(x,draws=40,chains=2,seed=12))$summary)
```


#### Example 2: Keep coefficient draws for further calculations


```r
f<-coda_bayes_regression(x,d,~dose,draws=40,chains=2,seed=12); str(coda_posterior(f,keep_draws=TRUE),max.level=1)
```


#### Example 3: Summarize a hierarchical model at a different credibility level


```r
f<-coda_bayes_mixed(xb,d,"block",~trt,draws=40,chains=2,warmup=50,seed=12); print(coda_posterior(f,level=.9)$summary)
```


### `coda_posterior_predict()`

Joint posterior predictions

Joint posterior predictions with explicit assumptions and reproducibility metadata.


**Usage**

```text
coda_posterior_predict(object, newdata = NULL, type = c("center", "predictive", "ilr_center"),
  new_group = NULL, seed = NULL)
```


**Arguments (Rd reference)**

```text
\item{object}{Compatible fitted model or bootstrap result, as described below.}
\item{newdata}{Prediction metadata; NULL uses training design matrix.}
\item{type}{Population compositional center, predictive composition, or ILR center.}
\item{new_group}{Labels for new groups, required for mixed predictive draws; matching labels share a simulated random intercept.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
```


**Value.** Numeric array with draws on first dimension; predictions share draw order.

**Details.** Returns draw x row x part array (or ILR coordinates for ilr_center). Center sets random intercept and residual to zero. Predictive includes residual noise and, for mixed models, new random intercepts shared by matching new_group labels. Existing group effects are not retained. Paired treatment contrasts should use the same posterior draws.


#### Example 1: Return conditional centers on the simplex


```r
f<-coda_bayes_regression(x,d,~trt,draws=40,chains=2,seed=12); print(dim(coda_posterior_predict(f,d[1:3,],type="center")))
```


#### Example 2: Include future residual variability


```r
f<-coda_bayes(x,draws=40,chains=2,seed=12); print(coda_uncertainty(coda_posterior_predict(f,type="predictive",seed=12)))
```


#### Example 3: Keep ILR centers for a linear contrast


```r
f<-coda_bayes_regression(x,d,~dose,draws=40,chains=2,seed=12); print(dim(coda_posterior_predict(f,data.frame(dose=c(.2,.8)),type="ilr_center")))
```


### `coda_prior_sensitivity()`

Compare Bayesian prior specifications

Compare Bayesian prior specifications with explicit assumptions and reproducibility metadata.


**Usage**

```text
coda_prior_sensitivity(y, data = NULL, rhs = ~1, priors, group = NULL, basis = NULL,
  total = 1, draws = 1000L, chains = 4L, warmup = 1000L,
  seed = NULL, level = 0.95)
```


**Arguments (Rd reference)**

```text
\item{y}{Positive compositional responses aligned with metadata; for relevance, paired draws matched to x.}
\item{data}{Complete aligned metadata data frame, or NULL when not needed.}
\item{rhs}{Explicit one-sided model formula referencing metadata columns.}
\item{priors}{Named list of at least two prior specifications.}
\item{group}{Name of one grouping column, or NULL for independent model.}
\item{basis}{Optional named orthonormal ILR basis.}
\item{total}{Positive closure total for predictions.}
\item{draws}{Retained draws per chain for Bayesian fits; numeric draw matrix/array or supported result for uncertainty summaries.}
\item{chains}{Number of chains or independent direct-draw batches.}
\item{warmup}{Discarded Gibbs iterations per chain.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
\item{level}{Marginal confidence or credible level strictly between zero and one.}
```


**Value.** List containing estimates, draws or scenario results and audit metadata.

**Details.** Fits each named prior, with no automatic selection, averaging or evidence ranking. For hierarchical fits inspect diagnostics for every scenario. Errors stop the comparison.


#### Example 1: Contrast two intercept prior scales


```r
print(coda_prior_sensitivity(x,priors=list(wide=list(),tight=list(V0=matrix(.5,1,1))),draws=40,chains=2,seed=12)$summaries)
```


#### Example 2: Contrast prior scales for a slope model


```r
print(coda_prior_sensitivity(x,d,~dose,priors=list(wide=list(V0=diag(10,2)),tight=list(V0=diag(1,2))),draws=40,chains=2,seed=12)$summaries)
```


#### Example 3: Compare intercept prior scales in hierarchical regression


```r
print(coda_prior_sensitivity(xb,d,~1,group="block",priors=list(wide=list(),tight=list(V0=matrix(.5,1,1))),draws=40,chains=2,warmup=50,seed=12)$summaries)
```


## Module: Bootstrap


### `coda_block_bootstrap()`

Circular moving-block bootstrap

Circular moving-block bootstrap with explicit assumptions and reproducibility metadata.


**Usage**

```text
coda_block_bootstrap(x, block_length, statistic = .unc_default, data = NULL,
  B = 999L, seed = NULL, min_success = 1, keep_indices = FALSE)
```


**Arguments (Rd reference)**

```text
\item{x}{Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling.}
\item{block_length}{Integer block length, less than number of ordered rows.}
\item{statistic}{Function(x, data, index) returning a finite fixed-length named numeric vector for bootstrap; for propagation, function(draw). index contains source row and resampled group IDs.}
\item{data}{Complete aligned metadata data frame, or NULL when not needed.}
\item{B}{Number of bootstrap or Monte Carlo repetitions, at least two.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
\item{min_success}{Minimum successful replicate fraction in (0,1]; default requires all successes.}
\item{keep_indices}{Retain source and resampling group identifiers for each successful replicate.}
```


**Value.** Bootstrap object with observed statistic, replicate matrix, failure status, warnings, seed and optionally indices.

**Details.** For a single stationary ordered series, circular blocks are sampled and concatenated, truncating the last block. Not the same as resampling agricultural experimental blocks. Use whole-cluster bootstrap for independent experimental blocks. No automatic block length selection.


#### Example 1: Resample three successive times


```r
print(coda_block_bootstrap(xt,3,B=30,seed=12)$estimate)
```


#### Example 2: Inspect blocks of length eight


```r
b<-coda_block_bootstrap(xt,8,B=10,seed=12,keep_indices=TRUE); print(b$indices[[1]])
```


#### Example 3: Estimate uncertainty for a specified temporal logratio


```r
s<-function(x,data,index)c(ratio=mean(log(x[,1]/x[,2]))); print(coda_block_bootstrap(xt,4,statistic=s,B=30,seed=12)$draws[1:5,])
```


### `coda_bootstrap()`

Row and stratified compositional bootstrap

Row and stratified compositional bootstrap with explicit assumptions and reproducibility metadata.


**Usage**

```text
coda_bootstrap(x, statistic = .unc_default, data = NULL, B = 999L,
  strata = NULL, seed = NULL, min_success = 1, keep_indices = FALSE)
```


**Arguments (Rd reference)**

```text
\item{x}{Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling.}
\item{statistic}{Function(x, data, index) returning a finite fixed-length named numeric vector for bootstrap; for propagation, function(draw). index contains source row and resampled group IDs.}
\item{data}{Complete aligned metadata data frame, or NULL when not needed.}
\item{B}{Number of bootstrap or Monte Carlo repetitions, at least two.}
\item{strata}{Optional stratum label per original row. Clusters cannot span strata.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
\item{min_success}{Minimum successful replicate fraction in (0,1]; default requires all successes.}
\item{keep_indices}{Retain source and resampling group identifiers for each successful replicate.}
```


**Value.** Bootstrap object with observed statistic, replicate matrix, failure status, warnings, seed and optionally indices.

**Details.** Row resampling is appropriate only for independent units within strata. The default statistic is the mean ILR vector, not the arithmetic mean of parts.


#### Example 1: Resample independent rows for a compositional center


```r
print(coda_bootstrap(x,B=30,seed=12)$estimate)
```


#### Example 2: Preserve treatment strata in an independent-unit example


```r
print(coda_bootstrap(x,B=30,strata=d$trt,seed=12)$estimate)
```


#### Example 3: Estimate uncertainty in a specified logratio


```r
s<-function(x,data,index)c(ratio=mean(log(x[,1]/x[,2]))); print(coda_bootstrap(x,statistic=s,B=30,seed=12)$draws[1:5,])
```


### `coda_bootstrap_ci()`

Pointwise bootstrap confidence intervals

Pointwise bootstrap confidence intervals with explicit assumptions and reproducibility metadata.


**Usage**

```text
coda_bootstrap_ci(object, level = 0.95, method = c("percentile", "basic", "normal"))
```


**Arguments (Rd reference)**

```text
\item{object}{Compatible fitted model or bootstrap result, as described below.}
\item{level}{Marginal confidence or credible level strictly between zero and one.}
\item{method}{Interval method.}
```


**Value.** Data frame with point estimates, bias, standard errors and pointwise interval endpoints.

**Details.** Quantile, basic or bias-corrected normal approximation, based on successful replicates. No BCa, studentized, simultaneous or compositional confidence region. Inverse-transforming marginal bounds does not construct a joint interval.


#### Example 1: Construct percentile intervals for the default statistic


```r
print(coda_bootstrap_ci(coda_bootstrap(x,B=50,seed=12)))
```


#### Example 2: Construct basic intervals for an explicitly selected ratio


```r
s<-function(x,data,index)c(ratio=mean(log(x[,1]/x[,2]))); print(coda_bootstrap_ci(coda_bootstrap(x,s,B=50,seed=12),method="basic"))
```


#### Example 3: Use normal intervals after cluster reallocation


```r
print(coda_bootstrap_ci(coda_clustered_bootstrap(x,d$block,B=50,seed=12),method="normal",level=.9))
```


### `coda_clustered_bootstrap()`

Whole-cluster compositional bootstrap

Whole-cluster compositional bootstrap with explicit assumptions and reproducibility metadata.


**Usage**

```text
coda_clustered_bootstrap(x, cluster, statistic = .unc_default, data = NULL, B = 999L,
  strata = NULL, seed = NULL, min_success = 1, keep_indices = FALSE)
```


**Arguments (Rd reference)**

```text
\item{x}{Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling.}
\item{cluster}{Cluster identifier per row; independent clusters are sampled with replacement.}
\item{statistic}{Function(x, data, index) returning a finite fixed-length named numeric vector for bootstrap; for propagation, function(draw). index contains source row and resampled group IDs.}
\item{data}{Complete aligned metadata data frame, or NULL when not needed.}
\item{B}{Number of bootstrap or Monte Carlo repetitions, at least two.}
\item{strata}{Optional stratum label per original row. Clusters cannot span strata.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
\item{min_success}{Minimum successful replicate fraction in (0,1]; default requires all successes.}
\item{keep_indices}{Retain source and resampling group identifiers for each successful replicate.}
```


**Value.** Bootstrap object with observed statistic, replicate matrix, failure status, warnings, seed and optionally indices.

**Details.** Samples independent clusters within strata, preserving all rows in each sampled cluster. Duplicate copies have distinct index$group IDs. A refit callback must use these IDs rather than merge repeated original cluster labels. Default row-weighted estimand may be inappropriate for informative cluster size.


#### Example 1: Resample complete experimental blocks


```r
print(coda_clustered_bootstrap(x,d$block,B=30,seed=12)$estimate)
```


#### Example 2: Retain copies of sampled cluster IDs


```r
b<-coda_clustered_bootstrap(x,d$block,B=10,seed=12,keep_indices=TRUE); print(b$indices[[1]])
```


#### Example 3: Resample independent clusters within site strata


```r
s<-ifelse(as.integer(d$block)<=10,"north","south"); print(coda_clustered_bootstrap(x,d$block,strata=s,B=30,seed=12)$estimate)
```


### `coda_parametric_bootstrap()`

Parametric compositional bootstrap

Parametric compositional bootstrap with explicit assumptions and reproducibility metadata.


**Usage**

```text
coda_parametric_bootstrap(object, x = NULL, statistic = .unc_default, B = 999L,
  seed = NULL, min_success = 1)
```


**Arguments (Rd reference)**

```text
\item{object}{Compatible fitted model or bootstrap result, as described below.}
\item{x}{Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling.}
\item{statistic}{Function(x, data, index) returning a finite fixed-length named numeric vector for bootstrap; for propagation, function(draw). index contains source row and resampled group IDs.}
\item{B}{Number of bootstrap or Monte Carlo repetitions, at least two.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
\item{min_success}{Minimum successful replicate fraction in (0,1]; default requires all successes.}
```


**Value.** Bootstrap object with observed statistic, replicate matrix, failure status, warnings, seed and optionally indices.

**Details.** Supports fitted compositional distributions or independent Gaussian ILR regression. For distributions, supply original fitting rows, which cannot be independently verified from the fit; closure is to one. Regression preserves fixed covariates and the model total. Refitting within callback is required for estimator uncertainty.


#### Example 1: Resample a fitted logistic-normal distribution


```r
print(coda_parametric_bootstrap(coda_logistic_normal(x),x,B=30,seed=12)$estimate)
```


#### Example 2: Resample a fitted Dirichlet distribution


```r
print(coda_parametric_bootstrap(coda_dirichlet(gamma_x),gamma_x,B=30,seed=12)$estimate)
```


#### Example 3: Simulate joint responses conditional on fixed covariates


```r
print(coda_parametric_bootstrap(coda_logistic_regression(x,d,~trt),B=30,seed=12)$estimate)
```


## Module: Clustering


### `coda_cluster()`

Clustering in Aitchison geometry

Clustering in Aitchison geometry.


**Usage**

```text
coda_cluster(x, k = 2L, method = c("ward", "kmeans", "pam",
  "complete", "average"), basis = NULL, nstart = 25L,
  seed = NULL, silhouette = TRUE)
\method{plot}{agri_coda_cluster}(x, ...)
```


**Arguments (Rd reference)**

```text
\item{...}{Additional arguments for dendrogram plot.}
  \item{x}{Positive numeric matrix, data frame or compositional object; for plot, a fitted cluster object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{k}{Number of clusters, at least two and less than the sample size.}
  \item{method}{Ward.D2, k-means, PAM, complete or average linkage. PAM requires cluster.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
  \item{nstart}{Number of random k-means starts.}
  \item{seed}{Optional integer seed; a supplied seed preserves the caller RNG state.}
  \item{silhouette}{Logical; compute individual silhouette widths (quadratic memory).}
```


**Value.** An agri_coda_cluster object with labels, Aitchison centers, optional silhouette, transform and backend.

**Details.** All distances are Euclidean on unscaled ILR. Reported centers are Aitchison means even for PAM; medoids remain in the backend. plot(object) draws a dendrogram for hierarchical fits.


#### Example 1: Group by Ward minimum variance


```r
print(coda_cluster(x,k=3,method="ward")$cluster)
```


#### Example 2: Use K-means with reproducible starts


```r
print(coda_cluster(x,k=3,method="kmeans",seed=12)$centers)
```


#### Example 3: Use complete linkage for four-part profiles


```r
print(coda_cluster(x4,k=2,method="complete")$silhouette)
```


### `coda_cluster_bootstrap()`

Bootstrap stability of clusters

Bootstrap stability of clusters.


**Usage**

```text
coda_cluster_bootstrap(object, B = 100L, seed = NULL)
```


**Arguments (Rd reference)**

```text
\item{object}{Fitted object returned by the indicated fitting function.}
  \item{B}{Number of independent resampling replicates.}
  \item{seed}{Optional integer seed; a supplied seed preserves the caller RNG state.}
```


**Value.** Clusterwise Jaccard summaries and individual replicate status.

**Details.** IID in-bag row bootstrap, duplicates contribute to refitting but overlap uses unique sampled rows. Ambiguous duplicate assignment is a failed replicate. Not out-of-bag prediction or confidence intervals.


#### Example 1: Assess Ward clusters using in-bag bootstrap


```r
print(coda_cluster_bootstrap(coda_cluster(x,k=3),B=20,seed=12))
```


#### Example 2: Assess average-linkage clusters


```r
print(coda_cluster_bootstrap(coda_cluster(x,method="average"),B=20,seed=12))
```


#### Example 3: Assess a two-cluster K-means solution


```r
print(coda_cluster_bootstrap(coda_cluster(x4,method="kmeans",seed=12),B=20,seed=12))
```


### `coda_cluster_stability()`

Subsampling stability of clusters

Subsampling stability of clusters.


**Usage**

```text
coda_cluster_stability(object, B = 100L, fraction = 0.8, seed = NULL)
```


**Arguments (Rd reference)**

```text
\item{object}{Fitted object returned by the indicated fitting function.}
  \item{B}{Number of independent resampling replicates.}
  \item{fraction}{Fraction of rows sampled without replacement.}
  \item{seed}{Optional integer seed; a supplied seed preserves the caller RNG state.}
```


**Value.** Clusterwise mean Jaccard overlap, empirical quantiles, valid counts, replicate matrix and failure reasons.

**Details.** IID subsampling of rows, matching each original cluster to its best resampled cluster on common observations. Matching is not one-to-one. Quantiles are descriptive, not confidence intervals. Not appropriate for dependent units without redesigned sampling.


#### Example 1: Assess Ward labels under subsampling


```r
print(coda_cluster_stability(coda_cluster(x,k=3),B=20,seed=12))
```


#### Example 2: Assess stability of K-means assignments


```r
print(coda_cluster_stability(coda_cluster(x,method="kmeans",seed=12),B=20,seed=12))
```


#### Example 3: Use a smaller sampling fraction to probe sensitivity


```r
print(coda_cluster_stability(coda_cluster(x4,k=3),B=20,fraction=.6,seed=12))
```


### `coda_mixture()`

Logistic-normal mixture clustering

Logistic-normal mixture clustering.


**Usage**

```text
coda_mixture(x, G = 1:3, basis = NULL,
  modelNames = c("EII", "VII"), seed = NULL)
\method{predict}{agri_coda_mixture}(object, newdata, ...)
```


**Arguments (Rd reference)**

```text
\item{newdata}{New positive compositions with matching part names and order.}
  \item{...}{Additional backend arguments, where supported.}
  \item{object}{Fitted object.}
  \item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{G}{Candidate numbers of mixture components.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
  \item{modelNames}{Covariance models supported by mclust; default spherical models, or E and V for one ILR dimension.}
  \item{seed}{Optional integer seed; a supplied seed preserves the caller RNG state.}
```


**Value.** An agri_coda_mixture object with labels, posterior membership, uncertainty, BIC, transform and backend.

**Details.** Requires mclust. Gaussian mixtures in ILR imply logistic-normal mixtures on the simplex. BIC compares candidate models on the same coordinate data. Mixtures are not evidence of distinct biological populations. Singular fits may fail. Predict on new positive compositions using predict.


#### Example 1: Compare one to three spherical Gaussian components in ILR


Requires optional R package `mclust`; the guard reports its absence.


```r
if(requireNamespace("mclust",quietly=TRUE)) print(coda_mixture(x,G=1:3,seed=12)) else message("Optional dependency unavailable: mclust")
```


#### Example 2: Fit a fixed two-component mixture


Requires optional R package `mclust`; the guard reports its absence.


```r
if(requireNamespace("mclust",quietly=TRUE)) print(coda_mixture(x,G=2,modelNames="EII",seed=12)) else message("Optional dependency unavailable: mclust")
```


#### Example 3: Predict memberships for held-out profiles


Requires optional R package `mclust`; the guard reports its absence.


```r
if(requireNamespace("mclust",quietly=TRUE)) {f<-coda_mixture(x4[1:40,],G=2,seed=12); print(predict(f,x4[41:60,]))} else message("Optional dependency unavailable: mclust")
```


## Module: Comparison


### `coda_isometry()`

Compare coordinate distance geometry

Compare coordinate distance geometry.


**Usage**

```text
coda_isometry(reference, candidate)
```


**Arguments (Rd reference)**

```text
\item{reference}{Finite reference coordinates with at least three rows.}
  \item{candidate}{Matched candidate coordinates.}
```


**Value.** Scale, rescaled stress, unscaled error, maximum absolute error, Pearson distance correlation and Procrustes correlation.

**Details.** Zero rescaled stress only indicates equality up to scale. Unscaled error is needed to assess exact isometry.


#### Example 1: Check CLR and ILR distance agreement


```r
print(coda_isometry(coda_ilr(x),coda_clr(x)))
```


#### Example 2: Distinguish scale-adjusted stress from unscaled error


```r
print(coda_isometry(coda_ilr(x),2*coda_ilr(x)))
```


#### Example 3: Assess alternative ALR distortion


```r
print(coda_isometry(coda_ilr(x),coda_alr(x,"B")))
```


### `coda_procrustes()`

Symmetric Procrustes geometry comparison

Symmetric Procrustes geometry comparison.


**Usage**

```text
coda_procrustes(reference, candidate)
```


**Arguments (Rd reference)**

```text
\item{reference}{Finite coordinate matrix with at least three rows.}
  \item{candidate}{Matched coordinate matrix with identical row order and names.}
```


**Value.** List with Procrustes correlation, squared residual, rotation and normalized fitted configurations.

**Details.** Centers configurations, normalizes Frobenius norms, zero-pads unequal dimensions and uses SVD. Descriptive; no permutation inference.


#### Example 1: Compare equivalent CLR and ILR configurations


```r
print(coda_procrustes(coda_clr(x),coda_ilr(x)))
```


#### Example 2: Assess uniform scale change


```r
print(coda_procrustes(coda_ilr(x),2*coda_ilr(x)))
```


#### Example 3: Compare ALR geometry with ILR


```r
print(coda_procrustes(coda_ilr(x),coda_alr(x,"C")))
```


### `coda_select_alr()`

Rank candidate ALR denominators

Rank candidate ALR denominators.


**Usage**

```text
coda_select_alr(x)
```


**Arguments (Rd reference)**

```text
\item{x}{Strictly positive compositions with at least three rows and nonconstant geometry.}
```


**Value.** Best denominator and ranking.

**Details.** Minimizes rescaled distance stress against ordinary Aitchison geometry; ties use Procrustes and denominator log variance. In-sample descriptive selection only.


#### Example 1: Rank references for soil profiles


```r
print(coda_select_alr(x)$ranking)
```


#### Example 2: Rank references for four-component profiles


```r
print(coda_select_alr(x4)$ranking)
```


#### Example 3: Assess stability under row rescaling


```r
print(coda_select_alr(x*seq_len(nrow(x)))$ranking)
```


### `coda_transform_benchmark()`

Compare candidate compositional transformations

Compare candidate compositional transformations.


**Usage**

```text
coda_transform_benchmark(x, methods = c("ilr","clr","alr","alpha","chipower"),
  powers = c(0.25,0.5,1), weights = NULL, reference = NULL, denominator = NULL)
```


**Arguments (Rd reference)**

```text
\item{x}{Compositions, possibly containing zeros.}
  \item{methods}{Unique supported method names.}
  \item{powers}{Distinct candidate powers for alpha and ChiPower.}
  \item{weights}{Named positive part weights for weighted methods.}
  \item{reference}{Matched positive reference; mandatory if x contains zeros.}
  \item{denominator}{ALR reference name; selected on positive inputs if NULL.}
```


**Value.** Ranking with per-candidate status, fitted transforms, and reference description.

**Details.** In-sample descriptive comparison. Errors are retained; no silent imputation or predictive selection. Weighted CLR uses the weighted metric.


#### Example 1: Compare positive logratio and power geometries


```r
print(coda_transform_benchmark(x)$ranking)
```


#### Example 2: Compare alpha powers under a frozen reference


```r
print(coda_transform_benchmark(x,methods=c("alpha","ilr"),powers=c(.1,.5,1))$ranking)
```


#### Example 3: Use a declared replacement reference for boundary input


```r
p<-coda_zero_replace(xz,.005,"rounded"); print(coda_transform_benchmark(xz,methods=c("alpha","chipower","ilr"),reference=p)$ranking)
```


## Module: Complete Mixtures


### `coda_allometry()`

Descriptive loglinear size-shape allometry

Descriptive loglinear size-shape allometry.


**Usage**

```text
coda_allometry(x, basis = NULL, total = 1)
\method{predict}{agri_coda_allometry}(object, newdata, ...)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{basis}{Named orthonormal ILR basis or NULL for default Helmert.}
  \item{total}{Positive closure total.}
  \item{object}{Fitted object of the corresponding class.}
  \item{newdata}{New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate.}
  \item{...}{Additional graphics or prediction arguments.}
```


**Value.** Coefficients, residuals and shape slopes; predict returns relative shape.

**Details.** Regresses ILR shape on log geometric mean size; log measurement slopes sum to D. No causal or errors-in-variables interpretation.


#### Example 1: Model relative shape against geometric size


```r
f<-coda_allometry(x); print(f$shape_slopes)
```


#### Example 2: Analyze Iris morphology descriptively


```r
f<-coda_allometry(as.matrix(datasets::iris[,1:4])); print(f$shape_slopes)
```


#### Example 3: Predict shape at two hypothetical positive sizes


```r
f<-coda_allometry(x4); print(predict(f,c(1,2)))
```


### `coda_complete_analysis()`

Hellinger analysis of complete compositions

Hellinger analysis of complete compositions.


**Usage**

```text
coda_complete_analysis(x, complete = FALSE)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{complete}{TRUE explicitly declares exhaustive mutually exclusive parts.}
```


**Value.** Arithmetic mean, Hellinger distance and PCA of square-root proportions.

**Details.** Requires explicit declaration of mutually exclusive exhaustive parts. Square-root proportions permit zeros; Hellinger distance is Euclidean distance between square roots divided by sqrt(2). Not subcomposition-invariant.


#### Example 1: Analyze exhaustive positive soil fractions in Hellinger geometry


```r
print(coda_complete_analysis(x,complete=TRUE)$arithmetic_center)
```


#### Example 2: Allow boundary fractions in a declared complete whole


```r
print(coda_complete_analysis(xz,complete=TRUE)$hellinger_dist)
```


#### Example 3: Examine two mutually exclusive allocation classes


```r
print(coda_complete_analysis(two,complete=TRUE)$variance_fraction)
```


### `coda_mixture_design()`

Simplex-lattice mixture candidate design

Simplex-lattice mixture candidate design.


**Usage**

```text
coda_mixture_design(parts, degree = 2, lower = NULL, upper = NULL, max_points = 100000)
```


**Arguments (Rd reference)**

```text
\item{parts}{Unique names for 2 to 50 mixture components.}
  \item{degree}{Positive lattice degree; regression supports degree one or two.}
  \item{lower}{Optional lower proportion bounds, in part order.}
  \item{upper}{Optional upper proportion bounds, in part order.}
  \item{max_points}{Maximum number of unfiltered lattice points (at most one million).}
```


**Value.** Matrix of feasible candidate proportions.

**Details.** Enumerates integer compositions of degree divided by degree and applies component bounds. Boundary zeros are allowed. Grid is not a randomized design or optimal design.


#### Example 1: Construct a three-part quadratic lattice


```r
print(coda_mixture_design(c("A","B","C"),degree=2))
```


#### Example 2: Construct a finer two-part gradient


```r
print(coda_mixture_design(c("A","B"),degree=5))
```


#### Example 3: Apply a maximum proportion constraint


```r
print(coda_mixture_design(c("A","B","C"),degree=4,upper=c(.75,1,1)))
```


### `coda_mixture_regression()`

Scheffe linear and quadratic mixture regression

Scheffe linear and quadratic mixture regression.


**Usage**

```text
coda_mixture_regression(x, y, degree = 2)
\method{predict}{agri_coda_mixture_reg}(object, newdata, ...)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{y}{Finite continuous response vector aligned to the rows.}
  \item{degree}{Positive lattice degree; regression supports degree one or two.}
  \item{object}{Fitted object of the corresponding class.}
  \item{newdata}{New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate.}
  \item{...}{Additional graphics or prediction arguments.}
```


**Value.** Fitted regression with coefficients, residuals and predict method.

**Details.** No intercept; linear parts and optional pairwise products. Requires proportions summing to one and full rank. Saturated designs have no residual variance estimate.


#### Example 1: Fit a linear Scheffe response


```r
print(coda_mixture_regression(mix,drop(mix%*%c(2,3,4)),degree=1)$coefficients)
```


#### Example 2: Estimate pairwise mixing interaction


```r
print(coda_mixture_regression(mix,mix_y,degree=2)$coefficients)
```


#### Example 3: Predict candidate formulations on a finer lattice


```r
f<-coda_mixture_regression(mix,mix_y,degree=2); print(head(predict(f,coda_mixture_design(colnames(mix),degree=10))))
```


### `coda_optimize()`

Optimize a mixture over a finite candidate set

Optimize a mixture over a finite candidate set.


**Usage**

```text
coda_optimize(object, candidates, direction = c("max", "min"))
```


**Arguments (Rd reference)**

```text
\item{object}{Fitted object of the corresponding class.}
  \item{candidates}{Matrix of feasible mixture proportions to evaluate.}
  \item{direction}{Maximize or minimize fitted response.}
```


**Value.** Selected composition, value, ties and all candidate values.

**Details.** Evaluates fitted response on supplied feasible candidates. No continuous global optimality guarantee or uncertainty adjustment.


#### Example 1: Maximize predicted response on a finite lattice


```r
f<-coda_mixture_regression(mix,mix_y); print(coda_optimize(f,mix,"max"))
```


#### Example 2: Minimize predicted response


```r
f<-coda_mixture_regression(mix,mix_y); print(coda_optimize(f,mix,"min"))
```


#### Example 3: Maximize under a compositional bound


```r
f<-coda_mixture_regression(mix,mix_y); a<-coda_mixture_design(colnames(mix),degree=10,upper=c(.5,1,1)); print(coda_optimize(f,a,"max"))
```


### `coda_pareto()`

Finite-candidate Pareto nondominance

Finite-candidate Pareto nondominance.


**Usage**

```text
coda_pareto(objectives, directions)
```


**Arguments (Rd reference)**

```text
\item{objectives}{Finite numeric matrix of objective values; rows are candidates.}
  \item{directions}{Character vector of max/min directions, one per objective.}
```


**Value.** Indices, logical flags and nondominated objective matrix.

**Details.** Retains candidates not weakly dominated with at least one strict improvement; ties retained. Quadratic search, maximum 10000 candidates.


#### Example 1: Maximize yield while minimizing cost


```r
print(coda_pareto(cbind(yield=mix_y,cost=drop(mix%*%c(6,3,1))),c("max","min")))
```


#### Example 2: Maximize two competing synthetic goals


```r
print(coda_pareto(cbind(mix[,1],mix[,2]),c("max","max")))
```


#### Example 3: Retain ties when minimizing two objectives


```r
print(coda_pareto(rbind(c(1,2),c(1,2),c(2,3),c(2,1)),c("min","min")))
```


### `coda_size_shape()`

Geometric mean size and logratio shape

Geometric mean size and logratio shape.


**Usage**

```text
coda_size_shape(x, basis = NULL, total = 1)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{basis}{Named orthonormal ILR basis or NULL for default Helmert.}
  \item{total}{Positive closure total.}
```


**Value.** Size, log size, shape, ILR and basis.

**Details.** Positive commensurable linear measurements. Geometric mean size and relative shape separated; not landmark-based shape analysis.


#### Example 1: Separate geometric size from relative morphology


```r
print(head(coda_size_shape(x)$size))
```


#### Example 2: Analyze real Iris linear measurements


```r
a<-as.matrix(datasets::iris[,1:4]); print(head(coda_size_shape(a)$size))
```


#### Example 3: Check size changes while shape remains invariant


```r
a<-coda_size_shape(x); b<-coda_size_shape(2*x); print(b$size/a$size)
```


### `coda_total_relative()`

Separate total magnitude from relative composition

Separate total magnitude from relative composition.


**Usage**

```text
coda_total_relative(x, measured_total = NULL, total = 1)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{measured_total}{Optional positive measured total for each observation.}
  \item{total}{Positive closure total.}
```


**Value.** Composition, observed sum, total, log total, reconstructed amounts and provenance.

**Details.** Measured total is optional. Sum of supplied parts is not automatically a physical absolute total. Absolute reconstructed quantities require a total corresponding to the same measured whole.


#### Example 1: Retain observed row totals and relative shares


```r
print(head(coda_total_relative(x)$absolute))
```


#### Example 2: Use an independently measured physical total


```r
print(head(coda_total_relative(x,measured_total=rep(100,nrow(x)))$absolute))
```


#### Example 3: Contrast equal shares at different absolute mass


```r
print(coda_total_relative(rbind(c(A=2,B=3,C=5),c(A=4,B=6,C=10))))
```


## Module: Data


### `coda_audit()`

Audit compositional input

Audit compositional input.


**Usage**

```text
coda_audit(x)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix, vector, numeric data frame or compositional object.}
```


**Value.** A list with counts of missing, infinite, negative and zero values, original totals and logratio readiness.

**Details.** Inspects observed data, not closed values, for a compositional object. Does not infer the mechanism of zeros or verify scientific suitability.


#### Example 1: Audit positive input before logratios


```r
print(coda_audit(x))
```


#### Example 2: Detect missing measurements


```r
print(coda_audit(xm))
```


#### Example 3: Compare original and current readiness after explicit replacement


```r
print(coda_audit(coda_zero_replace(xz, .005, "rounded")))
```


### `coda_close()`

Close a composition

Close a composition.


**Usage**

```text
coda_close(x, total = 1)
```


**Arguments (Rd reference)**

```text
\item{x}{Nonnegative finite numeric input or compositional object.}
  \item{total}{Positive closure constant.}
```


**Value.** Matrix with rows summing to total, up to floating point rounding.

**Details.** Rows are scaled by their maxima before normalization. All-zero rows and unrepresentable underflow are rejected.


#### Example 1: Close raw masses to percentages


```r
print(head(coda_close(x, 100)))
```


#### Example 2: Convert two-part amounts to fractions


```r
print(coda_close(two))
```


#### Example 3: Check scale invariance of closure


```r
stopifnot(isTRUE(all.equal(coda_close(x), coda_close(x * seq_len(nrow(x))))))
```


### `coda_data()`

Construct a compositional data object

Construct a compositional data object.


**Usage**

```text
coda_data(data, parts = NULL, units = NULL, total = 1)
```


**Arguments (Rd reference)**

```text
\item{data}{Numeric matrix, named numeric vector or data frame.}
  \item{parts}{Character vector of selected part columns; other columns are retained as metadata.}
  \item{units}{Optional common physical unit; no conversion is performed.}
  \item{total}{Positive closure constant.}
```


**Value.** An S3 agri_coda_data list containing original measurements, original totals, closed composition, part names, metadata and audit information.

**Details.** Preserves the measured scale before closure. Nonnegative finite values and at least two parts are required. Missing values and all-zero rows are rejected. Zeros are retained, not imputed. Units and scientific relevance of ratios must be established by the user.


#### Example 1: Preserve soil sample identifiers and original masses


```r
print(coda_data(data.frame(id=1:nrow(x), x), colnames(x), units="g", total=100))
```


#### Example 2: Represent a two-part allocation


```r
print(coda_data(two, units="g"))
```


#### Example 3: Retain observed rounded zeros without replacing them


```r
print(coda_data(xz)$raw[1:3, ])
```


### `coda_zero_audit()`

Locate zeros without replacement

Locate zeros without replacement.


**Usage**

```text
coda_zero_audit(x)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric input or compositional object.}
```


**Value.** A list with counts by part and row, positions and explicit unknown mechanism.

**Details.** Zeros are not replaced. Distinguishing structural absence, sampling and censoring requires scientific metadata.


#### Example 1: Confirm the absence of zeros


```r
print(coda_zero_audit(x)$by_part)
```


#### Example 2: Locate individual nondetects


```r
print(coda_zero_audit(xz)$positions)
```


#### Example 3: Retain evidence of replacement


```r
print(coda_zero_audit(coda_zero_replace(xz, .005, "rounded")))
```


## Module: Distributions


### `coda_density()`

Evaluate fitted compositional density

Evaluate fitted compositional density.


**Usage**

```text
coda_density(object, x, log = FALSE)
```


**Arguments (Rd reference)**

```text
\item{object}{Fitted logistic-normal or Dirichlet distribution.}
  \item{x}{Positive compositions in fitted part order.}
  \item{log}{Logical; return log density when TRUE.}
```


**Value.** Numeric vector of densities or log densities.

**Details.** Input is closed to one. Density is with respect to Lebesgue measure in first D-1 proportions; logistic-normal includes Jacobian 1/(sqrt(D) times product of proportions).


#### Example 1: Evaluate logistic-normal log density


```r
print(head(coda_density(coda_logistic_normal(x),x,log=TRUE)))
```


#### Example 2: Evaluate Dirichlet density


```r
print(head(coda_density(coda_dirichlet(gamma_x),gamma_x)))
```


#### Example 3: Compare density at two candidate profiles


```r
f<-coda_logistic_normal(x); print(coda_density(f,rbind(c(A=1,B=1,C=1),c(A=8,B=1,C=1)),log=TRUE))
```


### `coda_dirichlet()`

Fit a Dirichlet distribution by maximum likelihood

Fit a Dirichlet distribution by maximum likelihood.


**Usage**

```text
coda_dirichlet(x, maxit = 1000L)
```


**Arguments (Rd reference)**

```text
\item{x}{Strictly positive nonconstant compositions.}
  \item{maxit}{Positive integer maximum optimizer iterations.}
```


**Value.** agri_coda_distribution object with concentration parameters, mean and log likelihood.

**Details.** Optimizes log concentrations with numerical bounds and verifies convergence and score. No zeros or covariates; no confidence intervals in this release.


#### Example 1: Estimate concentrations on simulated gamma-normalized input


```r
print(coda_dirichlet(gamma_x)$alpha)
```


#### Example 2: Fit two-part beta-equivalent concentrations


```r
print(coda_dirichlet(gamma_x[,1:2])$alpha)
```


#### Example 3: Compare a more concentrated synthetic sample


```r
print(coda_dirichlet(gamma_tight)$alpha)
```


### `coda_logistic_normal()`

Fit a logistic-normal composition distribution

Fit a logistic-normal composition distribution.


**Usage**

```text
coda_logistic_normal(x, shrinkage = 0)
```


**Arguments (Rd reference)**

```text
\item{x}{Strictly positive compositions.}
  \item{shrinkage}{Fixed covariance shrinkage toward scalar identity in [0,1].}
```


**Value.** agri_coda_distribution object with fitted ILR mean and covariance.

**Details.** Uses maximum-likelihood covariance divided by n, then optional shrinkage. Singular fits fail unless regularization makes the covariance positive definite.


#### Example 1: Fit positive soil composition distribution


```r
print(coda_logistic_normal(x))
```


#### Example 2: Fit a two-part distribution


```r
print(coda_logistic_normal(two))
```


#### Example 3: Use covariance shrinkage in four parts


```r
print(coda_logistic_normal(x4,shrinkage=.2))
```


### `coda_outliers()`

Exploratory compositional outlier flags

Exploratory compositional outlier flags.


**Usage**

```text
coda_outliers(x, probability = 0.975, shrinkage = 0,
  method = c("classical","mcd"))
```


**Arguments (Rd reference)**

```text
\item{x}{Positive compositions.}
  \item{probability}{Chi-square reference probability strictly between zero and one.}
  \item{shrinkage}{Fixed covariance shrinkage for classical method only.}
  \item{method}{Classical or optional MASS MCD.}
```


**Value.** Squared distances, flags, cutoff, degrees of freedom and interpretation.

**Details.** Exploratory in-sample flags, not calibrated hypothesis tests. MCD requires optional MASS. No observations removed.


#### Example 1: Flag unusual relative profiles without deleting them


```r
print(which(coda_outliers(x)$flag))
```


#### Example 2: Evaluate a deliberately unusual synthetic profile


```r
a<-rbind(x,c(A=1000,B=1,C=1)); print(which(coda_outliers(a,probability=.99)$flag))
```


#### Example 3: Use optional MCD location and scatter


Requires optional R package `MASS`; the guard reports its absence.


```r
if(requireNamespace("MASS",quietly=TRUE)) print(which(coda_outliers(x,method="mcd")$flag)) else message("Optional dependency unavailable: MASS")
```


### `coda_simulate()`

Generate compositions from a fitted distribution

Generate compositions from a fitted distribution.


**Usage**

```text
coda_simulate(object, n = 100L, total = 1)
```


**Arguments (Rd reference)**

```text
\item{object}{Fitted distribution.}
  \item{n}{Positive integer number of samples.}
  \item{total}{Closure constant.}
```


**Value.** Simulated composition matrix.

**Details.** Uses current R RNG state; set.seed explicitly for reproducibility. Fails on unrepresentable values rather than adding pseudocounts.


#### Example 1: Generate new logistic-normal soil profiles


```r
print(coda_simulate(coda_logistic_normal(x),5))
```


#### Example 2: Generate Dirichlet percentages


```r
print(coda_simulate(coda_dirichlet(gamma_x),5,total=100))
```


#### Example 3: Check closure of simulated two-part profiles


```r
print(rowSums(coda_simulate(coda_logistic_normal(two),10)))
```


## Module: Experiment


### `coda_anova()`

Analysis of variance or deviance for compositional models

Analysis of variance or deviance for compositional models.


**Usage**

```text
coda_anova(object, test = c("Pillai", "Wilks", "Hotelling-Lawley", "Roy"))
```


**Arguments (Rd reference)**

```text
\item{object}{Fitted object of the class required by this function.}
  \item{test}{Multivariate test statistic; Pillai by default.}
```


**Value.** List with test table or coordinate-specific tables.

**Details.** Fixed independent models use sequential tests; coordinate-wise mixed models use approximate marginal F with Holm adjustment across non-intercept terms and coordinates. No joint mixed inference.


#### Example 1: Analyze continuous yield


```r
print(coda_anova(coda_lm(x,y))$table)
```


#### Example 2: Analyze binary response deviance


```r
print(coda_anova(coda_glm(x,binary))$table)
```


#### Example 3: Analyze joint compositional response


```r
print(coda_anova(coda_logistic_regression(x,d,~trt))$table)
```


### `coda_design()`

Specify and validate an agricultural experimental design

Specify and validate an agricultural experimental design.


**Usage**

```text
coda_design(data, type = c("DIC", "DBC", "DQL", "factorial", "splitplot", "repeated"), treatment, unit, block = NULL, row = NULL, column = NULL, wholeplot = NULL, time = NULL)
```


**Arguments (Rd reference)**

```text
\item{data}{Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion.}
  \item{type}{Design type or prediction scale, depending on method.}
  \item{treatment}{Treatment column name(s) in scientific main/sub order where applicable.}
  \item{unit}{Column identifying experimental units; unique except for repeated observations.}
  \item{block}{Block column, where required or supported.}
  \item{row}{Latin-square row column.}
  \item{column}{Latin-square column column.}
  \item{wholeplot}{Globally unique wholeplot identifier column.}
  \item{time}{Integer time-index column.}
```


**Value.** agri_coda_design containing metadata, validated factors and explicit formulas.

**Details.** DIC requires replication; DBC and DQL require complete layouts; blocked factorial requires complete cells once per block. Splitplot requires globally unique wholeplot identifiers with a complete subplot factorial. Repeated design requires integer time indices, constant treatment within unit and replicated units per treatment. Layout checks do not prove randomization.


#### Example 1: Declare independent experimental units


```r
print(coda_design(d,"DIC","trt","id")$rhs)
```


#### Example 2: Declare a randomized complete block design


```r
print(coda_design(d,"DBC","trt","id",block="block")$rhs)
```


#### Example 3: Declare a complete factorial design


```r
print(coda_design(dfact,"factorial",c("a","b"),"id",block="block")$rhs)
```


### `coda_experiment()`

Fit a model respecting the specified experimental design

Fit a model respecting the specified experimental design.


**Usage**

```text
coda_experiment(y, design, basis = NULL, total = 1)
```


**Arguments (Rd reference)**

```text
\item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{design}{Validated agri_coda_design object.}
  \item{basis}{Named orthonormal ILR basis, or NULL for default Helmert basis.}
  \item{total}{Positive closure total for returned compositions.}
```


**Value.** Joint agri_coda_response for fixed designs or agri_coda_mixed for splitplot and repeated.

**Details.** Fixed-effects designs fit Gaussian ILR errors jointly; mixed designs fit coordinate-wise. No silent simplification of strata.


#### Example 1: Fit a completely randomized experiment


```r
print(coda_experiment(x,coda_design(d,"DIC","trt","id")))
```


#### Example 2: Adjust treatment for complete blocks


```r
print(coda_experiment(x,coda_design(d,"DBC","trt","id",block="block")))
```


#### Example 3: Estimate factorial main effects and interaction


```r
print(coda_experiment(x,coda_design(dfact,"factorial",c("a","b"),"id",block="block")))
```


### `coda_manova()`

Joint tests for multivariate linear models

Joint tests for multivariate linear models.


**Usage**

```text
coda_manova(object, test = c("Pillai", "Wilks", "Hotelling-Lawley", "Roy"))
```


**Arguments (Rd reference)**

```text
\item{object}{Fitted object of the class required by this function.}
  \item{test}{Multivariate test statistic; Pillai by default.}
```


**Value.** List with sequential test table and test description.

**Details.** Joint independent Gaussian ILR model only. Type I tests are order dependent in nonorthogonal designs. Two-part responses use ordinary F. Coordinate-wise mixed models are refused.


#### Example 1: Use Pillai for a treatment model


```r
print(coda_manova(coda_logistic_regression(x,d,~trt),"Pillai")$table)
```


#### Example 2: Use Wilks for a blocked treatment model


```r
print(coda_manova(coda_logistic_regression(x,d,~block+trt),"Wilks")$table)
```


#### Example 3: Handle a two-part response as univariate F


```r
print(coda_manova(coda_logistic_regression(x[,1:2],d,~trt))$table)
```


### `coda_mixed()`

Coordinate-wise Gaussian mixed models

Coordinate-wise Gaussian mixed models.


**Usage**

```text
coda_mixed(y, data, rhs, random, correlation = NULL, basis = NULL, total = 1, method = c("REML", "ML"))
\method{predict}{agri_coda_mixed}(object, newdata, type = c("center", "ilr"), ...)
```


**Arguments (Rd reference)**

```text
\item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{data}{Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion.}
  \item{rhs}{Explicit one-sided formula using columns of data; no dot or offsets.}
  \item{random}{One-sided nlme random-effects formula with grouping.}
  \item{correlation}{Optional AR1 formula using time and grouping columns.}
  \item{basis}{Named orthonormal ILR basis, or NULL for default Helmert basis.}
  \item{total}{Positive closure total for returned compositions.}
  \item{method}{ML or REML for mixed models.}
  \item{object}{Fitted object of the class required by this function.}
  \item{newdata}{New positive compositions or metadata, depending on fitted class.}
  \item{type}{Design type or prediction scale, depending on method.}
  \item{...}{Arguments for the fitted predict method.}
```


**Value.** agri_coda_mixed with one nlme lme backend per ILR coordinate.

**Details.** Separate fits do not model cross-coordinate residual or random-effect covariance. Estimates and tests may depend on basis. No joint MANOVA or global contrasts. Correlation is an optional AR1 formula; prediction uses fixed effects only. Inspect convergence and grouping.


#### Example 1: Fit block random intercepts by ILR coordinate


Requires optional R package `nlme`; the guard reports its absence.


```r
if(requireNamespace("nlme",quietly=TRUE)) print(coda_mixed(xb,d,~trt,~1|block)) else message("Optional dependency unavailable: nlme")
```


#### Example 2: Fit a dose response with random blocks using ML


Requires optional R package `nlme`; the guard reports its absence.


```r
if(requireNamespace("nlme",quietly=TRUE)) print(coda_mixed(xb,d,~dose,~1|block,method="ML")) else message("Optional dependency unavailable: nlme")
```


#### Example 3: Fit repeated observations with AR1 errors


Requires optional R package `nlme`; the guard reports its absence.


```r
if(requireNamespace("nlme",quietly=TRUE)) print(coda_mixed(xr,dr,~trt*time,~1|unit,correlation=~time|unit)) else message("Optional dependency unavailable: nlme")
```


## Module: Geometry


### `coda_center()`

Aitchison center

Aitchison center.


**Usage**

```text
coda_center(x, total = 1)
```


**Arguments (Rd reference)**

```text
\item{x}{Strictly positive numeric input or compositional object.}
  \item{total}{Positive closure constant.}
```


**Value.** Named numeric vector.

**Details.** Closed componentwise geometric means, not arithmetic mean proportions.


#### Example 1: Summarize a set of soil profiles


```r
print(coda_center(x, total=100))
```


#### Example 2: Compare treatment-specific relative centers


```r
print(lapply(split(seq_len(nrow(x)), d$trt), function(i) coda_center(x[i, ])))
```


#### Example 3: Contrast center with arithmetic proportions


```r
print(rbind(geometric=coda_center(x4), arithmetic=colMeans(coda_close(x4))))
```


### `coda_clr()`

Centered logratio coordinates

Centered logratio coordinates.


**Usage**

```text
coda_clr(x)
```


**Arguments (Rd reference)**

```text
\item{x}{Strictly positive finite numeric input or compositional object.}
```


**Value.** Matrix of CLR coordinates.

**Details.** Subtracts each row mean of log parts. The coordinate sum is zero; the covariance is singular.


#### Example 1: Interpret relative deviations from a geometric mean


```r
print(coda_clr(c(A=50,B=30,C=20)))
```


#### Example 2: Check a two-part logratio representation


```r
print(coda_clr(two))
```


#### Example 3: Verify zero sum on a four-part profile


```r
print(range(rowSums(coda_clr(x4))))
```


### `coda_clr_inv()`

Inverse centered logratio

Inverse centered logratio.


**Usage**

```text
coda_clr_inv(z, total = 1, tol = 1e-8)
```


**Arguments (Rd reference)**

```text
\item{z}{Numeric CLR matrix or vector with zero-sum rows.}
  \item{total}{Positive closure constant.}
  \item{tol}{Relative tolerance for zero-sum constraint.}
```


**Value.** Positive closed matrix.

**Details.** Uses a stabilized exponential normalization. Invalid coordinates and unrepresentable numerical ranges are rejected.


#### Example 1: Recover the original proportions


```r
print(head(coda_clr_inv(coda_clr(x))))
```


#### Example 2: Reconstruct percentages from centered log coordinates


```r
print(coda_clr_inv(c(A=.4,B=.1,C=-.5), total=100))
```


#### Example 3: Recover two-part data at a different closure


```r
print(coda_clr_inv(coda_clr(two), total=10))
```


### `coda_dist()`

Aitchison distance

Aitchison distance.


**Usage**

```text
coda_dist(x)
```


**Arguments (Rd reference)**

```text
\item{x}{Strictly positive numeric input or compositional object.}
```


**Value.** An object of class dist.

**Details.** Euclidean distances in CLR coordinates equal Aitchison distances.


#### Example 1: Compare soil profiles in Aitchison geometry


```r
print(coda_dist(x[1:4, ]))
```


#### Example 2: Compare paired allocation profiles with two parts


```r
print(coda_dist(two))
```


#### Example 3: Check independence of row totals


```r
stopifnot(isTRUE(all.equal(as.numeric(coda_dist(x)), as.numeric(coda_dist(x*2)))))
```


### `coda_perturb()`

Aitchison perturbation

Aitchison perturbation.


**Usage**

```text
coda_perturb(x, y, total = 1)
```


**Arguments (Rd reference)**

```text
\item{x}{Strictly positive numeric input.}
  \item{y}{Positive input with identical part names and order; one row or matching rows.}
  \item{total}{Positive closure constant.}
```


**Value.** Closed matrix of elementwise products.

**Details.** Computed in log space. A single row of y may be applied to all rows of x; multirow inputs require matching row names.


#### Example 1: Simulate a doubling of part A relative to the rest


```r
print(head(coda_perturb(x, c(A=2,B=1,C=1))))
```


#### Example 2: Apply a common inverse perturbation


```r
print(head(coda_perturb(x, c(A=.5,B=1,C=1), total=100)))
```


#### Example 3: Verify the neutral composition


```r
stopifnot(isTRUE(all.equal(coda_perturb(x,c(A=1,B=1,C=1)),coda_close(x))))
```


### `coda_power()`

Aitchison powering

Aitchison powering.


**Usage**

```text
coda_power(x, alpha, total = 1)
```


**Arguments (Rd reference)**

```text
\item{x}{Strictly positive numeric input.}
  \item{alpha}{Finite real scalar exponent.}
  \item{total}{Positive closure constant.}
```


**Value.** Closed matrix of component powers.

**Details.** Computed using scaled CLR coordinates, with stabilized inversion.


#### Example 1: Shrink relative contrasts toward the center of the simplex


```r
print(head(coda_power(x,.5)))
```


#### Example 2: Reverse relative contrasts


```r
print(head(coda_power(x,-1)))
```


#### Example 3: Check the zero-power identity composition


```r
print(coda_power(two,0))
```


### `coda_subcomposition()`

Extract a subcomposition

Extract a subcomposition.


**Usage**

```text
coda_subcomposition(x, parts, total = 1)
```


**Arguments (Rd reference)**

```text
\item{x}{Nonnegative finite numeric input or compositional object.}
  \item{parts}{At least two distinct observed part names, in desired order.}
  \item{total}{Positive closure constant.}
```


**Value.** Closed numeric matrix of selected parts.

**Details.** Subcomposition uses selected parts only. All-zero selected rows are rejected.


#### Example 1: Focus on two soil fractions and reclose


```r
print(head(coda_subcomposition(x,c("A","C"),100)))
```


#### Example 2: Choose three parts of a four-part profile


```r
print(head(coda_subcomposition(x4,c("A","B","D"))))
```


#### Example 3: Check the retained ratio before and after closure


```r
s <- coda_subcomposition(x,c("A","B")); print(max(abs(log(s[,1]/s[,2])-log(x[,1]/x[,2]))))
```


### `coda_total_variation()`

Total compositional variation

Total compositional variation.


**Usage**

```text
coda_total_variation(x)
```


**Arguments (Rd reference)**

```text
\item{x}{Strictly positive numeric input with at least two observations.}
```


**Value.** Scalar total sample variation.

**Details.** Equals the trace of the CLR covariance and the sum of the variation matrix divided by twice the number of parts.


#### Example 1: Quantify overall relative dispersion


```r
print(coda_total_variation(x))
```


#### Example 2: Compare two treatment groups on the same parts


```r
print(sapply(split(seq_len(nrow(x)), d$trt), function(i) coda_total_variation(x[i, ])))
```


#### Example 3: Verify equivalence to trace of CLR covariance


```r
print(c(total=coda_total_variation(x4), trace=sum(diag(cov(coda_clr(x4))))))
```


### `coda_variation()`

Logratio variation matrix

Logratio variation matrix.


**Usage**

```text
coda_variation(x)
```


**Arguments (Rd reference)**

```text
\item{x}{Strictly positive numeric input with at least two observations.}
```


**Value.** Symmetric matrix of sample variances of pairwise logratios.

**Details.** The diagonal is zero. Sample variances use n-1.


#### Example 1: Identify comparatively stable ratios


```r
print(coda_variation(x))
```


#### Example 2: Measure the variability of a two-part ratio


```r
print(coda_variation(two))
```


#### Example 3: Check invariance to row-specific mass changes


```r
stopifnot(isTRUE(all.equal(coda_variation(x4), coda_variation(x4*seq_len(nrow(x4))))))
```


## Module: Inference


### `coda_contrasts()`

Joint compositional contrasts

Joint compositional contrasts.


**Usage**

```text
coda_contrasts(object, contrasts = NULL, adjust = "holm", level = 0.95)
```


**Arguments (Rd reference)**

```text
\item{object}{Fitted object of the class required by this function.}
  \item{contrasts}{Numeric contrast matrix with named columns matching groups and zero-sum rows, or NULL for all pairs.}
  \item{adjust}{Method passed to p.adjust for global contrast tests.}
  \item{level}{Pointwise confidence level between zero and one.}
```


**Value.** List with global F tests, adjusted p-values, Aitchison distances, CLR differences, perturbation compositions and pointwise ILR intervals.

**Details.** Uses rank-one multivariate general linear hypotheses (Hotelling-type F). Independent Gaussian errors and full covariance assumed. Pairwise contrasts default; custom named zero-sum rows accepted. Multiplicity adjustment applies to global p-values, not intervals.


#### Example 1: Compare all treatment pairs with Holm adjustment


```r
m<-coda_emmeans(coda_logistic_regression(x,d,~trt),d,d$trt); print(coda_contrasts(m)$table)
```


#### Example 2: Test a planned treatment versus average of others


```r
m<-coda_emmeans(coda_logistic_regression(x,d,~block+trt),d,d$trt); L<-matrix(c(1,-.5,-.5),1,dimnames=list("planned",rownames(m$L))); print(coda_contrasts(m,L)$table)
```


#### Example 3: Compare raw and multiplicity-adjusted contrasts


```r
m<-coda_emmeans(coda_logistic_regression(x,d,~trt),d,d$trt); print(coda_contrasts(m,adjust="BH")$table)
```


### `coda_effect_size()`

Aitchison effect size between compositions

Aitchison effect size between compositions.


**Usage**

```text
coda_effect_size(x, y)
```


**Arguments (Rd reference)**

```text
\item{x}{Positive named composition rows, except where the fitted function explicitly allows zeros.}
  \item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
```


**Value.** List with distances, CLR differences, centered relative changes and unit-closed perturbations.

**Details.** Aligned strictly positive compositions. Distance is a magnitude, not a signed or causal effect. Relative change is centered by geometric mean; it is not raw partwise fold change.


#### Example 1: Compare two treatment centers


```r
print(coda_effect_size(coda_center(x[d$trt=="a",]),coda_center(x[d$trt=="b",])))
```


#### Example 2: Compare paired positive profiles


```r
print(coda_effect_size(x[1:3,],x[4:6,])$distance)
```


#### Example 3: Check zero distance for proportional amounts


```r
print(coda_effect_size(x,2*x)$distance)
```


### `coda_emmeans()`

Adjusted compositional centers on an explicit reference grid

Adjusted compositional centers on an explicit reference grid.


**Usage**

```text
coda_emmeans(object, grid, group = NULL, weights = NULL, level = 0.95)
```


**Arguments (Rd reference)**

```text
\item{object}{Fitted object of the class required by this function.}
  \item{grid}{Explicit metadata reference grid with valid factor levels.}
  \item{group}{Group labels for averaging grid rows, or NULL for a single center.}
  \item{weights}{Nonnegative weights per reference row, normalized within group.}
  \item{level}{Pointwise confidence level between zero and one.}
```


**Value.** agri_coda_emmeans with centers, ILR means, contrast design rows and covariance/pointwise ILR intervals.

**Details.** Only for joint independent Gaussian ILR model. Grid and scientific weights must be supplied; equal weights within group by default. Inverse averaged linear predictor is not arithmetic mean. Intervals are coordinate-wise, not simultaneous simplex regions.


#### Example 1: Estimate centers for each treatment


```r
f<-coda_logistic_regression(x,d,~trt); print(coda_emmeans(f,d,d$trt)$centers)
```


#### Example 2: Average over blocks explicitly


```r
f<-coda_logistic_regression(x,d,~block+trt); print(coda_emmeans(f,d,d$trt)$centers)
```


#### Example 3: Weight a dose reference grid


```r
f<-coda_logistic_regression(x,d,~dose); g<-data.frame(dose=c(.2,.8)); print(coda_emmeans(f,g,weights=c(3,1))$centers)
```


### `coda_model_compare()`

Compare nested compositional linear models

Compare nested compositional linear models.


**Usage**

```text
coda_model_compare(reduced, full, test = c("Pillai", "Wilks", "Hotelling-Lawley", "Roy"))
```


**Arguments (Rd reference)**

```text
\item{reduced}{Reduced fitted logistic-normal linear model.}
  \item{full}{Full fitted logistic-normal linear model.}
  \item{test}{Multivariate test statistic; Pillai by default.}
```


**Value.** List with nested F or multivariate test.

**Details.** Only joint Gaussian ILR fixed models with identical data, response and basis. Reduced design must be strictly nested. No cross-family AIC or REML comparison.


#### Example 1: Test addition of treatment to blocks


```r
r<-coda_logistic_regression(x,d,~block); f<-coda_logistic_regression(x,d,~block+trt); print(coda_model_compare(r,f)$table)
```


#### Example 2: Test a continuous predictor versus intercept


```r
r<-coda_logistic_regression(x,d,~1); f<-coda_logistic_regression(x,d,~dose); print(coda_model_compare(r,f,"Wilks")$table)
```


#### Example 3: Test factorial interaction against additive effects


```r
r<-coda_logistic_regression(x,dfact,~a+b); f<-coda_logistic_regression(x,dfact,~a*b); print(coda_model_compare(r,f)$table)
```


### `coda_model_diagnostics()`

Exploratory model diagnostics

Exploratory model diagnostics.


**Usage**

```text
coda_model_diagnostics(object)
```


**Arguments (Rd reference)**

```text
\item{object}{Fitted object of the class required by this function.}
```


**Value.** List with residuals and applicable marginal tests, leverage, distance or dispersion diagnostics.

**Details.** Shapiro tests are marginal, adjusted by Holm; they do not establish joint normality. GLM uses Pearson dispersion, not Shapiro tests. Mixed-model covariance and convergence require backend inspection.


#### Example 1: Inspect scalar influence diagnostics


```r
print(coda_model_diagnostics(coda_lm(x,y))$cooks_distance)
```


#### Example 2: Inspect binary model Pearson dispersion


```r
print(coda_model_diagnostics(coda_glm(x,binary))$pearson_dispersion)
```


#### Example 3: Inspect joint ILR residual covariance


```r
print(coda_model_diagnostics(coda_logistic_regression(x,d,~trt))$residual_covariance)
```


### `coda_relevance()`

Assess point-estimate agronomic relevance

Assess point-estimate agronomic relevance.


**Usage**

```text
coda_relevance(x, y, threshold)
```


**Arguments (Rd reference)**

```text
\item{x}{Positive named composition rows, except where the fitted function explicitly allows zeros.}
  \item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{threshold}{Positive pre-specified Aitchison distance threshold.}
```


**Value.** List with distances, supplied threshold and indicators.

**Details.** Threshold must be scientifically justified and specified before analysis. No uncertainty, equivalence claim or causal interpretation.


#### Example 1: Compare treatment centers to a prespecified margin


```r
print(coda_relevance(coda_center(x[d$trt=="a",]),coda_center(x[d$trt=="b",]),.3))
```


#### Example 2: Examine paired profiles


```r
print(coda_relevance(x[1:3,],x[4:6,],.5))
```


#### Example 3: Use proportional profiles as a negative control


```r
print(coda_relevance(x,2*x,.2))
```


### `coda_residuals()`

Extract model residuals

Extract model residuals.


**Usage**

```text
coda_residuals(object)
```


**Arguments (Rd reference)**

```text
\item{object}{Fitted object of the class required by this function.}
```


**Value.** Numeric vector or matrix of model residuals.

**Details.** Raw ILR residuals for joint Gaussian model, normalized coordinate residuals for nlme, backend default for scalar lm/glm. Dirichlet/count residuals not standardized here.


#### Example 1: Inspect scalar regression residuals


```r
print(head(coda_residuals(coda_lm(x,y))))
```


#### Example 2: Inspect joint ILR residuals


```r
print(head(coda_residuals(coda_logistic_regression(x,d,~trt))))
```


#### Example 3: Inspect normalized mixed-model residuals


Requires optional R package `nlme`; the guard reports its absence.


```r
if(requireNamespace("nlme",quietly=TRUE)) print(head(coda_residuals(coda_mixed(xb,d,~trt,~1|block)))) else message("Optional dependency unavailable: nlme")
```


## Module: Learning


### `coda_feature_importance()`

Held-out pivot logratio permutation importance

Held-out pivot logratio permutation importance.


**Usage**

```text
coda_feature_importance(object,
  x,
  y,
  B=30L,
  seed=123L)
```


**Arguments (Rd reference)**

```text
\item{object}{Fitted agriCoDA model or omics object appropriate to the function.}
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{B}{Number of repeated resamples or permutations (at least two).}
  \item{seed}{Integer seed, or NULL to use current RNG state.}
```


**Value.** Table of loss increases and permutation draws.

**Details.** Positive raw holdout data only, row exchangeability required. Permutes one normalized pivot direction, preserving the orthogonal logratio complement. Does not isolate an absolute part effect or establish causality. Binary evaluation requires both classes.


#### Example 1: Measure held-out pivot importance for continuous ridge


```r
f<-coda_ml(x[1:40,],y[1:40]); print(coda_feature_importance(f,x[41:60,],y[41:60],B=10))
```


#### Example 2: Measure held-out pivot importance for binary ridge


```r
f<-coda_ml(x[1:40,],binary[1:40],family="binomial"); print(coda_feature_importance(f,x[41:60,],binary[41:60],B=10))
```


#### Example 3: Evaluate a four-part regularized signature


```r
f<-coda_ml(x4[1:40,],y[1:40],method="logcontrast"); print(coda_feature_importance(f,x4[41:60,],y[41:60],B=10))
```


### `coda_grouped_cv()`

Construct independent-group cross-validation folds

Construct independent-group cross-validation folds.


**Usage**

```text
coda_grouped_cv(n,
  group=NULL,
  k=5L,
  seed=123L)
```


**Arguments (Rd reference)**

```text
\item{n}{Number of observations.}
  \item{group}{Row-aligned independent group identifiers; NULL means individual rows for resampling. For differential analysis, two group labels.}
  \item{k}{Number of folds or clusters, depending on function.}
  \item{seed}{Integer seed, or NULL to use current RNG state.}
```


**Value.** List of train/test index pairs.

**Details.** Random tie order followed by size-balanced greedy assignment of whole groups. No outcome stratification; binary training folds need both classes.


#### Example 1: Split independent rows into folds


```r
print(lapply(coda_grouped_cv(nrow(x),k=3),function(f)length(f$test)))
```


#### Example 2: Check that no block crosses training and test


```r
f<-coda_grouped_cv(nrow(x),d$block,k=4); print(sapply(f,function(i)length(intersect(d$block[i$train],d$block[i$test]))))
```


#### Example 3: Balance unequal group sizes


```r
g<-rep(1:6,c(2,3,4,5,6,7)); print(lapply(coda_grouped_cv(length(g),g,k=3),function(f)length(f$test)))
```


### `coda_ml()`

Fit a frozen compositional learning workflow

Fit a frozen compositional learning workflow.


**Usage**

```text
coda_ml(x,
  y,
  method=c("ridge","logcontrast","balance","random_forest","xgboost","svm"),
  family=c("gaussian","binomial"),
  transform=c("ilr","clr","alr","alpha","chipower"),
  power=0.5,
  denominator=NULL,
  filter=list(),
  delta=NULL,
  mechanism=NULL,
  params=list(),
  seed=123L)
\method{predict}{agri_coda_ml}(object, newdata, ...)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{method}{Method from the stated choices; unsupervised clustering accepts ward, kmeans, pam, complete or average.}
  \item{family}{Gaussian continuous outcome or binomial binary outcome.}
  \item{transform}{Frozen feature representation: ILR, CLR, ALR, alpha or ChiPower. Direct balance/logcontrast require the default ILR label and operate on parts.}
  \item{power}{Power for alpha or ChiPower transformation.}
  \item{denominator}{Named ALR reference part, retained during training screening.}
  \item{filter}{Named list of min_prevalence, min_mean and/or max_parts; learned in each training fold.}
  \item{delta}{Optional fixed positive replacement fraction on unit closure. Required with explicit mechanism if using logratios on zeros.}
  \item{mechanism}{Explicit zero mechanism: rounded or sampling. Structural zeros are not supported by replacement.}
  \item{params}{Named backend hyperparameters; see Details and methods registry.}
  \item{seed}{Integer seed, or NULL to use current RNG state.}
  \item{object}{Fitted agriCoDA model or omics object appropriate to the function.}
  \item{newdata}{New raw observations with the original part names and order.}
  \item{...}{Arguments passed to coda_ml for wrappers; predict methods use no additional arguments.}
```


**Value.** An agri_coda_ml model with training recipe and fitted engine.

**Details.** Ridge supports Gaussian and binary outcomes; direct logcontrast and balance are Gaussian only. Ranger, xgboost, e1071 optional. Parameters: ridge lambda; logcontrast lambda, alpha, tol, maxit; balance max_size, complexity, allowed_numerator, allowed_denominator, max_candidates; forest num.trees, mtry, min.node.size, max.depth; boosting nrounds, max_depth, eta, min_child_weight, subsample, colsample_bytree, lambda, alpha; SVM cost, gamma, epsilon, kernel. No external preprocessing or built-in tuning. Predict on original raw parts.


#### Example 1: Fit continuous ridge prediction


```r
f<-coda_ml(x,y,method="ridge"); print(head(predict(f,x)))
```


#### Example 2: Fit binary ridge prediction


```r
f<-coda_ml(x,binary,family="binomial"); print(head(predict(f,x)))
```


#### Example 3: Use a power transformation for boundary observations


```r
f<-coda_ml(xz,y,transform="alpha",power=.5); print(head(predict(f,xz)))
```


### `coda_ml_unsupervised()`

Exploratory compositional PCA and clustering

Exploratory compositional PCA and clustering.


**Usage**

```text
coda_ml_unsupervised(x,
  k=3L,
  ncomp=NULL,
  filter=list(),
  delta=NULL,
  mechanism=NULL,
  method="ward",
  seed=123L)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{k}{Number of folds or clusters, depending on function.}
  \item{ncomp}{Number of PCA components; NULL retains positive numerical rank.}
  \item{filter}{Named list of min_prevalence, min_mean and/or max_parts; learned in each training fold.}
  \item{delta}{Optional fixed positive replacement fraction on unit closure. Required with explicit mechanism if using logratios on zeros.}
  \item{mechanism}{Explicit zero mechanism: rounded or sampling. Structural zeros are not supported by replacement.}
  \item{method}{Method from the stated choices; unsupervised clustering accepts ward, kmeans, pam, complete or average.}
  \item{seed}{Integer seed, or NULL to use current RNG state.}
```


**Value.** A list containing PCA, cluster and recipe.

**Details.** Exploratory whole-data fit using positive prepared parts. Does not evaluate predictive performance or cluster stability automatically.


#### Example 1: Explore Ward clusters and PCA


```r
print(coda_ml_unsupervised(x,k=3))
```


#### Example 2: Use a K-means representation with selected parts


```r
print(coda_ml_unsupervised(x4,k=2,filter=list(max_parts=3),method="kmeans"))
```


#### Example 3: Process rounded zeros explicitly before unsupervised learning


```r
print(coda_ml_unsupervised(xz,k=3,delta=.005,mechanism="rounded"))
```


### `coda_model_explain()`

Relative multiplicative prediction scenarios

Relative multiplicative prediction scenarios.


**Usage**

```text
coda_model_explain(object,
  x,
  part,
  factors=c(.5,1,2))
```


**Arguments (Rd reference)**

```text
\item{object}{Fitted agriCoDA model or omics object appropriate to the function.}
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{part}{Name of one retained part.}
  \item{factors}{Positive multiplicative perturbation factors.}
```


**Value.** A table of predictions and changes for each observation and factor.

**Details.** Positive raw compositions only. Multiplies the chosen part and recloses; all other ratios among remaining parts stay unchanged. Not causal or a recommendation.


#### Example 1: Perturb a predictor relative to remaining parts


```r
f<-coda_ml(x,y); print(coda_model_explain(f,x[1:3,],"A"))
```


#### Example 2: Inspect changes in binary probabilities


```r
f<-coda_ml(x,binary,family="binomial"); print(coda_model_explain(f,x[1:3,],"B",factors=c(.5,1,1.5)))
```


#### Example 3: Explain sparse-model changes in a four-part profile


```r
f<-coda_ml(x4,y,method="logcontrast"); print(coda_model_explain(f,x4[1:3,],"D"))
```


### `coda_nested_cv()`

Nested group-aware evaluation and final refit

Nested group-aware evaluation and final refit.


**Usage**

```text
coda_nested_cv(x,
  y,
  candidates,
  family=c("gaussian","binomial"),
  group=NULL,
  outer_k=5L,
  inner_k=4L,
  outer_folds=NULL,
  seed=123L,
  refit=TRUE)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{candidates}{Named list of prespecified balances (numerator and denominator character vectors), or named model configurations for nested CV, as appropriate.}
  \item{family}{Gaussian continuous outcome or binomial binary outcome.}
  \item{group}{Row-aligned independent group identifiers; NULL means individual rows for resampling. For differential analysis, two group labels.}
  \item{outer_k}{Number of outer folds.}
  \item{inner_k}{Number of inner folds, also used for final tuning.}
  \item{outer_folds}{Optional outer train/test partition (each row tested once).}
  \item{seed}{Integer seed, or NULL to use current RNG state.}
  \item{refit}{Whether to tune and fit a final model on all supplied observations, after outer evaluation.}
```


**Value.** Out-of-fold predictions, pooled metrics, history, models and optional final refit.

**Details.** Each inner/outer training fit learns screening and transforms from training rows. Failed inner candidates are ineligible; no outer failures are silently discarded. Final tuning is separate from outer evaluation. Metrics weight rows equally. Groups must encode independent sampling units.


#### Example 1: Compare continuous ridge and logcontrast


```r
print(coda_nested_cv(x,y,candidates,outer_k=3,inner_k=3,refit=FALSE)$metrics)
```


#### Example 2: Estimate generalization to new groups


```r
print(coda_nested_cv(x,y,candidates,group=d$block,outer_k=3,inner_k=3,refit=FALSE)$metrics)
```


#### Example 3: Tune binary ridge with nested folds


```r
print(coda_nested_cv(x,binary,bincandidates,family="binomial",outer_k=3,inner_k=3,refit=FALSE)$metrics)
```


### `coda_random_forest()`

Optional compositional random forest

Optional compositional random forest.


**Usage**

```text
coda_random_forest(x,
  y,
  ...)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{...}{Arguments passed to coda_ml for wrappers; predict methods use no additional arguments.}
```


**Value.** An agri_coda_ml model.

**Details.** Wrapper using ranger, with single-thread training and probability forests for binary outcomes.


#### Example 1: Fit continuous forest with fixed training observations


Requires optional R package `ranger`; the guard reports its absence.


```r
if(requireNamespace("ranger",quietly=TRUE)) {f<-coda_random_forest(x[1:40,],y[1:40],params=list(num.trees=100)); print(predict(f,x[41:60,]))} else message("Optional dependency unavailable: ranger")
```


#### Example 2: Fit binary probabilities


Requires optional R package `ranger`; the guard reports its absence.


```r
if(requireNamespace("ranger",quietly=TRUE)) {f<-coda_random_forest(x,binary,family="binomial",params=list(num.trees=100)); print(head(predict(f,x)))} else message("Optional dependency unavailable: ranger")
```


#### Example 3: Use declared zero-compatible alpha geometry


Requires optional R package `ranger`; the guard reports its absence.


```r
if(requireNamespace("ranger",quietly=TRUE)) {f<-coda_random_forest(xz,y,transform="alpha",params=list(num.trees=100)); print(head(predict(f,xz)))} else message("Optional dependency unavailable: ranger")
```


### `coda_svm()`

Optional compositional support vector machine

Optional compositional support vector machine.


**Usage**

```text
coda_svm(x,
  y,
  ...)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{...}{Arguments passed to coda_ml for wrappers; predict methods use no additional arguments.}
```


**Value.** An agri_coda_ml model.

**Details.** Wrapper using e1071; scale=FALSE. Binary probabilities are backend estimates, not externally calibrated.


#### Example 1: Fit continuous nonlinear prediction


Requires optional R package `e1071`; the guard reports its absence.


```r
if(requireNamespace("e1071",quietly=TRUE)) {f<-coda_svm(x,y); print(head(predict(f,x)))} else message("Optional dependency unavailable: e1071")
```


#### Example 2: Fit binary probability prediction


Requires optional R package `e1071`; the guard reports its absence.


```r
if(requireNamespace("e1071",quietly=TRUE)) {f<-coda_svm(x,binary,family="binomial"); print(head(predict(f,x)))} else message("Optional dependency unavailable: e1071")
```


#### Example 3: Compare a linear kernel in CLR coordinates


Requires optional R package `e1071`; the guard reports its absence.


```r
if(requireNamespace("e1071",quietly=TRUE)) {f<-coda_svm(x4,y,transform="clr",params=list(kernel="linear")); print(head(predict(f,x4)))} else message("Optional dependency unavailable: e1071")
```


### `coda_xgboost()`

Optional compositional gradient boosting

Optional compositional gradient boosting.


**Usage**

```text
coda_xgboost(x,
  y,
  ...)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{...}{Arguments passed to coda_ml for wrappers; predict methods use no additional arguments.}
```


**Value.** An agri_coda_ml model.

**Details.** Wrapper using xgboost with explicit objective, single-thread training, fixed nrounds and no validation-set early stopping.


#### Example 1: Fit continuous boosting with fixed iterations


Requires optional R package `xgboost`; the guard reports its absence.


```r
if(requireNamespace("xgboost",quietly=TRUE)) {f<-coda_xgboost(x,y,params=list(nrounds=20,max_depth=2)); print(head(predict(f,x)))} else message("Optional dependency unavailable: xgboost")
```


#### Example 2: Fit binary probabilities with logistic loss


Requires optional R package `xgboost`; the guard reports its absence.


```r
if(requireNamespace("xgboost",quietly=TRUE)) {f<-coda_xgboost(x,binary,family="binomial",params=list(nrounds=20)); print(head(predict(f,x)))} else message("Optional dependency unavailable: xgboost")
```


#### Example 3: Predict boundary samples after learning power coordinates


Requires optional R package `xgboost`; the guard reports its absence.


```r
if(requireNamespace("xgboost",quietly=TRUE)) {f<-coda_xgboost(xz,y,transform="alpha",params=list(nrounds=20)); print(head(predict(f,xz)))} else message("Optional dependency unavailable: xgboost")
```


## Module: Multiblock


### `coda_joint_analysis()`

Descriptive multiblock RV association

Descriptive multiblock RV association.


**Usage**

```text
coda_joint_analysis(x)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
```


**Value.** Symmetric RV matrix.

**Details.** RV coefficient of centered block Gram matrices, no permutation inference or causal interpretation.


#### Example 1: Describe association of two aligned blocks


```r
print(coda_joint_analysis(coda_multiblock(blocks))$RV)
```


#### Example 2: Check identical blocks as a positive control


```r
print(coda_joint_analysis(coda_multiblock(list(one=x,two=x)))$RV)
```


#### Example 3: Compare a deliberately shuffled block alignment as a negative-control simulation


```r
print(coda_joint_analysis(coda_multiblock(list(one=x,two=x[sample(nrow(x)),])))$RV)
```


### `coda_multiblock()`

Aligned compositional multiblock preprocessing

Aligned compositional multiblock preprocessing.


**Usage**

```text
coda_multiblock(blocks, weighting = c("equal_inertia", "equal", "first_singular"), weights = NULL)
```


**Arguments (Rd reference)**

```text
\item{blocks}{Named list of at least two aligned positive compositional matrices.}
  \item{weighting}{Rule for scaling centered blocks.}
  \item{weights}{Optional positive named block multipliers, in block order.}
```


**Value.** Fitted block recipe and weighted coordinates.

**Details.** Each block independently transformed to ILR and centered. Weights optionally equalize inertia or first singular value; numeric weights fixed by user. Assumes row correspondence when row names absent.


#### Example 1: Equalize total inertia between two simplexes


```r
print(coda_multiblock(blocks,weighting="equal_inertia")$weights)
```


#### Example 2: Use unscaled blocks


```r
print(coda_multiblock(blocks,weighting="equal")$weights)
```


#### Example 3: Use declared external weights


```r
print(coda_multiblock(blocks,weights=c(soil=1,plant=2))$weights)
```


### `coda_multiblock_pca()`

Weighted concatenated multiblock PCA

Weighted concatenated multiblock PCA.


**Usage**

```text
coda_multiblock_pca(x, ncomp = 2)
\method{predict}{agri_coda_mb_pca}(object, newdata, ...)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{ncomp}{Positive integer number of components.}
  \item{object}{Fitted object of the corresponding class.}
  \item{newdata}{New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate.}
  \item{...}{Additional graphics or prediction arguments.}
```


**Value.** Scores, rotation, explained fraction and block contributions; predict supports aligned new blocks.

**Details.** PCA on weighted concatenated ILR coordinates. Block contribution is sum of squared global loadings within each block. First-singular weighting is MFA-style, not a complete MFA implementation.


#### Example 1: Ordinate equal-inertia blocks


```r
print(coda_multiblock_pca(coda_multiblock(blocks),ncomp=2)$block_contribution)
```


#### Example 2: Retain one component after first-singular weighting


```r
print(coda_multiblock_pca(coda_multiblock(blocks,weighting="first_singular"),ncomp=1)$variance_fraction)
```


#### Example 3: Project held-out aligned blocks


```r
b<-lapply(blocks,function(a)a[1:40,]); f<-coda_multiblock_pca(coda_multiblock(b),ncomp=2); print(head(predict(f,lapply(blocks,function(a)a[41:60,]))))
```


### `coda_multiblock_pls()`

Weighted multiblock PLS1

Weighted multiblock PLS1.


**Usage**

```text
coda_multiblock_pls(x, y, ncomp = 2)
\method{predict}{agri_coda_mb_pls}(object, newdata, ...)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{y}{Finite continuous response vector aligned to the rows.}
  \item{ncomp}{Positive integer number of components.}
  \item{object}{Fitted object of the corresponding class.}
  \item{newdata}{New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate.}
  \item{...}{Additional graphics or prediction arguments.}
```


**Value.** Fitted model with coefficients and predict method.

**Details.** Optional pls SIMPLS engine on concatenated block coordinates for continuous response. No automatic tuning or block-specific latent model. Fit recipe inside training folds.


#### Example 1: Predict yield from two weighted blocks


Requires optional R package `pls`; the guard reports its absence.


```r
if(requireNamespace("pls",quietly=TRUE)) print(coda_multiblock_pls(coda_multiblock(blocks),y,ncomp=1)) else message("Optional dependency unavailable: pls")
```


#### Example 2: Use equal rather than equal-inertia weights


Requires optional R package `pls`; the guard reports its absence.


```r
if(requireNamespace("pls",quietly=TRUE)) print(coda_multiblock_pls(coda_multiblock(blocks,weighting="equal"),y,ncomp=2)) else message("Optional dependency unavailable: pls")
```


#### Example 3: Predict held-out aligned blocks


Requires optional R package `pls`; the guard reports its absence.


```r
if(requireNamespace("pls",quietly=TRUE)) {f<-coda_multiblock_pls(coda_multiblock(lapply(blocks,function(a)a[1:40,])),y[1:40],ncomp=1); print(predict(f,lapply(blocks,function(a)a[41:60,])))} else message("Optional dependency unavailable: pls")
```


## Module: Multivariate Models


### `coda_discriminant()`

Discriminant analysis of compositions

Discriminant analysis of compositions.


**Usage**

```text
coda_discriminant(x, group, method = c("lda", "qda"),
  basis = NULL, prior = NULL)
\method{predict}{agri_coda_discriminant}(object, newdata, ...)
```


**Arguments (Rd reference)**

```text
\item{newdata}{New positive compositions with matching part names and order.}
  \item{...}{Additional backend arguments, where supported.}
  \item{object}{Fitted object.}
  \item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{group}{Group labels aligned with rows; missing labels are not permitted.}
  \item{method}{Linear or quadratic discriminant analysis.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
  \item{prior}{Positive class probabilities summing to one, in factor-level order; NULL uses observed frequencies.}
```


**Value.** An agri_coda_discriminant object with transform, backend and class metadata. predict returns backend classes and posterior probabilities.

**Details.** Requires MASS. Full within-group covariance rank is mandatory (pooled for LDA; per class for QDA). No automatic regularization or model selection. Apparent classification is not validated prediction.


#### Example 1: Classify treatment labels with pooled covariance


Requires optional R package `MASS`; the guard reports its absence.


```r
if(requireNamespace("MASS",quietly=TRUE)) print(coda_discriminant(x,d$trt,method="lda")) else message("Optional dependency unavailable: MASS")
```


#### Example 2: Allow class-specific covariance matrices


Requires optional R package `MASS`; the guard reports its absence.


```r
if(requireNamespace("MASS",quietly=TRUE)) print(coda_discriminant(x,d$trt,method="qda")) else message("Optional dependency unavailable: MASS")
```


#### Example 3: Predict held-out class probabilities


Requires optional R package `MASS`; the guard reports its absence.


```r
if(requireNamespace("MASS",quietly=TRUE)) {f<-coda_discriminant(x[1:45,],d$trt[1:45]); print(predict(f,x[46:60,]))} else message("Optional dependency unavailable: MASS")
```


### `coda_dispersion()`

Multivariate group dispersion

Multivariate group dispersion.


**Usage**

```text
coda_dispersion(x, group, permutations = 999L, basis = NULL,
  seed = NULL, type = c("median", "centroid"), bias_adjust = TRUE)
```


**Arguments (Rd reference)**

```text
\item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{group}{Group labels aligned with rows; missing labels are not permitted.}
  \item{permutations}{Positive integer for random permutations, or a matrix with one complete permutation of observation indices per row. Scientific exchangeability must be justified.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
  \item{seed}{Optional integer seed; a supplied seed preserves the caller RNG state.}
  \item{type}{Spatial median or centroid.}
  \item{bias_adjust}{Apply the backend small-sample adjustment.}
```


**Value.** Distances to group centers, permutation test, table, backend and permutation matrix.

**Details.** Requires vegan. Uses betadisper and residual permutation test. No automatic block adjustment; supplied permutation schemes require scientific justification.


#### Example 1: Compare distances to group medians


Requires optional R package `vegan`; the guard reports its absence.


```r
if(requireNamespace("vegan",quietly=TRUE)) print(coda_dispersion(x,d$trt,permutations=49,seed=12)) else message("Optional dependency unavailable: vegan")
```


#### Example 2: Use group centroids instead


Requires optional R package `vegan`; the guard reports its absence.


```r
if(requireNamespace("vegan",quietly=TRUE)) print(coda_dispersion(x,d$trt,type="centroid",permutations=49,seed=12)) else message("Optional dependency unavailable: vegan")
```


#### Example 3: Examine four-part profiles with unequal sample sizes


Requires optional R package `vegan`; the guard reports its absence.


```r
if(requireNamespace("vegan",quietly=TRUE)) print(coda_dispersion(x4,rep(c("a","b"),c(20,40)),permutations=49,seed=12,bias_adjust=TRUE)) else message("Optional dependency unavailable: vegan")
```


### `coda_heatmap()`

Heatmap of compositional variation or coordinates

Heatmap of compositional variation or coordinates.


**Usage**

```text
coda_heatmap(x, method = c("variation", "rho", "clr"),
  cluster = TRUE, ...)
```


**Arguments (Rd reference)**

```text
\item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{method}{Variation matrix, CLR-based rho or CLR data.}
  \item{cluster}{Logical; reorder by hierarchical clustering of matrix profiles.}
  \item{...}{Additional arguments passed to the graphics or backend method.}
```


**Value.** Invisibly, the plotted matrix or matrix and ordering.

**Details.** No automatic scaling. Symmetric matrices share one row and column order. Undefined rho entries are rejected. Matrix-profile clustering is descriptive, not a test of association.


#### Example 1: Display logratio variation


```r
coda_heatmap(x,method="variation")
```


#### Example 2: Display CLR proportionality without reordering


```r
coda_heatmap(x4,method="rho",cluster=FALSE)
```


#### Example 3: Inspect CLR covariance


```r
coda_heatmap(x4,method="clr")
```


### `coda_permanova()`

Permutational multivariate analysis of variance

Permutational multivariate analysis of variance.


**Usage**

```text
coda_permanova(x, group, permutations = 999L, basis = NULL,
  seed = NULL, block = NULL)
```


**Arguments (Rd reference)**

```text
\item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{group}{Group labels aligned with rows; missing labels are not permitted.}
  \item{permutations}{Positive integer for random permutations, or a matrix with one complete permutation of observation indices per row. Scientific exchangeability must be justified.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
  \item{seed}{Optional integer seed; a supplied seed preserves the caller RNG state.}
  \item{block}{Optional complete randomized block labels, exactly one observation per treatment per block.}
```


**Value.** Permutation test table, scheme, permutation matrix, transform and seed.

**Details.** Requires vegan. One-way test for independent exchangeable units; complete randomized blocks use a marginal treatment test adjusting for block with within-block permutations. Block p-values are not returned. Arbitrary repeated or split-plot designs are unsupported. Check differences in group dispersion.


#### Example 1: Test independent group differences in distances


Requires optional R package `vegan`; the guard reports its absence.


```r
if(requireNamespace("vegan",quietly=TRUE)) print(coda_permanova(x,d$trt,permutations=49,seed=12)) else message("Optional dependency unavailable: vegan")
```


#### Example 2: Respect complete-block exchangeability


Requires optional R package `vegan`; the guard reports its absence.


```r
if(requireNamespace("vegan",quietly=TRUE)) print(coda_permanova(x,d$trt,block=d$block,permutations=49,seed=12)) else message("Optional dependency unavailable: vegan")
```


#### Example 3: Use a two-part independent example


Requires optional R package `vegan`; the guard reports its absence.


```r
if(requireNamespace("vegan",quietly=TRUE)) print(coda_permanova(two,rep(c("a","b"),each=3),permutations=19,seed=12)) else message("Optional dependency unavailable: vegan")
```


### `coda_pls()`

Partial least squares with compositional predictors

Partial least squares with compositional predictors.


**Usage**

```text
coda_pls(x, y, ncomp = 2L, basis = NULL)
\method{predict}{agri_coda_pls}(object, newdata, ...)
```


**Arguments (Rd reference)**

```text
\item{newdata}{New positive compositions with matching part names and order.}
  \item{...}{Additional backend arguments, where supported.}
  \item{object}{Fitted object.}
  \item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{y}{Finite nonconstant scalar response aligned with the composition rows.}
  \item{ncomp}{Number of retained components; NULL selects the positive numerical rank where supported.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
```


**Value.** An agri_coda_pls object with fitted transform, model, fitted responses and zero-sum part coefficients.

**Details.** Requires pls; SIMPLS with no coordinate scaling. The fitted values are apparent performance only. Component selection and preprocessing must be performed within training folds. Predict on new compositions with predict.


#### Example 1: Fit one supervised latent component


Requires optional R package `pls`; the guard reports its absence.


```r
if(requireNamespace("pls",quietly=TRUE)) print(coda_pls(x,y,ncomp=1)) else message("Optional dependency unavailable: pls")
```


#### Example 2: Fit two components in four-part data


Requires optional R package `pls`; the guard reports its absence.


```r
if(requireNamespace("pls",quietly=TRUE)) print(coda_pls(x4,y,ncomp=2)) else message("Optional dependency unavailable: pls")
```


#### Example 3: Predict held-out continuous responses


Requires optional R package `pls`; the guard reports its absence.


```r
if(requireNamespace("pls",quietly=TRUE)) {f<-coda_pls(x[1:40,],y[1:40],ncomp=1); print(predict(f,x[41:60,]))} else message("Optional dependency unavailable: pls")
```


### `coda_proportionality()`

Logratio variation or symmetric proportionality

Logratio variation or symmetric proportionality.


**Usage**

```text
coda_proportionality(x, method = c("rho", "variation"))
```


**Arguments (Rd reference)**

```text
\item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{method}{CLR-based symmetric rho or variance of pairwise logratios.}
```


**Value.** Symmetric matrix named by parts; undefined rho entries are NA.

**Details.** Rho is twice CLR covariance divided by sum of CLR variances. It is reference-dependent; variation of logratios is subcompositionally coherent. Neither implies biological interaction or causation.


#### Example 1: Inspect CLR rho


```r
print(coda_proportionality(x,"rho"))
```


#### Example 2: Inspect logratio variance instead


```r
print(coda_proportionality(x,"variation"))
```


#### Example 3: Check a pair with exact constant ratio


```r
a<-cbind(A=x[,1],B=2*x[,1],C=x[,3]); print(coda_proportionality(a,"variation"))
```


## Module: Omics


### `coda_differential()`

Two-group relative differential logratio tests

Two-group relative differential logratio tests.


**Usage**

```text
coda_differential(x,
  group,
  reference,
  parts=NULL,
  delta=NULL,
  mechanism=NULL,
  adjust="BH",
  level=0.95)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{group}{Row-aligned independent group identifiers; NULL means individual rows for resampling. For differential analysis, two group labels.}
  \item{reference}{Prespecified character vector of reference parts, disjoint from targets.}
  \item{parts}{Optional prespecified target parts, excluding reference parts.}
  \item{delta}{Optional fixed positive replacement fraction on unit closure. Required with explicit mechanism if using logratios on zeros.}
  \item{mechanism}{Explicit zero mechanism: rounded or sampling. Structural zeros are not supported by replacement.}
  \item{adjust}{Multiplicity adjustment accepted by stats::p.adjust.}
  \item{level}{Marginal confidence level strictly between zero and one.}
```


**Value.** Table with logratio differences, ratios of geometric ratios, marginal intervals, p-values, adjusted p-values and status.

**Details.** Welch tests comparing the second factor level to the first. Prespecify stable reference and targets independently of outcomes. Independent rows only; no absolute abundance claim. Not ANCOM-BC or ALDEx2.


#### Example 1: Compare independent groups relative to C


```r
print(coda_differential(x,g2,reference="C")$table)
```


#### Example 2: Use a multi-part reference with four-component input


```r
print(coda_differential(x4,g2,reference=c("C","D"),adjust="holm")$table)
```


#### Example 3: Use explicitly rounded-zero input


```r
print(coda_differential(xz,g2,reference="C",delta=.005,mechanism="rounded")$table)
```


### `coda_highdim_benchmark()`

Compare learning strategies on shared outer folds

Compare learning strategies on shared outer folds.


**Usage**

```text
coda_highdim_benchmark(x,
  y,
  strategies,
  family=c("gaussian","binomial"),
  group=NULL,
  outer_k=5L,
  inner_k=4L,
  seed=123L)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{strategies}{Named list of candidate grids for comparison on common outer folds.}
  \item{family}{Gaussian continuous outcome or binomial binary outcome.}
  \item{group}{Row-aligned independent group identifiers; NULL means individual rows for resampling. For differential analysis, two group labels.}
  \item{outer_k}{Number of outer folds.}
  \item{inner_k}{Number of inner folds, also used for final tuning.}
  \item{seed}{Integer seed, or NULL to use current RNG state.}
```


**Value.** Table of metrics/status and complete nested evaluations.

**Details.** Each strategy supplies its own candidate grid; common outer folds. Descriptive comparison only, selecting a winner from these outer scores requires fresh evaluation. Failures retained.


#### Example 1: Compare strategies on shared independent folds


```r
print(coda_highdim_benchmark(x4,y,strategies,outer_k=3,inner_k=3)$table)
```


#### Example 2: Compare strategies on new groups


```r
print(coda_highdim_benchmark(x4,y,strategies,group=d$block,outer_k=3,inner_k=3)$table)
```


#### Example 3: Compare binary ridge representations


```r
s<-list(ilr=list(a=list(method="ridge")),clr=list(a=list(method="ridge",transform="clr"))); print(coda_highdim_benchmark(x4,binary,s,family="binomial",outer_k=3,inner_k=3)$table)
```


### `coda_network()`

Descriptive compositional association network

Descriptive compositional association network.


**Usage**

```text
coda_network(x,
  method=c("rho","variation"),
  threshold=0.8,
  max_parts=1000L)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{method}{Method from the stated choices; unsupervised clustering accepts ward, kmeans, pam, complete or average.}
  \item{threshold}{Selection frequency cutoff, network absolute rho minimum or logratio variance maximum, as appropriate.}
  \item{max_parts}{Optional maximum retained parts, ranked by CLR variance within the prevalence-filtered training data.}
```


**Value.** Node and edge tables and full association matrix.

**Details.** Dense pairwise rho or logratio variance; rho depends on the CLR reference. Thresholding is descriptive, not statistical or causal network inference.


#### Example 1: Inspect CLR proportionality associations


```r
print(coda_network(x4,"rho",threshold=.5)$edges)
```


#### Example 2: Use small logratio variance as an edge criterion


```r
print(coda_network(x4,"variation",threshold=1)$edges)
```


#### Example 3: Find an exact ratio association in constructed data


```r
a<-cbind(A=x[,1],B=2*x[,1],C=x[,3]); print(coda_network(a,"variation",threshold=.01)$edges)
```


### `coda_omics()`

Store raw omics measurements and library totals

Store raw omics measurements and library totals.


**Usage**

```text
coda_omics(x,
  metadata=NULL,
  type=c("counts","intensity"))
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{metadata}{Optional data frame aligned to samples; no automatic matching.}
  \item{type}{Counts (integer raw observations) or intensity.}
```


**Value.** An agri_coda_omics object with counts/intensity and metadata.

**Details.** No normalization or zero replacement. Totals are observed measurement totals, not estimates of absolute biological abundance.


#### Example 1: Retain sequencing counts and metadata


```r
print(coda_omics(counts,metadata=d,type="counts"))
```


#### Example 2: Store continuous intensity profiles


```r
print(coda_omics(x4,metadata=d,type="intensity"))
```


#### Example 3: Audit the impact of sampling zeros without replacement


```r
a<-counts; a[1:5,1]<-0; print(coda_omics(a,type="counts"))
```


### `coda_omics_filter()`

Filter omics parts without losing raw totals

Filter omics parts without losing raw totals.


**Usage**

```text
coda_omics_filter(object,
  min_prevalence=0.1,
  min_mean=0,
  max_parts=NULL,
  delta=NULL,
  mechanism=NULL)
```


**Arguments (Rd reference)**

```text
\item{object}{Fitted agriCoDA model or omics object appropriate to the function.}
  \item{min_prevalence}{Minimum fraction of rows in which a part is positive (0 to 1). All-zero parts are excluded.}
  \item{min_mean}{Minimum arithmetic mean relative abundance in the original closed composition (0 to 1).}
  \item{max_parts}{Optional maximum retained parts, ranked by CLR variance within the prevalence-filtered training data.}
  \item{delta}{Optional fixed positive replacement fraction on unit closure. Required with explicit mechanism if using logratios on zeros.}
  \item{mechanism}{Explicit zero mechanism: rounded or sampling. Structural zeros are not supported by replacement.}
```


**Value.** Filtered raw data, original and retained totals, metadata and selection record.

**Details.** Errors if a row loses all mass; never silently drops a row. Fit filtering within training folds for prediction.


#### Example 1: Screen intensity profiles by abundance


```r
print(coda_omics_filter(coda_omics(x4,type="intensity"),min_mean=.1))
```


#### Example 2: Screen counts by prevalence and maximum size


```r
print(coda_omics_filter(coda_omics(counts),min_prevalence=.9,max_parts=2))
```


#### Example 3: Declare sampling-zero replacement when filtering


```r
a<-counts; a[1:5,1]<-0; print(coda_omics_filter(coda_omics(a),delta=.001,mechanism="sampling"))
```


## Module: Ordination


### `coda_biplot()`

Compositional covariance biplot

Compositional covariance biplot.


**Usage**

```text
coda_biplot(object, axes = c(1L, 2L), scaling = 0.5,
  group = NULL, labels = TRUE)
```


**Arguments (Rd reference)**

```text
\item{object}{Fitted object returned by the indicated fitting function.}
  \item{axes}{Two distinct retained principal axes.}
  \item{scaling}{Singular value allocation to row scores in [0,1].}
  \item{group}{Group labels aligned with rows; missing labels are not permitted.}
  \item{labels}{Logical; draw part names.}
```


**Value.** Invisibly, the plotted scores and part vectors.

**Details.** Classical PCA only. Row and part coordinates reconstruct the rank-two centered CLR matrix; differences between part vectors describe logratio contrasts. Equal aspect ratio, no arbitrary arrow magnification. Colors identify supplied groups in factor order.


#### Example 1: Use symmetric scaling


```r
coda_biplot(coda_pca(x),scaling=.5)
```


#### Example 2: Emphasize row scores and display treatment labels


```r
coda_biplot(coda_pca(x),scaling=1,group=d$trt,labels=FALSE)
```


#### Example 3: Inspect a different pair of axes in four parts


```r
coda_biplot(coda_pca(x4),axes=c(2,3),scaling=0)
```


### `coda_pca()`

Principal component analysis in Aitchison geometry

Principal component analysis in Aitchison geometry.


**Usage**

```text
coda_pca(x, ncomp = NULL, basis = NULL)
\method{predict}{agri_coda_pca}(object, newdata, ...)
```


**Arguments (Rd reference)**

```text
\item{newdata}{New positive compositions with matching part names and order.}
  \item{...}{Additional backend arguments, where supported.}
  \item{object}{Fitted object.}
  \item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{ncomp}{Number of retained components; NULL selects the positive numerical rank where supported.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
```


**Value.** A fitted agri_coda_pca object with scores, ILR rotation, CLR part loadings, eigenvalues, variance fractions and fitted transform.

**Details.** Covariance PCA of unscaled ILR coordinates. Eigenvalues and fitted subspaces are invariant to orthonormal basis changes, up to numerical precision and tied axes. The sign of an axis is arbitrary. Predict on new compositions with predict(object, newdata).


#### Example 1: Summarize compositional variability in soil


```r
print(coda_pca(x)$variance_fraction)
```


#### Example 2: Retain one axis in a four-part profile


```r
print(head(coda_pca(x4,ncomp=1)$scores))
```


#### Example 3: Project held-out samples using frozen axes


```r
f<-coda_pca(x[1:40,]); print(head(predict(f,x[41:60,])))
```


### `coda_pcoa()`

Classical principal coordinates analysis

Classical principal coordinates analysis.


**Usage**

```text
coda_pcoa(x, ncomp = NULL, basis = NULL)
```


**Arguments (Rd reference)**

```text
\item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{ncomp}{Number of retained components; NULL selects the positive numerical rank where supported.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
```


**Value.** An agri_coda_pcoa object with points, eigenvalues, distances and retained variance fractions.

**Details.** Classical scaling of Aitchison distances. Requires quadratic memory in sample size. Positive rank limits the number of axes.


#### Example 1: Ordinate soil profiles from Aitchison distances


```r
print(head(coda_pcoa(x)$points))
```


#### Example 2: Retain two axes of four-part data


```r
print(coda_pcoa(x4,ncomp=2)$variance_fraction)
```


#### Example 3: Inspect the one-dimensional two-part geometry


```r
print(head(coda_pcoa(two,ncomp=1)$points))
```


### `coda_robust_pca()`

MCD covariance principal component analysis

MCD covariance principal component analysis.


**Usage**

```text
coda_robust_pca(x, ncomp = 2L, basis = NULL, alpha = 0.75,
  seed = NULL)
```


**Arguments (Rd reference)**

```text
\item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{ncomp}{Number of retained components; NULL selects the positive numerical rank where supported.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
  \item{alpha}{Fraction used to set the MCD subset size; must satisfy the full-rank MCD feasibility constraints.}
  \item{seed}{Optional integer seed; a supplied seed preserves the caller RNG state.}
```


**Value.** A fitted agri_coda_pca object with MCD center, rotation, scores, robust eigenvalues and backend fit.

**Details.** Requires MASS. This is PCA of the MCD covariance, not ROBPCA. For low to moderate dimensions with full rank. Variance fractions refer to the robust covariance. No observations are deleted from the returned scores.


#### Example 1: Use MCD scatter for positive profiles


Requires optional R package `MASS`; the guard reports its absence.


```r
if(requireNamespace("MASS",quietly=TRUE)) print(coda_robust_pca(x,seed=12)$variance_fraction) else message("Optional dependency unavailable: MASS")
```


#### Example 2: Assess a synthetic outlying observation


Requires optional R package `MASS`; the guard reports its absence.


```r
if(requireNamespace("MASS",quietly=TRUE)) print(coda_robust_pca(rbind(x,c(A=1000,B=1,C=1)),seed=12)$variance_fraction) else message("Optional dependency unavailable: MASS")
```


#### Example 3: Retain one axis and increase MCD subset fraction


Requires optional R package `MASS`; the guard reports its absence.


```r
if(requireNamespace("MASS",quietly=TRUE)) print(coda_robust_pca(x4,ncomp=1,alpha=.85,seed=12)$scores[1:4,]) else message("Optional dependency unavailable: MASS")
```


### `coda_sparse_pca()`

Sparse PCA of ILR coordinates

Sparse PCA of ILR coordinates.


**Usage**

```text
coda_sparse_pca(x, ncomp = 2L, nonzero = 2L, basis = NULL)
```


**Arguments (Rd reference)**

```text
\item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{ncomp}{Number of retained components; NULL selects the positive numerical rank where supported.}
  \item{nonzero}{Target number of nonzero loadings per ILR component, scalar or vector of length ncomp.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
```


**Value.** A fitted agri_coda_pca object with sparse ILR rotation, scores, actual nonzero counts and backend explained-variance summary.

**Details.** Requires elasticnet. Sparsity is relative to the chosen ILR basis, not necessarily to original parts. Scores need not be orthogonal. No classical additive variance fractions are reported.


#### Example 1: Fit a single sparse balance-space component


Requires optional R package `elasticnet`; the guard reports its absence.


```r
if(requireNamespace("elasticnet",quietly=TRUE)) print(coda_sparse_pca(x4,ncomp=1,nonzero=1)) else message("Optional dependency unavailable: elasticnet")
```


#### Example 2: Allow two active ILR coordinates


Requires optional R package `elasticnet`; the guard reports its absence.


```r
if(requireNamespace("elasticnet",quietly=TRUE)) print(coda_sparse_pca(x4,ncomp=1,nonzero=2)) else message("Optional dependency unavailable: elasticnet")
```


#### Example 3: Compare basis-dependent sparsity


Requires optional R package `elasticnet`; the guard reports its absence.


```r
if(requireNamespace("elasticnet",quietly=TRUE)) print(coda_sparse_pca(x,ncomp=1,nonzero=1,basis=coda_sbp(sbp))) else message("Optional dependency unavailable: elasticnet")
```


## Module: Preprocessing


### `coda_impute()`

Reference logratio imputation of missing parts

Reference logratio imputation of missing parts.


**Usage**

```text
coda_impute(x, reference, total = .total_of(x))
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix with NA, no zeros, at least one positive observed part per row.}
  \item{reference}{Single positive composition with identical part names and order; estimate using training data only.}
  \item{total}{Positive output closure constant.}
```


**Value.** Preprocessing object with imputed composition and missing positions.

**Details.** Aligns reference logratios to geometric mean of observed parts. Preserves observed ratios. Deterministic baseline; does not represent imputation uncertainty or MNAR mechanism.


#### Example 1: Impute one missing part using a declared reference


```r
print(head(coda_impute(xm,c(A=2,B=3,C=5))$composition))
```


#### Example 2: Use a distinct reference to assess dependence on its ratios


```r
print(head(coda_impute(xm,c(A=4,B=3,C=3))$composition))
```


#### Example 3: Preserve observed ratios after imputing a four-part profile


```r
a <- x4; a[1,4]<-NA; p<-coda_impute(a,c(A=2,B=3,C=4,D=5)); print(p$composition[1,1]/p$composition[1,2]); print(a[1,1]/a[1,2])
```


### `coda_zero_censored()`

Detection-limit multiplicative replacement

Detection-limit multiplicative replacement.


**Usage**

```text
coda_zero_censored(x, detection_limit, known_total, fraction = 0.65,
  total = .total_of(x))
```


**Arguments (Rd reference)**

```text
\item{x}{Raw nonnegative measured values; zero marks left censoring.}
  \item{detection_limit}{Named vector or same-dimension named matrix of limits in the raw measurement unit. Positive at zeros.}
  \item{known_total}{Known positive total in raw unit, scalar or per row.}
  \item{fraction}{Strictly between zero and one.}
  \item{total}{Output closure constant.}
```


**Value.** Preprocessing object with censored positions and settings.

**Details.** Assigns fraction times detection limit divided by known total, then rescales observed positive parts proportionally. Observed absolute amounts can change. Not censored likelihood or EM.


#### Example 1: Use a known total and a single detection limit


```r
print(coda_zero_censored(c(A=2,B=0,C=7),c(A=0,B=1,C=0),10)$composition)
```


#### Example 2: Compare a lower replacement fraction


```r
print(coda_zero_censored(c(A=2,B=0,C=7),c(A=0,B=1,C=0),10,fraction=.3)$composition)
```


#### Example 3: Use row-specific limits and totals


```r
a <- rbind(c(A=2,B=0,C=7),c(A=0,B=5,C=4)); dl <- rbind(c(A=0,B=1,C=0),c(A=1,B=0,C=0)); print(coda_zero_censored(a,dl,c(10,10),total=100)$composition)
```


### `coda_zero_replace()`

Explicit multiplicative zero replacement

Explicit multiplicative zero replacement.


**Usage**

```text
coda_zero_replace(x, delta, mechanism, total = .total_of(x))
```


**Arguments (Rd reference)**

```text
\item{x}{Nonnegative numeric composition or compositional object.}
  \item{delta}{Positive fraction of unit closure assigned to each zero; sum in each row must be less than one.}
  \item{mechanism}{Explicitly choose "rounded" or "sampling". Structural zeros are not supported.}
  \item{total}{Positive output closure constant.}
```


**Value.** Preprocessing object with raw data, composition, settings and changed zero positions.

**Details.** Positive parts are proportionally rescaled, preserving their pairwise ratios. This is deterministic sensitivity preprocessing, not a model of count zeros.


#### Example 1: Use a stated rounded-zero mechanism


```r
print(head(coda_zero_replace(xz,.005,"rounded")$composition))
```


#### Example 2: Use a sampling-zero scenario with smaller replacement


```r
print(head(coda_zero_replace(xz,.001,"sampling")$composition))
```


#### Example 3: Verify preservation of positive ratios


```r
p <- coda_zero_replace(xz,.01,"rounded",total=100); print(p$composition[1,1]/p$composition[1,3]); print(xz[1,1]/xz[1,3])
```


### `coda_zero_sensitivity()`

Sensitivity to multiplicative zero replacement

Sensitivity to multiplicative zero replacement.


**Usage**

```text
coda_zero_sensitivity(x, deltas, mechanism)
```


**Arguments (Rd reference)**

```text
\item{x}{Nonnegative compositions.}
  \item{deltas}{At least two distinct replacement fractions. First is baseline.}
  \item{mechanism}{Explicit rounded or sampling mechanism.}
```


**Value.** List of summary and preprocessing results.

**Details.** Reports Aitchison shift relative to the first replacement and sample total variation. Does not select a scientifically correct delta.


#### Example 1: Inspect three rounded-zero replacement magnitudes


```r
print(coda_zero_sensitivity(xz,c(.001,.005,.01),"rounded")$summary)
```


#### Example 2: Assess sampling-zero replacement


```r
print(coda_zero_sensitivity(xz,c(.0001,.001,.005),"sampling")$summary)
```


#### Example 3: Check a no-zero control scenario


```r
print(coda_zero_sensitivity(x,c(.001,.01),"rounded")$summary)
```


## Module: Regression


### `coda_dirichlet_regression()`

Dirichlet regression

Dirichlet regression.


**Usage**

```text
coda_dirichlet_regression(y, data, rhs = ~1, total = 1)
```


**Arguments (Rd reference)**

```text
\item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{data}{Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion.}
  \item{rhs}{Explicit one-sided formula using columns of data; no dot or offsets.}
  \item{total}{Positive closure total for returned compositions.}
```


**Value.** agri_coda_response with DirichletReg backend.

**Details.** Strictly positive response, closed to one. Alternative mean/precision parametrization with constant precision. No automatic zero replacement, random effects, or dispersion formula. Inspect backend fit.


#### Example 1: Estimate a treatment-specific mean composition


Requires optional R package `DirichletReg`; the guard reports its absence.


```r
if(requireNamespace("DirichletReg",quietly=TRUE)) {f<-coda_dirichlet_regression(x,d,~trt); print(head(predict(f,d)))} else message("Optional dependency unavailable: DirichletReg")
```


#### Example 2: Fit a continuous dose effect


Requires optional R package `DirichletReg`; the guard reports its absence.


```r
if(requireNamespace("DirichletReg",quietly=TRUE)) {f<-coda_dirichlet_regression(x,d,~dose,total=100); print(head(predict(f,d)))} else message("Optional dependency unavailable: DirichletReg")
```


#### Example 3: Fit an intercept-only reference distribution


Requires optional R package `DirichletReg`; the guard reports its absence.


```r
if(requireNamespace("DirichletReg",quietly=TRUE)) {f<-coda_dirichlet_regression(x,d,~1); print(head(predict(f,d)))} else message("Optional dependency unavailable: DirichletReg")
```


### `coda_glm()`

Generalized log-contrast regression

Generalized log-contrast regression.


**Usage**

```text
coda_glm(x, y, family = stats::binomial(), data = NULL, rhs = ~1, basis = NULL)
```


**Arguments (Rd reference)**

```text
\item{x}{Positive named composition rows, except where the fitted function explicitly allows zeros.}
  \item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{family}{R family object for a supported scalar response.}
  \item{data}{Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion.}
  \item{rhs}{Explicit one-sided formula using columns of data; no dot or offsets.}
  \item{basis}{Named orthonormal ILR basis, or NULL for default Helmert basis.}
```


**Value.** Fitted agri_coda_reg with glm backend and coefficients on the link scale.

**Details.** Independent scalar responses; binary, Poisson, Gaussian, Gamma and quasi families. Binary response is 0/1; no grouped trials, offsets or weights. Check separation and overdispersion.


#### Example 1: Model binary disease occurrence


```r
print(coda_glm(x,binary)$part_coefficients)
```


#### Example 2: Model counts with a Poisson link


```r
print(coda_glm(x,counts[,1],family=poisson())$part_coefficients)
```


#### Example 3: Model positive mass with Gamma log link


```r
print(coda_glm(x,exp(y/3),family=Gamma(link="log"))$part_coefficients)
```


### `coda_lm()`

Linear log-contrast regression

Linear log-contrast regression.


**Usage**

```text
coda_lm(x, y, data = NULL, rhs = ~1, basis = NULL)
\method{predict}{agri_coda_reg}(object, newdata, data = NULL, type = c("response", "link"), ...)
```


**Arguments (Rd reference)**

```text
\item{x}{Positive named composition rows, except where the fitted function explicitly allows zeros.}
  \item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{data}{Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion.}
  \item{rhs}{Explicit one-sided formula using columns of data; no dot or offsets.}
  \item{basis}{Named orthonormal ILR basis, or NULL for default Helmert basis.}
  \item{object}{Fitted object of the class required by this function.}
  \item{newdata}{New positive compositions or metadata, depending on fitted class.}
  \item{type}{Design type or prediction scale, depending on method.}
  \item{...}{Arguments for the fitted predict method.}
```


**Value.** Fitted S3 agri_coda_reg with an lm backend, frozen ILR transform, zero-sum part coefficients and covariance.

**Details.** Fits independent Gaussian errors with a complete unscaled ILR block and additive ordinary covariates. No imputation or variable selection.


#### Example 1: Predict yield from relative soil profiles


```r
print(coda_lm(x,y)$part_coefficients)
```


#### Example 2: Adjust for a measured dose


```r
print(coda_lm(x,y,d,~dose)$part_coefficients)
```


#### Example 3: Check basis-invariant coefficients


```r
print(coda_lm(x,y,basis=coda_sbp(sbp))$part_coefficients)
```


### `coda_logcontrast()`

Log-contrast regression

Log-contrast regression.


**Usage**

```text
coda_logcontrast(x, y, data = NULL, rhs = ~1, basis = NULL)
```


**Arguments (Rd reference)**

```text
\item{x}{Positive named composition rows, except where the fitted function explicitly allows zeros.}
  \item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{data}{Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion.}
  \item{rhs}{Explicit one-sided formula using columns of data; no dot or offsets.}
  \item{basis}{Named orthonormal ILR basis, or NULL for default Helmert basis.}
```


**Value.** Same object as coda_lm.

**Details.** Alias for ordinary linear log-contrast regression. Coefficients sum to zero and are invariant to common positive rescaling.


#### Example 1: Estimate a zero-sum coefficient vector


```r
print(coda_logcontrast(x,y)$part_coefficients)
```


#### Example 2: Include an ordinary covariate


```r
print(coda_logcontrast(x,y,d,~dose)$part_coefficients)
```


#### Example 3: Predict a two-part allocation response


```r
f<-coda_logcontrast(two,seq_len(nrow(two))+two[,1]); print(predict(f,two))
```


### `coda_logistic_regression()`

Joint logistic-normal linear regression

Joint logistic-normal linear regression.


**Usage**

```text
coda_logistic_regression(y, data, rhs = ~1, basis = NULL, total = 1)
\method{predict}{agri_coda_response}(object, newdata, type = NULL, ...)
```


**Arguments (Rd reference)**

```text
\item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{data}{Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion.}
  \item{rhs}{Explicit one-sided formula using columns of data; no dot or offsets.}
  \item{basis}{Named orthonormal ILR basis, or NULL for default Helmert basis.}
  \item{total}{Positive closure total for returned compositions.}
  \item{object}{Fitted object of the class required by this function.}
  \item{newdata}{New positive compositions or metadata, depending on fitted class.}
  \item{type}{Design type or prediction scale, depending on method.}
  \item{...}{Arguments for the fitted predict method.}
```


**Value.** agri_coda_response with lm/mlm backend, ILR coefficients, residual covariance and frozen transform.

**Details.** Assumes independent Gaussian ILR errors with common covariance. Requires full rank and nonsingular residual covariance. Inverse mean in ILR gives the compositional center, not the arithmetic mean. Two parts reduce to ordinary linear regression.


#### Example 1: Model compositional response by treatment


```r
print(coda_logistic_regression(x,d,~trt)$coefficients)
```


#### Example 2: Estimate a continuous dose association


```r
print(coda_logistic_regression(x,d,~dose)$coefficients)
```


#### Example 3: Adjust treatment for blocks and report percentages


```r
f<-coda_logistic_regression(x,d,~block+trt,total=100); print(head(predict(f,d)))
```


### `coda_multinomial()`

Multinomial regression for compositional counts

Multinomial regression for compositional counts.


**Usage**

```text
coda_multinomial(y, data, rhs = ~1, total = 1, maxit = 200L)
```


**Arguments (Rd reference)**

```text
\item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{data}{Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion.}
  \item{rhs}{Explicit one-sided formula using columns of data; no dot or offsets.}
  \item{total}{Positive closure total for returned compositions.}
  \item{maxit}{Maximum multinomial optimization iterations.}
```


**Value.** agri_coda_response with nnet multinom backend.

**Details.** Nonnegative integer counts with positive row totals; sampling zeros allowed. All categories observed in training. Conditional multinomial likelihood, not Dirichlet-multinomial or zero-inflated.


#### Example 1: Model original category counts by treatment


Requires optional R package `nnet`; the guard reports its absence.


```r
if(requireNamespace("nnet",quietly=TRUE)) {f<-coda_multinomial(counts,d,~trt); print(head(predict(f,d)))} else message("Optional dependency unavailable: nnet")
```


#### Example 2: Model category probabilities across doses


Requires optional R package `nnet`; the guard reports its absence.


```r
if(requireNamespace("nnet",quietly=TRUE)) {f<-coda_multinomial(counts,d,~dose,total=100); print(head(predict(f,d)))} else message("Optional dependency unavailable: nnet")
```


#### Example 3: Retain sampling zeros in count responses


Requires optional R package `nnet`; the guard reports its absence.


```r
if(requireNamespace("nnet",quietly=TRUE)) {a<-counts; a[1:5,1]<-0; f<-coda_multinomial(a,d,~1); print(head(predict(f,d)))} else message("Optional dependency unavailable: nnet")
```


### `coda_predict()`

Predict using a fitted compositional model

Predict using a fitted compositional model.


**Usage**

```text
coda_predict(object, newdata, ...)
```


**Arguments (Rd reference)**

```text
\item{object}{Fitted object of the class required by this function.}
  \item{newdata}{New positive compositions or metadata, depending on fitted class.}
  \item{...}{Arguments for the fitted predict method.}
```


**Value.** Prediction on the scale supported by the fitted class.

**Details.** Scalar models receive new compositions and optional ordinary covariates through data. Composition-response models receive new metadata. Logistic-normal and coordinate-wise mixed models return centers by default; Dirichlet and multinomial return means.


#### Example 1: Predict new scalar responses


```r
print(coda_predict(coda_lm(x,y),x[1:4,]))
```


#### Example 2: Predict adjusted composition centers


```r
print(coda_predict(coda_logistic_regression(x,d,~dose),data.frame(dose=c(.2,.8))))
```


#### Example 3: Predict probabilities from binary GLM


```r
print(coda_predict(coda_glm(x,binary),x[1:4,]))
```


## Module: Reporting


### `coda_methods()`

Inspect the agriCoDA method registry

Return the versioned inventory of exported functions and their structural audit status.


**Usage**

```text
coda_methods(module = NULL)
```


**Arguments (Rd reference)**

```text
\item{module}{Character vector of source module names, or NULL for all.}
```


**Value.** A data frame of function names, source modules, documentation titles and audit information.

**Details.** A static inventory is not certification of numerical or statistical correctness. Runtime validation is recorded separately.


#### Example 1: Inspect complete installed function registry


```r
print(head(coda_methods()))
```


#### Example 2: Filter spatial functions


```r
print(coda_methods("spatial"))
```


#### Example 3: Find functions in two modules


```r
print(coda_methods(c("geometry","weights")))
```


### `coda_report()`

Export explicitly selected analytical results

Create a portable self-contained HTML or Markdown report from selected results.


**Usage**

```text
coda_report(sections, file, title = "agriCoDA analysis report",
  format = c("html", "md"), overwrite = FALSE, include_session = TRUE)
```


**Arguments (Rd reference)**

```text
\item{sections}{Named list of printable results or text. Select only information intended for disclosure.}
\item{file}{Output path with matching extension in an existing directory.}
\item{title}{Report title.}
\item{format}{HTML or Markdown.}
\item{overwrite}{Allow replacement of an existing file.}
\item{include_session}{Include R session information.}
```


**Value.** Invisibly, the normalized output path.

**Details.** No model fitting or automatic inference is performed. HTML text is escaped; Markdown output uses indented text blocks. Review results and session information before sharing.


#### Example 1: Write a self-contained HTML audit report


```r
f<-tempfile(fileext=".html"); coda_report(list(Audit=coda_audit(x)),f); print(file.exists(f)); unlink(f)
```


#### Example 2: Write a portable Markdown report


```r
f<-tempfile(fileext=".md"); coda_report(list(Center=coda_center(x)),f,format="md"); print(head(readLines(f))); unlink(f)
```


#### Example 3: Record diagnostics and session provenance


```r
f<-tempfile(fileext=".html"); coda_report(list(Diagnostics=coda_model_diagnostics(coda_lm(x,y))),f,include_session=TRUE); print(file.info(f)$size); unlink(f)
```


## Module: Selection


### `coda_amalgamation()`

Amalgamate composition parts by summation

Amalgamate composition parts by summation.


**Usage**

```text
coda_amalgamation(x,
  groups,
  total=1)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{groups}{Named list of nonempty disjoint groups partitioning all parts exactly once.}
  \item{total}{Positive closure total.}
```


**Value.** A closed matrix of group sums.

**Details.** Amalgamation sums amounts, not geometric means. The groups must cover all parts. Distances need not preserve Aitchison geometry.


#### Example 1: Combine soil fractions into a named group


```r
print(head(coda_amalgamation(x,list(AB=c("A","B"),C="C"))))
```


#### Example 2: Combine two disjoint groups in four parts


```r
print(head(coda_amalgamation(x4,list(AB=c("A","B"),CD=c("C","D")),total=100)))
```


#### Example 3: Retain zeros when aggregating parts


```r
print(head(coda_amalgamation(xz,list(A="A",BC=c("B","C")))))
```


### `coda_balance_learning()`

Greedy learning of an interpretable balance

Greedy learning of an interpretable balance.


**Usage**

```text
coda_balance_learning(x,
  y,
  max_size=min(4L,ncol(.coda_matrix(x))),
  complexity=0,
  allowed_numerator=NULL,
  allowed_denominator=NULL,
  max_candidates=50000L)
\method{predict}{agri_coda_balance_learning}(object, newdata, ...)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{max_size}{Maximum number of parts in a learned balance.}
  \item{complexity}{Nonnegative penalty per included part in the balance objective, in squared outcome units.}
  \item{allowed_numerator}{Optional set of parts permitted in the numerator.}
  \item{allowed_denominator}{Optional set of parts permitted in the denominator.}
  \item{max_candidates}{Maximum candidate budget; exceeding it raises an error.}
  \item{object}{Fitted agriCoDA model or omics object appropriate to the function.}
  \item{newdata}{New raw observations with the original part names and order.}
  \item{...}{Arguments passed to coda_ml for wrappers; predict methods use no additional arguments.}
```


**Value.** A balance-learning object with selected groups, coefficients and greedy path.

**Details.** Gaussian response only. Starts with ordered pairs and greedily adds one part per step. Objective uses training MSE plus complexity penalty. Use nested CV to tune size or complexity. Not a global search or selbal/codacore implementation.


#### Example 1: Learn a simple pair of components


```r
print(coda_balance_learning(x,y,max_size=2)$balance)
```


#### Example 2: Allow a three-part ratio with complexity penalty


```r
print(coda_balance_learning(x4,y,max_size=3,complexity=.02)$path)
```


#### Example 3: Constrain scientific numerator and denominator sets


```r
print(coda_balance_learning(x4,y,max_size=3,allowed_numerator=c("A","C"),allowed_denominator=c("B","D"))$balance)
```


### `coda_elasticnet()`

Constrained Gaussian elastic net

Constrained Gaussian elastic net.


**Usage**

```text
coda_elasticnet(x,
  y,
  lambda=0.1,
  alpha=0.5,
  tol=1e-7,
  maxit=10000L)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{lambda}{Strictly positive regularization parameter, on the mean-loss scale.}
  \item{alpha}{Elastic-net mixing parameter between zero (ridge) and one (LASSO).}
  \item{tol}{Positive proximal-gradient convergence tolerance.}
  \item{maxit}{Maximum optimization iterations.}
```


**Value.** A fitted penalized logcontrast object.

**Details.** Wrapper for Gaussian constrained regression with configurable mixing parameter.


#### Example 1: Combine L1 and L2 penalties


```r
print(coda_elasticnet(x4,y,lambda=.1,alpha=.5)$coefficients)
```


#### Example 2: Use ridge limit without direct sparsity


```r
print(coda_elasticnet(x4,y,lambda=.1,alpha=0)$coefficients)
```


#### Example 3: Check scale invariance of predictions


```r
f<-coda_elasticnet(x,y,lambda=.1,alpha=.8); print(max(abs(predict(f,x)-predict(f,2*x))))
```


### `coda_lasso()`

Constrained Gaussian LASSO

Constrained Gaussian LASSO.


**Usage**

```text
coda_lasso(x,
  y,
  lambda=0.1,
  tol=1e-7,
  maxit=10000L)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{lambda}{Strictly positive regularization parameter, on the mean-loss scale.}
  \item{tol}{Positive proximal-gradient convergence tolerance.}
  \item{maxit}{Maximum optimization iterations.}
```


**Value.** A fitted penalized logcontrast object.

**Details.** Wrapper with alpha=1. Penalizes original part coefficients, not ILR coordinates.


#### Example 1: Fit sparse logcontrast to yield


```r
print(coda_lasso(x4,y,lambda=.1)$coefficients)
```


#### Example 2: Compare stronger regularization for a sparse signature


```r
print(coda_lasso(x4,y,lambda=.5)$coefficients)
```


#### Example 3: Predict held-out responses using fixed coefficients


```r
f<-coda_lasso(x[1:40,],y[1:40],lambda=.1); print(predict(f,x[41:60,]))
```


### `coda_logcontrast_penalized()`

Constrained Gaussian elastic-net logcontrast

Constrained Gaussian elastic-net logcontrast.


**Usage**

```text
coda_logcontrast_penalized(x,
  y,
  lambda=0.1,
  alpha=1,
  tol=1e-7,
  maxit=10000L)
\method{predict}{agri_coda_penalized}(object, newdata, ...)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{lambda}{Strictly positive regularization parameter, on the mean-loss scale.}
  \item{alpha}{Elastic-net mixing parameter between zero (ridge) and one (LASSO).}
  \item{tol}{Positive proximal-gradient convergence tolerance.}
  \item{maxit}{Maximum optimization iterations.}
  \item{object}{Fitted agriCoDA model or omics object appropriate to the function.}
  \item{newdata}{New raw observations with the original part names and order.}
  \item{...}{Arguments passed to coda_ml for wrappers; predict methods use no additional arguments.}
```


**Value.** A fitted penalized object with coefficients, intercept, objective and convergence residual.

**Details.** Minimizes mean squared residual loss divided by two plus elastic-net penalty on original part coefficients subject to sum zero. Accelerated proximal gradient with bisection. No scaling by coordinate. Fails if convergence criterion is not met.


#### Example 1: Inspect zero-sum LASSO estimates


```r
f<-coda_logcontrast_penalized(x4,y,lambda=.1,alpha=1); print(sum(f$coefficients))
```


#### Example 2: Inspect optimization residual under Elastic Net


```r
f<-coda_logcontrast_penalized(x4,y,lambda=.2,alpha=.5); print(f$proximal_residual)
```


#### Example 3: Compare ridge coefficients on four parts


```r
print(coda_logcontrast_penalized(x4,y,lambda=.2,alpha=0)$coefficients)
```


### `coda_select_balances()`

Rank prespecified balances using selection CV

Rank prespecified balances using selection CV.


**Usage**

```text
coda_select_balances(x,
  y,
  candidates,
  folds=NULL,
  k=5L,
  group=NULL,
  complexity=0,
  penalties=NULL,
  seed=123L)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{candidates}{Named list of prespecified balances (numerator and denominator character vectors), or named model configurations for nested CV, as appropriate.}
  \item{folds}{Optional exhaustive, disjoint test-fold partition, each with train and test indices.}
  \item{k}{Number of folds or clusters, depending on function.}
  \item{group}{Row-aligned independent group identifiers; NULL means individual rows for resampling. For differential analysis, two group labels.}
  \item{complexity}{Nonnegative penalty per included part in the balance objective, in squared outcome units.}
  \item{penalties}{Nonnegative additive costs aligned to prespecified candidates, in squared outcome units.}
  \item{seed}{Integer seed, or NULL to use current RNG state.}
```


**Value.** A balance-learning object with ranking, chosen balance, fitted line and folds.

**Details.** Gaussian response only. Objective is pooled CV MSE plus complexity times size plus prespecified penalty. Candidate CV is for selection, not independent performance. Candidates must be prespecified before seeing outcomes.


#### Example 1: Compare prespecified ratios using independent folds


```r
print(coda_select_balances(x,y,balances,k=3)$ranking)
```


#### Example 2: Preserve complete groups during selection


```r
print(coda_select_balances(x,y,balances,k=3,group=d$block)$ranking)
```


#### Example 3: Penalize larger balances and a prespecified scientific constraint


```r
print(coda_select_balances(x,y,balances,k=3,complexity=.1,penalties=c(0,.1,.2))$ranking)
```


### `coda_select_parts()`

Training-only part screening

Training-only part screening.


**Usage**

```text
coda_select_parts(x,
  min_prevalence=0,
  min_mean=0,
  max_parts=NULL,
  delta=NULL,
  mechanism=NULL)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{min_prevalence}{Minimum fraction of rows in which a part is positive (0 to 1). All-zero parts are excluded.}
  \item{min_mean}{Minimum arithmetic mean relative abundance in the original closed composition (0 to 1).}
  \item{max_parts}{Optional maximum retained parts, ranked by CLR variance within the prevalence-filtered training data.}
  \item{delta}{Optional fixed positive replacement fraction on unit closure. Required with explicit mechanism if using logratios on zeros.}
  \item{mechanism}{Explicit zero mechanism: rounded or sampling. Structural zeros are not supported by replacement.}
```


**Value.** A list with retained names, selection table and criteria.

**Details.** Prevalence and mean relative abundance are measured before subcomposition. Optional ranking uses CLR variance after explicit zero treatment. No supervised inference.


#### Example 1: Screen low-prevalence components


```r
print(coda_select_parts(xz,min_prevalence=.98)$table)
```


#### Example 2: Rank four-part profiles and retain three


```r
print(coda_select_parts(x4,max_parts=3)$table)
```


#### Example 3: Apply relative abundance screening


```r
print(coda_select_parts(x4,min_mean=.1)$table)
```


### `coda_stability_selection()`

Descriptive stability of selected logcontrast parts

Descriptive stability of selected logcontrast parts.


**Usage**

```text
coda_stability_selection(x,
  y,
  lambda=0.1,
  alpha=1,
  B=100L,
  fraction=0.5,
  group=NULL,
  threshold=0.8,
  coefficient_tol=1e-6,
  seed=123L)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{lambda}{Strictly positive regularization parameter, on the mean-loss scale.}
  \item{alpha}{Elastic-net mixing parameter between zero (ridge) and one (LASSO).}
  \item{B}{Number of repeated resamples or permutations (at least two).}
  \item{fraction}{Fraction of independent units drawn without replacement, strictly between zero and one.}
  \item{group}{Row-aligned independent group identifiers; NULL means individual rows for resampling. For differential analysis, two group labels.}
  \item{threshold}{Selection frequency cutoff, network absolute rho minimum or logratio variance maximum, as appropriate.}
  \item{coefficient_tol}{Positive absolute coefficient tolerance used to count selections.}
  \item{seed}{Integer seed, or NULL to use current RNG state.}
```


**Value.** A table of frequencies, coefficient draws, success count and errors.

**Details.** Subsamples independent groups without replacement. Frequencies are descriptive, conditional on chosen lambda and alpha; no formal error-control claim.


#### Example 1: Estimate selection frequencies from independent rows


```r
print(coda_stability_selection(x4,y,B=20,seed=12))
```


#### Example 2: Subsample independent groups


```r
print(coda_stability_selection(x4,y,B=20,group=d$block,seed=12))
```


#### Example 3: Compare a stronger regularization scenario


```r
print(coda_stability_selection(x4,y,lambda=.3,alpha=.5,B=20,seed=12))
```


## Module: Spatial


### `coda_cokriging()`

Collocated separable compositional cokriging

Collocated separable compositional cokriging.


**Usage**

```text
coda_cokriging(x, coords, range, nugget = 0.05, shrinkage = 0, basis = NULL, total = 1)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{coords}{Two-column matrix of projected coordinates in a common distance unit; rows aligned to x.}
  \item{range}{Positive exponential e-folding distance, in coordinate units.}
  \item{nugget}{Nonnegative independent nugget-to-spatial variance ratio.}
  \item{shrinkage}{Isotropic covariance shrinkage fraction between zero and one.}
  \item{basis}{Named orthonormal ILR basis or NULL for default Helmert.}
  \item{total}{Positive closure total.}
```


**Value.** Spatial fit with common-weight cokriging label.

**Details.** Special case of joint prediction with all coordinates observed at all sites and separable covariance. The common weights coincide with ordinary kriging. Not a general linear model of coregionalization.


#### Example 1: Predict a colocalized multivariate spatial profile


```r
f<-coda_cokriging(xt,xy,range=5); print(predict(f,newxy)$center)
```


#### Example 2: Use an alternative orthonormal basis


```r
f<-coda_cokriging(xt,xy,range=5,basis=coda_sbp(sbp)); print(predict(f,newxy)$center)
```


#### Example 3: Inspect joint variance with covariance shrinkage


```r
f<-coda_cokriging(xt,xy,range=5,shrinkage=.2); print(predict(f,newxy,joint=TRUE)$site_covariance)
```


### `coda_kriging()`

Separable compositional ordinary kriging

Separable compositional ordinary kriging.


**Usage**

```text
coda_kriging(x, coords, range, nugget = 0.05, shrinkage = 0, basis = NULL, total = 1)
\method{predict}{agri_coda_spatial}(object, newdata, target = c("latent", "observation"), joint = FALSE, ...)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{coords}{Two-column matrix of projected coordinates in a common distance unit; rows aligned to x.}
  \item{range}{Positive exponential e-folding distance, in coordinate units.}
  \item{nugget}{Nonnegative independent nugget-to-spatial variance ratio.}
  \item{shrinkage}{Isotropic covariance shrinkage fraction between zero and one.}
  \item{basis}{Named orthonormal ILR basis or NULL for default Helmert.}
  \item{total}{Positive closure total.}
  \item{object}{Fitted object of the corresponding class.}
  \item{newdata}{New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate.}
  \item{target}{Latent field or independent new observation including nugget.}
  \item{joint}{Whether to compute full cross-site prediction covariance.}
  \item{...}{Additional graphics or prediction arguments.}
```


**Value.** Spatial fit; predict returns center, ILR, variance factor, covariance and weights.

**Details.** Exponential correlation exp(-h/range) and independent nugget ratio; range and nugget fixed by the user. GLS constant mean and plug-in coordinate covariance, isotropic shrinkage optional. Prediction targets latent field or new observation. Projected coordinates only; no anisotropy or automatic variogram fitting.


#### Example 1: Predict latent soil composition at new sites


```r
f<-coda_kriging(xt,xy,range=5); print(predict(f,newxy)$center)
```


#### Example 2: Check exact interpolation without nugget


```r
f<-coda_kriging(xt,xy,range=5,nugget=0); print(max(abs(predict(f,xy)$center-coda_close(xt))))
```


#### Example 3: Predict new observations with nugget and joint covariance


```r
f<-coda_kriging(xt,xy,range=5,nugget=.1); print(predict(f,newxy,target="observation",joint=TRUE)$variance_factor)
```


### `coda_map()`

Plot spatial compositional predictions

Plot spatial compositional predictions.


**Usage**

```text
coda_map(prediction, part, values = NULL, ...)
```


**Arguments (Rd reference)**

```text
\item{prediction}{Spatial prediction list returned by predict.}
  \item{part}{Name of the part to display.}
  \item{values}{Optional numeric values per site to display instead of center.}
  \item{...}{Additional graphics or prediction arguments.}
```


**Value.** Invisibly, plotted values.

**Details.** Point map in projected coordinates. Optional values allow plotting uncertainty summaries for the selected part. No interpolation to raster or CRS conversion.


#### Example 1: Plot the predicted relative share of A


```r
f<-coda_kriging(xt,xy,range=5); coda_map(predict(f,newxy),part="A")
```


#### Example 2: Plot a plug-in variance factor instead of a share


```r
f<-coda_kriging(xt,xy,range=5); p<-predict(f,newxy); coda_map(p,part="A",values=p$variance_factor)
```


#### Example 3: Plot percent-scale predictions of C


```r
f<-coda_kriging(xt,xy,range=5,total=100); coda_map(predict(f,newxy),part="C")
```


### `coda_spatial_cv()`

Spatial hold-group-out validation

Spatial hold-group-out validation.


**Usage**

```text
coda_spatial_cv(x, coords, group, range, nugget = 0.05, shrinkage = 0, basis = NULL, total = 1)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{coords}{Two-column matrix of projected coordinates in a common distance unit; rows aligned to x.}
  \item{group}{Spatial group label per row; groups are held out whole.}
  \item{range}{Positive exponential e-folding distance, in coordinate units.}
  \item{nugget}{Nonnegative independent nugget-to-spatial variance ratio.}
  \item{shrinkage}{Isotropic covariance shrinkage fraction between zero and one.}
  \item{basis}{Named orthonormal ILR basis or NULL for default Helmert.}
  \item{total}{Positive closure total.}
```


**Value.** Predictions, Aitchison errors and RMSE.

**Details.** Groups must be defined independently of response. All sites of each group held out. Range, nugget and shrinkage fixed in advance; no buffered or nested tuning.


#### Example 1: Hold out contiguous groups of locations


```r
print(coda_spatial_cv(xt,xy,rep(1:4,each=8),range=5)$rmse)
```


#### Example 2: Assess a different assumed spatial range


```r
print(coda_spatial_cv(xt,xy,rep(1:4,each=8),range=15)$rmse)
```


#### Example 3: Compare interleaved holdouts to contiguous groups descriptively


```r
print(coda_spatial_cv(xt,xy,rep(1:4,8),range=5)$rmse)
```


### `coda_spatial_simulate()`

Joint conditional spatial simulation

Joint conditional spatial simulation.


**Usage**

```text
coda_spatial_simulate(object, newdata, B = 100, target = c("latent", "observation"), seed = NULL)
```


**Arguments (Rd reference)**

```text
\item{object}{Fitted object of the corresponding class.}
  \item{newdata}{New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate.}
  \item{B}{Number of simulation draws (zero disables forecast simulation).}
  \item{target}{Latent field or independent new observation including nugget.}
  \item{seed}{Optional random seed (sets R random state).}
```


**Value.** Array B by prediction site by part.

**Details.** Joint Gaussian prediction-error draws using separable site and coordinate covariance with unknown constant mean correction. Fixed fitted parameters; not a posterior over covariance parameters.


#### Example 1: Simulate latent profiles jointly at new sites


```r
f<-coda_kriging(xt,xy,range=5); print(dim(coda_spatial_simulate(f,newxy,B=30,seed=12)))
```


#### Example 2: Simulate new observations including nugget


```r
f<-coda_kriging(xt,xy,range=5,nugget=.2); a<-coda_spatial_simulate(f,newxy,B=30,target="observation",seed=12); print(apply(a,c(2,3),sd))
```


#### Example 3: Check closure for percent-scale spatial draws


```r
f<-coda_kriging(xt,xy,range=5,total=100); a<-coda_spatial_simulate(f,newxy,B=20,seed=12); print(range(apply(a,c(1,2),sum)))
```


### `coda_variogram()`

Empirical ILR cross-variograms

Empirical ILR cross-variograms.


**Usage**

```text
coda_variogram(x, coords, breaks, basis = NULL)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{coords}{Two-column matrix of projected coordinates in a common distance unit; rows aligned to x.}
  \item{breaks}{Strictly increasing nonnegative distance-bin boundaries.}
  \item{basis}{Named orthonormal ILR basis or NULL for default Helmert.}
```


**Value.** List with table, cross_variogram array and basis.

**Details.** Matrix-valued empirical semivariograms by projected distance bin; trace is half the mean squared Aitchison increment. Empty bins return NA.


#### Example 1: Compute total semivariation in distance bins


```r
print(coda_variogram(xt,xy,c(0,5,15,40))$table)
```


#### Example 2: Inspect cross-variograms in a balance basis


```r
print(coda_variogram(xt,xy,c(0,5,15,40),basis=coda_sbp(sbp))$cross_variogram)
```


#### Example 3: Use wider bins to assess pair support


```r
print(coda_variogram(xt,xy,c(0,10,20,40))$table)
```


## Module: Temporal


### `coda_changepoint()`

Descriptive compositional mean-change scan

Descriptive compositional mean-change scan.


**Usage**

```text
coda_changepoint(x, min_size = 5)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{min_size}{Minimum segment size for change scan.}
```


**Value.** Selected index, time and score table.

**Details.** Maximizes weighted squared distance between segment ILR means. No significance test; serial dependence can create large scores.


#### Example 1: Search for a descriptive change in a stationary series


```r
ts1 <- coda_ts(xt, 1:32); print(coda_changepoint(ts1))
```


#### Example 2: Inspect a synthetic step change


```r
a<-xt; a[17:32,1]<-a[17:32,1]*4; print(coda_changepoint(coda_ts(a,1:32)))
```


#### Example 3: Enforce longer segments in a change search


```r
ts1 <- coda_ts(xt, 1:32); print(coda_changepoint(ts1,min_size=10))
```


### `coda_dynamic()`

Vector autoregression in ILR

Vector autoregression in ILR.


**Usage**

```text
coda_dynamic(x, lag = 1, lambda = 0, shrinkage = 0)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{lag}{Positive integer VAR order.}
  \item{lambda}{Nonnegative ridge penalty on lag coefficients (unscaled sum of squares).}
  \item{shrinkage}{Isotropic covariance shrinkage fraction between zero and one.}
```


**Value.** Dynamic model with coefficients, Sigma, residuals and spectral radius.

**Details.** Joint VAR with common lags, unpenalized intercept and optional ridge. Gaussian innovation covariance estimated by residual ML-style divisor and optional isotropic shrinkage. Warns for spectral radius at least one; no automatic stationarity correction.


#### Example 1: Fit a first-order VAR


```r
ts1 <- coda_ts(xt, 1:32); print(coda_dynamic(ts1,lag=1)$spectral_radius)
```


#### Example 2: Regularize a second-order VAR


```r
ts1 <- coda_ts(xt, 1:32); print(coda_dynamic(ts1,lag=2,lambda=1)$spectral_radius)
```


#### Example 3: Use isotropic innovation covariance shrinkage


```r
ts1 <- coda_ts(xt, 1:32); print(coda_dynamic(ts1,lag=1,lambda=.2,shrinkage=.2))
```


### `coda_forecast()`

Joint compositional forecasts

Joint compositional forecasts.


**Usage**

```text
coda_forecast(object, h = 1, B = 0, level = 0.95, seed = NULL)
```


**Arguments (Rd reference)**

```text
\item{object}{Fitted object of the corresponding class.}
  \item{h}{Forecast horizon in observation steps.}
  \item{B}{Number of simulation draws (zero disables forecast simulation).}
  \item{level}{Marginal prediction interval probability between zero and one.}
  \item{seed}{Optional random seed (sets R random state).}
```


**Value.** List with centers, ILR, times and optional draws and marginal intervals.

**Details.** Recursive VAR forecasting; center is inverse ILR of conditional mean. Simulated marginal intervals incorporate Gaussian innovation uncertainty only, not coefficient uncertainty.


#### Example 1: Generate one-step center forecasts


```r
ts1 <- coda_ts(xt, 1:32); print(coda_forecast(coda_dynamic(ts1,lambda=1),h=1)$center)
```


#### Example 2: Simulate multi-step predictive uncertainty


```r
ts1 <- coda_ts(xt, 1:32); print(coda_forecast(coda_dynamic(ts1,lambda=1),h=4,B=50,seed=12)$lower)
```


#### Example 3: Verify closure of simulated percentage paths


```r
f<-coda_dynamic(coda_ts(xt,1:32,total=100),lambda=1); a<-coda_forecast(f,h=3,B=30,seed=12); print(range(apply(a$draws,c(1,2),sum)))
```


### `coda_temporal_cv()`

Expanding-window compositional validation

Expanding-window compositional validation.


**Usage**

```text
coda_temporal_cv(x, initial, h = 1, step = 1, lag = 1, lambda = 0, shrinkage = 0)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{initial}{Initial training length.}
  \item{h}{Forecast horizon in observation steps.}
  \item{step}{Spacing between forecast origins, in rows.}
  \item{lag}{Positive integer VAR order.}
  \item{lambda}{Nonnegative ridge penalty on lag coefficients (unscaled sum of squares).}
  \item{shrinkage}{Isotropic covariance shrinkage fraction between zero and one.}
```


**Value.** Aitchison errors by origin and horizon, horizon-specific RMSE.

**Details.** Fixed model settings; refit at each origin using only earlier data. Overlapping horizons are not independent.


#### Example 1: Evaluate one-step prospective prediction


```r
ts1 <- coda_ts(xt, 1:32); print(coda_temporal_cv(ts1,initial=20,h=1,lambda=1)$rmse)
```


#### Example 2: Evaluate performance by multi-step horizon


```r
ts1 <- coda_ts(xt, 1:32); print(coda_temporal_cv(ts1,initial=20,h=3,lambda=1)$rmse)
```


#### Example 3: Evaluate a second-order model using spaced origins


```r
ts1 <- coda_ts(xt, 1:32); print(coda_temporal_cv(ts1,initial=20,h=2,step=2,lag=2,lambda=1)$rmse)
```


### `coda_ts()`

Regular compositional time series

Regular compositional time series.


**Usage**

```text
coda_ts(x, time, basis = NULL, total = 1)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{time}{Strictly increasing regularly spaced numeric times or Date/POSIX times.}
  \item{basis}{Named orthonormal ILR basis or NULL for default Helmert.}
  \item{total}{Positive closure total.}
```


**Value.** Series object containing ILR, time and basis.

**Details.** Requires strictly increasing equally spaced observations. Does not fill missing dates; numeric time, Date or POSIX time supported.


#### Example 1: Represent regularly spaced daily allocations


```r
print(coda_ts(xt,1:32)$step)
```


#### Example 2: Represent weekly indices with a fixed step


```r
print(coda_ts(xt,seq(0,by=7,length.out=32),total=100)$step)
```


#### Example 3: Represent a series in a custom balance basis


```r
print(head(coda_ts(xt,1:32,basis=coda_sbp(sbp))$z))
```


### `coda_wavelet()`

Multivariate Haar wavelet decomposition

Multivariate Haar wavelet decomposition.


**Usage**

```text
coda_wavelet(x, levels = NULL)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{levels}{Number of dyadic Haar levels, or NULL for all levels.}
```


**Value.** Detail matrices, approximation, scale energy and total energy.

**Details.** Orthonormal dyadic Haar DWT of ILR coordinates; sum of squared coefficients is energy, invariant to orthonormal ILR rotations. No padding, coherence, significance or continuous Morlet analysis.


#### Example 1: Decompose all dyadic Haar scales


```r
ts1 <- coda_ts(xt, 1:32); print(coda_wavelet(ts1)$energy)
```


#### Example 2: Retain only two levels


```r
ts1 <- coda_ts(xt, 1:32); print(coda_wavelet(ts1,levels=2)$energy)
```


#### Example 3: Check energy conservation and rotation invariance


```r
ts1 <- coda_ts(xt, 1:32); a<-coda_wavelet(ts1); b<-coda_wavelet(coda_ts(xt,1:32,basis=coda_sbp(sbp))); print(sum(a$energy)+a$approximation_energy-a$total_energy); print(max(abs(a$energy-b$energy)))
```


## Module: Transformations


### `coda_alr()`

Additive logratio coordinates

Additive logratio coordinates.


**Usage**

```text
coda_alr(x, denominator)
```


**Arguments (Rd reference)**

```text
\item{x}{Strictly positive numeric input.}
  \item{denominator}{Name of reference part.}
```


**Value.** Numeric matrix with denominator and part-order attributes.

**Details.** Log ratios of each nonreference part to the denominator. Not generally isometric.


#### Example 1: Use C as an explicit reference


```r
print(head(coda_alr(x,"C")))
```


#### Example 2: Choose A to demonstrate reference dependence


```r
print(head(coda_alr(x,"A")))
```


#### Example 3: Encode a two-part composition


```r
print(coda_alr(two,"B"))
```


### `coda_alr_inv()`

Inverse additive logratio

Inverse additive logratio.


**Usage**

```text
coda_alr_inv(z, denominator = attr(z, "denominator"),
  parts = attr(z, "parts"), total = 1)
```


**Arguments (Rd reference)**

```text
\item{z}{Named ALR coordinate matrix or named vector.}
  \item{denominator}{Reference part name, default from attributes.}
  \item{parts}{Original ordered part names, default from attributes.}
  \item{total}{Positive closure constant.}
```


**Value.** Closed positive numeric matrix.

**Details.** Explicit reference and coordinate names prevent ambiguous inversions; provide metadata if attributes are lost.


#### Example 1: Recover proportions from C-referenced coordinates


```r
print(head(coda_alr_inv(coda_alr(x,"C"))))
```


#### Example 2: Recover percentages from an A-referenced representation


```r
print(head(coda_alr_inv(coda_alr(x,"A"), total=100)))
```


#### Example 3: Decode a single supplied logratio


```r
print(coda_alr_inv(c(A=log(3/7)),"B",c("A","B")))
```


### `coda_ilr()`

Isometric logratio coordinates

Isometric logratio coordinates.


**Usage**

```text
coda_ilr(x, basis = NULL)
```


**Arguments (Rd reference)**

```text
\item{x}{Strictly positive numeric input.}
  \item{basis}{Optional named orthonormal contrast basis; defaults to coda_basis.}
```


**Value.** Coordinate matrix with basis attribute.

**Details.** Projects CLR coordinates on an orthonormal basis of the zero-sum hyperplane.


#### Example 1: Use the default orthonormal basis


```r
print(head(coda_ilr(x)))
```


#### Example 2: Use a scientifically defined partition


```r
print(head(coda_ilr(x,coda_sbp(sbp))))
```


#### Example 3: Verify preservation of Aitchison distances


```r
print(max(abs(as.matrix(dist(coda_ilr(x4)))-as.matrix(coda_dist(x4)))))
```


### `coda_ilr_inv()`

Inverse isometric logratio

Inverse isometric logratio.


**Usage**

```text
coda_ilr_inv(z, basis = attr(z, "basis"), total = 1)
```


**Arguments (Rd reference)**

```text
\item{z}{Named ILR coordinate matrix or named vector.}
  \item{basis}{Basis from the original transformation; supplied explicitly if attributes are lost.}
  \item{total}{Positive closure constant.}
```


**Value.** Closed positive matrix with original part names.

**Details.** Requires exact correspondence between coordinate names and basis columns.


#### Example 1: Recover soil percentages from default coordinates


```r
print(head(coda_ilr_inv(coda_ilr(x),total=100)))
```


#### Example 2: Decode custom balances


```r
v <- coda_sbp(sbp); print(head(coda_ilr_inv(coda_ilr(x,v),v)))
```


#### Example 3: Decode zero coordinates as equal allocation


```r
v <- coda_basis(colnames(x4)); print(coda_ilr_inv(matrix(0,1,3,dimnames=list(NULL,colnames(v))),v))
```


### `coda_inverse()`

Invert a fitted transformation

Invert a fitted transformation.


**Usage**

```text
coda_inverse(object, z = object$coordinates, total = object$total)
```


**Arguments (Rd reference)**

```text
\item{object}{Fitted agri_coda_transform object.}
  \item{z}{Coordinates with exactly matching names and order.}
  \item{total}{Positive closure constant, default from specification.}
```


**Value.** Closed composition matrix.

**Details.** Supports CLR, ALR, ILR, weighted CLR and ILR, alpha and ChiPower. Rejects coordinates outside supported inverse domains. PLR inversion is intentionally unavailable.


#### Example 1: Reconstruct ILR coordinates as percentages


```r
print(head(coda_inverse(coda_transform(x),total=100)))
```


#### Example 2: Recover a positive alpha profile with observed zeros


```r
print(head(coda_inverse(coda_transform(xz,"alpha",power=.5))))
```


#### Example 3: Recover a weighted geometry profile


```r
print(head(coda_inverse(coda_transform(x,"weighted_ilr",weights=w))))
```


### `coda_plr()`

Pairwise logratios

Pairwise logratios.


**Usage**

```text
coda_plr(x)
```


**Arguments (Rd reference)**

```text
\item{x}{Strictly positive numeric input.}
```


**Value.** Matrix with D(D-1)/2 columns and a pairs attribute.

**Details.** Computes all logratios for unordered part pairs with fixed orientation. Quadratic growth; redundant coordinates; no inversion in this release.


#### Example 1: Inspect pairwise ratios among three parts


```r
print(head(coda_plr(x)))
```


#### Example 2: Use one independent ratio in a two-part example


```r
print(coda_plr(two))
```


#### Example 3: Show redundancy as dimension increases


```r
print(dim(coda_plr(x4)))
```


### `coda_transform()`

Create a reusable transformation specification

Create a reusable transformation specification.


**Usage**

```text
coda_transform(x, method = c("ilr", "clr", "alr", "plr", "alpha", "chipower",
    "weighted_ilr", "weighted_clr"),
  basis = NULL, denominator = NULL, power = NULL, weights = NULL)
```


**Arguments (Rd reference)**

```text
\item{x}{Numeric input or compositional object; zeros only for positive power alternatives.}
  \item{method}{Transformation name.}
  \item{basis}{Optional ILR or alpha basis.}
  \item{denominator}{Required ALR reference part; NULL otherwise.}
  \item{power}{Alpha or ChiPower parameter; NULL for other methods.}
  \item{weights}{Positive named weights for weighted methods; NULL otherwise.}
```


**Value.** S3 agri_coda_transform list containing coordinates, part order, basis or reference and closure constant.

**Details.** Retain the specification and apply it unchanged to new data. Power, masses, translation, weights and bases are frozen where applicable.


#### Example 1: Freeze an ILR representation


```r
print(head(coda_transform(x,"ilr")$coordinates))
```


#### Example 2: Freeze an ALR denominator


```r
print(head(coda_transform(x,"alr",denominator="C")$coordinates))
```


#### Example 3: Fit a zero-compatible positive alpha transformation


```r
print(head(coda_transform(xz,"alpha",power=.5)$coordinates))
```


### `coda_transform_apply()`

Apply a transformation to new data

Apply a transformation to new data.


**Usage**

```text
coda_transform_apply(object, newdata)
```


**Arguments (Rd reference)**

```text
\item{object}{Fitted agri_coda_transform object.}
  \item{newdata}{Numeric input with identical part names and order; zeros allowed only for supported positive powers.}
```


**Value.** Numeric coordinate matrix.

**Details.** Reuses all fitted parameters, including ChiPower masses and translation, and weighted bases; does not refit anything.


#### Example 1: Apply frozen ILR to held-out profiles


```r
t <- coda_transform(x[1:40,]); print(head(coda_transform_apply(t,x[41:60,])))
```


#### Example 2: Keep a training ALR reference fixed


```r
t <- coda_transform(x[1:40,],"alr",denominator="B"); print(head(coda_transform_apply(t,x[41:60,])))
```


#### Example 3: Reuse training ChiPower masses on new observations


```r
t <- coda_transform(x[1:40,],"chipower",power=.5); print(head(coda_transform_apply(t,x[41:60,])))
```


## Module: Uncertainty


### `coda_assumption_audit()`

Audit compositional assumptions

Audit compositional assumptions with explicit assumptions and reproducibility metadata.


**Usage**

```text
coda_assumption_audit(x, data = NULL, design = NULL, sensitivity = NULL)
```


**Arguments (Rd reference)**

```text
\item{x}{Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling.}
\item{data}{Complete aligned metadata data frame, or NULL when not needed.}
\item{design}{Optional validated coda_design object aligned with x.}
\item{sensitivity}{Optional sensitivity result.}
```


**Value.** List containing estimates, draws or scenario results and audit metadata.

**Details.** Screens zeros, invalid values, sample dimension and experimental structure. Supply a coda_design object; if data also supplied it must match the validated design metadata. Cannot certify independence, model fit or causal interpretation.


#### Example 1: Identify zeros before transformation


```r
print(coda_assumption_audit(xz))
```


#### Example 2: Record complete-block design


```r
print(coda_assumption_audit(x,design=coda_design(d,"DBC","trt","id",block="block")))
```


#### Example 3: Attach a sensitivity analysis to the audit


```r
s<-coda_sensitivity(xz,list(a=.001,b=.01),function(x,data,spec)c(v=coda_total_variation(coda_zero_replace(x,spec,"rounded")))); print(coda_assumption_audit(xz,sensitivity=s))
```


### `coda_equivalence()`

Scalar and joint ILR equivalence

Scalar and joint ILR equivalence with explicit assumptions and reproducibility metadata.


**Usage**

```text
coda_equivalence(estimate, margin, se = NULL, df = Inf, alpha = 0.05, covariance = NULL)
```


**Arguments (Rd reference)**

```text
\item{estimate}{Scalar effect or vector of ILR contrast estimates.}
\item{margin}{Positive pre-specified equivalence margin.}
\item{se}{Positive scalar standard error for TOST.}
\item{df}{Residual degrees of freedom or Inf for normal/known covariance approximation.}
\item{alpha}{Test significance in (0,0.5).}
\item{covariance}{Symmetric positive-definite covariance of joint contrast estimate, mutually exclusive with se.}
```


**Value.** List with equivalence decision, margin, interval or upper bound and method.

**Details.** Scalar TOST tests equivalence in (-margin, margin). Joint ILR procedure uses a conservative upper bound for norm over a confidence ellipsoid. For finite df the covariance is h times the independent Gaussian regression residual covariance; df must be residual degrees of freedom. Infinite df uses a known/asymptotic covariance. Failure to establish equivalence does not demonstrate difference.


#### Example 1: Demonstrate scalar TOST with finite degrees of freedom


```r
print(coda_equivalence(.1,.3,se=.05,df=30))
```


#### Example 2: Show a nonsignificant result need not imply equivalence


```r
print(coda_equivalence(.1,.3,se=.2,df=30))
```


#### Example 3: Use a joint ILR covariance for a compositional contrast


```r
print(coda_equivalence(c(.08,.04),.5,covariance=diag(c(.001,.002)),df=50))
```


### `coda_multiverse()`

Compositional multiverse analysis

Compositional multiverse analysis with explicit assumptions and reproducibility metadata.


**Usage**

```text
coda_multiverse(x, scenarios, analysis, data = NULL, baseline = NULL, seed = NULL)
```


**Arguments (Rd reference)**

```text
\item{x}{Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling.}
\item{scenarios}{At least two named scientifically admissible scenario specifications.}
\item{analysis}{Function(x, data, spec) returning a common finite named numeric vector.}
\item{data}{Complete aligned metadata data frame, or NULL when not needed.}
\item{baseline}{Name of reference scenario; defaults to first.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
```


**Value.** List containing estimates, draws or scenario results and audit metadata.

**Details.** Alias for explicit sensitivity scenarios. Predefine scientifically admissible alternatives and compare common estimands, preferably on frozen data splits.


#### Example 1: Compare replacement assumptions without choosing by p value


```r
s<-function(x,data,spec)c(total=coda_total_variation(coda_zero_replace(x,spec,"rounded"))); print(coda_multiverse(xz,list(a=.001,b=.005,c=.01),s)$estimates)
```


#### Example 2: Compare alternative power geometries using the same distortion metric


```r
s<-function(x,data,spec)c(stress=coda_isometry(coda_ilr(x),coda_alpha(x,spec))$stress); print(coda_multiverse(x,list(a=.25,b=.5,c=1),s)$estimates)
```


#### Example 3: Compare candidate models on a fixed held-out set


```r
s<-function(x,data,spec){f<-coda_lasso(x[1:40,],data$y[1:40],lambda=spec); c(mse=mean((predict(f,x[41:60,])-data$y[41:60])^2))}; print(coda_multiverse(x,list(a=.05,b=.1,c=.2),s,data=data.frame(y=y))$estimates)
```


### `coda_probability_relevance()`

Paired-draw compositional relevance

Paired-draw compositional relevance with explicit assumptions and reproducibility metadata.


**Usage**

```text
coda_probability_relevance(x, y, threshold, source = c("posterior", "bootstrap", "simulation"), iid = FALSE)
```


**Arguments (Rd reference)**

```text
\item{x}{Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling.}
\item{y}{Positive compositional responses aligned with metadata; for relevance, paired draws matched to x.}
\item{threshold}{Positive pre-specified Aitchison distance threshold.}
\item{source}{Explicit draw provenance: posterior, bootstrap or simulation.}
\item{iid}{Compute binomial Monte Carlo standard error only if independent draws.}
```


**Value.** List with comparison table, paired distance draws, provenance and interpretation.

**Details.** Computes fraction of paired Aitchison distances at or above threshold. Source must be explicitly supplied. Bootstrap fraction is not posterior probability or frequentist p-value. IID Monte Carlo SE is meaningful only for independent draws, not autocorrelated MCMC.


#### Example 1: Compare paired simulated profiles


```r
print(coda_probability_relevance(x,coda_perturb(x,c(A=2,B=1,C=1)),.3,source="simulation")$table)
```


#### Example 2: Compare paired conjugate posterior centers


```r
f<-coda_bayes_regression(x,d,~trt,draws=40,chains=2,seed=12); p<-coda_posterior_predict(f,d[1:2,]); a<-matrix(p[,1,],ncol=3,dimnames=list(NULL,colnames(x))); b<-matrix(p[,2,],ncol=3,dimnames=list(NULL,colnames(x))); print(coda_probability_relevance(a,b,.3,source="posterior",iid=TRUE)$table)
```


#### Example 3: Distinguish bootstrap exceedance from posterior probability


```r
b<-coda_bootstrap(x,statistic=function(x,data,index)setNames(as.numeric(coda_center(x)),colnames(x)),B=30,seed=12); ref<-matrix(rep(coda_center(x),each=nrow(b$draws)),ncol=3,dimnames=list(NULL,colnames(x))); print(coda_probability_relevance(b$draws,ref,.2,source="bootstrap")$table)
```


### `coda_sensitivity()`

Auditable compositional sensitivity analysis

Auditable compositional sensitivity analysis with explicit assumptions and reproducibility metadata.


**Usage**

```text
coda_sensitivity(x, scenarios, analysis, data = NULL, baseline = NULL, seed = NULL)
```


**Arguments (Rd reference)**

```text
\item{x}{Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling.}
\item{scenarios}{At least two named scientifically admissible scenario specifications.}
\item{analysis}{Function(x, data, spec) returning a common finite named numeric vector.}
\item{data}{Complete aligned metadata data frame, or NULL when not needed.}
\item{baseline}{Name of reference scenario; defaults to first.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
```


**Value.** List containing estimates, draws or scenario results and audit metadata.

**Details.** Runs explicitly named scenarios and retains failures and warnings. Callback returns a common named finite numeric vector with comparable estimands and units; baseline failure stops. Not p-value pooling or automatic model selection.


#### Example 1: Assess rounded-zero replacement effects on dispersion


```r
s<-function(x,data,spec)c(total=coda_total_variation(coda_zero_replace(x,spec,"rounded"))); print(coda_sensitivity(xz,list(low=.001,high=.01),s)$change)
```


#### Example 2: Compare equivalent bases using a common estimand


```r
s<-function(x,data,spec)c(total=sum(diag(cov(coda_ilr(x,spec))))); print(coda_sensitivity(x,list(default=coda_basis(colnames(x)),balance=coda_sbp(sbp)),s)$change)
```


#### Example 3: Evaluate reference-dependent ALR coordinate magnitude


```r
s<-function(x,data,spec)c(stress=coda_isometry(coda_ilr(x),coda_alr(x,spec))$stress); print(coda_sensitivity(x,list(A="A",C="C"),s)$estimates)
```


### `coda_uncertainty()`

Summarize uncertainty draws

Summarize uncertainty draws with explicit assumptions and reproducibility metadata.


**Usage**

```text
coda_uncertainty(draws, level = 0.95)
```


**Arguments (Rd reference)**

```text
\item{draws}{Retained draws per chain for Bayesian fits; numeric draw matrix/array or supported result for uncertainty summaries.}
\item{level}{Marginal confidence or credible level strictly between zero and one.}
```


**Value.** Marginal summary matrix or data frame, according to input class.

**Details.** Summarizes numeric draw matrices or draw x row x part arrays. Bootstrap objects return bootstrap intervals; Bayesian fits return credible intervals. Raw quantiles are descriptive unless provenance establishes inference.


#### Example 1: Summarize simulated quantities


```r
print(coda_uncertainty(cbind(logratio=log(x[,1]/x[,2]),mass=y)))
```


#### Example 2: Summarize a bootstrap object as confidence intervals


```r
print(coda_uncertainty(coda_bootstrap(x,B=30,seed=12)))
```


#### Example 3: Summarize posterior draws as credibility intervals


```r
print(coda_uncertainty(coda_bayes(x,draws=40,chains=2,seed=12)))
```


### `coda_uncertainty_propagate()`

Monte Carlo propagation of input uncertainty

Monte Carlo propagation of input uncertainty with explicit assumptions and reproducibility metadata.


**Usage**

```text
coda_uncertainty_propagate(generator, statistic, B = 1000L, seed = NULL, level = 0.95)
```


**Arguments (Rd reference)**

```text
\item{generator}{Function with no arguments generating one joint uncertainty realization.}
\item{statistic}{Function(x, data, index) returning a finite fixed-length named numeric vector for bootstrap; for propagation, function(draw). index contains source row and resampled group IDs.}
\item{B}{Number of bootstrap or Monte Carlo repetitions, at least two.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
\item{level}{Marginal confidence or credible level strictly between zero and one.}
```


**Value.** List containing estimates, draws or scenario results and audit metadata.

**Details.** The generator must encode all scientifically required dependence and measurement uncertainty. Callback output is a fixed named numeric vector. Errors are not silently discarded.


#### Example 1: Propagate uncertain positive measurements to a ratio


```r
print(coda_uncertainty_propagate(function()exp(rnorm(3)),function(a)c(ratio=log(a[1]/a[2])),B=50,seed=12)$summary)
```


#### Example 2: Propagate a shared measurement factor to a composition


```r
g<-function(){s<-exp(rnorm(1)); setNames(s*c(2,3,5),c("A","B","C"))}; print(coda_uncertainty_propagate(g,function(a)c(A=coda_close(a)[1,1]),B=50,seed=12)$summary)
```


#### Example 3: Propagate uncertainty in a rounded-zero replacement amount


```r
g<-function()runif(1,.001,.01); print(coda_uncertainty_propagate(g,function(a)c(dispersion=coda_total_variation(coda_zero_replace(xz,a,"rounded"))),B=50,seed=12)$summary)
```


## Module: Visualization


### `coda_eda()`

Exploratory compositional summaries

Exploratory compositional summaries.


**Usage**

```text
coda_eda(x, total = 1)
```


**Arguments (Rd reference)**

```text
\item{x}{Positive numeric input with at least two observations.}
  \item{total}{Closure constant for reported center.}
```


**Value.** S3 agri_coda_eda list with audit, center, variation matrix, total variation, ILR coordinates and distances.

**Details.** Provides descriptive statistics only. Distance matrix uses quadratic memory in sample size.


#### Example 1: Summarize soil fractions


```r
print(coda_eda(x,total=100)$center)
```


#### Example 2: Examine dispersion of a two-part allocation


```r
print(coda_eda(two)$variation)
```


#### Example 3: Compare four-part total variability


```r
print(coda_eda(x4)$total_variation)
```


### `coda_ternary()`

Plot a three-part composition

Plot a three-part composition.


**Usage**

```text
coda_ternary(x, col = "#246B52", pch = 19, main = "Ternary composition", ...)
```


**Arguments (Rd reference)**

```text
\item{x}{Nonnegative numeric input with exactly three parts.}
  \item{col}{Point color(s).}
  \item{pch}{Point symbol(s).}
  \item{main}{Plot title.}
  \item{...}{Additional arguments passed to graphics::points.}
```


**Value.** Invisibly returns two-dimensional plotting coordinates.

**Details.** First part is left vertex, second right vertex, third top vertex. Boundary zeros are permitted. This is a barycentric plot, not an Aitchison isometric map.


#### Example 1: Plot positive soil samples


```r
coda_ternary(x, main="Soil profiles")
```


#### Example 2: Display zero-containing boundary profiles


```r
coda_ternary(xz, main="Boundary observations")
```


#### Example 3: Distinguish treatments visually


```r
coda_ternary(x,col=as.integer(d$trt)+1,main="Treatment labels")
```


## Module: Weights


### `coda_weighted_clr()`

Weighted centered logratios

Weighted centered logratios.


**Usage**

```text
coda_weighted_clr(x, weights)
```


**Arguments (Rd reference)**

```text
\item{x}{Positive compositions.}
  \item{weights}{Positive named weights in part order; normalized to sum D.}
```


**Value.** Weighted centered logratio matrix with weights attribute.

**Details.** Subtracts weighted mean log abundance. For weighted Euclidean distance multiply columns by square roots of weights. Equal weights recover CLR.


#### Example 1: Emphasize B in the geometry


```r
print(head(coda_weighted_clr(x,w)))
```


#### Example 2: Use equal weights to recover ordinary CLR


```r
print(max(abs(coda_weighted_clr(x,c(A=1,B=1,C=1))-coda_clr(x))))
```


#### Example 3: Check weighted centering for four parts


```r
z<-coda_weighted_clr(x4,c(A=1,B=2,C=3,D=4)); print(range(z%*%attr(z,"weights")))
```


### `coda_weighted_ilr()`

Weighted isometric logratio coordinates

Weighted isometric logratio coordinates.


**Usage**

```text
coda_weighted_ilr(x, weights)
```


**Arguments (Rd reference)**

```text
\item{x}{Positive compositions.}
  \item{weights}{Positive named part weights in part order.}
```


**Value.** Coordinates with normalized weights and weighted_basis attributes.

**Details.** Orthonormal coordinates for the weighted metric with weights summing to D; distinct from observation weights.


#### Example 1: Use a declared unequal weighting


```r
print(head(coda_weighted_ilr(x,w)))
```


#### Example 2: Compare equal-weight distances to ordinary Aitchison distances


```r
print(max(abs(as.matrix(dist(coda_weighted_ilr(x,c(A=1,B=1,C=1))))-as.matrix(coda_dist(x)))))
```


#### Example 3: Represent four parts in three weighted coordinates


```r
print(dim(coda_weighted_ilr(x4,c(A=1,B=2,C=3,D=4))))
```


### `coda_weighted_ilr_inv()`

Inverse weighted ILR

Inverse weighted ILR.


**Usage**

```text
coda_weighted_ilr_inv(z, weights = attr(z,"weights"),
  basis = attr(z,"weighted_basis"), total = 1)
```


**Arguments (Rd reference)**

```text
\item{z}{Named weighted ILR coordinates.}
  \item{weights}{Fitted part weights.}
  \item{basis}{Fitted weighted basis.}
  \item{total}{Closure constant.}
```


**Value.** Composition matrix.

**Details.** Retain weights and basis from the forward transformation.


#### Example 1: Reconstruct from unequal weights


```r
print(head(coda_weighted_ilr_inv(coda_weighted_ilr(x,w))))
```


#### Example 2: Return equal-weight coordinates to percentages


```r
print(head(coda_weighted_ilr_inv(coda_weighted_ilr(x,c(A=1,B=1,C=1)),total=100)))
```


#### Example 3: Check round-trip in four parts


```r
z<-coda_weighted_ilr(x4,c(A=1,B=2,C=3,D=4)); print(max(abs(coda_weighted_ilr_inv(z)-coda_close(x4))))
```


## Validation status

All 441 example cases execute without errors or warnings with the installed agriCoDA 1.0.0 package and the declared optional engines available (R 4.6.2, Windows 11): `results.csv` from the bundled executor reports PASS for all 441 cases (147 functions). Execution completion does not establish the correctness of every numerical output or statistical claim; inspect values and diagnostics in the applied context. The three numbered examples per function are also part of the installed help pages; the original estimators, NAMESPACE and the twelve English vignettes are unchanged.
