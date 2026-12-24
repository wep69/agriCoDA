# agriCoDA 0.7.0: relatório de desenvolvimento e auditoria

Candidato a release, blocos 47–54.

- 145 exportações (24 novas); 145 arquivos Rd; 26 arquivos R.
- 22 arquivos R prévios preservados byte a byte em comparação com o ZIP 0.6.0.
- Sete arquivos de teste R acumulados; novo `tests/extensions.R`.
- Nenhuma nova dependência externa obrigatória; `grDevices` do R acrescentado a Imports, `pls` já constava em Suggests.
- DRIS/CND excluído.
- 241 arquivos no ZIP, incluindo este relatório.

## Validação independente efetivamente executada

```text
80 matrices; seed 7070; D=2,3,5,10; n=32; NumPy/SciPy independent reference.
kriging_weight_sum: 8.881784197e-16
kriging_rotation: 1.11022302463e-15
kriging_covariance_rotation: 2.22044604925e-15
spatial_prediction_closure: 2.22044604925e-16
spatial_covariance_psd_violation: 0
kriging_interpolation: 3.67622599029e-14
kriging_augmented_system: 4.16333634234e-16
var_rotation: 5.66213742559e-15
forecast_closure: 3.33066907388e-16
haar_parseval: 1.70530256582e-13
haar_rotation: 5.68434188608e-14
size_shape_reconstruction: 2.13162820728e-14
equal_block_inertia: 3.33066907388e-16
block_loading_contribution: 2.55351295664e-15
scheffe_parameter_recovery: 4.99600361081e-15
lattice_closure: 0
PASS: 16 identities, tolerance 1e-9. R implementation not executed.
```

## Auditoria estática

```text
PASS: 26 R modules; 145 exported functions match source and Rd aliases.
PASS: lexical delimiter scan; no DRIS/CND-specific function in R source.
LIMIT: no R parser, package build, Rd parser or R execution performed.
```

A verificação lexical não é um parser R. R/Rscript não foram encontrados no ambiente. R CMD build, INSTALL, check, testes R, exemplos Rd, integração contínua e validação dos backends permanecem pendentes. Não se afirma compatibilidade de execução, apenas preservação de fontes e correspondência estática das exportações. Os valores congelados em `inst/extdata/reference_070*.csv` devem ser usados para verificar a implementação R.

## Decisões e limitações

Krigagem exponencial separável com range/nugget fixos, covariância plug-in, coordenadas projetadas; cokrigagem restrita a dados collocated. Simulação espacial conjunta, mas sem incerteza de parâmetros. VAR em séries regulares, com inovação gaussiana e parâmetros fixos na previsão; não há modelo espaço-temporal conjunto. Haar DWT exclusivamente descritiva e dyádica. Multibloco por concatenação ponderada, não MFA ou MB-PLS completos. Completude declarada, Hellinger alternativa não subcomposicional. Morfometria de medidas comensuráveis, não landmarks. Misturas de Scheffé lineares/quadráticas e busca finita, sem ótimo contínuo garantido. Autoria/metadados provisórios. Não foi verificada a licença de bases reais, pois não foram incorporadas.

## Validação local

```sh
R CMD build agriCoDA
R CMD check --no-manual agriCoDA_0.7.0.tar.gz
R CMD INSTALL agriCoDA_0.7.0.tar.gz
Rscript agriCoDA/tests/extensions.R
python agriCoDA/dev/reference_validation_070.py
```

Executar também os seis testes R anteriores. Instalar `pls` para testar PLS. A CI configurada não foi executada.

## Roadmap

54/64 blocos abrangidos por código inicial (84,375% do planejamento, não da validação). Próxima versão 0.9.0: congelamento da API, correções dos testes acumulados em R, revisão dos pressupostos, benchmarks com dados reais licenciados, vinhetas e relatórios, documentação de instalação, auditoria das dependências e preparação para release.
