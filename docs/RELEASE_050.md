# agriCoDA 0.5.0 | Relatório de desenvolvimento

Candidato de desenvolvimento, blocos 33–38 do roadmap. O código R da versão 0.4.0 foi mantido sem alterações. 19 novos exports, total 99; 19 arquivos R; documentação Rd correspondente. Sem funcionalidades especializadas DRIS/CND. Arquitetura S3, `posterior` em Suggests. Metadados de autoria/contato continuam provisórios.

## Auditoria e execução

- Auditoria estática de exportações, funções e aliases Rd, delimitadores e ausência de DRIS/CND realizada.
- 100 matrizes simuladas: 7 identidades matemáticas verificadas em Python/NumPy/SciPy; tolerância 1e-9.
- Cobertura prior-preditiva do intervalo marginal conjugado: 948/1000 (94,8%) para nominal 95%; não é cobertura frequentista uniforme, nem validação de todos os parâmetros.
- 20.000 sorteios independentes de posterior MNIW para a amostra congelada; diferenças máximas das médias amostrais e teóricas: B=0,0010674 e Sigma=0,0018973. Resultado Monte Carlo, não tolerância de igualdade exata.
- Gibbs independente: 4 cadeias, 300 warmup, 800 sorteios retidos por cadeia; menor autovalor das matrizes retidas 0,04671346. Este cenário verifica positividade, não prova convergência; sem diagnóstico R-hat/ESS executado nesta entrega.
- Comparação de bootstrap: 300 experimentos com 20 conglomerados de tamanho 5, efeitos aleatórios N(0,1), erro N(0,0,5²), 399 réplicas por método. Cobertura percentil de 95% para média da primeira coordenada ILR: linhas 185/300 (61,7%), conglomerados 281/300 (93,7%). Cenário específico, não garantia universal. Erro-padrão Monte Carlo da taxa: aproximadamente 2,8 e 1,4 pontos percentuais, respectivamente.

Veja `docs/reference_validation_050_output.txt`, `dev/reference_validation_050.py`, `inst/extdata/reference_050*.csv`, `tests/uncertainty.R`.

## Estado real

R/Rscript indisponíveis neste ambiente. Nenhum R CMD build, INSTALL, check, teste de exemplos, parsing completo ou CI executado. O ZIP é um arquivo de código-fonte, não um tarball CRAN nem binário. Os testes escritos devem ser executados no R, com e sem backends opcionais. O modelo Gibbs precisa de validação extensiva, diagnósticos, testes de recuperação e comparação com uma implementação independente de referência antes de uso científico confirmatório. As versões anteriores também permanecem sem certificação em R; não se presume que funcionem por terem sido preservadas.

## Limites de escopo

Bootstrap hierárquico de múltiplos níveis, BCa, bayesiano não gaussiano, efeitos aleatórios cruzados/aninhados, inclinações aleatórias e predição condicional aos grupos observados ficam pendentes. Não há seleção automática de priors, cenários ou limiares agronômicos. O pacote preserva as diferenças entre probabilidade posterior, frequência bootstrap, equivalência e relevância pontual. `coda_bayes_mixed` não substitui a modelagem de parcelas subdivididas ou de medidas repetidas AR1. A documentação detalha as hipóteses e os estimandos.

## Próxima fase: 0.6.0

Blocos 39–46: seleção de balanços, regularização, ML, validação aninhada e agrupada, dados ômicos e proporcionalidade/redes quando pertinentes. Antes de ampliar, executar a validação R acumulada, especialmente os testes de 0.4.0–0.5.0.
