# agriCoDA 0.5.0 | Registro científico dos métodos

**Escopo:** blocos 33–38, bootstrap, modelos bayesianos conjuntos, incerteza e sensibilidade. O pacote continua sem diagnóstico especializado DRIS/CND. Candidato de desenvolvimento, não certificado em R.

## 1. Reamostragem

| Função | Unidade de reamostragem | Pressupostos/limites |
|---|---|---|
| `coda_bootstrap` | Linhas, opcionalmente estratificadas | Independência dentro dos estratos; preservar a unidade experimental real |
| `coda_clustered_bootstrap` | Conglomerados completos, opcionalmente estratificados | Conglomerados independentes; todo o conjunto de linhas é copiado; IDs novos em `index$group` |
| `coda_block_bootstrap` | Blocos circulares contíguos de comprimento fixo | Uma série ordenada aproximadamente estacionária; não confundir com DBC |
| `coda_parametric_bootstrap` | Simulação da distribuição ajustada ou do modelo gaussiano ILR | Modelo correto; covariáveis fixas na regressão; reestimar dentro do callback |
| `coda_bootstrap_ci` | Replicações válidas | Intervalos marginais percentil, básico ou normal com correção de viés; sem BCa ou intervalos simultâneos |

O callback `statistic(x, data, index)` retorna vetor numérico de comprimento e nomes constantes. `index$source` informa a linha de origem e `index$group` identifica a nova unidade reamostrada. Em modelos de conglomerados, reconstruir o ID do grupo a partir desse último campo. A rotina não modifica automaticamente os rótulos originais dos metadados. Por padrão, todas as replicações devem funcionar; `min_success < 1` é uma decisão explícita, com avisos e registro das falhas. Falhas seletivas podem invalidar a inferência. A estatística padrão é a média ILR, não uma média aritmética das proporções. Em conglomerados de tamanho desigual, essa estatística é ponderada pelas linhas; a média de grupos exige outro estimando. Para zero/missing e transformações aprendidas, refazer todas as etapas necessárias dentro do callback. Dados com ausências devem ser tratados explicitamente antes de usar as rotinas de bootstrap de 0.5.0. Reamostragem hierárquica em múltiplos níveis, bootstrap selvagem, BCa e escolha automática do comprimento do bloco não foram incluídos.

Para uma estimativa $\hat\theta$ e quantis de réplicas $Q_a$, os intervalos percentil e básico são respectivamente $[Q_{\alpha/2},Q_{1-\alpha/2}]$ e $[2\hat\theta-Q_{1-\alpha/2},2\hat\theta-Q_{\alpha/2}]$. O intervalo normal utiliza a estimativa corrigida pelo viés bootstrap e o desvio padrão das replicações. A inversão de limites ILR marginais não fornece uma região conjunta no simplex.

## 2. Modelo bayesiano logístico-normal independente

Seja $Z=\operatorname{ilr}(Y)$ de dimensão $n\times q$, $q=D-1$, e a matriz de delineamento $X$ de dimensão $n\times p$. O modelo é:

$$Z=XB+E,\quad E_i\sim N_q(0,\Sigma).$$

Prior própria conjugada:

$$ B\mid\Sigma\sim MN_{p,q}(M_0,V_0,\Sigma),\quad \Sigma\sim IW_q(S_0,\nu_0).$$

A parametrização IW é a inversa de Wishart com escala $S_0^{-1}$; $E(\Sigma)=S_0/(\nu_0-q-1)$. O usuário pode definir `M0`, `V0`, `S0`, `nu0`. Exige-se `nu0 >= q+2` para média finita. Padrões: $M_0=0, V_0=10I_p,S_0=I_q,\nu_0=q+2$. Esses padrões não são universais: padronizar covariáveis conforme interesse, examinar predições a priori e avaliar alternativas. As covariáveis não são padronizadas automaticamente. Bases ILR rotacionadas exigem a transformação coerente das priors não isotrópicas.

$$V_n=(V_0^{-1}+X^TX)^{-1},\quad M_n=V_n(V_0^{-1}M_0+X^TZ),\quad \nu_n=\nu_0+n.$$

