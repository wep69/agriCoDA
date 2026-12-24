# agriCoDA 0.6.0: registro metodológico

Data: 28/11/2026. Blocos 39 a 46. Candidato de desenvolvimento; não houve execução de R neste ambiente. O escopo exclui diagnóstico especializado DRIS/CND.

## 1. Delimitação e posicionamento

A versão integra seleção de partes, balanços e regressão regularizada; aprendizado supervisionado e exploração não supervisionada; validação agrupada e aninhada; fluxos ômicos de associações relativas e interpretação preditiva. Não é uma reprodução de selbal, CoDaCoRe, ANCOM-BC2 ou ALDEx2. O objetivo é combinar estimadores transparentes, preparação aprendida somente no treinamento, integração opcional e rastreabilidade. Não há alegação de novidade científica ou superioridade.

| Método/ecossistema | Capacidade | Decisão 0.6.0 |
|---|---|---|
| Lin et al. (2014) | LASSO log-contraste com restrição | Formulação de referência; solução proximal própria, validada independentemente |
| `glmnet` | LASSO/elastic net em coordenadas | Não equivale a restrição de soma zero sobre os coeficientes originais; referência de comparação futura |
| `selbal`, `codacore`, `coda4microbiome` | Seleção de razões e assinaturas | Comparadores futuros; busca gulosa nativa, orçamento explícito |
| `ranger`, `xgboost`, `e1071` | Modelos não lineares | Adaptadores opcionais com parâmetros explícitos |
| `ANCOMBC`, `ALDEx2` | Métodos específicos de abundância diferencial | Não reimplementados; análise de referência fixa é baseline relativo |
| `vegan`, `mclust`, `compositions` | Métodos anteriores | Preservados; comparação futura com backends |

## 2. Seleção, balanços e amalgamação

`coda_select_parts()` estima prevalência e média aritmética das proporções na composição original, exclui partes inteiramente ausentes e opcionalmente ordena a variância CLR na subcomposição restante. Não se trata de inferência de associação. Se a filtragem deixa menos de duas partes ou uma linha sem massa, há erro; não são removidas observações. O filtro para predição é treinado separadamente em cada fold.

Para dois conjuntos disjuntos R e S, de tamanhos r e s, o balanço é:

$$b(x)=\sqrt{rs/(r+s)}\left[\frac{1}{r}\sum_{j\in R}\log x_j-\frac{1}{s}\sum_{j\in S}\log x_j\right].$$

`coda_select_balances()` classifica candidatos preespecificados por MSE agrupado fora da amostra de seleção, penalizado por complexidade e custo científico explícito. O objetivo é $J(b)=MSE_{CV}(b)+\lambda_c(|R|+|S|)+P_A(b)$. Os custos devem estar em unidades de erro quadrático; candidatos e custos devem ser especificados independentemente dos resultados. O erro do candidato vencedor nesse CV não é desempenho externo.

`coda_balance_learning()` inicia por pares orientados, retém o par com menor MSE de treinamento e acrescenta uma parte a cada etapa até atingir o limite. Restrições em numerador e denominador e orçamento de candidatos são explícitos. Escolhe ao longo do caminho pela perda de treinamento penalizada. A seleção de tamanho e penalidade deve ser feita em CV aninhado; não é busca global nem o algoritmo CoDaCoRe. O termo de estabilidade no objetivo multicritério original ainda não foi integrado ao otimizador; há uma rotina separada de estabilidade.

`coda_amalgamation()` soma quantidades de grupos disjuntos que particionam a composição e fecha o resultado. Amalgamar por soma e construir balanço por média geométrica são operações distintas. A amalgamação não é necessariamente isométrica.

## 3. Elastic net log-contraste restrito

Resposta gaussiana escalar, composição positiva. Seja $Z=\operatorname{clr}(X)$ e $y$ a resposta. Minimizamos

$$\min_{a,\beta:\mathbf 1^T\beta=0}\frac{1}{2n}\|y-a\mathbf1-Z\beta\|_2^2+\lambda\left[\alpha\|\beta\|_1+\frac{1-\alpha}{2}\|\beta\|_2^2\right].$$

