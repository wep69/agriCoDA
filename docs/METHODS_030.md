# agriCoDA 0.3.0: registro metodológico

Escopo: blocos 18 a 24, análise multivariada de composições estritamente positivas. Nenhuma imputação silenciosa. O módulo não inclui diagnóstico nutricional DRIS/CND. A matriz de entrada deve ter partes comparáveis, com nomes únicos e ordem fixa; para predição, a base ILR é congelada no ajuste. O total físico original continua acessível no objeto de dados; os métodos multivariados aqui analisam informação relativa.

## 1. Geometria e ordenação

Seja V uma matriz D por (D-1), com V'V=I e V'1=0. As coordenadas z=clr(x)V são isométricas à distância de Aitchison. Para Z centrada, a decomposição singular Z=U S W' fornece escores U S, autovalores s_j²/(n-1) e cargas por partes VW. A soma dos autovalores é a variação total (soma das variâncias de logratios / 2D). A PCA usa covariância, sem escalar cada coordenada, para preservar a invariância ortogonal. Os sinais e direções dentro de autoespaços repetidos não são identificáveis individualmente.

- `coda_pca`: `stats::prcomp`, rank numérico positivo; `predict` aplica a mesma transformação e centro.
- `coda_pcoa`: `stats::cmdscale` sobre distâncias de Aitchison. B=-J D² J/2 é semidefinida positiva teoricamente. Custo de memória O(n²). Não implementa correção para dissimilaridades não euclidianas.
- `coda_biplot`: alocação de valores singulares s^a e s^(1-a); o produto escores × cargas' reconstrói CLR centrada truncada. Sem magnificação arbitrária de vetores. Dois eixos distintos obrigatórios.
- `coda_robust_pca`: PCA da covariância MCD (`MASS::cov.rob`), não ROBPCA. Exige p=D-1 < h < n, posto completo e tamanho de subconjunto admissível. Fração de variância é da covariância MCD, não da covariância clássica. Não remove observações; não indicada para p >= n.
- `coda_sparse_pca`: `elasticnet::spca` com número alvo de cargas não nulas em coordenadas ILR. A seleção depende da base. Escores podem não ser ortogonais; não se interpreta sua variância como decomposição aditiva. Retorna o PEV do backend e o número efetivo de coeficientes não nulos. Não equivale à seleção de partes originais.

## 2. Agrupamento

`coda_cluster`: Ward.D2, complete, average, k-means e PAM (`cluster::pam`). Todos usam distância euclidiana nas coordenadas ILR. Os centros retornados são médias geométricas fechadas, inclusive para PAM; os medoides estão no objeto backend. Para ponto i, silhueta (b_i-a_i)/max(a_i,b_i); singleton=0. Silhuetas são opcionais (O(n²)). A escolha de k permanece decisão científica.

`coda_cluster_stability` (subamostragem sem reposição) e `coda_cluster_bootstrap` (reamostragem com reposição) comparam cada grupo original aos grupos reajustados, maximizando J(A,B)=|A∩B|/|A∪B| nos índices distintos presentes na réplica. Rótulos não são alinhados por número, e o pareamento não é bijetivo. Duplicatas contribuem para o ajuste, não para a contagem do Jaccard. Falhas são registradas por réplica; grupos ausentes retornam NA. Quantis 2,5% e 97,5% são descritivos, não IC. Exige independência entre linhas; não é bootstrap de blocos nem avaliação out-of-bag.

`coda_mixture`: mistura gaussiana nas coordenadas ILR via `mclust::Mclust`, inferindo componentes logístico-normais no simplex. BIC compara candidatos ajustados ao mesmo conjunto e geometria, sem provar grupos biológicos. Padrão de covariância esférica EII/VII para p>1, E/V em p=1; outros modelos admissíveis são selecionados explicitamente. Retorna probabilidades de pertencimento, incerteza e objeto do backend. Não inclui mistura Dirichlet ou zeros estruturais.

