# agriCoDA 0.9.0: consolidação científica

## Escopo
Esta versão não acrescenta novos estimadores; preserva o núcleo da 0.7.0 e adiciona interfaces de documentação e relatório. DRIS/CND continua fora do escopo.

## Calibração inferencial
Simulação independente em Python para o contraste conjunto em duas populações balanceadas. Seja q=D-1, d a diferença entre médias ILR, S a covariância combinada e C=(1/n1+1/n2)S. Então T²=d'C^{-1}d e F=(n-q-1)T²/[q(n-2)], com graus de liberdade q e n-q-1 sob normalidade multivariada independente, covariância comum e hipótese nula. Fonte: https://www.itl.nist.gov/div898/software/dataplot/refman2/auxillar/2samphot.htm.

Fatores: n total=24,60,120; D=3,6; erros gaussianos ou t5 multivariados reescalados para covariância comum; efeito 0 ou 0,5 na primeira coordenada ILR. Covariância 0,5^|i-j|, 400 repetições por cenário, semente 9090, alfa 0,05. São 24 cenários e 9.600 repetições. `docs/simulation_090.csv` inclui rejeições, erro-padrão Monte Carlo e limites de Wilson de 95%. O intervalo quantifica incerteza da taxa simulada, não da composição. Sob t5, a distribuição F não é exata.

Resultados: rejeição sob H0 entre 3,0% e 6,75% (gaussiano) e 4,0% a 7,25% (t5); poder entre 12,25% e 81,75% (gaussiano), 14,5% a 82,0% (t5). Com n=24,D=3,t5, foram 29/400 rejeições; IC Monte Carlo de Wilson 5,10% a 10,22%. Não generalizar a um padrão de inflação universal, nem interpretar diferenças pequenas entre cenários como conclusivas sem maior número de repetições. Com n=120,D=3,gaussiano o poder foi 81,75%; com D=6, 64,0%, para o mesmo efeito especificado na primeira coordenada.

## Morfometria de Iris
Observações reais: 150 flores, três espécies, quatro dimensões lineares em cm, provenientes de scikit-learn `load_iris` (1.8.0 local). R `datasets::iris` é o correspondente para o roteiro local, sujeito a conferência de versão. Define-se tamanho g(x)=exp(mean(log(x))) e forma CLR=log(x)-log(g(x)). As quatro medidas não são partes exaustivas de uma massa: a análise é de tamanho e forma, não de composição física completa. PCA em ILR explicou 96,7993%, 2,7346%, 0,4662% nos três eixos. O tamanho geométrico médio (cm) por espécie foi 1,5381; 3,0829; 3,8296, respectivamente setosa, versicolor, virginica. A regressão alométrica conjunta é descritiva, confunde variação intra e interespecífica e não deve ser interpretada como curva longitudinal de crescimento. Arquivos `iris_case_090.csv` e `iris_allometry_090.csv` contêm as estimativas. Fontes: https://stat.ethz.ch/R-manual/R-devel/library/datasets/html/iris.html e https://scikit-learn.org/stable/modules/generated/sklearn.datasets.load_iris.html.

## GEMAS
O roteiro externo analisa areia, silte, argila do conjunto `robCompositions::gemas`, com auditoria e número de linhas excluídas. Não houve carregamento dos dados nem resultados numéricos. A seleção de linhas estritamente positivas é uma opção descritiva, sujeita a viés; não constitui tratamento geral de zeros. Fonte: https://cran.rstudio.com/web/packages/robCompositions/refman/robCompositions.html. Nenhum dado bruto externo foi redistribuído.

## Comparadores e limites
Veja BENCHMARK_PLAN_090.md para equivalências planejadas. Não há comparação executada entre pacotes R nesta entrega. Não há alegação de novidade, aprovação no CRAN ou desempenho em campo. O registro de referências identifica fontes consultadas; a verificação bibliográfica completa para artigo permanece pendente.
