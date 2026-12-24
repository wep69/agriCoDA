# agriCoDA 0.3.0: relatório de entrega

**Status:** candidato de desenvolvimento, não release estável validado. Construído a partir do ZIP 0.2.0; preserva as 46 exportações existentes, acrescenta 15 e totaliza 61 páginas Rd individuais. Núcleo R base/S3 com dependências opcionais; nenhuma implementação de DRIS/CND.

## Blocos abrangidos

| Bloco | Escopo | Estado |
|---|---|---|
| 18 | PCA ILR | Código e testes escritos |
| 19 | PCoA Aitchison | Código e testes escritos |
| 20 | Ward, complete, average, k-means, PAM | Código e testes escritos |
| 21 | Misturas logístico-normais | Adaptador mclust escrito |
| 22 | PLS e LDA/QDA | Adaptadores pls e MASS escritos |
| 23 | PCA MCD e esparsa | Adaptadores MASS e elasticnet escritos |
| 24 | Biplot, dendrograma, heatmap, estabilidade, PERMANOVA, dispersão e proporcionalidade | Código e testes escritos |

## Validação efetivamente realizada

- Verificação matemática independente em Python/NumPy/SciPy, 100 matrizes de 40 linhas, D=2,3,5,10,30, semente 3030. Dez identidades verificadas a tolerância 1e-9. Ver `docs/reference_validation_030_output.txt`.
- Exemplo sintético separado (30 observações, duas classes geradas): ARI=1, silhueta média=0.921158. Resultado da implementação independente de referência, não do pacote R e não uma avaliação geral de desempenho.
- Fixture congelada `inst/extdata/reference_030.csv`: valores de autovalores, rho e silhueta confrontáveis com testes em R.
- Auditoria estática de nomes exportados e páginas Rd, delimitadores lexicais e ausência de funções específicas DRIS/CND. Não equivale a parser R/Rd.

## Pendências e limitações

R/Rscript indisponível no ambiente. Tentativa curta de atualização dos índices apt não teve sucesso. Não foram executados R CMD build, INSTALL, check, exemplos R ou testes de backends. Os testes de integração foram escritos e a CI de dependências opcionais configurada, mas não executada. Não há tar.gz produzido pelo R, binário Windows ou aprovação CRAN. O ZIP é código-fonte, não pacote certificado. Autoria e manutenção permanecem provisórias; nome, licença e compatibilidade de dependências devem ser confirmados antes da publicação.

Decisões: PCA resistente via MCD, não ROBPCA; PCA esparsa em base ILR fixa, não seleção direta de partes; misturas gaussianas em ILR; PLS escalar sem seleção automática; estabilidade IID, não reamostragem hierárquica; PERMANOVA automática somente DIC de uma via e DBC completo. Não alegamos inovação dos métodos de backend. Etapa seguinte, após validação em R: 0.4.0 regressão e experimentação, blocos 25 a 32.

## Resultado numérico independente

```text
Independent NumPy/SciPy reference, 100 matrices (40 rows, D=2,3,5,10,30); seed=3030
pca_total_variation: 2.48689957516e-14
clr_reconstruction: 2.53130849615e-14
pca_distance: 2.6645352591e-14
pcoa_distance: 1.42108547152e-14
basis_eigenvalues: 1.11022302463e-14
basis_distance: 5.3290705182e-15
biplot_reconstruction: 8.881784197e-16
rho_symmetry: 0
rho_identity: 2.49800180541e-16
center_closure: 3.33066907388e-16
One separated synthetic example: adjusted Rand index=1.000000; mean silhouette=0.921158; minimum silhouette=0.857831
PASS: all 10 numerical identities within 1e-9. No R or optional backend runtime execution.
```

## Auditoria de compatibilidade estática

Os 10 arquivos R da versão 0.2.0 foram preservados byte a byte, assim como as 46 exportações. 61 páginas Rd apresentam chaves balanceadas em verificação lexical. Não houve regressão executada em R.
