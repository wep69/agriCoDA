# agriCoDA 0.6.0: relatório de desenvolvimento e validação

Data: 28/11/2026. Versão candidata, não submetida ao CRAN. Base: `agriCoDA_0.5.0_source.zip`. Scientific Package Builder: escopo, comparação inicial, arquitetura/API, implementação, validação independente, documentação, testes e auditoria; gates de execução R e release permanecem abertos.

## Entrega

- 22 novos exports (121 acumulados), 22 módulos R (3 novos), 121 páginas Rd correspondentes às funções exportadas.
- 19 arquivos R anteriores preservados byte a byte e 99 exports anteriores mantidos. Objetos S3. Nenhuma nova dependência obrigatória.
- Arquivos novos: `R/selection.R`, `R/learning.R`, `R/omics.R`; `tests/learning.R`; `dev/reference_validation_060.py`; dois fixtures congelados; workflow `.github/workflows/learning.yaml`; documentação e registro metodológico.
- Backends opcionais novos: ranger, xgboost, e1071. Nenhum DRIS/CND específico.

## Blocos 39–46

| Bloco | Estado do código |
|---|---|
| 39 | Filtragem por prevalência/média/variância CLR, amalgamação |
| 40 | Seleção CV de candidatos preespecificados e busca gulosa de balanços |
| 41 | Elastic net log-contraste restrito, LASSO, estabilidade descritiva |
| 42 | Ridge e adaptadores floresta, boosting e SVM |
| 43 | PCA e agrupamento integrados com preparação |
| 44 | CV agrupada e aninhada, refit e registro dos folds |
| 45 | Dados ômicos, filtros, testes relativos e redes descritivas |
| 46 | Importância por pivot, cenários de perturbação e benchmark compartilhado |

Os blocos foram abrangidos por implementações iniciais. Não significa cobertura integral de todos os métodos candidatos, nem aprovação científica.

## Resultados executados independentemente em Python

40 matrizes sintéticas (50 linhas; D=3,6,12,25; semente 6060) e otimização comparadora SLSQP. Valores máximos absolutos:

| Propriedade | Erro |
|---|---:|
| Restrição soma zero | 2.22044604925e-16 |
| Diferença do objetivo proximal vs SLSQP | 7.5529860144e-13 |
| Invariância de predição à escala | 2.72004641033e-15 |
| Invariância ridge à rotação ILR | 3.10862446895e-15 |
| Preservação do complemento ortogonal pivot | 1.94908554001e-15 |
| Fechamento após amalgamação | 4.4408920985e-16 |
| Invariância do balanço à escala | 9.99200722163e-16 |
| Resíduo de gradiente proximal | 9.96853202733e-10 |

Tolerâncias: diferença de objetivo <1e-8 e demais medidas <1e-6. Todas passaram no script independente. Fixture sintético: intercepto 0.92393966; A 0.89116241; B -0.89116241; C, D, E zero dentro da precisão mostrada; lambda=.08, alpha=.5. Os testes R referenciam esses valores.

### Experimento ilustrativo de generalização por grupo

40 grupos, cinco observações por grupo. Composições próximas dentro dos grupos; desfechos gerados por efeito aleatório de grupo independente da composição e ruído individual. KNN de um vizinho em CLR (somente demonstração em Python; não backend novo do agriCoDA). Cinco folds:

| Partição | RMSE | Soma de grupos compartilhados entre treino e teste nos folds |
|---|---:|---:|
| Por linhas | 0.13624462 | 137 |
| Por grupos | 1.08315798 | 0 |

Demonstra que generalização para novas observações dos mesmos grupos e para novos grupos são problemas diferentes. Não constitui benchmark de superioridade do agriCoDA.

## Auditoria

| Gate | Status |
|---|---|
| Escopo, exclusão DRIS/CND | Verificado estaticamente |
| Compatibilidade de fontes 0.5.0 | 19 arquivos R idênticos e 99 exports preservados |
| Exportações, Rd, delimitadores léxicos | Passou auditoria estática |
| Validação matemática independente | Executada, arquivo de saída incluído |
| Testes R, incluindo fold de componente raro | Escritos, não executados |
| Validação de backends e comparação externa em R | Pendente |
| R CMD build / INSTALL / check | Pendentes |
| Metadados autoria/manutenção | Provisórios, substituir antes de release |

A consulta ao ambiente não encontrou R/Rscript e o cache de pacotes apt não ofereceu r-base-core. Não há validação pelo parser R ou Rd, nem teste de integração executado. Os scripts CI foram preparados, não disparados. O ZIP é código-fonte, não binário nem tarball gerado por R. Validação matemática em Python não garante equivalência de execução em R.

## Decisões e lacunas

Log-contraste penalizado nativo apenas gaussiano; ridge suporta binário. A busca de balanços é gulosa, sem termo de estabilidade incorporado ao objetivo; estabilidade descritiva separada. Fold agrupado sem estratificação de desfecho, ponderação igual por observação, ausência de CV temporal com lacunas, redes sem inferência de arestas, diferencial relativo de duas amostras independentes sem ajuste por covariáveis e importância pivot apenas para avaliação com linhas permutáveis. Núcleo denso; escalabilidade extrema não verificada. Não foram implementados CoDaCoRe, ANCOM-BC2 ou ALDEx2; nem análise causal ou inferência pós-seleção. Nenhum dado agronômico real usado. Nenhuma alegação de originalidade ou desempenho geral.

## Próxima versão 0.7.0

Blocos 47–54: geoestatística e CV espacial, séries temporais e validação prospectiva, composições múltiplas, análise multibloco, composições completas e forma, otimização de misturas. Priorizar verificação acumulada no ambiente R antes da ampliação.

**Arquivos distribuídos no ZIP:** 204.
