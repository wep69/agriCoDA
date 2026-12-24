# agriCoDA 0.4.0: registro científico e metodológico

Data: 28 de novembro de 2026. Escopo: blocos 25 a 32, candidato de desenvolvimento. DRIS/CND permanece excluído.

## 1. Modelo log-contraste para resposta escalar

Para composição positiva x de D partes e matriz ortonormal V de dimensão D por D-1, z = clr(x) V (representação por linhas). A regressão linear/generalizada utiliza um bloco completo de coordenadas ILR não padronizadas, aditivo às covariáveis convencionais:

$$g(E[Y|x,w])=\beta_0+z\gamma+w^T\eta,\qquad\beta=V\gamma,\quad\mathbf1^T\beta=0.$$

Covariância dos coeficientes por parte: V Cov(gamma) V^T. A transformação é congelada para predição. Não há seleção de variáveis nesta versão. A invariância à base pressupõe modelo não penalizado, posto completo e bloco integral de coordenadas. Famílias GLM: gaussiana, binomial binária, Poisson, Gamma e quase-famílias; offsets, pesos e ensaios binomiais agrupados não são implementados. Separação deve ser investigada, mesmo quando o algoritmo declara convergência. Coeficientes GLM estão na escala do link.

## 2. Regressão logístico-normal conjunta

$$Z=XB+E,\qquad E_i\sim N_{D-1}(0,\Sigma),\qquad \widehat B=(X^TX)^{-1}X^TZ,\qquad \widehat\Sigma=E^TE/(n-p).$$

A implementação usa lm e QR, não inversão explícita de X^TX no ajuste. Exige posto completo e covariância residual de posto completo. A predição inversa de E[Z|X] é centro de Aitchison condicional, não esperança aritmética da composição. A média aritmética logístico-normal requer integração numérica e não é oferecida. Duas partes produzem uma única coordenada, com teste F univariado.

MANOVA: Pillai (padrão), Wilks, Hotelling-Lawley e Roy através de stats::anova para mlm; testes sequenciais tipo I, dependentes da ordem em delineamentos não ortogonais. Comparação de modelos aninhados verifica igualdade de dados e inclusão dos espaços de desenho. Para experimentos desbalanceados, formular hipóteses específicas e usar comparação de modelos aninhados, quando pertinente; não interpretar testes sequenciais como tipo II/III.

## 3. Regressão Dirichlet e multinomial

DirichletReg, parametrização alternativa: Y ~ Dirichlet(phi mu), logit multinomial para mu, precisão constante. São exigidas proporções estritamente positivas; não há substituição automática de zeros. Predição mu é a média condicional aritmética. Inferência e convergência devem ser verificadas no backend.

Contagens: Y_i | N_i ~ Multinomial(N_i, p_i). nnet::multinom utiliza contagens inteiras, preservando os totais amostrais e permitindo zeros amostrais. Não permite categoria inteira ausente do treinamento, superdispersão Dirichlet-multinomial ou zeros estruturais. O modelo condiciona no total observado, não modela o total. Predição retorna proporções esperadas, e não contagens observadas.

## 4. Delineamento experimental

| Delineamento | Modelo padrão | Requisitos e limites |
|---|---|---|
| DIC | tratamento | unidades independentes, replicação |
| DBC | bloco + tratamento | bloco fixo, uma observação por tratamento/bloco |
| DQL | linha + coluna + tratamento | quadrado latino completo, >= 3 tratamentos; posto residual suficiente |
| Fatorial | A*B*...; bloco fixo opcional | células completas; em blocos, uma repetição de cada célula por bloco |
| Parcelas subdivididas | A*B, interceptos aleatórios bloco/parcela principal | uma parcela principal por tratamento principal/bloco e todos os subtratamentos por parcela |
| Medidas repetidas | tratamento*tempo, intercepto de unidade e AR1 | tempo inteiro, tratamento constante dentro da unidade, pares unidade/tempo únicos; efeito temporal linear |