Para evitar cancelamento de matrizes grandes, utiliza-se:

$$S_n=S_0+(Z-XM_n)^T(Z-XM_n)+(M_n-M_0)^TV_0^{-1}(M_n-M_0).$$

A posterior é $\Sigma|Z\sim IW(S_n,\nu_n)$, $B|\Sigma,Z\sim MN(M_n,V_n,\Sigma)$. São sorteios diretos independentes, não HMC nem MCMC; a divisão em `chains` é apenas organização. `coda_bayes()` é o caso de intercepto; `coda_bayes_regression()` inclui covariáveis e fatores. Matriz de delineamento de posto completo e composições positivas são exigidas. Sem GLM bayesiano ou Dirichlet bayesiana nesta versão.

## 3. Modelo bayesiano hierárquico conjunto

$$z_{ig}=X_{ig}B+u_g+e_{ig},\qquad u_g\sim N_q(0,\Psi),\quad e_{ig}\sim N_q(0,\Sigma).$$

Os interceptos aleatórios e resíduos são multivariados; ambas as covariâncias são estimadas conjuntamente. Prior adicional $\Psi\sim IW(T_0,\eta_0)$ independente de $(B,\Sigma)$, com padrão $T_0=I_q,\eta_0=q+2$. O Gibbs amostra:

1. $u_g|B,\Sigma,\Psi,Z\sim N_q(m_g,C_g)$, $C_g=(\Psi^{-1}+n_g\Sigma^{-1})^{-1}$ e $m_g=C_g\Sigma^{-1}\sum_{i\in g}(z_i-X_iB)$;
2. $(\Sigma,B)$ conjuntamente usando a posterior MNIW de $Z-U$;
3. $\Psi|U\sim IW(T_0+U^TU,\eta_0+G)$.

`coda_bayes_mixed()` armazena B, Sigma, Psi por cadeia e iteração; os interceptos U não são retidos. Somente um nível de agrupamento com intercepto aleatório; não há inclinações aleatórias, efeitos cruzados/aninhados, estruturas AR(1) ou erros não gaussianos. Isso não substitui automaticamente o modelo de parcelas subdivididas de 0.4.0. Mínimo computacional de três grupos com duas observações não constitui recomendação de tamanho amostral. As priors de covariância podem influenciar fortemente amostras pequenas.

`coda_bayes_diagnostics()` usa opcionalmente `posterior` para R-hat rank-normalizado dividido, ESS bulk/tail e MCSE da média dos parâmetros retidos. R-hat > 1,01 e ESS < 400 são alertas, não prova de convergência. Diagnosticar traços, sensibilidade e adequação preditiva externamente. A implementação independente foi testada apenas em um cenário de Gibbs; não há evidência ampla de convergência ou calibração do modelo hierárquico.

## 4. Predição, incerteza e relevância

`coda_posterior_predict()` retorna array sorteio × observação × componente. Para `type="center"`, calcula o inverso ILR de cada preditor linear fixo, com intercepto aleatório e resíduo iguais a zero; não é esperança aritmética. Para `type="predictive"`, inclui resíduo multivariado e, no modelo misto, intercepto de um grupo novo com rótulo explícito. Linhas com o mesmo novo rótulo compartilham o intercepto. Não há predição condicional a grupos já ajustados. `type="ilr_center"` retorna coordenadas para contrastes. Para estimar a média aritmética preditiva, integrar/obter médias dos sorteios preditivos, reconhecendo a distribuição marginal escolhida.

`coda_posterior()` e `coda_uncertainty()` retornam quantis marginais e resumos. `coda_uncertainty_propagate()` recebe `generator()` e `statistic(draw)`; a dependência conjunta e o significado da distribuição devem ser definidos pelo usuário. A origem dos sorteios deve ser explicitada. Composições previstas em duas condições devem ser comparadas usando sorteios pareados, idealmente extraídos de uma única chamada de predição:

$$d_s=\|\operatorname{ilr}(x_s)-\operatorname{ilr}(y_s)\|,\qquad \hat p=\frac1S\sum_s I(d_s\ge\delta).$$

