# agriCoDA 1.0.0 | Manual técnico e catálogo da API

Candidato a release. R/Rscript não disponíveis durante a elaboração; exemplos e vinhetas precisam ser executados em R. Este catálogo transcreve seções selecionadas dos arquivos Rd; `help()` é a referência para argumentos e métodos S3.

## Guia científico de utilização

1. Defina o todo, as partes, suas unidades e o mecanismo dos zeros; preserve a magnitude original quando cientificamente relevante.
2. Use `coda_data()` e `coda_audit()`. Para logratios, trate zeros explicitamente; não substitua zeros estruturais.
3. Escolha a geometria de acordo com a pergunta. ILR preserva distâncias de Aitchison; CLR é singular; Hellinger admite zeros mas tem outra geometria.
4. Ajuste modelos respeitando o delineamento e a unidade de generalização. Modelos mistos por coordenada não são modelos multivariados conjuntos.
5. Quantifique incerteza com reamostragem compatível com a dependência ou modelo bayesiano explicitamente definido.
6. Na predição, treine todas as escolhas dentro dos folds. Não confunda explicação de modelo com causalidade.
7. Para espaço/tempo, use coordenadas projetadas e séries regulares; a incerteza de parâmetros ainda não é incorporada nas previsões da 0.7.0.
8. Registre resultados, pressupostos, versões e limitações com `coda_report()`.

## Instalação e validação

```sh
Rscript dev/validate_release.R full
```

Execute a partir do diretório do pacote, com R, dependências sugeridas e Pandoc instalados. Consulte `validation-local/` e não trate o código de saída como certificação científica.

## Índice de módulos

- alternative: 4 funções
- bases: 3 funções
- bayesian: 7 funções
- bootstrap: 5 funções
- clustering: 4 funções
- comparison: 4 funções
- complete-mixtures: 8 funções
- data: 4 funções
- distributions: 5 funções
- experiment: 5 funções
- geometry: 9 funções
- inference: 7 funções
- learning: 9 funções
- multiblock: 4 funções
- multivariate-models: 6 funções
- omics: 5 funções
- ordination: 5 funções
- preprocessing: 4 funções
- regression: 7 funções
- reporting: 2 funções
- selection: 8 funções
- spatial: 6 funções
- temporal: 6 funções
- transformations: 8 funções
- uncertainty: 7 funções
- visualization: 2 funções
- weights: 3 funções

## Módulo: alternative

### `coda_alpha()`

Alpha power transformation

**Interface Rd**

```text
coda_alpha(x, alpha = 1, basis = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Nonnegative compositions for positive alpha; strictly positive otherwise.}
  \item{alpha}{Finite real power; zero is the ILR limit.}
  \item{basis}{Optional named orthonormal CLR basis.}
```

**Retorno**

```text
Coordinate matrix with basis attribute.
```

**Detalhes**

```text
Uses (D times closed powered composition minus one) divided by alpha, projected onto basis. Not generally Aitchison-isometric.
```

**Exemplo R**

```r
coda_alpha(c(A=1,B=0,C=3), .5)
```

Testes com chamada direta no código: `advanced.R;coverage-gaps.R`. Estado: execução pendente.

### `coda_alpha_inv()`

Inverse alpha transformation

**Interface Rd**

```text
coda_alpha_inv(z, alpha, basis, total = 1)
```

**Argumentos (fonte Rd)**

```text
\item{z}{Named coordinate matrix.}
  \item{alpha}{Power used in forward transform.}
  \item{basis}{Original named orthonormal basis.}
  \item{total}{Positive closure constant.}
```

**Retorno**

```text
Composition matrix.
```

**Detalhes**

```text
Rejects coordinates outside the inverse domain rather than projecting predictions onto the simplex. Tiny roundoff at boundary is tolerated.
```

**Exemplo R**

```r
z <- coda_alpha(c(A=1,B=2,C=3), .5)
coda_alpha_inv(z,.5,attr(z,"basis"))
```

Testes com chamada direta no código: `coverage-gaps.R`. Estado: execução pendente.

### `coda_chipower()`

Fit a reusable ChiPower transformation

**Interface Rd**

```text
coda_chipower(x, power = 0.5)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Nonnegative composition matrix, each part observed in training.}
  \item{power}{Positive power at least 1e-7.}
```

**Retorno**

```text
agri_coda_transform object with coordinates, column masses and translation.
```

**Detalhes**

```text
Power closure, chi-square column scaling and CLR-limit translation. Freeze masses and translation for prediction. No guarantee of exact isometry at nonzero power.
```

**Exemplo R**

```r
coda_chipower(rbind(c(1,0,3),c(2,1,1)),.5)
```

Testes com chamada direta no código: `advanced.R`. Estado: execução pendente.

### `coda_chipower_apply()`

Apply fitted ChiPower transformation

**Interface Rd**

```text
coda_chipower_apply(object, newdata)
```

**Argumentos (fonte Rd)**

```text
\item{object}{Fitted ChiPower transformation.}
  \item{newdata}{Nonnegative compositions with identical part order.}
```

**Retorno**

```text
Coordinate matrix.
```

**Detalhes**

```text
Uses training masses and translation; never recalculates from new observations.
```

**Exemplo R**

```r
x <- rbind(c(1,0,3),c(2,1,1))
coda_chipower_apply(coda_chipower(x),x)
```

Testes com chamada direta no código: `advanced.R`. Estado: execução pendente.

## Módulo: bases

### `coda_balance()`

Compute a logratio balance

**Interface Rd**

```text
coda_balance(x, numerator, denominator)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Strictly positive numeric input.}
  \item{numerator}{Nonempty character vector of numerator parts.}
  \item{denominator}{Nonempty character vector of disjoint denominator parts.}
```

**Retorno**

```text
Numeric vector of balances, one per observation.
```

**Detalhes**

```text
Uses sqrt(r*s/(r+s)) times the difference of mean log parts of the two groups. A single balance does not itself define a full basis.
```

**Exemplo R**

```r
coda_balance(c(A = 2, B = 3, C = 5), c("A", "B"), "C")
```

Testes com chamada direta no código: `core.R`. Estado: execução pendente.

### `coda_basis()`

Construct an orthonormal Helmert basis

**Interface Rd**

```text
coda_basis(parts)
```

**Argumentos (fonte Rd)**

```text
\item{parts}{Character vector of at least two unique part names.}
```

**Retorno**

```text
Named D by (D-1) matrix.
```

**Detalhes**

```text
Column k contrasts the first k parts positively against part k+1. Other orthonormal bases can be supplied to ILR.
```

**Exemplo R**

```r
v <- coda_basis(c("A", "B", "C"))
crossprod(v)
```

Testes com chamada direta no código: `core.R;coverage-gaps.R;extensions.R;multivariate.R;regression.R;uncertainty.R`. Estado: execução pendente.

### `coda_sbp()`

Construct a basis from a signed partition matrix

**Interface Rd**

```text
coda_sbp(partition)
```

**Argumentos (fonte Rd)**

```text
\item{partition}{Numeric matrix with named rows and entries -1, 0 or 1; columns describe balance groups.}
```

**Retorno**

```text
An orthonormal D by (D-1) basis matrix.
```

**Detalhes**

```text
Checks group presence, orthogonality and centering. Rejects incompatible partitions. Does not infer a hierarchical tree.
```

**Exemplo R**

```r
p <- cbind(b1 = c(1, 1, -1), b2 = c(1, -1, 0))
rownames(p) <- c("A", "B", "C")
coda_sbp(p)
```

Testes com chamada direta no código: `core.R`. Estado: execução pendente.

## Módulo: bayesian

### `coda_bayes()`

Conjugate Bayesian compositional center model

**Interface Rd**

```text
coda_bayes(y, basis = NULL, total = 1, prior = list(), draws = 1000L,
  chains = 4L, seed = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{y}{Positive compositional responses aligned with metadata; for relevance, paired draws matched to x.}
\item{basis}{Optional named orthonormal ILR basis.}
\item{total}{Positive closure total for predictions.}
\item{prior}{Named list of M0 (p by q), V0 (p by p SPD), S0 (q by q SPD), nu0 (integer at least q+2), and for mixed models T0 and eta0 (same constraints as S0 and nu0).}
\item{draws}{Retained draws per chain for Bayesian fits; numeric draw matrix/array or supported result for uncertainty summaries.}
\item{chains}{Number of chains or independent direct-draw batches.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
```

**Retorno**

```text
Bayesian fit with frozen design, prior, transform and posterior arrays.
```

**Detalhes**

```text
Intercept-only joint Gaussian ILR model using direct posterior draws. Inverse ILR of mean coordinates is a compositional center, not the arithmetic expectation.
```

**Exemplo R**

```r
set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = rep(1:8, each = 3), dose = rep(1:3, 8))
coda_bayes(x, draws = 20, chains = 1, seed = 1)
```

Testes com chamada direta no código: `uncertainty.R`. Estado: execução pendente.

### `coda_bayes_diagnostics()`

Bayesian sampling diagnostics

**Interface Rd**

```text
coda_bayes_diagnostics(object)
```

**Argumentos (fonte Rd)**

```text
\item{object}{Compatible fitted model or bootstrap result, as described below.}
```

**Retorno**

```text
List containing estimates, draws or scenario results and audit metadata.
```

**Detalhes**

```text
For Gibbs sampling, optional posterior package computes rank-normalized split Rhat, bulk/tail ESS and MCSE for stored parameters. Thresholds are screening only. Direct independent conjugate draws do not require MCMC convergence diagnostics. No automatic model adequacy or posterior predictive checks.
```

**Exemplo R**

```r
set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = rep(1:8, each = 3), dose = rep(1:3, 8))
coda_bayes_diagnostics(coda_bayes(x, draws = 20, chains = 1, seed = 1))
```

Testes com chamada direta no código: `uncertainty.R`. Estado: execução pendente.

### `coda_bayes_mixed()`

Bayesian multivariate random-intercept model

**Interface Rd**

```text
coda_bayes_mixed(y, data, group, rhs = ~1, basis = NULL, total = 1,
  prior = list(), draws = 1000L, chains = 4L, warmup = 1000L, seed = NULL)
```

**Argumentos (fonte Rd)**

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

**Retorno**

```text
Bayesian fit with posterior fixed coefficients, residual and group covariance arrays.
```

**Detalhes**

```text
One grouping level, joint Gaussian ILR random intercepts and residual covariance. Gibbs sampling with proper conjugate priors and separate inverse-Wishart scale T0 and df eta0 for group covariance. No crossed or nested effects, slopes, AR1, non-Gaussian likelihoods, or prediction conditional on existing group effects. At least three groups, each with two or more rows, are required. This minimum is not a sample-size recommendation.
```

**Exemplo R**

```r
set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = rep(1:8, each = 3), dose = rep(1:3, 8))
coda_bayes_mixed(x, d, "group", ~ dose, draws = 20, chains = 2, warmup = 20, seed = 1)
```

Testes com chamada direta no código: `uncertainty.R`. Estado: execução pendente.

### `coda_bayes_regression()`

Conjugate Bayesian joint logistic-normal regression

**Interface Rd**

```text
coda_bayes_regression(y, data = NULL, rhs = ~1, basis = NULL, total = 1,
  prior = list(), draws = 1000L, chains = 4L, seed = NULL)
```

**Argumentos (fonte Rd)**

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

**Retorno**

```text
Bayesian fit with frozen design, exact posterior parameters and posterior arrays.
```

**Detalhes**

```text
Gaussian multivariate regression in fixed ILR coordinates. Matrix-normal inverse-Wishart conjugate prior, independent direct posterior draws (not MCMC). Defaults M0=0, V0=10 I, S0=I, nu0=q+2. Priors are on the ILR scale and must be justified; for custom priors rotation requires consistent transformation. Full rank design required.
```

**Exemplo R**

```r
set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = rep(1:8, each = 3), dose = rep(1:3, 8))
coda_bayes_regression(x, d, ~ dose, draws = 20, chains = 1, seed = 1)
```

Testes com chamada direta no código: `uncertainty.R`. Estado: execução pendente.

### `coda_posterior()`

Summarize Bayesian parameter draws

**Interface Rd**

```text
coda_posterior(object, level = 0.95, keep_draws = FALSE)
```

**Argumentos (fonte Rd)**

```text
\item{object}{Compatible fitted model or bootstrap result, as described below.}
\item{level}{Marginal confidence or credible level strictly between zero and one.}
\item{keep_draws}{Return raw parameter draws in addition to summaries.}
```

**Retorno**

```text
List with summary, optional draws, chain and iteration identifiers.
```

**Detalhes**

```text
Marginal equal-tail credible intervals, chain and iteration IDs. Includes fixed effects and lower triangles of residual and (if present) group covariance. Random intercepts are not retained.
```

**Exemplo R**

```r
set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = rep(1:8, each = 3), dose = rep(1:3, 8))
coda_posterior(coda_bayes(x, draws = 20, chains = 1, seed = 1))
```

Testes com chamada direta no código: `uncertainty.R`. Estado: execução pendente.

### `coda_posterior_predict()`

Joint posterior predictions

**Interface Rd**

```text
coda_posterior_predict(object, newdata = NULL, type = c("center", "predictive", "ilr_center"),
  new_group = NULL, seed = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{object}{Compatible fitted model or bootstrap result, as described below.}
\item{newdata}{Prediction metadata; NULL uses training design matrix.}
\item{type}{Population compositional center, predictive composition, or ILR center.}
\item{new_group}{Labels for new groups, required for mixed predictive draws; matching labels share a simulated random intercept.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
```

**Retorno**

```text
Numeric array with draws on first dimension; predictions share draw order.
```

**Detalhes**

```text
Returns draw x row x part array (or ILR coordinates for ilr_center). Center sets random intercept and residual to zero. Predictive includes residual noise and, for mixed models, new random intercepts shared by matching new_group labels. Existing group effects are not retained. Paired treatment contrasts should use the same posterior draws.
```

**Exemplo R**

```r
set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = rep(1:8, each = 3), dose = rep(1:3, 8))
coda_posterior_predict(coda_bayes(x, draws = 20, chains = 1, seed = 1), type = "predictive", seed = 2)
```

Testes com chamada direta no código: `uncertainty.R`. Estado: execução pendente.

### `coda_prior_sensitivity()`

Compare Bayesian prior specifications

**Interface Rd**

```text
coda_prior_sensitivity(y, data = NULL, rhs = ~1, priors, group = NULL, basis = NULL,
  total = 1, draws = 1000L, chains = 4L, warmup = 1000L,
  seed = NULL, level = 0.95)
```

**Argumentos (fonte Rd)**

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

**Retorno**

```text
List containing estimates, draws or scenario results and audit metadata.
```

**Detalhes**

```text
Fits each named prior, with no automatic selection, averaging or evidence ranking. For hierarchical fits inspect diagnostics for every scenario. Errors stop the comparison.
```

**Exemplo R**

```r
set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = rep(1:8, each = 3), dose = rep(1:3, 8))
coda_prior_sensitivity(x, priors = list(a = list(), b = list(V0 = matrix(2, 1, 1))), draws = 20, chains = 1, seed = 1)
```

Testes com chamada direta no código: `uncertainty.R`. Estado: execução pendente.

## Módulo: bootstrap

### `coda_block_bootstrap()`

Circular moving-block bootstrap

**Interface Rd**

```text
coda_block_bootstrap(x, block_length, statistic = .unc_default, data = NULL,
  B = 999L, seed = NULL, min_success = 1, keep_indices = FALSE)
```

**Argumentos (fonte Rd)**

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

**Retorno**

```text
Bootstrap object with observed statistic, replicate matrix, failure status, warnings, seed and optionally indices.
```

**Detalhes**

```text
For a single stationary ordered series, circular blocks are sampled and concatenated, truncating the last block. Not the same as resampling agricultural experimental blocks. Use whole-cluster bootstrap for independent experimental blocks. No automatic block length selection.
```

**Exemplo R**

```r
set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = rep(1:8, each = 3), dose = rep(1:3, 8))
coda_block_bootstrap(x, 3, B = 20, seed = 1)
```

Testes com chamada direta no código: `uncertainty.R`. Estado: execução pendente.

### `coda_bootstrap()`

Row and stratified compositional bootstrap

**Interface Rd**

```text
coda_bootstrap(x, statistic = .unc_default, data = NULL, B = 999L,
  strata = NULL, seed = NULL, min_success = 1, keep_indices = FALSE)
```

**Argumentos (fonte Rd)**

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

**Retorno**

```text
Bootstrap object with observed statistic, replicate matrix, failure status, warnings, seed and optionally indices.
```

**Detalhes**

```text
Row resampling is appropriate only for independent units within strata. The default statistic is the mean ILR vector, not the arithmetic mean of parts.
```

**Exemplo R**

```r
set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = rep(1:8, each = 3), dose = rep(1:3, 8))
coda_bootstrap(x, B = 20, seed = 1)
```

