# Fit a frozen compositional learning workflow

Fit a frozen compositional learning workflow.

## Usage

``` r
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
# S3 method for class 'agri_coda_ml'
predict(object, newdata, ...)
```

## Arguments

- x:

  Numeric matrix or data frame, rows as samples and named columns as
  parts. Supply raw finite nonnegative observations to learning
  workflows; direct logratio methods require positive data.

- y:

  Aligned numeric outcome vector. Binary training outcomes must be coded
  0/1 and contain both classes; otherwise continuous.

- method:

  Method from the stated choices; unsupervised clustering accepts ward,
  kmeans, pam, complete or average.

- family:

  Gaussian continuous outcome or binomial binary outcome.

- transform:

  Frozen feature representation: ILR, CLR, ALR, alpha or ChiPower.
  Direct balance/logcontrast require the default ILR label and operate
  on parts.

- power:

  Power for alpha or ChiPower transformation.

- denominator:

  Named ALR reference part, retained during training screening.

- filter:

  Named list of min_prevalence, min_mean and/or max_parts; learned in
  each training fold.

- delta:

  Optional fixed positive replacement fraction on unit closure. Required
  with explicit mechanism if using logratios on zeros.

- mechanism:

  Explicit zero mechanism: rounded or sampling. Structural zeros are not
  supported by replacement.

- params:

  Named backend hyperparameters; see Details and methods registry.

- seed:

  Integer seed, or NULL to use current RNG state.

- object:

  Fitted agriCoDA model or omics object appropriate to the function.

- newdata:

  New raw observations with the original part names and order.

- ...:

  Arguments passed to coda_ml for wrappers; predict methods use no
  additional arguments.

## Value

An agri_coda_ml model with training recipe and fitted engine.

## Details

Ridge supports Gaussian and binary outcomes; direct logcontrast and
balance are Gaussian only. Ranger, xgboost, e1071 optional. Parameters:
ridge lambda; logcontrast lambda, alpha, tol, maxit; balance max_size,
complexity, allowed_numerator, allowed_denominator, max_candidates;
forest num.trees, mtry, min.node.size, max.depth; boosting nrounds,
max_depth, eta, min_child_weight, subsample, colsample_bytree, lambda,
alpha; SVM cost, gamma, epsilon, kernel. No external preprocessing or
built-in tuning. Predict on original raw parts.

## Examples

``` r
# \donttest{
# coda_ml-01: Fit continuous ridge prediction
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_ml(x,y,method="ridge"); print(head(predict(f,x)))
})
#> [1] 5.284556 5.400339 5.438803 5.611327 5.327147 5.299606
# }

# \donttest{
# coda_ml-02: Fit binary ridge prediction
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_ml(x,binary,family="binomial"); print(head(predict(f,x)))
})
#> [1] 0.4906609 0.5119349 0.4929515 0.5045343 0.4715654 0.5325766
# }

# \donttest{
# coda_ml-03: Use a power transformation for boundary observations
local({
  source(system.file("examples", "contrastive", "fixture.R",
                     package = "agriCoDA"), local = TRUE)
  f<-coda_ml(xz,y,transform="alpha",power=.5); print(head(predict(f,xz)))
})
#> [1] 7.138291 5.299110 5.439295 6.916701 5.478730 5.119322
# }
```
