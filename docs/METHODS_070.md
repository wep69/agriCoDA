# agriCoDA 0.7.0: registro científico dos métodos

## Escopo e maturidade

Blocos 47 a 54. Candidato a release: implementações R ainda não executadas. Todos os métodos desta versão são adaptações ou implementações de formulações conhecidas, não alegações de novidade. DRIS/CND fora do escopo. Os dados utilizados em exemplos e validação são sintéticos.

## 47–49. Geoestatística composicional

`coda_variogram`: para distâncias h agrupadas em intervalos, Γ(h) = Σ[(z_i − z_j)(z_i − z_j)^T]/(2N_h), com z = ILR(x). A matriz é semivariância cruzada empírica; o traço equivale à metade da média do quadrado da distância de Aitchison. Não ajusta automaticamente um modelo de variograma. Pares sem observações no intervalo retornam NA.

`coda_kriging` e `coda_cokriging`: modelo gaussiano multivariado separável, Cov(z(s_i), z(s_j)) = K_ij Σ, K_ij = exp(−h_ij/r) + η I(i=j). r é distância e-folding, η razão nugget/variância espacial. r e η são fixados pelo pesquisador; não se estima range por ML/REML. Média constante desconhecida estimada por GLS, Σ = E^T K^{-1} E/(n−1), com contração isotrópica opcional. São requeridas coordenadas projetadas, unidades comuns, sítios distintos e composições estritamente positivas; não há conversão de CRS nem tratamento automático de zeros. Para q ≥ n, a covariância não regularizada pode ser singular. A regularização não elimina problemas de identificabilidade.

Se C é a matriz de correlação cruzada entre treino e predição, u = K^{-1}1, d = 1 − C^T u e W = K^{-1}C + u d^T/(1^T u), então Z_hat = W^T Z. Cada coluna de W soma um. A matriz de covariância do erro em locais novos é Q = K_new − C^T K^{-1}C + dd^T/(1^T u). Para alvo latente, K_new não inclui nugget; para nova observação inclui nugget independente. Σ e Q definem a covariância separável dos erros de predição. A simulação utiliza A G chol(Σ), com AA^T = Q e G normal padrão. Os parâmetros de covariância são tratados como fixos; a variabilidade de sua estimação não é propagada. Inversão ILR fornece centros composicionais e simulações fechadas, não a média aritmética das proporções.

A cokrigagem collocated separável coincide com krigagem de pesos comuns quando todas as coordenadas estão disponíveis nos mesmos sítios. Não é uma implementação de LMC geral, variogramas com alcances diferentes, dados heterotópicos ou cokrigagem com covariáveis externas. `coda_spatial_cv` retém grupos inteiros, refaz o ajuste e calcula RMSE de Aitchison; grupos devem ser definidos geograficamente sem usar a resposta. Não implementa buffers ou ajuste aninhado de hiperparâmetros. `coda_map` é um gráfico de pontos em coordenadas projetadas; recebe valores opcionais (por exemplo, amplitude de intervalo marginal calculada a partir de simulações). Não gera rasters nem mapas cartográficos com CRS.

## 50–51. Séries temporais e análise multiescala

`coda_ts`: série de observações estritamente positivas e regulares; rejeita espaçamento irregular. Para meses de calendário com duração desigual, fornecer índice mensal inteiro. `coda_dynamic`: VAR(p) em ILR, z_t = a + Σ A_j z_{t−j} + ε_t, ε_t ~ N(0,Σ). Estimação conjunta por mínimos quadrados com penalidade ridge opcional nas inclinações; intercepto não penalizado. A penalidade é λ||B_lag||² em escala de soma dos quadrados, não em média. A matriz companheira fornece raio espectral; alerta quando ≥1, sem impor estabilidade. Σ usa divisor número de resíduos e contração isotrópica opcional. Não há seleção automática de p ou λ, sazonalidade explícita, ARIMA, covariáveis exógenas, dependência espaço-temporal conjunta ou correção de não estacionariedade.

`coda_forecast`: recursão VAR, simulações com inovações gaussianas conjuntas. Intervalos de predição marginais, condicionais aos parâmetros; quantis não formam região conjunta e seus limites não precisam somar ao total. `coda_temporal_cv`: janela de treino expansiva, horizonte fixado, erros por origem/horizonte, sem acesso a observações futuras. Origens sobrepostas não são independentes; não fornece inferência de diferenças de desempenho. `coda_changepoint`: maximiza k(n−k)/n ||mean(z_1:k)−mean(z_{k+1:n})||²; exploração de uma mudança média, não teste inferencial nem segmentação múltipla.

`coda_wavelet`: DWT Haar ortonormal para n=2^J; pares (a,b) viram (a+b)/√2 e (a−b)/√2. Soma das energias de detalhes e aproximação conserva ||Z||²_F (energia bruta, não variância centrada). A energia somada em coordenadas é invariante à rotação ILR ortonormal. Não há preenchimento, CWT Morlet, coerência, cone de influência ou significância. Integrações com outros pacotes wavelet devem reutilizar a base e as coordenadas armazenadas em `coda_ts`.

## 52. Múltiplos blocos