A restrição implica $Z\beta=\log(X)\beta$. A penalização incide nos D componentes originais, não em D-1 coordenadas ILR. A interceptação é não penalizada; são centrados os preditores e a resposta. O problema é convexo, com lambda > 0, alpha entre 0 e 1. Coeficientes penalizados não fornecem testes de hipóteses tradicionais. Se alpha=1 e o desenho é deficiente em posto, pode haver múltiplas soluções; não se reivindica unicidade dos coeficientes.

### 3.1. Algoritmo

Passo $t=1/\max(\|Z_c\|_2^2/n,10^{-12})$. Proximal para o termo regularizador com restrição:

$$b_j=\frac{S_{t\lambda\alpha}(v_j-\xi)}{1+t\lambda(1-\alpha)},\quad S_\tau(u)=\operatorname{sign}(u)\max(|u|-\tau,0).$$

Encontra-se $\xi$ por bisseção para que $\sum_j b_j=0$. Para alpha=0, o operador é projeção de média zero seguida de contração ridge. Utiliza-se aceleração de FISTA e verifica-se a norma infinita do mapeamento de gradiente proximal e o resíduo da restrição. Falha de convergência gera erro explícito; nenhuma solução é aceita silenciosamente.

`coda_lasso()` e `coda_elasticnet()` são interfaces para o mesmo estimador. O modelo direto suporta apenas resposta gaussiana. Para resposta binária, `coda_ml(method="ridge", family="binomial")` utiliza regressão logística penalizada em coordenadas selecionadas (BFGS com gradiente analítico). Ridge gaussiana usa SVD. Em ILR não escalada, a penalização ridge isotrópica é invariante a rotações ortonormais; não se estende essa propriedade a LASSO nas coordenadas, florestas, SVM arbitrária ou boosting.

`coda_stability_selection()` subamostra grupos independentes completos sem reposição, ajusta a penalização fixa e resume frequência de coeficientes acima de tolerância. Erros e número de ajustes válidos são mantidos. As frequências são descritivas; não implementa controle formal de PFER/FDR nem intervalos simultâneos.

## 4. Aprendizado supervisionado e não supervisionado

| Método | Resposta | Engine | Configurações |
|---|---|---|---|
| ridge | gaussiana/binária | base R | lambda |
| logcontrast | gaussiana | nativo | lambda, alpha, tol, maxit |
| balance | gaussiana | nativo | max_size, complexity, allowed_numerator, allowed_denominator, max_candidates |
| random_forest | gaussiana/binária | ranger | num.trees, mtry, min.node.size, max.depth |
| xgboost | gaussiana/binária | xgboost | nrounds, max_depth, eta, min_child_weight, subsample, colsample_bytree, lambda, alpha |
| svm | gaussiana/binária | e1071 | cost, gamma, epsilon, kernel |

Os modelos não lineares e ridge aceitam ILR, CLR, ALR, alfa ou ChiPower. ALR exige denominador retido. O uso de potência positiva pode admitir zeros, sujeito ao domínio do método. Log-contraste e balanço requerem partes positivas e operam diretamente sobre as partes preparadas. Zeros não recebem pseudovalor automático: a substituição multiplicativa exige delta e mecanismo rounded/sampling; zeros estruturais não devem ser substituídos. Não se faz inferência automática do mecanismo. O procedimento não aceita dados ausentes sem preparação explícita; pré-processamento que estima parâmetros no conjunto integral não deve ser usado antes de CV. Entradas brutas e nomes/ordem dos componentes são exigidos.

`coda_ml_unsupervised()` combina PCA e agrupamento anteriores em uma receita explícita de preparação. É exploração descritiva de dados completos, não validação de grupos. Utilize as funções de estabilidade da versão 0.3.0 para avaliação adicional.

## 5. Validação cruzada e prevenção de vazamento

