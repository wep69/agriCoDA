# Registro metodológico 0.2.0

## Escopo e decisões

Blocos 11–17 do plano revisado. Núcleo geral, sem DRIS/CND. A classificação científica de zeros é informada pelo usuário; dados são preservados em `raw`, com a composição preparada em `composition`. `changed` identifica células substituídas/imputadas, não todas as células cujo valor mudou após fechamento. `coda_audit()` informa prontidão da origem e do estado atual. Não remover observações automaticamente.

| Método | Equação / definição | Limitação / validação |
|---|---|---|
| Substituição multiplicativa | Para k zeros e fração δ, zeros recebem δ, partes positivas fechadas recebem (1-kδ)p_j. | Preserva razões observadas; δ definido pelo usuário. Não serve para zeros estruturais. |
| Censura | δ_ij = fração × LD_ij / total conhecido_i. | Censura indicada por zero em dados brutos; reescala valores positivos. Não é EM nem verossimilhança censurada. |
| Ausência NA | log x_m = log r_m + média_{j observado}(log x_j - log r_j). | Referência positiva fornecida; centro apenas do treinamento. Não é imputação múltipla nem solução MNAR. |
| Alfa | u = C(x^α); z = (D u - 1)V/α; α=0: ILR. | Zeros somente com α>0; domínio inverso limitado. V pode ter orientação distinta de outras bibliotecas. |
| ChiPower | u = C(x^λ); m = média de u no treinamento; t = (sqrt(D)u/sqrt(m)-1)/λ; z = t + média(t). | λ>0, cada componente observado no treinamento; translação e massas congeladas. Geometria não necessariamente isométrica. |
| CLR ponderada | c_j = log x_j - sum(w log x)/sum(w); sum(w)=D. | Pesos das partes, não dos indivíduos. Distância usa sqrt(w)c. |
| ILR ponderada | z = (sqrt(w)c)Q, Q'Q=I, Q'sqrt(w)=0. | Base QR; distância equivalente à métrica ponderada. |
| Stress | s = (a'b)/(b'b), stress = norm(a-sb)/norm(a), a,b vetores de distâncias. | Distinção de erro sem reescala. O(n²) em memória. |
| Procrustes | Após centrar e normalizar, rho = soma dos valores singulares de B'A; resíduo 1-rho². | Completa dimensões com zeros; descrição, sem teste de permutação. |
| ALR | Menor stress relativo à geometria ILR, desempates por Procrustes e variância do log da proporção de referência. | Escolha descritiva, dependente da amostra. Não seleciona por desempenho preditivo. |
| Logístico-normal | z=ILR(x) ~ N(μ,Σ); covariância ML/n, retração fixa opcional para identidade escalada. | Positividade e covariância não singular; não é estimativa automática ótima de retração. |
| Dirichlet | log L = n[lgamma(sum α)-sum lgamma(α)+sum((α-1)mean log x)]. | Ajuste em log α; convergência e score verificados, sem IC ou covariáveis. |
| Densidades | Medida em x_1,...,x_(D-1) de composições unitárias; jacobiano ILR = 1/(sqrt(D)prod x_j). | Não confundir com densidade em coordenadas ILR ou medida de Hausdorff. |
| Outliers | Distância de Mahalanobis ao centro em ILR, covariância clássica ou MCD opcional. | Corte qui-quadrado descritivo, não p-valor calibrado; não excluir pontos. |

O benchmark retorna erros individuais e não substitui automaticamente zeros. Em dados com zeros é obrigatória uma referência positiva alinhada. Comparar com referência imputada é condicional às escolhas de imputação. Em aprendizado preditivo, seleção de transformação, potência, pesos, denominador e referência devem ocorrer dentro dos folds de treinamento. Não há CV aninhada nesta versão.

## Fontes consultadas para esta etapa (28/11/2026)

- Greenacre, M. (2024). The chiPower transformation: a valid alternative to logratio transformations in compositional data analysis. Advances in Data Analysis and Classification. DOI: https://doi.org/10.1007/s11634-024-00600-x ; documentação e código de referência: https://rdrr.io/cran/easyCODA/man/chiPower.html e https://rdrr.io/cran/easyCODA/src/R/chiPower.r . O código novo foi escrito a partir da definição matemática, com aplicação fora da amostra explícita.
- Tsagris, M.; Preston, S.; Wood, A. T. (2011). A data-based power transformation for compositional data. https://arxiv.org/abs/1106.1451 ; documentação do pacote Compositional: https://search.r-project.org/CRAN/refmans/Compositional/html/alfa.html .
- zCompositions: https://search.r-project.org/CRAN/refmans/zCompositions/html/00Index.html e https://cran.rstudio.org/web/packages/zCompositions/refman/zCompositions.html . Referência para métodos mais completos de zeros, censura e dados ausentes; não alegamos equivalência do procedimento simples implementado com lrEM ou cmultRepl.
- robCompositions: https://cloud.r-project.org/web/packages/robCompositions/refman/robCompositions.html . Referência de geometria ponderada e métodos resistentes; a convenção sum(w)=D é explicitamente escolhida aqui.

## Trabalho pendente

Adapter validado para zCompositions (EM, contagens), imputação múltipla, mecanismos estruturais, pesos estimados com CV, seleção preditiva, intervalos e testes calibrados para modelos de distribuição, estimação bayesiana, alternativas resistentes e auditoria abrangente. Comparação real com easyCODA/compositions programada, não executada. Não reivindicar novidade pelos métodos existentes.