A especificação verifica a estrutura observada, não prova randomização, causalidade ou independência. DQL de ordem pequena pode não dispor de GL suficientes para a dimensão da resposta. Não se agregam subamostras automaticamente. Modelos mistos em nlme são ajustados separadamente em cada coordenada ILR, com estruturas de variância e correlação próprias; não estimam covariância entre coordenadas e não são invariantes à base em geral. Predições são fixas (level=0); não há intervalos conjuntos ou predições condicionais por unidade. Testes F marginais aproximados são ajustados por Holm entre coordenadas e termos, exceto interceptos. Modelos com cruzamento complexo ou covariância multivariada conjunta permanecem fora do escopo atual.

## 5. Médias ajustadas e contrastes

Grade explícita de referência G. Para pesos não negativos normalizados por grupo, L = sum_i w_i X_i. Centro ajustado = ILR^{-1}(L B). Pesos iguais são padrão dentro de cada grupo, não uma escolha universal; o usuário deve especificar a população-alvo e evitar extrapolação. Esta função é própria do pacote e não um adaptador de emmeans.

Para contraste zero-soma entre grupos, h = L (X^TX)^{-1} L^T; d = L B; Cov(d) = h Sigma_hat. Com q = D-1 e nu = n-p:

$$T^2=d(h\widehat\Sigma)^{-1}d^T,\qquad F=\frac{\nu-q+1}{q\nu}T^2\sim F_{q,\nu-q+1}$$

sob H0 de contraste nulo, com normalidade multivariada, independência, homoscedasticidade e desenho fixo. h é calculado via QR; o teste é para uma linha de contraste por vez. Ajuste Holm por padrão entre os testes globais. Intervalos t por coordenada são pontuais, sem simultaneidade; não devem ser tratados como intervalos dos componentes originais. Não existe teste de equivalência implementado.

Distância de efeito = ||d||_2; diferença CLR = d V^T; perturbação = fechamento de exp(d V^T). A interpretação é mudança relativa entre as composições. O limiar de relevância precisa de justificativa agronômica anterior; a função compara apenas estimativas pontuais, sem inferência causal ou probabilidade.

## 6. Diagnóstico e limites

Resíduos ILR, testes de Shapiro marginais e ajuste Holm, alavancagem, distância de Mahalanobis descritiva, diagnóstico de Cook para regressão escalar e dispersão de Pearson para GLM. Nenhum desses procedimentos valida sozinho pressupostos conjuntos. Resíduos Dirichlet e multinomiais não são padronizados pela API nesta versão. Não há remoção automática de observações ou seleção por p-valor. Imputação/transformação dos dados deve ser realizada dentro dos conjuntos de treinamento quando houver predição.

## 7. Fontes consultadas

- Aitchison, J.; Bacon-Shone, J. (1984). Log contrast models for experiments with mixtures. Biometrika 71(2), 323 (página inicial). https://academic.oup.com/biomet/article-abstract/71/2/323/233378 (título, autores, volume e página inicial consultados).
- R stats. Comparisons between Multivariate Linear Models. https://web.mit.edu/r/current/lib/R/library/stats/html/anova.mlm.html
- R stats. Summary Method for Multivariate Analysis of Variance. https://search.r-project.org/R/refmans/stats/html/summary.manova.html
- DirichletReg. Documentação CRAN: https://cran.r-project.org/web/packages/DirichletReg/index.html e https://cran.rstudio.com/web/packages/DirichletReg/refman/DirichletReg.html
- nlme. Linear Mixed-Effects Models. https://stat.ethz.ch/R-manual/R-devel/library/nlme/html/lme.html
- nnet. Referência candidata a conferir na execução local: https://stat.ethz.ch/R-manual/R-devel/library/nnet/html/multinom.html

Consultas de documentação e artigo efetuadas em 28/11/2026, exceto quando indicado como candidato. Não se alega revisão sistemática exaustiva, novidade dos estimadores ou validação de backends. A especificação de métodos anteriores permanece em METHODS_020.md e METHODS_030.md.