Testes com chamada direta no código: `uncertainty.R`. Estado: execução pendente.

### `coda_bootstrap_ci()`

Pointwise bootstrap confidence intervals

**Interface Rd**

```text
coda_bootstrap_ci(object, level = 0.95, method = c("percentile", "basic", "normal"))
```

**Argumentos (fonte Rd)**

```text
\item{object}{Compatible fitted model or bootstrap result, as described below.}
\item{level}{Marginal confidence or credible level strictly between zero and one.}
\item{method}{Interval method.}
```

**Retorno**

```text
Data frame with point estimates, bias, standard errors and pointwise interval endpoints.
```

**Detalhes**

```text
Quantile, basic or bias-corrected normal approximation, based on successful replicates. No BCa, studentized, simultaneous or compositional confidence region. Inverse-transforming marginal bounds does not construct a joint interval.
```

**Exemplo R**

```r
set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = rep(1:8, each = 3), dose = rep(1:3, 8))
coda_bootstrap_ci(coda_bootstrap(x, B = 30, seed = 1))
```

Testes com chamada direta no código: `uncertainty.R`. Estado: execução pendente.

### `coda_clustered_bootstrap()`

Whole-cluster compositional bootstrap

**Interface Rd**

```text
coda_clustered_bootstrap(x, cluster, statistic = .unc_default, data = NULL, B = 999L,
  strata = NULL, seed = NULL, min_success = 1, keep_indices = FALSE)
```

**Argumentos (fonte Rd)**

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

**Retorno**

```text
Bootstrap object with observed statistic, replicate matrix, failure status, warnings, seed and optionally indices.
```

**Detalhes**

```text
Samples independent clusters within strata, preserving all rows in each sampled cluster. Duplicate copies have distinct index$group IDs. A refit callback must use these IDs rather than merge repeated original cluster labels. Default row-weighted estimand may be inappropriate for informative cluster size.
```

**Exemplo R**

```r
set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = rep(1:8, each = 3), dose = rep(1:3, 8))
coda_clustered_bootstrap(x, d$group, B = 20, seed = 1)
```

Testes com chamada direta no código: `uncertainty.R`. Estado: execução pendente.

### `coda_parametric_bootstrap()`

Parametric compositional bootstrap

**Interface Rd**

```text
coda_parametric_bootstrap(object, x = NULL, statistic = .unc_default, B = 999L,
  seed = NULL, min_success = 1)
```

**Argumentos (fonte Rd)**

```text
\item{object}{Compatible fitted model or bootstrap result, as described below.}
\item{x}{Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling.}
\item{statistic}{Function(x, data, index) returning a finite fixed-length named numeric vector for bootstrap; for propagation, function(draw). index contains source row and resampled group IDs.}
\item{B}{Number of bootstrap or Monte Carlo repetitions, at least two.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
\item{min_success}{Minimum successful replicate fraction in (0,1]; default requires all successes.}
```

**Retorno**

```text
Bootstrap object with observed statistic, replicate matrix, failure status, warnings, seed and optionally indices.
```

**Detalhes**

```text
Supports fitted compositional distributions or independent Gaussian ILR regression. For distributions, supply original fitting rows, which cannot be independently verified from the fit; closure is to one. Regression preserves fixed covariates and the model total. Refitting within callback is required for estimator uncertainty.
```

**Exemplo R**

```r
set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = rep(1:8, each = 3), dose = rep(1:3, 8))
coda_parametric_bootstrap(coda_logistic_normal(x), x, B = 20, seed = 1)
```

Testes com chamada direta no código: `uncertainty.R`. Estado: execução pendente.

## Módulo: clustering

### `coda_cluster()`

Clustering in Aitchison geometry

**Interface Rd**

```text
coda_cluster(x, k = 2L, method = c("ward", "kmeans", "pam",
  "complete", "average"), basis = NULL, nstart = 25L,
  seed = NULL, silhouette = TRUE)
\method{plot}{agri_coda_cluster}(x, ...)
```

**Argumentos (fonte Rd)**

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

**Retorno**

```text
An agri_coda_cluster object with labels, Aitchison centers, optional silhouette, transform and backend.
```

**Detalhes**

```text
All distances are Euclidean on unscaled ILR. Reported centers are Aitchison means even for PAM; medoids remain in the backend. plot(object) draws a dendrogram for hierarchical fits.
```

**Exemplo R**

```r
set.seed(17)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
coda_cluster(x, k = 3)
```

Testes com chamada direta no código: `multivariate.R`. Estado: execução pendente.

### `coda_cluster_bootstrap()`

Bootstrap stability of clusters

**Interface Rd**

```text
coda_cluster_bootstrap(object, B = 100L, seed = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{object}{Fitted object returned by the indicated fitting function.}
  \item{B}{Number of independent resampling replicates.}
  \item{seed}{Optional integer seed; a supplied seed preserves the caller RNG state.}
```

**Retorno**

```text
Clusterwise Jaccard summaries and individual replicate status.
```

**Detalhes**

```text
IID in-bag row bootstrap, duplicates contribute to refitting but overlap uses unique sampled rows. Ambiguous duplicate assignment is a failed replicate. Not out-of-bag prediction or confidence intervals.
```

**Exemplo R**

```r
set.seed(17)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
coda_cluster_bootstrap(coda_cluster(x), B = 5, seed = 42)
```

Testes com chamada direta no código: `multivariate.R`. Estado: execução pendente.

### `coda_cluster_stability()`

Subsampling stability of clusters

**Interface Rd**

```text
coda_cluster_stability(object, B = 100L, fraction = 0.8, seed = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{object}{Fitted object returned by the indicated fitting function.}
  \item{B}{Number of independent resampling replicates.}
  \item{fraction}{Fraction of rows sampled without replacement.}
  \item{seed}{Optional integer seed; a supplied seed preserves the caller RNG state.}
```

**Retorno**

```text
Clusterwise mean Jaccard overlap, empirical quantiles, valid counts, replicate matrix and failure reasons.
```

**Detalhes**

```text
IID subsampling of rows, matching each original cluster to its best resampled cluster on common observations. Matching is not one-to-one. Quantiles are descriptive, not confidence intervals. Not appropriate for dependent units without redesigned sampling.
```

**Exemplo R**

```r
set.seed(17)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
coda_cluster_stability(coda_cluster(x), B = 5, seed = 42)
```

Testes com chamada direta no código: `multivariate.R`. Estado: execução pendente.

### `coda_mixture()`

Logistic-normal mixture clustering

**Interface Rd**

```text
coda_mixture(x, G = 1:3, basis = NULL,
  modelNames = c("EII", "VII"), seed = NULL)
\method{predict}{agri_coda_mixture}(object, newdata, ...)
```

**Argumentos (fonte Rd)**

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

**Retorno**

```text
An agri_coda_mixture object with labels, posterior membership, uncertainty, BIC, transform and backend.
```

**Detalhes**

```text
Requires mclust. Gaussian mixtures in ILR imply logistic-normal mixtures on the simplex. BIC compares candidate models on the same coordinate data. Mixtures are not evidence of distinct biological populations. Singular fits may fail. Predict on new positive compositions using predict.
```

**Exemplo R**

```r
set.seed(17)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
if (requireNamespace("mclust", quietly = TRUE)) coda_mixture(x, G = 1:2, seed = 42)
```

Testes com chamada direta no código: `multivariate.R`. Estado: execução pendente.

## Módulo: comparison

### `coda_isometry()`

Compare coordinate distance geometry

**Interface Rd**

```text
coda_isometry(reference, candidate)
```

**Argumentos (fonte Rd)**

```text
\item{reference}{Finite reference coordinates with at least three rows.}
  \item{candidate}{Matched candidate coordinates.}
```

**Retorno**

```text
Scale, rescaled stress, unscaled error, maximum absolute error, Pearson distance correlation and Procrustes correlation.
```

**Detalhes**

```text
Zero rescaled stress only indicates equality up to scale. Unscaled error is needed to assess exact isometry.
```

**Exemplo R**

```r
x <- cbind(1:4,c(1,3,2,5))
coda_isometry(x,x*2)
```

Testes com chamada direta no código: `advanced.R`. Estado: execução pendente.

### `coda_procrustes()`

Symmetric Procrustes geometry comparison

**Interface Rd**

```text
coda_procrustes(reference, candidate)
```

**Argumentos (fonte Rd)**

```text
\item{reference}{Finite coordinate matrix with at least three rows.}
  \item{candidate}{Matched coordinate matrix with identical row order and names.}
```

**Retorno**

```text
List with Procrustes correlation, squared residual, rotation and normalized fitted configurations.
```

**Detalhes**

```text
Centers configurations, normalizes Frobenius norms, zero-pads unequal dimensions and uses SVD. Descriptive; no permutation inference.
```

**Exemplo R**

```r
x <- cbind(1:4,c(1,3,2,5))
coda_procrustes(x,x*2)
```

Testes com chamada direta no código: `coverage-gaps.R`. Estado: execução pendente.

### `coda_select_alr()`

Rank candidate ALR denominators

**Interface Rd**

```text
coda_select_alr(x)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Strictly positive compositions with at least three rows and nonconstant geometry.}
```

**Retorno**

```text
Best denominator and ranking.
```

**Detalhes**

```text
Minimizes rescaled distance stress against ordinary Aitchison geometry; ties use Procrustes and denominator log variance. In-sample descriptive selection only.
```

**Exemplo R**

```r
coda_select_alr(rbind(c(1,2,3),c(2,3,1),c(4,2,3)))
```

Testes com chamada direta no código: `advanced.R`. Estado: execução pendente.

### `coda_transform_benchmark()`

Compare candidate compositional transformations

**Interface Rd**

```text
coda_transform_benchmark(x, methods = c("ilr","clr","alr","alpha","chipower"),
  powers = c(0.25,0.5,1), weights = NULL, reference = NULL, denominator = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Compositions, possibly containing zeros.}
  \item{methods}{Unique supported method names.}
  \item{powers}{Distinct candidate powers for alpha and ChiPower.}
  \item{weights}{Named positive part weights for weighted methods.}
  \item{reference}{Matched positive reference; mandatory if x contains zeros.}
  \item{denominator}{ALR reference name; selected on positive inputs if NULL.}
```

**Retorno**

```text
Ranking with per-candidate status, fitted transforms, and reference description.
```

**Detalhes**

```text
In-sample descriptive comparison. Errors are retained; no silent imputation or predictive selection. Weighted CLR uses the weighted metric.
```

**Exemplo R**

```r
x <- rbind(c(1,2,3),c(2,3,1),c(4,2,3))
coda_transform_benchmark(x)$ranking
```

Testes com chamada direta no código: `advanced.R`. Estado: execução pendente.

## Módulo: complete-mixtures

### `coda_allometry()`

Descriptive loglinear size-shape allometry

**Interface Rd**

```text
coda_allometry(x, basis = NULL, total = 1)
\method{predict}{agri_coda_allometry}(object, newdata, ...)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{basis}{Named orthonormal ILR basis or NULL for default Helmert.}
  \item{total}{Positive closure total.}
  \item{object}{Fitted object of the corresponding class.}
  \item{newdata}{New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate.}
  \item{...}{Additional graphics or prediction arguments.}
```

**Retorno**

```text
Coefficients, residuals and shape slopes; predict returns relative shape.
```

**Detalhes**

```text
Regresses ILR shape on log geometric mean size; log measurement slopes sum to D. No causal or errors-in-variables interpretation.
```

**Exemplo R**

```r
set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
f <- coda_allometry(x)
predict(f, c(1, 2))
```

Testes com chamada direta no código: `extensions.R`. Estado: execução pendente.

### `coda_complete_analysis()`

Hellinger analysis of complete compositions

**Interface Rd**

```text
coda_complete_analysis(x, complete = FALSE)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{complete}{TRUE explicitly declares exhaustive mutually exclusive parts.}
```

**Retorno**

```text
Arithmetic mean, Hellinger distance and PCA of square-root proportions.
```

**Detalhes**

```text
Requires explicit declaration of mutually exclusive exhaustive parts. Square-root proportions permit zeros; Hellinger distance is Euclidean distance between square roots divided by sqrt(2). Not subcomposition-invariant.
```

**Exemplo R**

```r
set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
coda_complete_analysis(x, complete = TRUE)$arithmetic_center
```

Testes com chamada direta no código: `extensions.R`. Estado: execução pendente.

### `coda_mixture_design()`

Simplex-lattice mixture candidate design

**Interface Rd**

```text
coda_mixture_design(parts, degree = 2, lower = NULL, upper = NULL, max_points = 100000)
```

**Argumentos (fonte Rd)**

```text
\item{parts}{Unique names for 2 to 50 mixture components.}
  \item{degree}{Positive lattice degree; regression supports degree one or two.}
  \item{lower}{Optional lower proportion bounds, in part order.}
  \item{upper}{Optional upper proportion bounds, in part order.}
  \item{max_points}{Maximum number of unfiltered lattice points (at most one million).}
```

**Retorno**

```text
Matrix of feasible candidate proportions.
```

**Detalhes**

```text
Enumerates integer compositions of degree divided by degree and applies component bounds. Boundary zeros are allowed. Grid is not a randomized design or optimal design.
```

**Exemplo R**

```r
coda_mixture_design(c("A", "B", "C"), degree = 2)
```

Testes com chamada direta no código: `extensions.R`. Estado: execução pendente.

### `coda_mixture_regression()`

Scheffe linear and quadratic mixture regression

**Interface Rd**

```text
coda_mixture_regression(x, y, degree = 2)
\method{predict}{agri_coda_mixture_reg}(object, newdata, ...)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{y}{Finite continuous response vector aligned to the rows.}
  \item{degree}{Positive lattice degree; regression supports degree one or two.}
  \item{object}{Fitted object of the corresponding class.}
  \item{newdata}{New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate.}
  \item{...}{Additional graphics or prediction arguments.}
```

**Retorno**

```text
Fitted regression with coefficients, residuals and predict method.
```

**Detalhes**

```text
No intercept; linear parts and optional pairwise products. Requires proportions summing to one and full rank. Saturated designs have no residual variance estimate.
```

**Exemplo R**

```r
g <- coda_mixture_design(c("A", "B", "C"), degree = 4)
y <- g[, 1] + 2*g[, 2] + 3*g[, 3] + g[, 1]*g[, 2]
coda_mixture_regression(g, y)$coefficients
```

Testes com chamada direta no código: `extensions.R`. Estado: execução pendente.

### `coda_optimize()`

Optimize a mixture over a finite candidate set

**Interface Rd**

```text
coda_optimize(object, candidates, direction = c("max", "min"))
```

**Argumentos (fonte Rd)**

```text
\item{object}{Fitted object of the corresponding class.}
  \item{candidates}{Matrix of feasible mixture proportions to evaluate.}
  \item{direction}{Maximize or minimize fitted response.}
```

**Retorno**

```text
Selected composition, value, ties and all candidate values.
```

**Detalhes**

```text
Evaluates fitted response on supplied feasible candidates. No continuous global optimality guarantee or uncertainty adjustment.
```

**Exemplo R**

```r
g <- coda_mixture_design(c("A", "B", "C"), degree = 4)
y <- g[, 1] + 2*g[, 2] + 3*g[, 3] + g[, 1]*g[, 2]
coda_optimize(coda_mixture_regression(g,y), g)$composition
```

Testes com chamada direta no código: `extensions.R`. Estado: execução pendente.

### `coda_pareto()`

Finite-candidate Pareto nondominance

**Interface Rd**

```text
coda_pareto(objectives, directions)
```

**Argumentos (fonte Rd)**

```text
\item{objectives}{Finite numeric matrix of objective values; rows are candidates.}
  \item{directions}{Character vector of max/min directions, one per objective.}
```

**Retorno**

```text
Indices, logical flags and nondominated objective matrix.
```

**Detalhes**

```text
Retains candidates not weakly dominated with at least one strict improvement; ties retained. Quadratic search, maximum 10000 candidates.
```

**Exemplo R**

```r
coda_pareto(rbind(c(1, 2), c(2, 1), c(1, 1)), c("max", "max"))$index
```

Testes com chamada direta no código: `extensions.R`. Estado: execução pendente.

### `coda_size_shape()`

Geometric mean size and logratio shape

**Interface Rd**

```text
coda_size_shape(x, basis = NULL, total = 1)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{basis}{Named orthonormal ILR basis or NULL for default Helmert.}
  \item{total}{Positive closure total.}
```

**Retorno**

```text
Size, log size, shape, ILR and basis.
```

**Detalhes**

```text
Positive commensurable linear measurements. Geometric mean size and relative shape separated; not landmark-based shape analysis.
```

**Exemplo R**

```r
set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
coda_size_shape(x)$size
```

Testes com chamada direta no código: `extensions.R`. Estado: execução pendente.

### `coda_total_relative()`

Separate total magnitude from relative composition

**Interface Rd**

