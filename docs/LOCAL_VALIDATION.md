# Validação local e condições para release

## Comandos

```sh
R CMD build agriCoDA
R CMD check --no-manual agriCoDA_0.5.0.tar.gz
R CMD INSTALL agriCoDA_0.5.0.tar.gz
Rscript agriCoDA/tests/core.R
Rscript agriCoDA/tests/advanced.R
Rscript agriCoDA/tests/multivariate.R
Rscript agriCoDA/tests/regression.R
Rscript agriCoDA/dev/compare_backends.R
```

Instale `compositions`, `easyCODA` e `MASS` para testes opcionais. Se não instalados, `_R_CHECK_FORCE_SUGGESTS_=false` permite verificar o núcleo, mas não certifica as integrações. A CI de Windows, Linux e macOS está configurada, sem resultados de execução. Substitua os metadados provisórios antes de publicar.

## Referência matemática independente

Executar com Python, NumPy e SciPy instalados: `python agriCoDA/dev/reference_validation.py` e `python agriCoDA/dev/reference_validation_020.py`. Os scripts geram fixtures numéricos utilizados pelos testes R. Os relatórios incluídos correspondem a verificações independentes executadas, não a testes R. `python agriCoDA/dev/static_audit.py` verifica exportações, aliases e delimitadores.

Ver `RELEASE_030.md` e `METHODS_030.md` para estado e limites. R CMD check sem erros e avisos não justificados, execução dos exemplos e comparação de backends são condições para declarar uma versão estável. Revisar notas de check, metadados, licenças, nome e documentação. Não há comprovação de desempenho agronômico ou novidade metodológica.

## Validação 0.3.0

Instalar as dependências opcionais em R: `install.packages(c("MASS", "cluster", "elasticnet", "mclust", "pls", "vegan"))`. Executar `Rscript agriCoDA/tests/multivariate.R` após instalar a versão 0.3.0. Os testes opcionais só rodam quando os respectivos pacotes estão disponíveis; a CI completa deve instalar todos.

Referência independente: `python agriCoDA/dev/reference_validation_030.py` (NumPy, SciPy, scikit-learn). Os valores congelados estão em `inst/extdata/reference_030.csv`. A execução de Python não é substituta da execução em R.

## Validação 0.4.0

Instalar `DirichletReg`, `nnet` e `nlme` para validar backends opcionais. Rodar `Rscript agriCoDA/tests/regression.R` após instalação. A CI de regressão instala os três explicitamente. `python agriCoDA/dev/reference_validation_040.py` gera fixtures e avaliação independente; NumPy e SciPy são necessários. Não substitui o runtime R.

## Validação 0.5.0

```sh
R CMD build agriCoDA
R CMD check --no-manual agriCoDA_0.5.0.tar.gz
R CMD INSTALL agriCoDA_0.5.0.tar.gz
Rscript agriCoDA/tests/uncertainty.R
python agriCoDA/dev/reference_validation_050.py
```

Run all four prior R test files as well. Install `posterior` for diagnostics; the new CI workflow includes it. The Python script is an independent mathematical reference, not an R test. See RELEASE_050.md.

## 0.6.0 learning and omics

Run `Rscript agriCoDA/tests/learning.R` after installing. Install `ranger`, `xgboost`, `e1071` to exercise optional engines. The test covers frozen optimization fixture, scale invariance, explicit zero handling, fold-local feature screening (including part observed only in held-out farm), strict group separation, binary probabilities and omics totals. The Python independent reference can be reproduced with `python agriCoDA/dev/reference_validation_060.py` (numpy, scipy, scikit-learn). No R runtime result is claimed.

## 0.7.0

Execute `R CMD build agriCoDA`, `R CMD check --no-manual agriCoDA_0.7.0.tar.gz`, `R CMD INSTALL agriCoDA_0.7.0.tar.gz` e todos os sete testes em `tests/`. Para o PLS multibloco instale `pls`. A CI inclui `extensions.yaml`. Referência independente: `python agriCoDA/dev/reference_validation_070.py` (NumPy/SciPy). O script gera dois CSV congelados para teste em R. Não houve execução do pacote R no ambiente de entrega.

## 0.9.0 consolidation
From extracted package root run `Rscript dev/validate_release.R` for a core-oriented check without building vignettes, or `Rscript dev/validate_release.R full` after installing all suggested dependencies, knitr/rmarkdown and Pandoc. The output directory is excluded from builds. Inspect every log, skips and check warnings/notes. `python dev/audit_090.py` regenerates method inventory and `python dev/reference_validation_090.py` reproduces new independent calculations. No R execution occurred in the release environment.

## 1.0.0 candidate

Use `docs/INSTALL_100.md` and `docs/RELEASE_GATES_100.md`. The new validation runner is version-aware, creates fresh log directories and checks the final `R CMD check` summary. This is a candidate, not a certified release. Historical instructions above refer to earlier snapshots.