## 3. Métodos supervisionados

`coda_pls`: SIMPLS (`pls::plsr`) para resposta numérica escalar; sem reescalonamento por coordenada. Coeficientes log-contraste beta=V b satisfazem 1'beta=0. A predição usa a base e o ajuste congelados. Não seleciona automaticamente ncomp, não oferece validação cruzada interna nem estimativa de erro fora da amostra. Toda seleção, imputação, ponderação e transformação treinável deve ser reajustada dentro dos folds; utilizar folds por unidade experimental quando apropriado.

`coda_discriminant`: LDA/QDA (`MASS`), probabilidades a priori em ordem dos níveis. Exige posto completo da covariância intragrupo (combinada na LDA, por classe na QDA). Não inclui regularização de alta dimensão. Predição retorna classe e posterior do backend; as probabilidades exigem calibração externa para uso decisório.

## 4. Inferência por permutação

`coda_permanova`: `vegan::adonis2` sobre distâncias de Aitchison. Teste de uma via sob permutabilidade de unidades independentes. Para DBC completo, exatamente uma observação por tratamento em cada bloco, usa modelo aditivo bloco + tratamento, teste marginal do tratamento e permutação dentro de bloco. O teste do bloco não é retornado. Matrizes de permutação fornecidas pelo usuário são validadas quanto aos índices e, no DBC, ao respeito aos blocos. Não é solução geral para parcela subdividida, repetição temporal, espacialidade ou outros estratos de erro. A hipótese de permutabilidade e a aleatorização devem ser estabelecidas previamente.

`coda_dispersion`: `vegan::betadisper` + `vegan::permutest`, distância à mediana espacial (padrão) ou centroide; ajuste para tamanho amostral por padrão. Teste de resíduos permutados; não há ajuste automático de bloco. PERMANOVA pode responder a diferenças de dispersão e não demonstra isoladamente deslocamento de centroides.

## 5. Proporcionalidade e visualização

`coda_proportionality`: matriz de variação T_ij=var(log(x_i/x_j)); rho_ij=2 cov(clr_i,clr_j)/(var(clr_i)+var(clr_j))=1-T_ij/(var(clr_i)+var(clr_j)). Rho é simétrica, limitada entre -1 e 1 quando definida, mas depende da referência CLR (conjunto de partes); T é coerente por subcomposição. Denominador zero retorna NA. Nenhuma medida implica causalidade.

`coda_heatmap`: matrizes de T, rho ou CLR, sem padronização; ordenação descritiva por perfis. Matriz simétrica usa a mesma ordem em ambos os eixos. Valores indefinidos são rejeitados. Não é teste de significância nem rede causal.

## 6. Backends e referências de documentação consultadas (2026-11-28)

- CRAN Task View, Compositional Data Analysis: https://cran.r-project.org/web/views/CompositionalData.html
- compositions: https://cran.r-project.org/package=compositions
- mclust, manual: https://cran.r-project.org/web/packages/mclust/refman/mclust.html
- elasticnet, `spca`: https://cran.r-project.org/web/packages/elasticnet/refman/elasticnet.html
- pls, referência de predição: https://search.r-project.org/CRAN/refmans/pls/html/predict.mvr.html
- vegan, PERMANOVA: https://vegandevs.github.io/vegan/reference/adonis.html
- vegan, dispersão: https://vegandevs.github.io/vegan/reference/betadisper.html
- vegan, teste de dispersão: https://vegandevs.github.io/vegan/reference/permutest.betadisper.html
- permutações restritas: https://vegandevs.github.io/vegan/reference/permutations.html

Essas fontes verificam capacidades e interfaces metodológicas, não a execução dos adaptadores. MASS, cluster e funções stats são dependências/métodos existentes. As referências anteriores continuam em METHODS_020.md. Uma revisão sistemática de originalidade e verificação bibliográfica dupla continua pendente; não se declara novidade dos estimadores.