```text
coda_total_relative(x, measured_total = NULL, total = 1)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{measured_total}{Optional positive measured total for each observation.}
  \item{total}{Positive closure total.}
```

**Retorno**

```text
Composition, observed sum, total, log total, reconstructed amounts and provenance.
```

**Detalhes**

```text
Measured total is optional. Sum of supplied parts is not automatically a physical absolute total. Absolute reconstructed quantities require a total corresponding to the same measured whole.
```

**Exemplo R**

```r
set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
coda_total_relative(x)$source
```

Testes com chamada direta no código: `extensions.R`. Estado: execução pendente.

## Módulo: data

### `coda_audit()`

Audit compositional input

**Interface Rd**

```text
coda_audit(x)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix, vector, numeric data frame or compositional object.}
```

**Retorno**

```text
A list with counts of missing, infinite, negative and zero values, original totals and logratio readiness.
```

**Detalhes**

```text
Inspects observed data, not closed values, for a compositional object. Does not infer the mechanism of zeros or verify scientific suitability.
```

**Exemplo R**

```r
coda_audit(rbind(c(3, 0, 7), c(2, NA, 8)))
```

Testes com chamada direta no código: `advanced.R;core.R`. Estado: execução pendente.

### `coda_close()`

Close a composition

**Interface Rd**

```text
coda_close(x, total = 1)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Nonnegative finite numeric input or compositional object.}
  \item{total}{Positive closure constant.}
```

**Retorno**

```text
Matrix with rows summing to total, up to floating point rounding.
```

**Detalhes**

```text
Rows are scaled by their maxima before normalization. All-zero rows and unrepresentable underflow are rejected.
```

**Exemplo R**

```r
coda_close(c(sand = 50, silt = 30, clay = 20))
```

Testes com chamada direta no código: `advanced.R;core.R;coverage-gaps.R;extensions.R`. Estado: execução pendente.

### `coda_data()`

Construct a compositional data object

**Interface Rd**

```text
coda_data(data, parts = NULL, units = NULL, total = 1)
```

**Argumentos (fonte Rd)**

```text
\item{data}{Numeric matrix, named numeric vector or data frame.}
  \item{parts}{Character vector of selected part columns; other columns are retained as metadata.}
  \item{units}{Optional common physical unit; no conversion is performed.}
  \item{total}{Positive closure constant.}
```

**Retorno**

```text
An S3 agri_coda_data list containing original measurements, original totals, closed composition, part names, metadata and audit information.
```

**Detalhes**

```text
Preserves the measured scale before closure. Nonnegative finite values and at least two parts are required. Missing values and all-zero rows are rejected. Zeros are retained, not imputed. Units and scientific relevance of ratios must be established by the user.
```

**Exemplo R**

```r
x <- coda_data(data.frame(site = c("A", "B"), sand = c(50, 40),
  silt = c(30, 35), clay = c(20, 25)),
  parts = c("sand", "silt", "clay"), units = "\%", total = 100)
print(x)
```

Testes com chamada direta no código: `core.R`. Estado: execução pendente.

### `coda_zero_audit()`

Locate zeros without replacement

**Interface Rd**

```text
coda_zero_audit(x)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric input or compositional object.}
```

**Retorno**

```text
A list with counts by part and row, positions and explicit unknown mechanism.
```

**Detalhes**

```text
Zeros are not replaced. Distinguishing structural absence, sampling and censoring requires scientific metadata.
```

**Exemplo R**

```r
coda_zero_audit(rbind(c(2, 0, 8), c(1, 3, 6)))
```

Testes com chamada direta no código: `core.R`. Estado: execução pendente.

## Módulo: distributions

### `coda_density()`

Evaluate fitted compositional density

**Interface Rd**

```text
coda_density(object, x, log = FALSE)
```

**Argumentos (fonte Rd)**

```text
\item{object}{Fitted logistic-normal or Dirichlet distribution.}
  \item{x}{Positive compositions in fitted part order.}
  \item{log}{Logical; return log density when TRUE.}
```

**Retorno**

```text
Numeric vector of densities or log densities.
```

**Detalhes**

```text
Input is closed to one. Density is with respect to Lebesgue measure in first D-1 proportions; logistic-normal includes Jacobian 1/(sqrt(D) times product of proportions).
```

**Exemplo R**

```r
x <- rbind(c(1,2,3),c(2,3,1),c(4,2,3))
coda_density(coda_logistic_normal(x,.1),x,TRUE)
```

Testes com chamada direta no código: `advanced.R`. Estado: execução pendente.

### `coda_dirichlet()`

Fit a Dirichlet distribution by maximum likelihood

**Interface Rd**

```text
coda_dirichlet(x, maxit = 1000L)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Strictly positive nonconstant compositions.}
  \item{maxit}{Positive integer maximum optimizer iterations.}
```

**Retorno**

```text
agri_coda_distribution object with concentration parameters, mean and log likelihood.
```

**Detalhes**

```text
Optimizes log concentrations with numerical bounds and verifies convergence and score. No zeros or covariates; no confidence intervals in this release.
```

**Exemplo R**

```r
x <- rbind(c(1,2,3),c(2,3,1),c(4,2,3),c(3,1,5))
coda_dirichlet(x)
```

Testes com chamada direta no código: `advanced.R`. Estado: execução pendente.

### `coda_logistic_normal()`

Fit a logistic-normal composition distribution

**Interface Rd**

```text
coda_logistic_normal(x, shrinkage = 0)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Strictly positive compositions.}
  \item{shrinkage}{Fixed covariance shrinkage toward scalar identity in [0,1].}
```

**Retorno**

```text
agri_coda_distribution object with fitted ILR mean and covariance.
```

**Detalhes**

```text
Uses maximum-likelihood covariance divided by n, then optional shrinkage. Singular fits fail unless regularization makes the covariance positive definite.
```

**Exemplo R**

```r
x <- rbind(c(1,2,3),c(2,3,1),c(4,2,3))
coda_logistic_normal(x,.1)
```

Testes com chamada direta no código: `advanced.R;uncertainty.R`. Estado: execução pendente.

### `coda_outliers()`

Exploratory compositional outlier flags

**Interface Rd**

```text
coda_outliers(x, probability = 0.975, shrinkage = 0,
  method = c("classical","mcd"))
```

**Argumentos (fonte Rd)**

```text
\item{x}{Positive compositions.}
  \item{probability}{Chi-square reference probability strictly between zero and one.}
  \item{shrinkage}{Fixed covariance shrinkage for classical method only.}
  \item{method}{Classical or optional MASS MCD.}
```

**Retorno**

```text
Squared distances, flags, cutoff, degrees of freedom and interpretation.
```

**Detalhes**

```text
Exploratory in-sample flags, not calibrated hypothesis tests. MCD requires optional MASS. No observations removed.
```

**Exemplo R**

```r
x <- rbind(c(1,2,3),c(2,3,1),c(4,2,3))
coda_outliers(x,shrinkage=.1)
```

Testes com chamada direta no código: `advanced.R`. Estado: execução pendente.

### `coda_simulate()`

Generate compositions from a fitted distribution

**Interface Rd**

```text
coda_simulate(object, n = 100L, total = 1)
```

**Argumentos (fonte Rd)**

```text
\item{object}{Fitted distribution.}
  \item{n}{Positive integer number of samples.}
  \item{total}{Closure constant.}
```

**Retorno**

```text
Simulated composition matrix.
```

**Detalhes**

```text
Uses current R RNG state; set.seed explicitly for reproducibility. Fails on unrepresentable values rather than adding pseudocounts.
```

**Exemplo R**

```r
x <- rbind(c(1,2,3),c(2,3,1),c(4,2,3))
set.seed(1)
coda_simulate(coda_logistic_normal(x,.1),5)
```

Testes com chamada direta no código: `advanced.R`. Estado: execução pendente.

## Módulo: experiment

### `coda_anova()`

Analysis of variance or deviance for compositional models

**Interface Rd**

```text
coda_anova(object, test = c("Pillai", "Wilks", "Hotelling-Lawley", "Roy"))
```

**Argumentos (fonte Rd)**

```text
\item{object}{Fitted object of the class required by this function.}
  \item{test}{Multivariate test statistic; Pillai by default.}
```

**Retorno**

```text
List with test table or coordinate-specific tables.
```

**Detalhes**

```text
Fixed independent models use sequential tests; coordinate-wise mixed models use approximate marginal F with Holm adjustment across non-intercept terms and coordinates. No joint mixed inference.
```

**Exemplo R**

```r
set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
m <- coda_logistic_regression(x, d, ~group)
coda_anova(m)
```

Testes com chamada direta no código: `regression.R`. Estado: execução pendente.

### `coda_design()`

Specify and validate an agricultural experimental design

**Interface Rd**

```text
coda_design(data, type = c("DIC", "DBC", "DQL", "factorial", "splitplot", "repeated"), treatment, unit, block = NULL, row = NULL, column = NULL, wholeplot = NULL, time = NULL)
```

**Argumentos (fonte Rd)**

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

**Retorno**

```text
agri_coda_design containing metadata, validated factors and explicit formulas.
```

**Detalhes**

```text
DIC requires replication; DBC and DQL require complete layouts; blocked factorial requires complete cells once per block. Splitplot requires globally unique wholeplot identifiers with a complete subplot factorial. Repeated design requires integer time indices, constant treatment within unit and replicated units per treatment. Layout checks do not prove randomization.
```

**Exemplo R**

```r
set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
coda_design(d, "DIC", "group", "id")
```

Testes com chamada direta no código: `regression.R`. Estado: execução pendente.

### `coda_experiment()`

Fit a model respecting the specified experimental design

**Interface Rd**

```text
coda_experiment(y, design, basis = NULL, total = 1)
```

**Argumentos (fonte Rd)**

```text
\item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{design}{Validated agri_coda_design object.}
  \item{basis}{Named orthonormal ILR basis, or NULL for default Helmert basis.}
  \item{total}{Positive closure total for returned compositions.}
```

**Retorno**

```text
Joint agri_coda_response for fixed designs or agri_coda_mixed for splitplot and repeated.
```

**Detalhes**

```text
Fixed-effects designs fit Gaussian ILR errors jointly; mixed designs fit coordinate-wise. No silent simplification of strata.
```

**Exemplo R**

```r
set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
s <- coda_design(d, "DIC", "group", "id")
m <- coda_experiment(x, s)
coda_anova(m)
```

Testes com chamada direta no código: `regression.R`. Estado: execução pendente.

### `coda_manova()`

Joint tests for multivariate linear models

**Interface Rd**

```text
coda_manova(object, test = c("Pillai", "Wilks", "Hotelling-Lawley", "Roy"))
```

**Argumentos (fonte Rd)**

```text
\item{object}{Fitted object of the class required by this function.}
  \item{test}{Multivariate test statistic; Pillai by default.}
```

**Retorno**

```text
List with sequential test table and test description.
```

**Detalhes**

```text
Joint independent Gaussian ILR model only. Type I tests are order dependent in nonorthogonal designs. Two-part responses use ordinary F. Coordinate-wise mixed models are refused.
```

**Exemplo R**

```r
set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
m <- coda_logistic_regression(x, d, ~group)
coda_manova(m)
```

Testes com chamada direta no código: `regression.R`. Estado: execução pendente.

### `coda_mixed()`

Coordinate-wise Gaussian mixed models

**Interface Rd**

```text
coda_mixed(y, data, rhs, random, correlation = NULL, basis = NULL, total = 1, method = c("REML", "ML"))
\method{predict}{agri_coda_mixed}(object, newdata, type = c("center", "ilr"), ...)
```

**Argumentos (fonte Rd)**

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

**Retorno**

```text
agri_coda_mixed with one nlme lme backend per ILR coordinate.
```

**Detalhes**

```text
Separate fits do not model cross-coordinate residual or random-effect covariance. Estimates and tests may depend on basis. No joint MANOVA or global contrasts. Correlation is an optional AR1 formula; prediction uses fixed effects only. Inspect convergence and grouping.
```

**Exemplo R**

```r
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

Testes com chamada direta no código: `coverage-gaps.R`. Estado: execução pendente.

## Módulo: geometry

### `coda_center()`

Aitchison center

**Interface Rd**

```text
coda_center(x, total = 1)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Strictly positive numeric input or compositional object.}
  \item{total}{Positive closure constant.}
```

**Retorno**

```text
Named numeric vector.
```

**Detalhes**

```text
Closed componentwise geometric means, not arithmetic mean proportions.
```

**Exemplo R**

```r
coda_center(rbind(c(2, 3, 5), c(4, 3, 3)))
```

Testes com chamada direta no código: `core.R`. Estado: execução pendente.

### `coda_clr()`

Centered logratio coordinates

**Interface Rd**

```text
coda_clr(x)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Strictly positive finite numeric input or compositional object.}
```

**Retorno**

```text
Matrix of CLR coordinates.
```

**Detalhes**

```text
Subtracts each row mean of log parts. The coordinate sum is zero; the covariance is singular.
```

**Exemplo R**

```r
coda_clr(c(A = 2, B = 3, C = 5))
```

Testes com chamada direta no código: `advanced.R;core.R;extensions.R;multivariate.R`. Estado: execução pendente.

### `coda_clr_inv()`

Inverse centered logratio

**Interface Rd**

```text
coda_clr_inv(z, total = 1, tol = 1e-8)
```

**Argumentos (fonte Rd)**

```text
\item{z}{Numeric CLR matrix or vector with zero-sum rows.}
  \item{total}{Positive closure constant.}
  \item{tol}{Relative tolerance for zero-sum constraint.}
```

**Retorno**

```text
Positive closed matrix.
```

**Detalhes**

```text
Uses a stabilized exponential normalization. Invalid coordinates and unrepresentable numerical ranges are rejected.
```

**Exemplo R**

```r
z <- coda_clr(c(A = 2, B = 3, C = 5))
coda_clr_inv(z)
```

Testes com chamada direta no código: `core.R`. Estado: execução pendente.

### `coda_dist()`

Aitchison distance

**Interface Rd**

```text
coda_dist(x)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Strictly positive numeric input or compositional object.}
```

**Retorno**

```text
An object of class dist.
```

**Detalhes**

```text
Euclidean distances in CLR coordinates equal Aitchison distances.
```

**Exemplo R**

```r
coda_dist(rbind(c(2, 3, 5), c(4, 3, 3)))
```

Testes com chamada direta no código: `advanced.R;core.R;multivariate.R`. Estado: execução pendente.

### `coda_perturb()`

Aitchison perturbation

**Interface Rd**

```text
coda_perturb(x, y, total = 1)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Strictly positive numeric input.}
  \item{y}{Positive input with identical part names and order; one row or matching rows.}
  \item{total}{Positive closure constant.}
```

**Retorno**

```text
Closed matrix of elementwise products.
```

**Detalhes**

```text
Computed in log space. A single row of y may be applied to all rows of x; multirow inputs require matching row names.
```

**Exemplo R**

```r
coda_perturb(c(A = 2, B = 3, C = 5), c(A = 1, B = 2, C = 1))
```

Testes com chamada direta no código: `core.R`. Estado: execução pendente.

### `coda_power()`

Aitchison powering

**Interface Rd**

```text
coda_power(x, alpha, total = 1)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Strictly positive numeric input.}
  \item{alpha}{Finite real scalar exponent.}
  \item{total}{Positive closure constant.}
```

**Retorno**

```text
Closed matrix of component powers.
```

**Detalhes**

```text
Computed using scaled CLR coordinates, with stabilized inversion.
```

**Exemplo R**

```r
coda_power(c(A = 2, B = 3, C = 5), 0.5)
```

Testes com chamada direta no código: `core.R`. Estado: execução pendente.

### `coda_subcomposition()`

Extract a subcomposition

**Interface Rd**

```text
coda_subcomposition(x, parts, total = 1)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Nonnegative finite numeric input or compositional object.}
  \item{parts}{At least two distinct observed part names, in desired order.}
  \item{total}{Positive closure constant.}