`coda_multiblock`: converte cada bloco em ILR, centra por médias de treinamento e aplica peso comum por bloco. `equal_inertia` usa w_b=1/√[||Z_b,c||²_F/(n−1)], `first_singular` usa inverso do primeiro desvio padrão singular, `equal` não reescala. O modo de primeiro singular é inspirado na MFA; não é implementação completa de MFA. As linhas devem representar as mesmas unidades, na mesma ordem. Se não há identificadores, assume-se alinhamento fornecido pelo usuário. Blocos constantes não admitem normalização por inércia ou primeiro singular.

`coda_multiblock_pca`: PCA por covariância sobre a concatenação ponderada; contribuição de bloco = soma dos quadrados dos loadings globais naquele bloco. `coda_multiblock_pls`: PLS1 SIMPLS (`pls` opcional) na mesma concatenação; não é um algoritmo de componentes latentes específicos de bloco. Transformações e pesos são reutilizados nas predições; estimá-los somente nos dados de treino. `coda_joint_analysis`: RV = tr(G_b G_c)/sqrt[tr(G_b²)tr(G_c²)], G_b = Z_b Z_b^T; associação descritiva, não causal ou inferencial. Não há seleção automática de hiperparâmetros multibloco, integração com amostras parcialmente pareadas ou análise de componentes comuns/distintos.

## 53. Completude, totais e morfometria

`coda_complete_analysis`: exige declaração explícita de que as partes são mutuamente exclusivas e exaustivas. Calcula centro aritmético, distância de Hellinger H(p,q)=||√p−√q||/√2 e PCA das raízes quadradas. Zeros são permitidos e não imputados. Hellinger não é geometria de Aitchison e não é invariante a subcomposições. A função não implementa todos os métodos discutidos na nova edição de Greenacre e não deduz completude a partir da soma.

`coda_total_relative`: preserva soma original e, se informado, total físico medido independentemente. Reconstrói quantidades por p_j T; exige que composição e T descrevam a mesma grandeza física. Não presume que soma de leituras, proporções ou intensidades represente quantidade absoluta. `coda_size_shape`: para medidas lineares positivas comensuráveis, tamanho g(x) e forma CLR/ILR. Identidade log(x)=log(g(x))1 + CLR(x). `coda_allometry`: regressão multivariada descritiva de ILR em log tamanho; inclinações CLR somam zero e inclinações log das medidas somam D. Não substitui morfometria geométrica por landmarks nem corrige erros de medida ou dependência amostral.

## 54. Misturas e decisão

`coda_mixture_design`: grade {D,m} de coordenadas inteiras não negativas com soma m, divididas por m. Cardinalidade sem restrições binom(m+D−1,D−1). Limites inferiores/superiores aplicados à grade; uma restrição contínua factível pode não ter ponto representado na resolução escolhida. Não é desenho ótimo ou plano de randomização. Fronteiras são válidas, sem logratio obrigatório.

`coda_mixture_regression`: modelo de Scheffé linear ou quadrático E(Y)=Σ β_j x_j + Σ_{j<k} β_jk x_j x_k, sem intercepto. Ajuste por mínimos quadrados, exige soma unitária e posto completo. Modelos saturados não estimam erro residual. `coda_optimize`: maximiza ou minimiza a predição na lista finita de misturas admissíveis; não prova ótimo contínuo. `coda_pareto`: identifica candidatos não dominados segundo direções de cada objetivo; retém empates. A decisão final necessita validação experimental, custos e restrições externas. Não implementa superfície de mistura-processo, efeitos aleatórios, otimização robusta ou intervalos para o ótimo.

## Referências e fontes de consulta

Páginas consultadas para fundamentar a arquitetura (metadados não submetidos a dupla verificação nesta etapa; links originais, sem DOI inferido):

- *Spatial analysis of compositional data: A historical review*. https://www.sciencedirect.com/science/article/pii/S0375674215301084
- *Guide for the spatial analysis of compositional data*. https://bgm.revistas.csic.es/index.php/bgm/article/view/544
- *Likelihood analysis for a class of spatial geostatistical compositional models*. https://www.sciencedirect.com/science/article/pii/S221167531630032X
- NIST/SEMATECH, *Simplex-lattice designs*. https://www.itl.nist.gov/div898/handbook/pri/section5/pri542.htm
- *Multiple factor analysis: principal component analysis for multitable and multiblock data sets*. https://doi.org/10.1002/wics.1246
- CRAN `multiblock` documentation. https://cran.r-project.org/web/packages/multiblock/refman/multiblock.html
- R documentation for `waveslim::dwt`. https://search.r-project.org/CRAN/refmans/waveslim/html/dwt.html

## Validação

A referência independente em Python verifica 16 propriedades em 80 matrizes (D=2,3,5,10; n=32), com seed 7070. Resultados em `docs/reference_validation_070_output.txt`. Testes R em `tests/extensions.R`, inclusive comparação com dois CSV congelados. Python não verifica a implementação R. A comparação com pacotes especializados (`gstat`, `compositions`, `multiblock`, `waveslim`) e análise de desempenho em dados agronômicos reais ficam para a etapa de validação. Nenhuma referência ou estimativa foi fabricada.
