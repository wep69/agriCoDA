# Estado da arte: levantamento inicial delimitado

Consulta pública em 28/11/2026. Esta etapa não constitui revisão sistemática nem prova de novidade. Base principal: [CRAN Task View](https://cran.r-project.org/web/views/CompositionalData.html), [espelho consultado](https://cran.wustl.edu/web/views/CompositionalData.html), [coda.base](https://cran.r-project.org/package=coda.base), [easyCODA](https://cran.r-project.org/package=easyCODA). Para o plano temático, o sumário informado pelo usuário é a base; [página Routledge](https://www.routledge.com/Compositional-Data-Analysis-in-Practice/Greenacre/p/book/9781041235422) é referência a confirmar em etapa bibliográfica posterior.

| Capacidade | Referência candidata | Decisão inicial |
|---|---|---|
| Geometria de Aitchison e coordenadas | compositions, coda.base | Implementação elementar em base R para portabilidade; benchmark planejado |
| Logratios e alternativas | easyCODA | Comparar representações, pesos e seleção de referência; não duplicar estimadores complexos |
| Estatística resistente | robCompositions | Backend candidato |
| Zeros, censura e missing | zCompositions | Backend candidato; não imputar silenciosamente |
| Regressão e seleção | DirichletReg, codacore, FLORAL | Adaptadores candidatos após validação |
| Aprendizado e ômicas | coda4microbiome, MicrobiomeStat | Referências candidatas |
| Geoestatística | gmGeostats | Backend candidato |
| Gráficos | ggtern, Ternary, coda.plot | Interoperabilidade candidata |

A matriz é preliminar; versões específicas, licenças, modelos, APIs e dependências deverão ser verificadas antes da integração. Nenhuma lacuna absoluta foi estabelecida. O diferencial pretendido é integração orientada à pergunta científica, delineamento, validação e reprodutibilidade em Ciências Agrárias.

## Fundamentos

- Egozcue, J. J.; Pawlowsky-Glahn, V.; Mateu-Figueras, G.; Barceló-Vidal, C. (2003). Isometric logratio transformations for compositional data analysis. [DOI](https://doi.org/10.1023/A:1023818214614). Metadados confrontados com [Universitat de Girona](https://recerca.udg.edu/en/publications/isometric-logratio-transformations-for-compositional-data-analysis/) e [INIST](https://pascal-francis.inist.fr/vibad/index.php?action=getRecordDetail&idt=14917777).
- Aitchison, J. (1986). The Statistical Analysis of Compositional Data. Referência clássica; dados editoriais completos a verificar antes do release.

## Contrato científico

Para composições positivas, a distância de Aitchison é a distância euclidiana em CLR ou em qualquer base ILR ortonormal. ALR e PLR não devem ser tratados automaticamente como isometrias sem ponderação apropriada. O fechamento preserva razões, não magnitude absoluta. A escolha de representação depende da pergunta científica. Para zeros, o mecanismo não pode ser determinado apenas pela matriz observada.

## 0.6.0 update (2026-11-28)

Lin et al. (2014), DOI 10.1093/biomet/asu031, motivate the constrained logcontrast baseline. CoDaCoRe (DOI 10.1093/bioinformatics/btab645), selbal and coda4microbiome (DOI 10.1186/s12859-023-05205-3) are important comparators for sparse ratios. They are not reimplemented. `glmnet` regularizes supplied features, which does not by itself impose a zero-sum constraint on original part coefficients. Optional learning engines are ranger, xgboost and e1071. The two-group relative reference-ratio tests are not substitutes for bias-corrected ANCOM-BC2 or ALDEx2. References, limits and exact scope are in METHODS_060.md. A full benchmark against these methods and a systematic novelty review remain pending.