```

**Retorno**

```text
Closed numeric matrix of selected parts.
```

**Detalhes**

```text
Subcomposition uses selected parts only. All-zero selected rows are rejected.
```

**Exemplo R**

```r
coda_subcomposition(c(A = 2, B = 3, C = 5), c("A", "C"))
```

Testes com chamada direta no código: `core.R`. Estado: execução pendente.

### `coda_total_variation()`

Total compositional variation

**Interface Rd**

```text
coda_total_variation(x)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Strictly positive numeric input with at least two observations.}
```

**Retorno**

```text
Scalar total sample variation.
```

**Detalhes**

```text
Equals the trace of the CLR covariance and the sum of the variation matrix divided by twice the number of parts.
```

**Exemplo R**

```r
coda_total_variation(rbind(c(2, 3, 5), c(4, 3, 3)))
```

Testes com chamada direta no código: `core.R;multivariate.R`. Estado: execução pendente.

### `coda_variation()`

Logratio variation matrix

**Interface Rd**

```text
coda_variation(x)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Strictly positive numeric input with at least two observations.}
```

**Retorno**

```text
Symmetric matrix of sample variances of pairwise logratios.
```

**Detalhes**

```text
The diagonal is zero. Sample variances use n-1.
```

**Exemplo R**

```r
coda_variation(rbind(c(2, 3, 5), c(4, 3, 3)))
```

Testes com chamada direta no código: `core.R;multivariate.R`. Estado: execução pendente.

## Módulo: inference

### `coda_contrasts()`

Joint compositional contrasts

**Interface Rd**

```text
coda_contrasts(object, contrasts = NULL, adjust = "holm", level = 0.95)
```

**Argumentos (fonte Rd)**

```text
\item{object}{Fitted object of the class required by this function.}
  \item{contrasts}{Numeric contrast matrix with named columns matching groups and zero-sum rows, or NULL for all pairs.}
  \item{adjust}{Method passed to p.adjust for global contrast tests.}
  \item{level}{Pointwise confidence level between zero and one.}
```

**Retorno**

```text
List with global F tests, adjusted p-values, Aitchison distances, CLR differences, perturbation compositions and pointwise ILR intervals.
```

**Detalhes**

```text
Uses rank-one multivariate general linear hypotheses (Hotelling-type F). Independent Gaussian errors and full covariance assumed. Pairwise contrasts default; custom named zero-sum rows accepted. Multiplicity adjustment applies to global p-values, not intervals.
```

**Exemplo R**

```r
set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
m <- coda_logistic_regression(x, d, ~group)
coda_contrasts(coda_emmeans(m, d, group = d$group))
```

Testes com chamada direta no código: `regression.R`. Estado: execução pendente.

### `coda_effect_size()`

Aitchison effect size between compositions

**Interface Rd**

```text
coda_effect_size(x, y)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Positive named composition rows, except where the fitted function explicitly allows zeros.}
  \item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
```

**Retorno**

```text
List with distances, CLR differences, centered relative changes and unit-closed perturbations.
```

**Detalhes**

```text
Aligned strictly positive compositions. Distance is a magnitude, not a signed or causal effect. Relative change is centered by geometric mean; it is not raw partwise fold change.
```

**Exemplo R**

```r
set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
coda_effect_size(x[1:2, ], x[3:4, ])
```

Testes com chamada direta no código: `regression.R`. Estado: execução pendente.

### `coda_emmeans()`

Adjusted compositional centers on an explicit reference grid

**Interface Rd**

```text
coda_emmeans(object, grid, group = NULL, weights = NULL, level = 0.95)
```

**Argumentos (fonte Rd)**

```text
\item{object}{Fitted object of the class required by this function.}
  \item{grid}{Explicit metadata reference grid with valid factor levels.}
  \item{group}{Group labels for averaging grid rows, or NULL for a single center.}
  \item{weights}{Nonnegative weights per reference row, normalized within group.}
  \item{level}{Pointwise confidence level between zero and one.}
```

**Retorno**

```text
agri_coda_emmeans with centers, ILR means, contrast design rows and covariance/pointwise ILR intervals.
```

**Detalhes**

```text
Only for joint independent Gaussian ILR model. Grid and scientific weights must be supplied; equal weights within group by default. Inverse averaged linear predictor is not arithmetic mean. Intervals are coordinate-wise, not simultaneous simplex regions.
```

**Exemplo R**

```r
set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
m <- coda_logistic_regression(x, d, ~group)
coda_emmeans(m, d, group = d$group)
```

Testes com chamada direta no código: `regression.R`. Estado: execução pendente.

### `coda_model_compare()`

Compare nested compositional linear models

**Interface Rd**

```text
coda_model_compare(reduced, full, test = c("Pillai", "Wilks", "Hotelling-Lawley", "Roy"))
```

**Argumentos (fonte Rd)**

```text
\item{reduced}{Reduced fitted logistic-normal linear model.}
  \item{full}{Full fitted logistic-normal linear model.}
  \item{test}{Multivariate test statistic; Pillai by default.}
```

**Retorno**

```text
List with nested F or multivariate test.
```

**Detalhes**

```text
Only joint Gaussian ILR fixed models with identical data, response and basis. Reduced design must be strictly nested. No cross-family AIC or REML comparison.
```

**Exemplo R**

```r
set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
a <- coda_logistic_regression(x, d, ~1)
b <- coda_logistic_regression(x, d, ~group)
coda_model_compare(a, b)
```

Testes com chamada direta no código: `regression.R`. Estado: execução pendente.

### `coda_model_diagnostics()`

Exploratory model diagnostics

**Interface Rd**

```text
coda_model_diagnostics(object)
```

**Argumentos (fonte Rd)**

```text
\item{object}{Fitted object of the class required by this function.}
```

**Retorno**

```text
List with residuals and applicable marginal tests, leverage, distance or dispersion diagnostics.
```

**Detalhes**

```text
Shapiro tests are marginal, adjusted by Holm; they do not establish joint normality. GLM uses Pearson dispersion, not Shapiro tests. Mixed-model covariance and convergence require backend inspection.
```

**Exemplo R**

```r
set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
m <- coda_logistic_regression(x, d, ~group)
coda_model_diagnostics(m)
```

Testes com chamada direta no código: `regression.R`. Estado: execução pendente.

### `coda_relevance()`

Assess point-estimate agronomic relevance

**Interface Rd**

```text
coda_relevance(x, y, threshold)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Positive named composition rows, except where the fitted function explicitly allows zeros.}
  \item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{threshold}{Positive pre-specified Aitchison distance threshold.}
```

**Retorno**

```text
List with distances, supplied threshold and indicators.
```

**Detalhes**

```text
Threshold must be scientifically justified and specified before analysis. No uncertainty, equivalence claim or causal interpretation.
```

**Exemplo R**

```r
set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
coda_relevance(x[1:2, ], x[3:4, ], threshold = 0.5)
```

Testes com chamada direta no código: `regression.R`. Estado: execução pendente.

### `coda_residuals()`

Extract model residuals

**Interface Rd**

```text
coda_residuals(object)
```

**Argumentos (fonte Rd)**

```text
\item{object}{Fitted object of the class required by this function.}
```

**Retorno**

```text
Numeric vector or matrix of model residuals.
```

**Detalhes**

```text
Raw ILR residuals for joint Gaussian model, normalized coordinate residuals for nlme, backend default for scalar lm/glm. Dirichlet/count residuals not standardized here.
```

**Exemplo R**

```r
set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
m <- coda_logistic_regression(x, d, ~group)
head(coda_residuals(m))
```

Testes com chamada direta no código: `regression.R`. Estado: execução pendente.

## Módulo: learning

### `coda_feature_importance()`

Held-out pivot logratio permutation importance

**Interface Rd**

```text
coda_feature_importance(object,
  x,
  y,
  B=30L,
  seed=123L)
```

**Argumentos (fonte Rd)**

```text
\item{object}{Fitted agriCoDA model or omics object appropriate to the function.}
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{B}{Number of repeated resamples or permutations (at least two).}
  \item{seed}{Integer seed, or NULL to use current RNG state.}
```

**Retorno**

```text
Table of loss increases and permutation draws.
```

**Detalhes**

```text
Positive raw holdout data only, row exchangeability required. Permutes one normalized pivot direction, preserving the orthogonal logratio complement. Does not isolate an absolute part effect or establish causality. Binary evaluation requires both classes.
```

**Exemplo R**

```r
set.seed(606)
x <- matrix(exp(rnorm(90)),30,3,
            dimnames=list(NULL,c("A","B","C")))
y <- log(x[,"A"]/x[,"B"])+rnorm(30)/3
m <- coda_ml(x[1:20,],y[1:20]); coda_feature_importance(m,x[21:30,],y[21:30],B=3)
```

Testes com chamada direta no código: `learning.R`. Estado: execução pendente.

### `coda_grouped_cv()`

Construct independent-group cross-validation folds

**Interface Rd**

```text
coda_grouped_cv(n,
  group=NULL,
  k=5L,
  seed=123L)
```

**Argumentos (fonte Rd)**

```text
\item{n}{Number of observations.}
  \item{group}{Row-aligned independent group identifiers; NULL means individual rows for resampling. For differential analysis, two group labels.}
  \item{k}{Number of folds or clusters, depending on function.}
  \item{seed}{Integer seed, or NULL to use current RNG state.}
```

**Retorno**

```text
List of train/test index pairs.
```

**Detalhes**

```text
Random tie order followed by size-balanced greedy assignment of whole groups. No outcome stratification; binary training folds need both classes.
```

**Exemplo R**

```r
set.seed(606)
x <- matrix(exp(rnorm(90)),30,3,
            dimnames=list(NULL,c("A","B","C")))
y <- log(x[,"A"]/x[,"B"])+rnorm(30)/3
coda_grouped_cv(nrow(x),rep(1:10,each=3),k=3)
```

Testes com chamada direta no código: `learning.R`. Estado: execução pendente.

### `coda_ml()`

Fit a frozen compositional learning workflow

**Interface Rd**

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

**Argumentos (fonte Rd)**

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

**Retorno**

```text
An agri_coda_ml model with training recipe and fitted engine.
```

**Detalhes**

```text
Ridge supports Gaussian and binary outcomes; direct logcontrast and balance are Gaussian only. Ranger, xgboost, e1071 optional. Parameters: ridge lambda; logcontrast lambda, alpha, tol, maxit; balance max_size, complexity, allowed_numerator, allowed_denominator, max_candidates; forest num.trees, mtry, min.node.size, max.depth; boosting nrounds, max_depth, eta, min_child_weight, subsample, colsample_bytree, lambda, alpha; SVM cost, gamma, epsilon, kernel. No external preprocessing or built-in tuning. Predict on original raw parts.
```

**Exemplo R**

```r
set.seed(606)
x <- matrix(exp(rnorm(90)),30,3,
            dimnames=list(NULL,c("A","B","C")))
y <- log(x[,"A"]/x[,"B"])+rnorm(30)/3
m <- coda_ml(x,y); predict(m,x[1:2,,drop=FALSE])
```

Testes com chamada direta no código: `learning.R`. Estado: execução pendente.

### `coda_ml_unsupervised()`

Exploratory compositional PCA and clustering

**Interface Rd**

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

**Argumentos (fonte Rd)**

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

**Retorno**

```text
A list containing PCA, cluster and recipe.
```

**Detalhes**

```text
Exploratory whole-data fit using positive prepared parts. Does not evaluate predictive performance or cluster stability automatically.
```

**Exemplo R**

```r
set.seed(606)
x <- matrix(exp(rnorm(90)),30,3,
            dimnames=list(NULL,c("A","B","C")))
y <- log(x[,"A"]/x[,"B"])+rnorm(30)/3
coda_ml_unsupervised(x,k=2)
```

Testes com chamada direta no código: `learning.R`. Estado: execução pendente.

### `coda_model_explain()`

Relative multiplicative prediction scenarios

**Interface Rd**

```text
coda_model_explain(object,
  x,
  part,
  factors=c(.5,1,2))
```

**Argumentos (fonte Rd)**

```text
\item{object}{Fitted agriCoDA model or omics object appropriate to the function.}
  \item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{part}{Name of one retained part.}
  \item{factors}{Positive multiplicative perturbation factors.}
```

**Retorno**

```text
A table of predictions and changes for each observation and factor.
```

**Detalhes**

```text
Positive raw compositions only. Multiplies the chosen part and recloses; all other ratios among remaining parts stay unchanged. Not causal or a recommendation.
```

**Exemplo R**

```r
set.seed(606)
x <- matrix(exp(rnorm(90)),30,3,
            dimnames=list(NULL,c("A","B","C")))
y <- log(x[,"A"]/x[,"B"])+rnorm(30)/3
m <- coda_ml(x,y); coda_model_explain(m,x[1:2,],"A")
```

Testes com chamada direta no código: `learning.R`. Estado: execução pendente.

### `coda_nested_cv()`

Nested group-aware evaluation and final refit

**Interface Rd**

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

**Argumentos (fonte Rd)**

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

**Retorno**

```text
Out-of-fold predictions, pooled metrics, history, models and optional final refit.
```

**Detalhes**

```text
Each inner/outer training fit learns screening and transforms from training rows. Failed inner candidates are ineligible; no outer failures are silently discarded. Final tuning is separate from outer evaluation. Metrics weight rows equally. Groups must encode independent sampling units.
```

**Exemplo R**

```r
set.seed(606)
x <- matrix(exp(rnorm(90)),30,3,
            dimnames=list(NULL,c("A","B","C")))
y <- log(x[,"A"]/x[,"B"])+rnorm(30)/3
coda_nested_cv(x,y,list(ridge=list(method="ridge")),outer_k=3,inner_k=2,refit=FALSE)
```

Testes com chamada direta no código: `learning.R`. Estado: execução pendente.

### `coda_random_forest()`

Optional compositional random forest

**Interface Rd**

```text
coda_random_forest(x,
  y,
  ...)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{...}{Arguments passed to coda_ml for wrappers; predict methods use no additional arguments.}
```

**Retorno**

```text
An agri_coda_ml model.
```

**Detalhes**

```text
Wrapper using ranger, with single-thread training and probability forests for binary outcomes.
```

**Exemplo R**

```r
set.seed(606)
x <- matrix(exp(rnorm(90)),30,3,
            dimnames=list(NULL,c("A","B","C")))
y <- log(x[,"A"]/x[,"B"])+rnorm(30)/3
if(requireNamespace("ranger",quietly=TRUE)) coda_random_forest(x,y,params=list(num.trees=20))
```

Testes com chamada direta no código: `coverage-gaps.R`. Estado: execução pendente.

### `coda_svm()`

Optional compositional support vector machine

**Interface Rd**

```text
coda_svm(x,
  y,
  ...)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{...}{Arguments passed to coda_ml for wrappers; predict methods use no additional arguments.}
```

**Retorno**

```text
An agri_coda_ml model.
```

**Detalhes**

```text
Wrapper using e1071; scale=FALSE. Binary probabilities are backend estimates, not externally calibrated.
```

**Exemplo R**

```r
set.seed(606)
x <- matrix(exp(rnorm(90)),30,3,
            dimnames=list(NULL,c("A","B","C")))
y <- log(x[,"A"]/x[,"B"])+rnorm(30)/3
if(requireNamespace("e1071",quietly=TRUE)) coda_svm(x,y)
```

Testes com chamada direta no código: `coverage-gaps.R`. Estado: execução pendente.

### `coda_xgboost()`

Optional compositional gradient boosting

**Interface Rd**

```text
coda_xgboost(x,
  y,
  ...)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{...}{Arguments passed to coda_ml for wrappers; predict methods use no additional arguments.}
```

**Retorno**

```text
An agri_coda_ml model.
```

**Detalhes**

```text
Wrapper using xgboost with explicit objective, single-thread training, fixed nrounds and no validation-set early stopping.
```

**Exemplo R**

```r
set.seed(606)
x <- matrix(exp(rnorm(90)),30,3,
            dimnames=list(NULL,c("A","B","C")))