`coda_probability_relevance()` exige `source`: posterior, bootstrap ou simulation. A frequência bootstrap não é probabilidade posterior, nem valor p. O erro-padrão Monte Carlo binomial só é calculado se `iid=TRUE`, justificado para sorteios independentes, não para Gibbs correlacionado. O limiar deve ser definido antes da análise com base científica; nenhuma recomendação de intervenção é automática.

## 5. Equivalência

### Escalar (TOST)

$H_0: \theta\le-\delta$ ou $\theta\ge\delta$ versus $H_1:-\delta<\theta<\delta$. Usa o máximo dos dois valores p unilaterais; equivalente ao IC bilateral de nível $1-2\alpha$ contido na margem. Para df finito utiliza t, para infinito normal.

### Vetorial (ILR)

Uma região de confiança conjunta $\mathcal E=\{d:(d-\hat d)^TC^{-1}(d-\hat d)\le r^2\}$ fornece um procedimento conservador. Para covariância estimada $C=h\widehat\Sigma$ de contraste de uma linha no modelo gaussiano independente com $\nu$ graus de liberdade residuais:

$$r^2=\frac{q\nu}{\nu-q+1}F_{q,\nu-q+1;1-\alpha}.$$

Para covariância conhecida ou aproximação assintótica, usa-se $\chi^2_{q;1-\alpha}$. Pela desigualdade triangular, um limite superior é $\|\hat d\|+\sqrt{r^2\lambda_{max}(C)}$. Declara-se equivalência somente se o limite for inferior ao limiar. É condição suficiente, não necessária; não reporta valor p. Não equivale a TOST coordenada a coordenada. Ausência de equivalência não demonstra diferença; ausência de significância não demonstra equivalência.

## 6. Sensibilidade e multiverso

`coda_sensitivity()` / `coda_multiverse()` avaliam uma lista de especificações nomeadas por `analysis(x,data,spec)`, com estimando, escala e nomes comuns. Retornam cenário de referência, estimativas, diferenças, status e avisos. Cenários falhos não são excluídos silenciosamente; falha da referência interrompe a execução. Nenhuma combinação automática, escolha por p-valor, ajuste para seleção ou média de modelos. `coda_prior_sensitivity()` reestima sob diferentes priors explícitas e devolve os modelos e resumos; é estrito em caso de erro. `coda_assumption_audit()` sinaliza problemas observáveis e questões pendentes, sem certificar causalidade, independência ou adequação do modelo. Para avaliação preditiva, o callback deve manter divisões externas fixas e reestimar parâmetros de pré-processamento apenas nos dados de treinamento.

## 7. Referências e rastreabilidade

Fontes técnicas consultadas nesta etapa (28/11/2026):

- `mniw`, *Distributions Provided by mniw*: https://mlysy.r-universe.dev/mniw/doc/mniw-distributions.html (parametrizações MN/IW). Espelho independente: https://cran.auckland.ac.nz/web/packages/mniw/vignettes/mniw-distributions.html .
- *Introduction to Bayesian Data Modeling*, seção 3.4, regressão multivariada conjugada: https://andresramirezhassan-introduction-bayesian-econometrics-gui.share.connect.posit.cloud/multivariate-linear-regression-the-conjugate-normal-normalinverse-wishart-model.html .
- `posterior`, manual: https://cran.r-project.org/web/packages/posterior/refman/posterior.html ; https://search.r-project.org/CRAN/refmans/posterior/html/ess_bulk.html .
- `boot`, manual `tsboot`: https://web.mit.edu/R/current/lib/R/library/boot/html/tsboot.html ; `boot.return`: https://stat.ethz.ch/R-manual/R-devel/library/boot/help/boot.return.html .

As fórmulas do limite conservador e das condicionais do Gibbs foram derivadas das distribuições normais e IW e comparadas numericamente de forma independente. Não são reivindicadas como novos estimadores. O script `dev/reference_validation_050.py` e os arquivos de referência congelados sustentam a validação matemática; não testam o código R. Revisão bibliográfica sistemática e comparação com backends ainda pendentes.