`coda_grouped_cv()` sorteia a ordem de desempate de grupos, distribui grupos inteiros por tamanho para equilibrar o número de linhas. Não estratifica por classe; se um fold de treinamento binário não contém as duas classes, o ajuste falha. Não é CV temporal forward-chaining. Para séries temporais e dependências espaciais, o pesquisador deve planejar partições compatíveis; esta interface exige partição completa de teste e não implementa lacunas temporais ou buffers espaciais.

`coda_nested_cv()` implementa o seguinte protocolo:

1. Divide as unidades independentes em folds externos.
2. Dentro de cada conjunto externo de treinamento, constrói folds internos agrupados.
3. Ajusta filtros, substituição de zeros declarada, transformação, seleção de balanços/partes e cada candidato exclusivamente no treinamento interno. Congela a receita para predizer validação interna.
4. Seleciona candidato por MSE (contínuo) ou log loss (binário) fora dos folds internos. Um candidato que falha em qualquer fold interno é inelegível. Registra avisos e erros.
5. Reajusta o candidato escolhido no treinamento externo; prediz teste externo uma única vez. Erro em fold externo interrompe a análise, sem excluir observações.
6. Agrega as predições fora da amostra e calcula RMSE, MAE, R2 preditivo, ou log loss, Brier, acurácia com limiar 0.5 e AUC. Métricas ponderam linhas igualmente; não são ICs nem inferência de comparação entre modelos. Para refit final, faz nova CV interna no conjunto completo e ajusta o candidato vencedor, sem atribuir ao refit seu desempenho externo como estimativa independente.

O agrupamento precisa representar a unidade de generalização (fazenda, parcela, indivíduo, local ou safra independente). O usuário é responsável por codificar a dependência corretamente. As receitas internas não garantem ausência de vazamento se o usuário pré-filtrar usando desfechos externos, escolher configurações após olhar o teste ou se os grupos não forem independentes.

`coda_highdim_benchmark()` compara grades de estratégias usando os mesmos folds externos, registra falhas de estratégias e resultados. Selecionar um vencedor após olhar esses resultados requer nova avaliação independente.

## 6. Interpretação

`coda_feature_importance()` usa dados positivos de avaliação independentes, não os dados de treino. Para uma parte j, a direção pivot unitária é $v_j=\sqrt{(D-1)/D}$ no componente j e $-1/\sqrt{D(D-1)}$ nos demais. Substitui a projeção logratio nessa direção por uma permutação entre linhas, preservando a projeção ortogonal complementar e fechando o resultado. O aumento médio de perda é uma medida descritiva de dependência do modelo. Exige permutabilidade entre linhas; não implementa permutação por grupo, nem importância condicional, nem causalidade. Resultados podem ser negativos e não se somam em 100%.

`coda_model_explain()` multiplica uma parte por fator positivo e fecha a composição, preservando razões entre todas as demais partes. Compara predições com a referência. Mudanças de predição são cenários relativos, não efeitos causais ou recomendações de intervenção.

## 7. Ômicas

`coda_omics()` armazena contagens inteiras ou intensidades, preservando totais observados e metadados alinhados. Total de reads não identifica carga microbiana absoluta. `coda_omics_filter()` mantém total original, total retido e histórico de partes. Para predição, a filtragem deve ocorrer dentro da validação.

`coda_differential()` compara duas populações independentes por testes Welch de $\log[x_j/g(x_R)]$, para referência R e alvos j disjuntos, preespecificados. A diferença de médias logratio é estimada como segundo nível menos primeiro (ordem dos níveis do fator construído). A exponencial representa razão das razões geométricas. Intervalos são marginais; ajuste BH é padrão e depende dos pressupostos de controle de FDR (independência ou dependência apropriada), não garante controle sob qualquer estrutura. Testes não calculáveis permanecem na tabela. Sem correção de viés de amostragem, ajuste por covariáveis, medidas repetidas ou modelo de contagem; não é ANCOM-BC2 nem ALDEx2. A estabilidade da referência deve ser fundamentada e investigada em análise de sensibilidade. Não permite concluir alteração absoluta.