y <- log(x[,"A"]/x[,"B"])+rnorm(30)/3
if(requireNamespace("xgboost",quietly=TRUE)) coda_xgboost(x,y,params=list(nrounds=5))
```

Testes com chamada direta no código: `coverage-gaps.R`. Estado: execução pendente.

## Módulo: multiblock

### `coda_joint_analysis()`

Descriptive multiblock RV association

**Interface Rd**

```text
coda_joint_analysis(x)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
```

**Retorno**

```text
Symmetric RV matrix.
```

**Detalhes**

```text
RV coefficient of centered block Gram matrices, no permutation inference or causal interpretation.
```

**Exemplo R**

```r
set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
b <- coda_multiblock(list(first = x, second = x[, 1:2]))
coda_joint_analysis(b)$RV
```

Testes com chamada direta no código: `extensions.R`. Estado: execução pendente.

### `coda_multiblock()`

Aligned compositional multiblock preprocessing

**Interface Rd**

```text
coda_multiblock(blocks, weighting = c("equal_inertia", "equal", "first_singular"), weights = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{blocks}{Named list of at least two aligned positive compositional matrices.}
  \item{weighting}{Rule for scaling centered blocks.}
  \item{weights}{Optional positive named block multipliers, in block order.}
```

**Retorno**

```text
Fitted block recipe and weighted coordinates.
```

**Detalhes**

```text
Each block independently transformed to ILR and centered. Weights optionally equalize inertia or first singular value; numeric weights fixed by user. Assumes row correspondence when row names absent.
```

**Exemplo R**

```r
set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
b <- coda_multiblock(list(first = x, second = x[, 1:2]))
b$weights
```

Testes com chamada direta no código: `extensions.R`. Estado: execução pendente.

### `coda_multiblock_pca()`

Weighted concatenated multiblock PCA

**Interface Rd**

```text
coda_multiblock_pca(x, ncomp = 2)
\method{predict}{agri_coda_mb_pca}(object, newdata, ...)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{ncomp}{Positive integer number of components.}
  \item{object}{Fitted object of the corresponding class.}
  \item{newdata}{New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate.}
  \item{...}{Additional graphics or prediction arguments.}
```

**Retorno**

```text
Scores, rotation, explained fraction and block contributions; predict supports aligned new blocks.
```

**Detalhes**

```text
PCA on weighted concatenated ILR coordinates. Block contribution is sum of squared global loadings within each block. First-singular weighting is MFA-style, not a complete MFA implementation.
```

**Exemplo R**

```r
set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
b <- coda_multiblock(list(first = x, second = x[, 1:2]))
coda_multiblock_pca(b)$block_contribution
```

Testes com chamada direta no código: `extensions.R`. Estado: execução pendente.

### `coda_multiblock_pls()`

Weighted multiblock PLS1

**Interface Rd**

```text
coda_multiblock_pls(x, y, ncomp = 2)
\method{predict}{agri_coda_mb_pls}(object, newdata, ...)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{y}{Finite continuous response vector aligned to the rows.}
  \item{ncomp}{Positive integer number of components.}
  \item{object}{Fitted object of the corresponding class.}
  \item{newdata}{New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate.}
  \item{...}{Additional graphics or prediction arguments.}
```

**Retorno**

```text
Fitted model with coefficients and predict method.
```

**Detalhes**

```text
Optional pls SIMPLS engine on concatenated block coordinates for continuous response. No automatic tuning or block-specific latent model. Fit recipe inside training folds.
```

**Exemplo R**

```r
set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
b <- coda_multiblock(list(first = x, second = x[, 1:2]))
if (requireNamespace("pls", quietly = TRUE)) {
  f <- coda_multiblock_pls(b, rnorm(32), ncomp = 1)
  predict(f, list(first=x, second=x[,1:2]))
}
```

Testes com chamada direta no código: `extensions.R`. Estado: execução pendente.

## Módulo: multivariate-models

### `coda_discriminant()`

Discriminant analysis of compositions

**Interface Rd**

```text
coda_discriminant(x, group, method = c("lda", "qda"),
  basis = NULL, prior = NULL)
\method{predict}{agri_coda_discriminant}(object, newdata, ...)
```

**Argumentos (fonte Rd)**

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

**Retorno**

```text
An agri_coda_discriminant object with transform, backend and class metadata. predict returns backend classes and posterior probabilities.
```

**Detalhes**

```text
Requires MASS. Full within-group covariance rank is mandatory (pooled for LDA; per class for QDA). No automatic regularization or model selection. Apparent classification is not validated prediction.
```

**Exemplo R**

```r
set.seed(17)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
if (requireNamespace("MASS", quietly = TRUE)) coda_discriminant(x, rep(1:3, each = 10))
```

Testes com chamada direta no código: `multivariate.R`. Estado: execução pendente.

### `coda_dispersion()`

Multivariate group dispersion

**Interface Rd**

```text
coda_dispersion(x, group, permutations = 999L, basis = NULL,
  seed = NULL, type = c("median", "centroid"), bias_adjust = TRUE)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{group}{Group labels aligned with rows; missing labels are not permitted.}
  \item{permutations}{Positive integer for random permutations, or a matrix with one complete permutation of observation indices per row. Scientific exchangeability must be justified.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
  \item{seed}{Optional integer seed; a supplied seed preserves the caller RNG state.}
  \item{type}{Spatial median or centroid.}
  \item{bias_adjust}{Apply the backend small-sample adjustment.}
```

**Retorno**

```text
Distances to group centers, permutation test, table, backend and permutation matrix.
```

**Detalhes**

```text
Requires vegan. Uses betadisper and residual permutation test. No automatic block adjustment; supplied permutation schemes require scientific justification.
```

**Exemplo R**

```r
set.seed(17)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
if (requireNamespace("vegan", quietly = TRUE)) coda_dispersion(x, rep(1:3, each = 10), 19, seed = 42)
```

Testes com chamada direta no código: `multivariate.R`. Estado: execução pendente.

### `coda_heatmap()`

Heatmap of compositional variation or coordinates

**Interface Rd**

```text
coda_heatmap(x, method = c("variation", "rho", "clr"),
  cluster = TRUE, ...)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{method}{Variation matrix, CLR-based rho or CLR data.}
  \item{cluster}{Logical; reorder by hierarchical clustering of matrix profiles.}
  \item{...}{Additional arguments passed to the graphics or backend method.}
```

**Retorno**

```text
Invisibly, the plotted matrix or matrix and ordering.
```

**Detalhes**

```text
No automatic scaling. Symmetric matrices share one row and column order. Undefined rho entries are rejected. Matrix-profile clustering is descriptive, not a test of association.
```

**Exemplo R**

```r
set.seed(17)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
coda_heatmap(x)
```

Testes com chamada direta no código: `multivariate.R`. Estado: execução pendente.

### `coda_permanova()`

Permutational multivariate analysis of variance

**Interface Rd**

```text
coda_permanova(x, group, permutations = 999L, basis = NULL,
  seed = NULL, block = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{group}{Group labels aligned with rows; missing labels are not permitted.}
  \item{permutations}{Positive integer for random permutations, or a matrix with one complete permutation of observation indices per row. Scientific exchangeability must be justified.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
  \item{seed}{Optional integer seed; a supplied seed preserves the caller RNG state.}
  \item{block}{Optional complete randomized block labels, exactly one observation per treatment per block.}
```

**Retorno**

```text
Permutation test table, scheme, permutation matrix, transform and seed.
```

**Detalhes**

```text
Requires vegan. One-way test for independent exchangeable units; complete randomized blocks use a marginal treatment test adjusting for block with within-block permutations. Block p-values are not returned. Arbitrary repeated or split-plot designs are unsupported. Check differences in group dispersion.
```

**Exemplo R**

```r
set.seed(17)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
if (requireNamespace("vegan", quietly = TRUE)) coda_permanova(x, rep(1:3, each = 10), 19, seed = 42)
```

Testes com chamada direta no código: `multivariate.R`. Estado: execução pendente.

### `coda_pls()`

Partial least squares with compositional predictors

**Interface Rd**

```text
coda_pls(x, y, ncomp = 2L, basis = NULL)
\method{predict}{agri_coda_pls}(object, newdata, ...)
```

**Argumentos (fonte Rd)**

```text
\item{newdata}{New positive compositions with matching part names and order.}
  \item{...}{Additional backend arguments, where supported.}
  \item{object}{Fitted object.}
  \item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{y}{Finite nonconstant scalar response aligned with the composition rows.}
  \item{ncomp}{Number of retained components; NULL selects the positive numerical rank where supported.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
```

**Retorno**

```text
An agri_coda_pls object with fitted transform, model, fitted responses and zero-sum part coefficients.
```

**Detalhes**

```text
Requires pls; SIMPLS with no coordinate scaling. The fitted values are apparent performance only. Component selection and preprocessing must be performed within training folds. Predict on new compositions with predict.
```

**Exemplo R**

```r
set.seed(17)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
if (requireNamespace("pls", quietly = TRUE)) coda_pls(x, seq_len(nrow(x)), 1L)
```

Testes com chamada direta no código: `multivariate.R`. Estado: execução pendente.

### `coda_proportionality()`

Logratio variation or symmetric proportionality

**Interface Rd**

```text
coda_proportionality(x, method = c("rho", "variation"))
```

**Argumentos (fonte Rd)**

```text
\item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{method}{CLR-based symmetric rho or variance of pairwise logratios.}
```

**Retorno**

```text
Symmetric matrix named by parts; undefined rho entries are NA.
```

**Detalhes**

```text
Rho is twice CLR covariance divided by sum of CLR variances. It is reference-dependent; variation of logratios is subcompositionally coherent. Neither implies biological interaction or causation.
```

**Exemplo R**

```r
set.seed(17)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
coda_proportionality(x)
```

Testes com chamada direta no código: `multivariate.R`. Estado: execução pendente.

## Módulo: omics

### `coda_differential()`

Two-group relative differential logratio tests

**Interface Rd**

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

**Argumentos (fonte Rd)**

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

**Retorno**

```text
Table with logratio differences, ratios of geometric ratios, marginal intervals, p-values, adjusted p-values and status.
```

**Detalhes**

```text
Welch tests comparing the second factor level to the first. Prespecify stable reference and targets independently of outcomes. Independent rows only; no absolute abundance claim. Not ANCOM-BC or ALDEx2.
```

**Exemplo R**

```r
set.seed(606)
x <- matrix(exp(rnorm(90)),30,3,
            dimnames=list(NULL,c("A","B","C")))
y <- log(x[,"A"]/x[,"B"])+rnorm(30)/3
coda_differential(x,rep(c("g1","g2"),each=15),reference="C")
```

Testes com chamada direta no código: `learning.R`. Estado: execução pendente.

### `coda_highdim_benchmark()`

Compare learning strategies on shared outer folds

**Interface Rd**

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

**Argumentos (fonte Rd)**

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

**Retorno**

```text
Table of metrics/status and complete nested evaluations.
```

**Detalhes**

```text
Each strategy supplies its own candidate grid; common outer folds. Descriptive comparison only, selecting a winner from these outer scores requires fresh evaluation. Failures retained.
```

**Exemplo R**

```r
set.seed(606)
x <- matrix(exp(rnorm(90)),30,3,
            dimnames=list(NULL,c("A","B","C")))
y <- log(x[,"A"]/x[,"B"])+rnorm(30)/3
coda_highdim_benchmark(x,y,list(ridge=list(r=list(method="ridge"))),outer_k=3,inner_k=2)
```

Testes com chamada direta no código: `learning.R`. Estado: execução pendente.

### `coda_network()`

Descriptive compositional association network

**Interface Rd**

```text
coda_network(x,
  method=c("rho","variation"),
  threshold=0.8,
  max_parts=1000L)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{method}{Method from the stated choices; unsupervised clustering accepts ward, kmeans, pam, complete or average.}
  \item{threshold}{Selection frequency cutoff, network absolute rho minimum or logratio variance maximum, as appropriate.}
  \item{max_parts}{Optional maximum retained parts, ranked by CLR variance within the prevalence-filtered training data.}
```

**Retorno**

```text
Node and edge tables and full association matrix.
```

**Detalhes**

```text
Dense pairwise rho or logratio variance; rho depends on the CLR reference. Thresholding is descriptive, not statistical or causal network inference.
```

**Exemplo R**

```r
set.seed(606)
x <- matrix(exp(rnorm(90)),30,3,
            dimnames=list(NULL,c("A","B","C")))
y <- log(x[,"A"]/x[,"B"])+rnorm(30)/3
coda_network(x,threshold=.3)
```

Testes com chamada direta no código: `learning.R`. Estado: execução pendente.

### `coda_omics()`

Store raw omics measurements and library totals

**Interface Rd**

```text
coda_omics(x,
  metadata=NULL,
  type=c("counts","intensity"))
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{metadata}{Optional data frame aligned to samples; no automatic matching.}
  \item{type}{Counts (integer raw observations) or intensity.}
```

**Retorno**

```text
An agri_coda_omics object with counts/intensity and metadata.
```

**Detalhes**

```text
No normalization or zero replacement. Totals are observed measurement totals, not estimates of absolute biological abundance.
```

**Exemplo R**

```r
set.seed(606)
x <- matrix(exp(rnorm(90)),30,3,
            dimnames=list(NULL,c("A","B","C")))
y <- log(x[,"A"]/x[,"B"])+rnorm(30)/3
coda_omics(round(100*x)+1)
```

Testes com chamada direta no código: `learning.R`. Estado: execução pendente.

### `coda_omics_filter()`

Filter omics parts without losing raw totals

**Interface Rd**

```text
coda_omics_filter(object,
  min_prevalence=0.1,
  min_mean=0,
  max_parts=NULL,
  delta=NULL,
  mechanism=NULL)
```

**Argumentos (fonte Rd)**

```text
\item{object}{Fitted agriCoDA model or omics object appropriate to the function.}
  \item{min_prevalence}{Minimum fraction of rows in which a part is positive (0 to 1). All-zero parts are excluded.}
  \item{min_mean}{Minimum arithmetic mean relative abundance in the original closed composition (0 to 1).}
  \item{max_parts}{Optional maximum retained parts, ranked by CLR variance within the prevalence-filtered training data.}
  \item{delta}{Optional fixed positive replacement fraction on unit closure. Required with explicit mechanism if using logratios on zeros.}
  \item{mechanism}{Explicit zero mechanism: rounded or sampling. Structural zeros are not supported by replacement.}
```

**Retorno**

```text
Filtered raw data, original and retained totals, metadata and selection record.
```

**Detalhes**

```text
Errors if a row loses all mass; never silently drops a row. Fit filtering within training folds for prediction.
```

**Exemplo R**

```r
set.seed(606)
x <- matrix(exp(rnorm(90)),30,3,
            dimnames=list(NULL,c("A","B","C")))
y <- log(x[,"A"]/x[,"B"])+rnorm(30)/3
coda_omics_filter(coda_omics(round(100*x)+1))
```

Testes com chamada direta no código: `learning.R`. Estado: execução pendente.

## Módulo: ordination

### `coda_biplot()`

Compositional covariance biplot

**Interface Rd**

```text
coda_biplot(object, axes = c(1L, 2L), scaling = 0.5,
  group = NULL, labels = TRUE)
```

**Argumentos (fonte Rd)**

```text
\item{object}{Fitted object returned by the indicated fitting function.}
  \item{axes}{Two distinct retained principal axes.}
  \item{scaling}{Singular value allocation to row scores in [0,1].}
  \item{group}{Group labels aligned with rows; missing labels are not permitted.}
  \item{labels}{Logical; draw part names.}
```

**Retorno**

```text
Invisibly, the plotted scores and part vectors.
```

**Detalhes**

```text
Classical PCA only. Row and part coordinates reconstruct the rank-two centered CLR matrix; differences between part vectors describe logratio contrasts. Equal aspect ratio, no arbitrary arrow magnification. Colors identify supplied groups in factor order.
```

**Exemplo R**

```r
set.seed(17)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
coda_biplot(coda_pca(x))
```

Testes com chamada direta no código: `multivariate.R`. Estado: execução pendente.

### `coda_pca()`

Principal component analysis in Aitchison geometry

**Interface Rd**

```text
coda_pca(x, ncomp = NULL, basis = NULL)
\method{predict}{agri_coda_pca}(object, newdata, ...)
```

**Argumentos (fonte Rd)**

```text
\item{newdata}{New positive compositions with matching part names and order.}
  \item{...}{Additional backend arguments, where supported.}
  \item{object}{Fitted object.}
  \item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{ncomp}{Number of retained components; NULL selects the positive numerical rank where supported.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
```

**Retorno**

```text
A fitted agri_coda_pca object with scores, ILR rotation, CLR part loadings, eigenvalues, variance fractions and fitted transform.
```

**Detalhes**

```text
Covariance PCA of unscaled ILR coordinates. Eigenvalues and fitted subspaces are invariant to orthonormal basis changes, up to numerical precision and tied axes. The sign of an axis is arbitrary. Predict on new compositions with predict(object, newdata).
```

**Exemplo R**

```r
set.seed(17)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
coda_pca(x)
```

Testes com chamada direta no código: `multivariate.R`. Estado: execução pendente.

### `coda_pcoa()`

Classical principal coordinates analysis

**Interface Rd**

```text
coda_pcoa(x, ncomp = NULL, basis = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{ncomp}{Number of retained components; NULL selects the positive numerical rank where supported.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
```

**Retorno**

```text
An agri_coda_pcoa object with points, eigenvalues, distances and retained variance fractions.
```

**Detalhes**

```text
Classical scaling of Aitchison distances. Requires quadratic memory in sample size. Positive rank limits the number of axes.
```

**Exemplo R**

```r
set.seed(17)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
coda_pcoa(x)
```

Testes com chamada direta no código: `multivariate.R`. Estado: execução pendente.

### `coda_robust_pca()`

MCD covariance principal component analysis

**Interface Rd**

```text
coda_robust_pca(x, ncomp = 2L, basis = NULL, alpha = 0.75,
  seed = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{ncomp}{Number of retained components; NULL selects the positive numerical rank where supported.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
  \item{alpha}{Fraction used to set the MCD subset size; must satisfy the full-rank MCD feasibility constraints.}
  \item{seed}{Optional integer seed; a supplied seed preserves the caller RNG state.}
```

**Retorno**

```text
A fitted agri_coda_pca object with MCD center, rotation, scores, robust eigenvalues and backend fit.
```

**Detalhes**

```text
Requires MASS. This is PCA of the MCD covariance, not ROBPCA. For low to moderate dimensions with full rank. Variance fractions refer to the robust covariance. No observations are deleted from the returned scores.
```

**Exemplo R**

```r
set.seed(17)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
if (requireNamespace("MASS", quietly = TRUE)) coda_robust_pca(x, seed = 42)
```

Testes com chamada direta no código: `multivariate.R`. Estado: execução pendente.

### `coda_sparse_pca()`

Sparse PCA of ILR coordinates

**Interface Rd**

```text
coda_sparse_pca(x, ncomp = 2L, nonzero = 2L, basis = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Positive numeric matrix, data frame or compositional object. Rows are observations; named columns are parts. Zeros must be handled explicitly.}
  \item{ncomp}{Number of retained components; NULL selects the positive numerical rank where supported.}
  \item{nonzero}{Target number of nonzero loadings per ILR component, scalar or vector of length ncomp.}
  \item{basis}{Named orthonormal ILR basis, or NULL for the default Helmert basis.}
```

**Retorno**

```text
A fitted agri_coda_pca object with sparse ILR rotation, scores, actual nonzero counts and backend explained-variance summary.
```

**Detalhes**

```text
Requires elasticnet. Sparsity is relative to the chosen ILR basis, not necessarily to original parts. Scores need not be orthogonal. No classical additive variance fractions are reported.
```

**Exemplo R**

```r
set.seed(17)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
if (requireNamespace("elasticnet", quietly = TRUE)) coda_sparse_pca(x, 1L, 1L)
```

Testes com chamada direta no código: `multivariate.R`. Estado: execução pendente.

## Módulo: preprocessing

### `coda_impute()`

Reference logratio imputation of missing parts

**Interface Rd**

```text
coda_impute(x, reference, total = .total_of(x))
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix with NA, no zeros, at least one positive observed part per row.}
  \item{reference}{Single positive composition with identical part names and order; estimate using training data only.}
  \item{total}{Positive output closure constant.}
```

**Retorno**

```text
Preprocessing object with imputed composition and missing positions.
```

**Detalhes**

```text
Aligns reference logratios to geometric mean of observed parts. Preserves observed ratios. Deterministic baseline; does not represent imputation uncertainty or MNAR mechanism.
```

**Exemplo R**

```r
coda_impute(c(A=2,B=NA_real_,C=8), c(A=1,B=2,C=4))
```

Testes com chamada direta no código: `advanced.R`. Estado: execução pendente.

### `coda_zero_censored()`

Detection-limit multiplicative replacement

**Interface Rd**

```text
coda_zero_censored(x, detection_limit, known_total, fraction = 0.65,
  total = .total_of(x))
```

**Argumentos (fonte Rd)**

```text
\item{x}{Raw nonnegative measured values; zero marks left censoring.}
  \item{detection_limit}{Named vector or same-dimension named matrix of limits in the raw measurement unit. Positive at zeros.}
  \item{known_total}{Known positive total in raw unit, scalar or per row.}
  \item{fraction}{Strictly between zero and one.}
  \item{total}{Output closure constant.}
```

**Retorno**

```text
Preprocessing object with censored positions and settings.
```

**Detalhes**

```text
Assigns fraction times detection limit divided by known total, then rescales observed positive parts proportionally. Observed absolute amounts can change. Not censored likelihood or EM.
```

**Exemplo R**

```r
coda_zero_censored(c(A=2,B=0,C=7), c(A=0,B=1,C=0), 10)
```

Testes com chamada direta no código: `advanced.R`. Estado: execução pendente.

### `coda_zero_replace()`

Explicit multiplicative zero replacement

**Interface Rd**

```text
coda_zero_replace(x, delta, mechanism, total = .total_of(x))
```

**Argumentos (fonte Rd)**

```text
\item{x}{Nonnegative numeric composition or compositional object.}
  \item{delta}{Positive fraction of unit closure assigned to each zero; sum in each row must be less than one.}
  \item{mechanism}{Explicitly choose "rounded" or "sampling". Structural zeros are not supported.}
  \item{total}{Positive output closure constant.}
```

**Retorno**

```text
Preprocessing object with raw data, composition, settings and changed zero positions.
```

**Detalhes**

```text
Positive parts are proportionally rescaled, preserving their pairwise ratios. This is deterministic sensitivity preprocessing, not a model of count zeros.
```

**Exemplo R**

```r
coda_zero_replace(c(A=1,B=0,C=3), 0.01, "rounded")
```

Testes com chamada direta no código: `advanced.R`. Estado: execução pendente.

### `coda_zero_sensitivity()`

Sensitivity to multiplicative zero replacement

**Interface Rd**

```text
coda_zero_sensitivity(x, deltas, mechanism)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Nonnegative compositions.}
  \item{deltas}{At least two distinct replacement fractions. First is baseline.}
  \item{mechanism}{Explicit rounded or sampling mechanism.}
```

**Retorno**

```text
List of summary and preprocessing results.
```

**Detalhes**

```text
Reports Aitchison shift relative to the first replacement and sample total variation. Does not select a scientifically correct delta.
```

**Exemplo R**

```r
coda_zero_sensitivity(rbind(c(1,0,3),c(2,1,1)), c(.001,.01), "rounded")
```

Testes com chamada direta no código: `advanced.R`. Estado: execução pendente.

## Módulo: regression

### `coda_dirichlet_regression()`

Dirichlet regression

**Interface Rd**

```text
coda_dirichlet_regression(y, data, rhs = ~1, total = 1)
```

**Argumentos (fonte Rd)**

```text
\item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{data}{Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion.}
  \item{rhs}{Explicit one-sided formula using columns of data; no dot or offsets.}
  \item{total}{Positive closure total for returned compositions.}
```

**Retorno**

```text
agri_coda_response with DirichletReg backend.
```

**Detalhes**

```text
Strictly positive response, closed to one. Alternative mean/precision parametrization with constant precision. No automatic zero replacement, random effects, or dispersion formula. Inspect backend fit.
```

**Exemplo R**

```r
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

Testes com chamada direta no código: `regression.R`. Estado: execução pendente.

### `coda_glm()`

Generalized log-contrast regression

**Interface Rd**

```text
coda_glm(x, y, family = stats::binomial(), data = NULL, rhs = ~1, basis = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Positive named composition rows, except where the fitted function explicitly allows zeros.}
  \item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{family}{R family object for a supported scalar response.}
  \item{data}{Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion.}
  \item{rhs}{Explicit one-sided formula using columns of data; no dot or offsets.}
  \item{basis}{Named orthonormal ILR basis, or NULL for default Helmert basis.}
```

**Retorno**

```text
Fitted agri_coda_reg with glm backend and coefficients on the link scale.
```

**Detalhes**

```text
Independent scalar responses; binary, Poisson, Gaussian, Gamma and quasi families. Binary response is 0/1; no grouped trials, offsets or weights. Check separation and overdispersion.
```

**Exemplo R**

```r
set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
coda_glm(x, rep(0:1, 15), data = d, rhs = ~dose)
```

Testes com chamada direta no código: `regression.R`. Estado: execução pendente.

### `coda_lm()`

Linear log-contrast regression

**Interface Rd**

```text
coda_lm(x, y, data = NULL, rhs = ~1, basis = NULL)
\method{predict}{agri_coda_reg}(object, newdata, data = NULL, type = c("response", "link"), ...)
```

**Argumentos (fonte Rd)**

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

**Retorno**

```text
Fitted S3 agri_coda_reg with an lm backend, frozen ILR transform, zero-sum part coefficients and covariance.
```

**Detalhes**

```text
Fits independent Gaussian errors with a complete unscaled ILR block and additive ordinary covariates. No imputation or variable selection.
```

**Exemplo R**

```r
set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
coda_lm(x, rnorm(30), d, ~dose)
```

Testes com chamada direta no código: `regression.R`. Estado: execução pendente.

### `coda_logcontrast()`

Log-contrast regression

**Interface Rd**

```text
coda_logcontrast(x, y, data = NULL, rhs = ~1, basis = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Positive named composition rows, except where the fitted function explicitly allows zeros.}
  \item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{data}{Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion.}
  \item{rhs}{Explicit one-sided formula using columns of data; no dot or offsets.}
  \item{basis}{Named orthonormal ILR basis, or NULL for default Helmert basis.}
```

**Retorno**

```text
Same object as coda_lm.
```

**Detalhes**

```text
Alias for ordinary linear log-contrast regression. Coefficients sum to zero and are invariant to common positive rescaling.
```

**Exemplo R**

```r
set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
coda_logcontrast(x, rnorm(30), d, ~dose)
```

Testes com chamada direta no código: `coverage-gaps.R`. Estado: execução pendente.

### `coda_logistic_regression()`

Joint logistic-normal linear regression

**Interface Rd**

```text
coda_logistic_regression(y, data, rhs = ~1, basis = NULL, total = 1)
\method{predict}{agri_coda_response}(object, newdata, type = NULL, ...)
```

**Argumentos (fonte Rd)**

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

**Retorno**

```text
agri_coda_response with lm/mlm backend, ILR coefficients, residual covariance and frozen transform.
```

**Detalhes**

```text
Assumes independent Gaussian ILR errors with common covariance. Requires full rank and nonsingular residual covariance. Inverse mean in ILR gives the compositional center, not the arithmetic mean. Two parts reduce to ordinary linear regression.
```

**Exemplo R**

```r
set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
m <- coda_logistic_regression(x, d, ~group + dose)
predict(m, d)
```

Testes com chamada direta no código: `regression.R;uncertainty.R`. Estado: execução pendente.

### `coda_multinomial()`

Multinomial regression for compositional counts

**Interface Rd**

```text
coda_multinomial(y, data, rhs = ~1, total = 1, maxit = 200L)
```

**Argumentos (fonte Rd)**

```text
\item{y}{Response aligned to rows: numeric scalar for lm/glm, positive compositions for logistic-normal/Dirichlet, integer count matrix for multinomial; for effect sizes the comparison composition.}
  \item{data}{Complete ordinary metadata data frame aligned by row position. No implicit joins or deletion.}
  \item{rhs}{Explicit one-sided formula using columns of data; no dot or offsets.}
  \item{total}{Positive closure total for returned compositions.}
  \item{maxit}{Maximum multinomial optimization iterations.}
```

**Retorno**

```text
agri_coda_response with nnet multinom backend.
```

**Detalhes**

```text
Nonnegative integer counts with positive row totals; sampling zeros allowed. All categories observed in training. Conditional multinomial likelihood, not Dirichlet-multinomial or zero-inflated.
```

**Exemplo R**

```r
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

Testes com chamada direta no código: `regression.R`. Estado: execução pendente.

### `coda_predict()`

Predict using a fitted compositional model

**Interface Rd**

```text
coda_predict(object, newdata, ...)
```

**Argumentos (fonte Rd)**

```text
\item{object}{Fitted object of the class required by this function.}
  \item{newdata}{New positive compositions or metadata, depending on fitted class.}
  \item{...}{Arguments for the fitted predict method.}
```

**Retorno**

```text
Prediction on the scale supported by the fitted class.
```

**Detalhes**

```text
Scalar models receive new compositions and optional ordinary covariates through data. Composition-response models receive new metadata. Logistic-normal and coordinate-wise mixed models return centers by default; Dirichlet and multinomial return means.
```

**Exemplo R**

```r
set.seed(404)
x <- matrix(exp(rnorm(90)), 30, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = factor(rep(c("a", "b"), each = 15)),
                dose = runif(30), id = seq_len(30))
m <- coda_logistic_regression(x, d, ~group)
coda_predict(m, d)
```

Testes com chamada direta no código: `coverage-gaps.R`. Estado: execução pendente.

## Módulo: reporting

### `coda_methods()`

Inspect the agriCoDA method registry

**Interface Rd**

```text
coda_methods(module = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{module}{Character vector of source module names, or NULL for all.}
```

**Retorno**

```text
A data frame of function names, source modules, documentation titles and audit information.
```

**Detalhes**

```text
A static inventory is not certification of numerical or statistical correctness. Runtime validation is recorded separately.
```

**Exemplo R**

```r
head(coda_methods())
```

Testes com chamada direta no código: `release.R;reporting.R`. Estado: execução pendente.

### `coda_report()`

Export explicitly selected analytical results

**Interface Rd**

```text
coda_report(sections, file, title = "agriCoDA analysis report",
  format = c("html", "md"), overwrite = FALSE, include_session = TRUE)
```

**Argumentos (fonte Rd)**

```text
\item{sections}{Named list of printable results or text. Select only information intended for disclosure.}
\item{file}{Output path with matching extension in an existing directory.}
\item{title}{Report title.}
\item{format}{HTML or Markdown.}
\item{overwrite}{Allow replacement of an existing file.}
\item{include_session}{Include R session information.}
```

**Retorno**

```text
Invisibly, the normalized output path.
```

**Detalhes**

```text
No model fitting or automatic inference is performed. HTML text is escaped; Markdown output uses indented text blocks. Review results and session information before sharing.
```

**Exemplo R**

```r
x <- rbind(c(A=1,B=2,C=3),c(A=2,B=3,C=4))
f <- tempfile(fileext=".html")
coda_report(list(Audit=coda_audit(x), Center=coda_center(x)), f)
unlink(f)
```

Testes com chamada direta no código: `reporting.R`. Estado: execução pendente.

## Módulo: selection

### `coda_amalgamation()`

Amalgamate composition parts by summation

**Interface Rd**

```text
coda_amalgamation(x,
  groups,
  total=1)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{groups}{Named list of nonempty disjoint groups partitioning all parts exactly once.}
  \item{total}{Positive closure total.}
```

**Retorno**

```text
A closed matrix of group sums.
```

**Detalhes**

```text
Amalgamation sums amounts, not geometric means. The groups must cover all parts. Distances need not preserve Aitchison geometry.
```

**Exemplo R**

```r
set.seed(606)
x <- matrix(exp(rnorm(90)),30,3,
            dimnames=list(NULL,c("A","B","C")))
y <- log(x[,"A"]/x[,"B"])+rnorm(30)/3
coda_amalgamation(x, list(AB = c("A", "B"), C = "C"))
```

Testes com chamada direta no código: `learning.R`. Estado: execução pendente.

### `coda_balance_learning()`

Greedy learning of an interpretable balance

**Interface Rd**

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

**Argumentos (fonte Rd)**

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

**Retorno**

```text
A balance-learning object with selected groups, coefficients and greedy path.
```

**Detalhes**

```text
Gaussian response only. Starts with ordered pairs and greedily adds one part per step. Objective uses training MSE plus complexity penalty. Use nested CV to tune size or complexity. Not a global search or selbal/codacore implementation.
```

**Exemplo R**

```r
set.seed(606)
x <- matrix(exp(rnorm(90)),30,3,
            dimnames=list(NULL,c("A","B","C")))
y <- log(x[,"A"]/x[,"B"])+rnorm(30)/3
coda_balance_learning(x, y, max_size=3)
```

Testes com chamada direta no código: `learning.R`. Estado: execução pendente.

### `coda_elasticnet()`

Constrained Gaussian elastic net

**Interface Rd**

```text
coda_elasticnet(x,
  y,
  lambda=0.1,
  alpha=0.5,
  tol=1e-7,
  maxit=10000L)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{lambda}{Strictly positive regularization parameter, on the mean-loss scale.}
  \item{alpha}{Elastic-net mixing parameter between zero (ridge) and one (LASSO).}
  \item{tol}{Positive proximal-gradient convergence tolerance.}
  \item{maxit}{Maximum optimization iterations.}
```

**Retorno**

```text
A fitted penalized logcontrast object.
```

**Detalhes**

```text
Wrapper for Gaussian constrained regression with configurable mixing parameter.
```

**Exemplo R**

```r
set.seed(606)
x <- matrix(exp(rnorm(90)),30,3,
            dimnames=list(NULL,c("A","B","C")))
y <- log(x[,"A"]/x[,"B"])+rnorm(30)/3
coda_elasticnet(x,y)
```

Testes com chamada direta no código: `learning.R`. Estado: execução pendente.

### `coda_lasso()`

Constrained Gaussian LASSO

**Interface Rd**

```text
coda_lasso(x,
  y,
  lambda=0.1,
  tol=1e-7,
  maxit=10000L)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{y}{Aligned numeric outcome vector. Binary training outcomes must be coded 0/1 and contain both classes; otherwise continuous.}
  \item{lambda}{Strictly positive regularization parameter, on the mean-loss scale.}
  \item{tol}{Positive proximal-gradient convergence tolerance.}
  \item{maxit}{Maximum optimization iterations.}
```

**Retorno**

```text
A fitted penalized logcontrast object.
```

**Detalhes**

```text
Wrapper with alpha=1. Penalizes original part coefficients, not ILR coordinates.
```

**Exemplo R**

```r
set.seed(606)
x <- matrix(exp(rnorm(90)),30,3,
            dimnames=list(NULL,c("A","B","C")))
y <- log(x[,"A"]/x[,"B"])+rnorm(30)/3
coda_lasso(x,y)
```

Testes com chamada direta no código: `coverage-gaps.R`. Estado: execução pendente.

### `coda_logcontrast_penalized()`

Constrained Gaussian elastic-net logcontrast

**Interface Rd**

```text
coda_logcontrast_penalized(x,
  y,
  lambda=0.1,
  alpha=1,
  tol=1e-7,
  maxit=10000L)
\method{predict}{agri_coda_penalized}(object, newdata, ...)
```

**Argumentos (fonte Rd)**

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

**Retorno**

```text
A fitted penalized object with coefficients, intercept, objective and convergence residual.
```

**Detalhes**

```text
Minimizes mean squared residual loss divided by two plus elastic-net penalty on original part coefficients subject to sum zero. Accelerated proximal gradient with bisection. No scaling by coordinate. Fails if convergence criterion is not met.
```

**Exemplo R**

```r
set.seed(606)
x <- matrix(exp(rnorm(90)),30,3,
            dimnames=list(NULL,c("A","B","C")))
y <- log(x[,"A"]/x[,"B"])+rnorm(30)/3
coda_logcontrast_penalized(x,y,lambda=.1,alpha=.5)
```

Testes com chamada direta no código: `coverage-gaps.R`. Estado: execução pendente.

### `coda_select_balances()`

Rank prespecified balances using selection CV

**Interface Rd**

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

**Argumentos (fonte Rd)**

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

**Retorno**

```text
A balance-learning object with ranking, chosen balance, fitted line and folds.
```

**Detalhes**

```text
Gaussian response only. Objective is pooled CV MSE plus complexity times size plus prespecified penalty. Candidate CV is for selection, not independent performance. Candidates must be prespecified before seeing outcomes.
```

**Exemplo R**

```r
set.seed(606)
x <- matrix(exp(rnorm(90)),30,3,
            dimnames=list(NULL,c("A","B","C")))
y <- log(x[,"A"]/x[,"B"])+rnorm(30)/3
coda_select_balances(x, y, list(ab = list(numerator="A", denominator="B")), k=3)
```

Testes com chamada direta no código: `learning.R`. Estado: execução pendente.

### `coda_select_parts()`

Training-only part screening

**Interface Rd**

```text
coda_select_parts(x,
  min_prevalence=0,
  min_mean=0,
  max_parts=NULL,
  delta=NULL,
  mechanism=NULL)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix or data frame, rows as samples and named columns as parts. Supply raw finite nonnegative observations to learning workflows; direct logratio methods require positive data.}
  \item{min_prevalence}{Minimum fraction of rows in which a part is positive (0 to 1). All-zero parts are excluded.}
  \item{min_mean}{Minimum arithmetic mean relative abundance in the original closed composition (0 to 1).}
  \item{max_parts}{Optional maximum retained parts, ranked by CLR variance within the prevalence-filtered training data.}
  \item{delta}{Optional fixed positive replacement fraction on unit closure. Required with explicit mechanism if using logratios on zeros.}
  \item{mechanism}{Explicit zero mechanism: rounded or sampling. Structural zeros are not supported by replacement.}
```

**Retorno**

```text
A list with retained names, selection table and criteria.
```

**Detalhes**

```text
Prevalence and mean relative abundance are measured before subcomposition. Optional ranking uses CLR variance after explicit zero treatment. No supervised inference.
```

**Exemplo R**

```r
set.seed(606)
x <- matrix(exp(rnorm(90)),30,3,
            dimnames=list(NULL,c("A","B","C")))
y <- log(x[,"A"]/x[,"B"])+rnorm(30)/3
coda_select_parts(x, max_parts = 2)
```

Testes com chamada direta no código: `coverage-gaps.R`. Estado: execução pendente.

### `coda_stability_selection()`

Descriptive stability of selected logcontrast parts

**Interface Rd**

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

**Argumentos (fonte Rd)**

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

**Retorno**

```text
A table of frequencies, coefficient draws, success count and errors.
```

**Detalhes**

```text
Subsamples independent groups without replacement. Frequencies are descriptive, conditional on chosen lambda and alpha; no formal error-control claim.
```

**Exemplo R**

```r
set.seed(606)
x <- matrix(exp(rnorm(90)),30,3,
            dimnames=list(NULL,c("A","B","C")))
y <- log(x[,"A"]/x[,"B"])+rnorm(30)/3
coda_stability_selection(x,y,B=3)
```

Testes com chamada direta no código: `learning.R`. Estado: execução pendente.

## Módulo: spatial

### `coda_cokriging()`

Collocated separable compositional cokriging

**Interface Rd**

```text
coda_cokriging(x, coords, range, nugget = 0.05, shrinkage = 0, basis = NULL, total = 1)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{coords}{Two-column matrix of projected coordinates in a common distance unit; rows aligned to x.}
  \item{range}{Positive exponential e-folding distance, in coordinate units.}
  \item{nugget}{Nonnegative independent nugget-to-spatial variance ratio.}
  \item{shrinkage}{Isotropic covariance shrinkage fraction between zero and one.}
  \item{basis}{Named orthonormal ILR basis or NULL for default Helmert.}
  \item{total}{Positive closure total.}
```

**Retorno**

```text
Spatial fit with common-weight cokriging label.
```

**Detalhes**

```text
Special case of joint prediction with all coordinates observed at all sites and separable covariance. The common weights coincide with ordinary kriging. Not a general linear model of coregionalization.
```

**Exemplo R**

```r
set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
xy <- cbind(seq_len(32), rep(0,32))
coda_cokriging(x, xy, range = 5)$method
```

Testes com chamada direta no código: `extensions.R`. Estado: execução pendente.

### `coda_kriging()`

Separable compositional ordinary kriging

**Interface Rd**

```text
coda_kriging(x, coords, range, nugget = 0.05, shrinkage = 0, basis = NULL, total = 1)
\method{predict}{agri_coda_spatial}(object, newdata, target = c("latent", "observation"), joint = FALSE, ...)
```

**Argumentos (fonte Rd)**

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

**Retorno**

```text
Spatial fit; predict returns center, ILR, variance factor, covariance and weights.
```

**Detalhes**

```text
Exponential correlation exp(-h/range) and independent nugget ratio; range and nugget fixed by the user. GLS constant mean and plug-in coordinate covariance, isotropic shrinkage optional. Prediction targets latent field or new observation. Projected coordinates only; no anisotropy or automatic variogram fitting.
```

**Exemplo R**

```r
set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
xy <- cbind(seq_len(32), rep(0,32))
f <- coda_kriging(x, xy, range = 5)
predict(f, xy[1:2, ])$center
```

Testes com chamada direta no código: `coverage-gaps.R;extensions.R`. Estado: execução pendente.

### `coda_map()`

Plot spatial compositional predictions

**Interface Rd**

```text
coda_map(prediction, part, values = NULL, ...)
```

**Argumentos (fonte Rd)**

```text
\item{prediction}{Spatial prediction list returned by predict.}
  \item{part}{Name of the part to display.}
  \item{values}{Optional numeric values per site to display instead of center.}
  \item{...}{Additional graphics or prediction arguments.}
```

**Retorno**

```text
Invisibly, plotted values.
```

**Detalhes**

```text
Point map in projected coordinates. Optional values allow plotting uncertainty summaries for the selected part. No interpolation to raster or CRS conversion.
```

**Exemplo R**

```r
set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
xy <- cbind(seq_len(32), rep(0,32))
f <- coda_kriging(x, xy, range = 5)
coda_map(predict(f, xy), "A")
```

Testes com chamada direta no código: `coverage-gaps.R`. Estado: execução pendente.

### `coda_spatial_cv()`

Spatial hold-group-out validation

**Interface Rd**

```text
coda_spatial_cv(x, coords, group, range, nugget = 0.05, shrinkage = 0, basis = NULL, total = 1)
```

**Argumentos (fonte Rd)**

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

**Retorno**

```text
Predictions, Aitchison errors and RMSE.
```

**Detalhes**

```text
Groups must be defined independently of response. All sites of each group held out. Range, nugget and shrinkage fixed in advance; no buffered or nested tuning.
```

**Exemplo R**

```r
set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
xy <- cbind(seq_len(32), rep(0,32))
coda_spatial_cv(x, xy, rep(1:4, each = 8), range = 5)$rmse
```

Testes com chamada direta no código: `extensions.R`. Estado: execução pendente.

### `coda_spatial_simulate()`

Joint conditional spatial simulation

**Interface Rd**

```text
coda_spatial_simulate(object, newdata, B = 100, target = c("latent", "observation"), seed = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{object}{Fitted object of the corresponding class.}
  \item{newdata}{New projected coordinates, aligned blocks, positive sizes or mixture proportions, as appropriate.}
  \item{B}{Number of simulation draws (zero disables forecast simulation).}
  \item{target}{Latent field or independent new observation including nugget.}
  \item{seed}{Optional random seed (sets R random state).}
```

**Retorno**

```text
Array B by prediction site by part.
```

**Detalhes**

```text
Joint Gaussian prediction-error draws using separable site and coordinate covariance with unknown constant mean correction. Fixed fitted parameters; not a posterior over covariance parameters.
```

**Exemplo R**

```r
set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
xy <- cbind(seq_len(32), rep(0,32))
f <- coda_kriging(x, xy, range = 5)
dim(coda_spatial_simulate(f, xy[1:2, ], B = 5))
```

Testes com chamada direta no código: `extensions.R`. Estado: execução pendente.

### `coda_variogram()`

Empirical ILR cross-variograms

**Interface Rd**

```text
coda_variogram(x, coords, breaks, basis = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{coords}{Two-column matrix of projected coordinates in a common distance unit; rows aligned to x.}
  \item{breaks}{Strictly increasing nonnegative distance-bin boundaries.}
  \item{basis}{Named orthonormal ILR basis or NULL for default Helmert.}
```

**Retorno**

```text
List with table, cross_variogram array and basis.
```

**Detalhes**

```text
Matrix-valued empirical semivariograms by projected distance bin; trace is half the mean squared Aitchison increment. Empty bins return NA.
```

**Exemplo R**

```r
set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
xy <- cbind(seq_len(32), rep(0,32))
coda_variogram(x, xy, c(0, 5, 10, 32))$table
```

Testes com chamada direta no código: `extensions.R`. Estado: execução pendente.

## Módulo: temporal

### `coda_changepoint()`

Descriptive compositional mean-change scan

**Interface Rd**

```text
coda_changepoint(x, min_size = 5)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{min_size}{Minimum segment size for change scan.}
```

**Retorno**

```text
Selected index, time and score table.
```

**Detalhes**

```text
Maximizes weighted squared distance between segment ILR means. No significance test; serial dependence can create large scores.
```

**Exemplo R**

```r
set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
s <- coda_ts(x, seq_len(32))
coda_changepoint(s)$index
```

Testes com chamada direta no código: `extensions.R`. Estado: execução pendente.

### `coda_dynamic()`

Vector autoregression in ILR

**Interface Rd**

```text
coda_dynamic(x, lag = 1, lambda = 0, shrinkage = 0)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{lag}{Positive integer VAR order.}
  \item{lambda}{Nonnegative ridge penalty on lag coefficients (unscaled sum of squares).}
  \item{shrinkage}{Isotropic covariance shrinkage fraction between zero and one.}
```

**Retorno**

```text
Dynamic model with coefficients, Sigma, residuals and spectral radius.
```

**Detalhes**

```text
Joint VAR with common lags, unpenalized intercept and optional ridge. Gaussian innovation covariance estimated by residual ML-style divisor and optional isotropic shrinkage. Warns for spectral radius at least one; no automatic stationarity correction.
```

**Exemplo R**

```r
set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
s <- coda_ts(x, seq_len(32))
coda_dynamic(s, lambda = 1)$spectral_radius
```

Testes com chamada direta no código: `extensions.R`. Estado: execução pendente.

### `coda_forecast()`

Joint compositional forecasts

**Interface Rd**

```text
coda_forecast(object, h = 1, B = 0, level = 0.95, seed = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{object}{Fitted object of the corresponding class.}
  \item{h}{Forecast horizon in observation steps.}
  \item{B}{Number of simulation draws (zero disables forecast simulation).}
  \item{level}{Marginal prediction interval probability between zero and one.}
  \item{seed}{Optional random seed (sets R random state).}
```

**Retorno**

```text
List with centers, ILR, times and optional draws and marginal intervals.
```

**Detalhes**

```text
Recursive VAR forecasting; center is inverse ILR of conditional mean. Simulated marginal intervals incorporate Gaussian innovation uncertainty only, not coefficient uncertainty.
```

**Exemplo R**

```r
set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
s <- coda_ts(x, seq_len(32))
coda_forecast(coda_dynamic(s, lambda = 1), h = 3, B = 10)$center
```

Testes com chamada direta no código: `extensions.R`. Estado: execução pendente.

### `coda_temporal_cv()`

Expanding-window compositional validation

**Interface Rd**

```text
coda_temporal_cv(x, initial, h = 1, step = 1, lag = 1, lambda = 0, shrinkage = 0)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{initial}{Initial training length.}
  \item{h}{Forecast horizon in observation steps.}
  \item{step}{Spacing between forecast origins, in rows.}
  \item{lag}{Positive integer VAR order.}
  \item{lambda}{Nonnegative ridge penalty on lag coefficients (unscaled sum of squares).}
  \item{shrinkage}{Isotropic covariance shrinkage fraction between zero and one.}
```

**Retorno**

```text
Aitchison errors by origin and horizon, horizon-specific RMSE.
```

**Detalhes**

```text
Fixed model settings; refit at each origin using only earlier data. Overlapping horizons are not independent.
```

**Exemplo R**

```r
set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
s <- coda_ts(x, seq_len(32))
coda_temporal_cv(s, initial = 20, h = 2, lambda = 1)$rmse
```

Testes com chamada direta no código: `extensions.R`. Estado: execução pendente.

### `coda_ts()`

Regular compositional time series

**Interface Rd**

```text
coda_ts(x, time, basis = NULL, total = 1)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{time}{Strictly increasing regularly spaced numeric times or Date/POSIX times.}
  \item{basis}{Named orthonormal ILR basis or NULL for default Helmert.}
  \item{total}{Positive closure total.}
```

**Retorno**

```text
Series object containing ILR, time and basis.
```

**Detalhes**

```text
Requires strictly increasing equally spaced observations. Does not fill missing dates; numeric time, Date or POSIX time supported.
```

**Exemplo R**

```r
set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
s <- coda_ts(x, seq_len(32))
s$step
```

Testes com chamada direta no código: `extensions.R`. Estado: execução pendente.

### `coda_wavelet()`

Multivariate Haar wavelet decomposition

**Interface Rd**

```text
coda_wavelet(x, levels = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric matrix/data frame of named parts (rows are observations), or fitted series/block object where required. Positive parts for ILR; complete Hellinger and mixture methods admit zeros.}
  \item{levels}{Number of dyadic Haar levels, or NULL for all levels.}
```

**Retorno**

```text
Detail matrices, approximation, scale energy and total energy.
```

**Detalhes**

```text
Orthonormal dyadic Haar DWT of ILR coordinates; sum of squared coefficients is energy, invariant to orthonormal ILR rotations. No padding, coherence, significance or continuous Morlet analysis.
```

**Exemplo R**

```r
set.seed(707)
x <- matrix(exp(rnorm(96)), 32, 3,
            dimnames = list(NULL, c("A", "B", "C")))
s <- coda_ts(x, seq_len(32))
coda_wavelet(s)$energy
```

Testes com chamada direta no código: `extensions.R`. Estado: execução pendente.

## Módulo: transformations

### `coda_alr()`

Additive logratio coordinates

**Interface Rd**

```text
coda_alr(x, denominator)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Strictly positive numeric input.}
  \item{denominator}{Name of reference part.}
```

**Retorno**

```text
Numeric matrix with denominator and part-order attributes.
```

**Detalhes**

```text
Log ratios of each nonreference part to the denominator. Not generally isometric.
```

**Exemplo R**

```r
z <- coda_alr(c(A = 2, B = 3, C = 5), "C")
coda_alr_inv(z)
```

Testes com chamada direta no código: `core.R`. Estado: execução pendente.

### `coda_alr_inv()`

Inverse additive logratio

**Interface Rd**

```text
coda_alr_inv(z, denominator = attr(z, "denominator"),
  parts = attr(z, "parts"), total = 1)
```

**Argumentos (fonte Rd)**

```text
\item{z}{Named ALR coordinate matrix or named vector.}
  \item{denominator}{Reference part name, default from attributes.}
  \item{parts}{Original ordered part names, default from attributes.}
  \item{total}{Positive closure constant.}
```

**Retorno**

```text
Closed positive numeric matrix.
```

**Detalhes**

```text
Explicit reference and coordinate names prevent ambiguous inversions; provide metadata if attributes are lost.
```

**Exemplo R**

```r
coda_alr_inv(c(A = log(2/5), B = log(3/5)), "C", c("A", "B", "C"))
```

Testes com chamada direta no código: `core.R`. Estado: execução pendente.

### `coda_ilr()`

Isometric logratio coordinates

**Interface Rd**

```text
coda_ilr(x, basis = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Strictly positive numeric input.}
  \item{basis}{Optional named orthonormal contrast basis; defaults to coda_basis.}
```

**Retorno**

```text
Coordinate matrix with basis attribute.
```

**Detalhes**

```text
Projects CLR coordinates on an orthonormal basis of the zero-sum hyperplane.
```

**Exemplo R**

```r
z <- coda_ilr(c(A = 2, B = 3, C = 5))
coda_ilr_inv(z)
```

Testes com chamada direta no código: `advanced.R;core.R;coverage-gaps.R;learning.R;uncertainty.R`. Estado: execução pendente.

### `coda_ilr_inv()`

Inverse isometric logratio

**Interface Rd**

```text
coda_ilr_inv(z, basis = attr(z, "basis"), total = 1)
```

**Argumentos (fonte Rd)**

```text
\item{z}{Named ILR coordinate matrix or named vector.}
  \item{basis}{Basis from the original transformation; supplied explicitly if attributes are lost.}
  \item{total}{Positive closure constant.}
```

**Retorno**

```text
Closed positive matrix with original part names.
```

**Detalhes**

```text
Requires exact correspondence between coordinate names and basis columns.
```

**Exemplo R**

```r
z <- coda_ilr(c(A = 2, B = 3, C = 5))
coda_ilr_inv(z)
```

Testes com chamada direta no código: `core.R;coverage-gaps.R;multivariate.R;regression.R;uncertainty.R`. Estado: execução pendente.

### `coda_inverse()`

Invert a fitted transformation

**Interface Rd**

```text
coda_inverse(object, z = object$coordinates, total = object$total)
```

**Argumentos (fonte Rd)**

```text
\item{object}{Fitted agri_coda_transform object.}
  \item{z}{Coordinates with exactly matching names and order.}
  \item{total}{Positive closure constant, default from specification.}
```

**Retorno**

```text
Closed composition matrix.
```

**Detalhes**

```text
Supports CLR, ALR, ILR, weighted CLR and ILR, alpha and ChiPower. Rejects coordinates outside supported inverse domains. PLR inversion is intentionally unavailable.
```

**Exemplo R**

```r
tr <- coda_transform(c(A = 2, B = 3, C = 5))
coda_inverse(tr)
```

Testes com chamada direta no código: `advanced.R;core.R`. Estado: execução pendente.

### `coda_plr()`

Pairwise logratios

**Interface Rd**

```text
coda_plr(x)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Strictly positive numeric input.}
```

**Retorno**

```text
Matrix with D(D-1)/2 columns and a pairs attribute.
```

**Detalhes**

```text
Computes all logratios for unordered part pairs with fixed orientation. Quadratic growth; redundant coordinates; no inversion in this release.
```

**Exemplo R**

```r
coda_plr(c(A = 2, B = 3, C = 5))
```

Testes com chamada direta no código: `core.R`. Estado: execução pendente.

### `coda_transform()`

Create a reusable transformation specification

**Interface Rd**

```text
coda_transform(x, method = c("ilr", "clr", "alr", "plr", "alpha", "chipower",
    "weighted_ilr", "weighted_clr"),
  basis = NULL, denominator = NULL, power = NULL, weights = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Numeric input or compositional object; zeros only for positive power alternatives.}
  \item{method}{Transformation name.}
  \item{basis}{Optional ILR or alpha basis.}
  \item{denominator}{Required ALR reference part; NULL otherwise.}
  \item{power}{Alpha or ChiPower parameter; NULL for other methods.}
  \item{weights}{Positive named weights for weighted methods; NULL otherwise.}
```

**Retorno**

```text
S3 agri_coda_transform list containing coordinates, part order, basis or reference and closure constant.
```

**Detalhes**

```text
Retain the specification and apply it unchanged to new data. Power, masses, translation, weights and bases are frozen where applicable.
```

**Exemplo R**

```r
tr <- coda_transform(c(A = 2, B = 3, C = 5))
coda_inverse(tr)
```

Testes com chamada direta no código: `advanced.R;core.R`. Estado: execução pendente.

### `coda_transform_apply()`

Apply a transformation to new data

**Interface Rd**

```text
coda_transform_apply(object, newdata)
```

**Argumentos (fonte Rd)**

```text
\item{object}{Fitted agri_coda_transform object.}
  \item{newdata}{Numeric input with identical part names and order; zeros allowed only for supported positive powers.}
```

**Retorno**

```text
Numeric coordinate matrix.
```

**Detalhes**

```text
Reuses all fitted parameters, including ChiPower masses and translation, and weighted bases; does not refit anything.
```

**Exemplo R**

```r
tr <- coda_transform(c(A = 2, B = 3, C = 5))
coda_transform_apply(tr, c(A = 4, B = 3, C = 3))
```

Testes com chamada direta no código: `advanced.R;core.R`. Estado: execução pendente.

## Módulo: uncertainty

### `coda_assumption_audit()`

Audit compositional assumptions

**Interface Rd**

```text
coda_assumption_audit(x, data = NULL, design = NULL, sensitivity = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling.}
\item{data}{Complete aligned metadata data frame, or NULL when not needed.}
\item{design}{Optional validated coda_design object aligned with x.}
\item{sensitivity}{Optional sensitivity result.}
```

**Retorno**

```text
List containing estimates, draws or scenario results and audit metadata.
```

**Detalhes**

```text
Screens zeros, invalid values, sample dimension and experimental structure. Supply a coda_design object; if data also supplied it must match the validated design metadata. Cannot certify independence, model fit or causal interpretation.
```

**Exemplo R**

```r
set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = rep(1:8, each = 3), dose = rep(1:3, 8))
coda_assumption_audit(x)
```

Testes com chamada direta no código: `uncertainty.R`. Estado: execução pendente.

### `coda_equivalence()`

Scalar and joint ILR equivalence

**Interface Rd**

```text
coda_equivalence(estimate, margin, se = NULL, df = Inf, alpha = 0.05, covariance = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{estimate}{Scalar effect or vector of ILR contrast estimates.}
\item{margin}{Positive pre-specified equivalence margin.}
\item{se}{Positive scalar standard error for TOST.}
\item{df}{Residual degrees of freedom or Inf for normal/known covariance approximation.}
\item{alpha}{Test significance in (0,0.5).}
\item{covariance}{Symmetric positive-definite covariance of joint contrast estimate, mutually exclusive with se.}
```

**Retorno**

```text
List with equivalence decision, margin, interval or upper bound and method.
```

**Detalhes**

```text
Scalar TOST tests equivalence in (-margin, margin). Joint ILR procedure uses a conservative upper bound for norm over a confidence ellipsoid. For finite df the covariance is h times the independent Gaussian regression residual covariance; df must be residual degrees of freedom. Infinite df uses a known/asymptotic covariance. Failure to establish equivalence does not demonstrate difference.
```

**Exemplo R**

```r
set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = rep(1:8, each = 3), dose = rep(1:3, 8))
coda_equivalence(c(0.01, 0.02), 0.5, covariance = diag(0.001, 2), df = 30)
```

Testes com chamada direta no código: `release.R;uncertainty.R`. Estado: execução pendente.

### `coda_multiverse()`

Compositional multiverse analysis

**Interface Rd**

```text
coda_multiverse(x, scenarios, analysis, data = NULL, baseline = NULL, seed = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling.}
\item{scenarios}{At least two named scientifically admissible scenario specifications.}
\item{analysis}{Function(x, data, spec) returning a common finite named numeric vector.}
\item{data}{Complete aligned metadata data frame, or NULL when not needed.}
\item{baseline}{Name of reference scenario; defaults to first.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
```

**Retorno**

```text
List containing estimates, draws or scenario results and audit metadata.
```

**Detalhes**

```text
Alias for explicit sensitivity scenarios. Predefine scientifically admissible alternatives and compare common estimands, preferably on frozen data splits.
```

**Exemplo R**

```r
set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = rep(1:8, each = 3), dose = rep(1:3, 8))
coda_multiverse(x, list(a = 1, b = 2), function(x, data, spec) c(value = spec * mean(coda_ilr(x))))
```

Testes com chamada direta no código: `uncertainty.R`. Estado: execução pendente.

### `coda_probability_relevance()`

Paired-draw compositional relevance

**Interface Rd**

```text
coda_probability_relevance(x, y, threshold, source = c("posterior", "bootstrap", "simulation"), iid = FALSE)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling.}
\item{y}{Positive compositional responses aligned with metadata; for relevance, paired draws matched to x.}
\item{threshold}{Positive pre-specified Aitchison distance threshold.}
\item{source}{Explicit draw provenance: posterior, bootstrap or simulation.}
\item{iid}{Compute binomial Monte Carlo standard error only if independent draws.}
```

**Retorno**

```text
List with comparison table, paired distance draws, provenance and interpretation.
```

**Detalhes**

```text
Computes fraction of paired Aitchison distances at or above threshold. Source must be explicitly supplied. Bootstrap fraction is not posterior probability or frequentist p-value. IID Monte Carlo SE is meaningful only for independent draws, not autocorrelated MCMC.
```

**Exemplo R**

```r
set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = rep(1:8, each = 3), dose = rep(1:3, 8))
coda_probability_relevance(x, x, 0.2, source = "simulation")
```

Testes com chamada direta no código: `uncertainty.R`. Estado: execução pendente.

### `coda_sensitivity()`

Auditable compositional sensitivity analysis

**Interface Rd**

```text
coda_sensitivity(x, scenarios, analysis, data = NULL, baseline = NULL, seed = NULL)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Composition matrix or supported data object; in relevance, paired positive draw matrix or three-dimensional array. For sensitivity, raw matrix may contain missing values requiring explicit handling.}
\item{scenarios}{At least two named scientifically admissible scenario specifications.}
\item{analysis}{Function(x, data, spec) returning a common finite named numeric vector.}
\item{data}{Complete aligned metadata data frame, or NULL when not needed.}
\item{baseline}{Name of reference scenario; defaults to first.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
```

**Retorno**

```text
List containing estimates, draws or scenario results and audit metadata.
```

**Detalhes**

```text
Runs explicitly named scenarios and retains failures and warnings. Callback returns a common named finite numeric vector with comparable estimands and units; baseline failure stops. Not p-value pooling or automatic model selection.
```

**Exemplo R**

```r
set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = rep(1:8, each = 3), dose = rep(1:3, 8))
coda_sensitivity(x, list(a = 1, b = 2), function(x, data, spec) c(value = spec * mean(coda_ilr(x))))
```

Testes com chamada direta no código: `uncertainty.R`. Estado: execução pendente.

### `coda_uncertainty()`

Summarize uncertainty draws

**Interface Rd**

```text
coda_uncertainty(draws, level = 0.95)
```

**Argumentos (fonte Rd)**

```text
\item{draws}{Retained draws per chain for Bayesian fits; numeric draw matrix/array or supported result for uncertainty summaries.}
\item{level}{Marginal confidence or credible level strictly between zero and one.}
```

**Retorno**

```text
Marginal summary matrix or data frame, according to input class.
```

**Detalhes**

```text
Summarizes numeric draw matrices or draw x row x part arrays. Bootstrap objects return bootstrap intervals; Bayesian fits return credible intervals. Raw quantiles are descriptive unless provenance establishes inference.
```

**Exemplo R**

```r
set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = rep(1:8, each = 3), dose = rep(1:3, 8))
coda_uncertainty(matrix(1:20, 10, 2))
```

Testes com chamada direta no código: `uncertainty.R`. Estado: execução pendente.

### `coda_uncertainty_propagate()`

Monte Carlo propagation of input uncertainty

**Interface Rd**

```text
coda_uncertainty_propagate(generator, statistic, B = 1000L, seed = NULL, level = 0.95)
```

**Argumentos (fonte Rd)**

```text
\item{generator}{Function with no arguments generating one joint uncertainty realization.}
\item{statistic}{Function(x, data, index) returning a finite fixed-length named numeric vector for bootstrap; for propagation, function(draw). index contains source row and resampled group IDs.}
\item{B}{Number of bootstrap or Monte Carlo repetitions, at least two.}
\item{seed}{Optional local integer random seed; previous RNG state restored.}
\item{level}{Marginal confidence or credible level strictly between zero and one.}
```

**Retorno**

```text
List containing estimates, draws or scenario results and audit metadata.
```

**Detalhes**

```text
The generator must encode all scientifically required dependence and measurement uncertainty. Callback output is a fixed named numeric vector. Errors are not silently discarded.
```

**Exemplo R**

```r
set.seed(505)
x <- matrix(exp(rnorm(72)), 24, 3,
            dimnames = list(NULL, c("A", "B", "C")))
d <- data.frame(group = rep(1:8, each = 3), dose = rep(1:3, 8))
coda_uncertainty_propagate(function() rnorm(3), function(z) c(sum = sum(z)), B = 20, seed = 1)
```

Testes com chamada direta no código: `uncertainty.R`. Estado: execução pendente.

## Módulo: visualization

### `coda_eda()`

Exploratory compositional summaries

**Interface Rd**

```text
coda_eda(x, total = 1)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Positive numeric input with at least two observations.}
  \item{total}{Closure constant for reported center.}
```

**Retorno**

```text
S3 agri_coda_eda list with audit, center, variation matrix, total variation, ILR coordinates and distances.
```

**Detalhes**

```text
Provides descriptive statistics only. Distance matrix uses quadratic memory in sample size.
```

**Exemplo R**

```r
e <- coda_eda(rbind(c(2, 3, 5), c(4, 3, 3)))
e$center
```

Testes com chamada direta no código: `core.R`. Estado: execução pendente.

### `coda_ternary()`

Plot a three-part composition

**Interface Rd**

```text
coda_ternary(x, col = "#246B52", pch = 19, main = "Ternary composition", ...)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Nonnegative numeric input with exactly three parts.}
  \item{col}{Point color(s).}
  \item{pch}{Point symbol(s).}
  \item{main}{Plot title.}
  \item{...}{Additional arguments passed to graphics::points.}
```

**Retorno**

```text
Invisibly returns two-dimensional plotting coordinates.
```

**Detalhes**

```text
First part is left vertex, second right vertex, third top vertex. Boundary zeros are permitted. This is a barycentric plot, not an Aitchison isometric map.
```

**Exemplo R**

```r
coda_ternary(rbind(c(sand = 50, silt = 30, clay = 20),
  c(sand = 40, silt = 35, clay = 25)))
```

Testes com chamada direta no código: `core.R`. Estado: execução pendente.

## Módulo: weights

### `coda_weighted_clr()`

Weighted centered logratios

**Interface Rd**

```text
coda_weighted_clr(x, weights)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Positive compositions.}
  \item{weights}{Positive named weights in part order; normalized to sum D.}
```

**Retorno**

```text
Weighted centered logratio matrix with weights attribute.
```

**Detalhes**

```text
Subtracts weighted mean log abundance. For weighted Euclidean distance multiply columns by square roots of weights. Equal weights recover CLR.
```

**Exemplo R**

```r
coda_weighted_clr(c(A=1,B=2,C=4),c(A=1,B=2,C=1))
```

Testes com chamada direta no código: `advanced.R`. Estado: execução pendente.

### `coda_weighted_ilr()`

Weighted isometric logratio coordinates

**Interface Rd**

```text
coda_weighted_ilr(x, weights)
```

**Argumentos (fonte Rd)**

```text
\item{x}{Positive compositions.}
  \item{weights}{Positive named part weights in part order.}
```

**Retorno**

```text
Coordinates with normalized weights and weighted_basis attributes.
```

**Detalhes**

```text
Orthonormal coordinates for the weighted metric with weights summing to D; distinct from observation weights.
```

**Exemplo R**

```r
coda_weighted_ilr(c(A=1,B=2,C=4),c(A=1,B=2,C=1))
```

Testes com chamada direta no código: `advanced.R`. Estado: execução pendente.

### `coda_weighted_ilr_inv()`

Inverse weighted ILR

**Interface Rd**

```text
coda_weighted_ilr_inv(z, weights = attr(z,"weights"),
  basis = attr(z,"weighted_basis"), total = 1)
```

**Argumentos (fonte Rd)**

```text
\item{z}{Named weighted ILR coordinates.}
  \item{weights}{Fitted part weights.}
  \item{basis}{Fitted weighted basis.}
  \item{total}{Closure constant.}
```

**Retorno**

```text
Composition matrix.
```

**Detalhes**

```text
Retain weights and basis from the forward transformation.
```

**Exemplo R**

```r
z <- coda_weighted_ilr(c(A=1,B=2,C=4),c(A=1,B=2,C=1))
coda_weighted_ilr_inv(z)
```

Testes com chamada direta no código: `advanced.R`. Estado: execução pendente.