`coda_network()` constrói rede descritiva com limiar de rho CLR em valor absoluto ou variância de logratios máxima. Rho depende da referência CLR; a variância do logratio entre dois componentes positivos não depende da remoção de outros componentes. Limitar D evita custo quadrático sem controle; não há inferência de arestas, correção de multiplicidade de rede ou interpretação causal.

## 8. Validação e limitações

`dev/reference_validation_060.py` usa NumPy/SciPy/scikit-learn com semente 6060 e gera os fixtures congelados. Em 40 matrizes (n=50, D=3,6,12,25, dez por dimensão) compara a formulação proximal a uma minimização SLSQP independente com variáveis positivas/negativas e restrição linear. Verifica escala, ridge rotacional, direção pivot, fechamento e balanço. A simulação ilustrativa KNN (40 grupos, cinco linhas cada) compara CV por linha com CV agrupada; KNN não é um novo backend do pacote. Veja o relatório para valores efetivamente calculados. O cenário não prova desempenho geral dos estimadores; R não foi executado.

A arquitetura é S3 e preserva a API anterior. O núcleo denso, SVD, busca de pares e redes quadráticas requerem limites/triagem para alta dimensionalidade. Não há garantia de escalabilidade para milhões de features nem avaliação empírica com dados reais. As extensões para análise multibloco, espacial e temporal, seleção longitudinal, regressão esparsa binária restrita, calibração externa e integração ANCOMBC ficam pendentes. Diagnóstico especializado DRIS/CND segue excluído.

## 9. Referências verificadas e documentação técnica

Consulta em 28/11/2026. Referências centrais verificadas em duas fontes quando disponível.

- Lin, W.; Shi, P.; Feng, R.; Li, H. (2014). Variable selection in regression with compositional covariates. *Biometrika*, 101(4), 785–797. DOI: https://doi.org/10.1093/biomet/asu031. Editora: https://academic.oup.com/biomet/article-abstract/101/4/785/1775476 ; Duke: https://scholars.duke.edu/publication/1456169 .
- Gordon-Rodriguez et al. Learning sparse log-ratios for high-throughput sequencing data. DOI: https://doi.org/10.1093/bioinformatics/btab645. Editora: https://academic.oup.com/bioinformatics/article/38/1/157/6366546 ; PubMed: https://pubmed.ncbi.nlm.nih.gov/34498030/ ; CRAN: https://cran.r-project.org/package=codacore .
- Variable selection in microbiome compositional data analysis (2020). DOI: https://doi.org/10.1093/nargab/lqaa029. Editora: https://academic.oup.com/nargab/article/2/2/lqaa029/5836692 ; PMC: https://pmc.ncbi.nlm.nih.gov/articles/PMC7671404/ .
- Varma, S.; Simon, R. (2006). Bias in error estimation when using cross-validation for model selection. *BMC Bioinformatics*, 7, 91. DOI: https://doi.org/10.1186/1471-2105-7-91. Editora: https://link.springer.com/article/10.1186/1471-2105-7-91 ; PubMed: https://pubmed.ncbi.nlm.nih.gov/16504092/ .
- coda4microbiome: compositional data analysis for microbiome cross-sectional and longitudinal studies (2023). DOI: https://doi.org/10.1186/s12859-023-05205-3. Editora: https://link.springer.com/article/10.1186/s12859-023-05205-3 ; PMC: https://pmc.ncbi.nlm.nih.gov/articles/PMC9990256/ .
- `glmnet` documentação: https://search.r-project.org/CRAN/refmans/glmnet/html/glmnet.html .
- `ranger` predição: https://imbs-hl.github.io/ranger/reference/predict.ranger.html .
- `xgboost` treinamento: https://search.r-project.org/CRAN/refmans/xgboost/html/xgb.train.html .
- `e1071` SVM: https://search.r-project.org/CRAN/refmans/e1071/help/svm.html .
- `ANCOMBC` tutorial: https://www.bioconductor.org/packages/release/bioc/vignettes/ANCOMBC/inst/doc/ANCOMBC2.html .
