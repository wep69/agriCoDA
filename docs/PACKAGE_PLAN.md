# agriCoDA: plano revisado e registro de desenvolvimento

Plano original registrado na versão candidata 0.2.0; atualização de execução 0.7.0 no final. Data: 28/11/2026.

## Missão e exclusões

Fornecer infraestrutura de análise composicional para pesquisadores, estudantes e profissionais de Ciências Agrárias e Ambientais. Unificar operações do simplex, preparar dados, comparar representações geométricas e modelos, respeitar delineamentos e dependência, oferecer inferência e visualização auditáveis. O diagnóstico específico DRIS/CND (normas, índices, populações de referência e classes nutricionais) está excluído. Uma integração futura poderá utilizar operadores gerais sem dependências circulares; as sugestões para o outro pacote foram entregues separadamente.

## Módulos e maturidade

| ID | Módulo | Estado nesta entrega |
|---|---|---|
| M01 | Fundamentos, dados e auditoria | Núcleo escrito; execução em R pendente |
| M02 | Geometria de Aitchison e visualização | Núcleo escrito: fechamento, subcomposição, perturbação, potência, distância e ternário |
| M03 | Transformações | CLR, ALR, ILR, PLR, balanços e bases escritos; alfa, ChiPower e ponderação escritas; execução R pendente |
| M04 | Estatística e distribuições | Centro e variabilidade escritos; logístico-normal, Dirichlet e outliers escritos; inferência calibrada pendente |
| M05 | Agrupamento | Planejado |
| M06 | Redução de dimensionalidade | Planejado |
| M07 | Regressão | Planejado |
| M08 | Zeros, censura e dados ausentes | Auditoria, substituição multiplicativa, censura simples e imputação por referência escritas; modelos avançados pendentes |
| M09 | Seleção de componentes e balanços | Ranking ALR descritivo escrito; seleção supervisionada planejada |
| M10 | Ponderação | CLR/ILR ponderadas escritas; execução R pendente |
| M11 | Composições completas | Planejado |
| M12 | Morfometria, forma e tamanho | Planejado |
| M13 | Ômicas de alta dimensionalidade | Planejado |
| M14 | Composição física e química do solo | Exemplo sintético; métodos especializados planejados |
| M15 | Experimentação agrícola | Planejado |
| M16 | Modelos hierárquicos e longitudinais | Planejado |
| M17 | Inferência bayesiana | Planejado |
| M18 | Aprendizado de máquina | Planejado |
| M19 | Geoestatística | Planejado |
| M20 | Séries temporais e espaço-temporais | Planejado |
| M21 | Composições múltiplas e multibloco | Planejado |
| M22 | Redes de associação | Planejado |
| M23 | Planejamento e otimização de misturas | Planejado |
| M24 | Relevância agronômica e decisão | Planejado |
| M25 | Simulações e benchmarks | Protocolo inicial e referência Python; execução R pendente |
| M26 | Visualização científica | Ternário inicial; demais gráficos planejados |
| M27 | Relatórios automatizados | Planejado |
| M28 | Auditoria e reprodutibilidade | Auditoria de entrada inicial; trilha completa planejada |

## Roadmap revisado

A exclusão dos oito blocos exclusivos de nutrição reduz a meta de 72 a 64 blocos. Trata-se de uma estimativa de planejamento, não de blocos já concluídos.

| Blocos | Versão-alvo | Entrega |
|---|---|---|
| 01–04 | 0.0.1 | Escopo, estado da arte, arquitetura, API |
| 05–10 | 0.1.0 | Núcleo matemático e transformações |
| 11–17 | 0.2.0 | Zeros, dados ausentes, ponderação, estatística exploratória |
| 18–24 | 0.3.0 | Métodos multivariados e visualização |
| 25–32 | 0.4.0 | Regressão, delineamentos e contrastes |
| 33–38 | 0.5.0 | Bootstrap, inferência bayesiana e sensibilidade |
| 39–46 | 0.6.0 | Seleção, aprendizado e ômicas |
| 47–54 | 0.7.0 | Espacial, temporal, forma, composições completas, multibloco e otimização |
| 55–60 | 0.9.0 | Simulações, benchmarks, documentação e vinhetas |
| 61–64 | 1.0.0 | Testes em plataformas, instalação limpa, auditoria e release |

Não avançar para uma versão estável sem validar o núcleo em R. Documentação, testes e verificação bibliográfica devem acompanhar cada bloco, não apenas a etapa final.

## Arquitetura

- `R/data.R`: validação numérica, armazenamento da escala original e auditoria.
- `R/geometry.R`: operações de Aitchison e estatística descritiva inicial.
- `R/bases.R`: bases Helmert, balanços, partições binárias e validação de bases.
- `R/transformations.R`: ALR, ILR, PLR e especificação reutilizável.
- `R/visualization.R`: ternário e EDA.
- `man/`, `tests/`, `inst/extdata/`: documentação, testes e dados sintéticos.

S3 com listas explícitas foi escolhido para o primeiro núcleo sem dependências externas obrigatórias. S7 será reavaliado para especificações de modelos, validação formal e interoperabilidade, sem quebrar a API pública. O objeto S3 é mutável; não alterar seus campos manualmente. As classes atuais não constituem um sistema completo de validação S7.

## Estratégia de inovação

Priorizar seleção adaptativa de representações (sem pressupor que logratio sempre vença), aprendizado de balanços gerais com restrições científicas, modelos composicionais para experimentos, modelagem absoluta e relativa, análise espacial/dinâmica, auditoria de sensibilidade e decisão. Excluir diagnóstico nutricional probabilístico do agriCoDA. Não reivindicar novidade sem revisão, benchmark e documentação do estimando.

## Dependências e distribuição

Núcleo em R >= 4.1, usando stats, graphics e utils. Backends especializados opcionais. O ZIP é código-fonte experimental; não é uma distribuição binária. GPL-3 e nome agriCoDA são propostas; verificar nome, licenças, autoria e e-mail antes do release. CI preparada, ainda não executada.

## Incremento 0.2.0

Ver `RELEASE_020.md` para situação dos blocos 11–17 e `METHODS_020.md` para decisões e limites.


## 0.4.0

Blocos 25 a 32: código inicial escrito, com escopo restrito e validação matemática independente. Ver RELEASE_040.md. Modelos mistos conjuntos e Dirichlet-multinomial não implementados. Execução R pendente.

## Atualização 0.7.0

Blocos 47–54: código inicial elaborado para geoestatística separável, séries temporais regulares, análise multibloco, composições completas, morfometria e misturas. Total 54/64 blocos abrangidos pelo desenvolvimento, não certificados. Ver RELEASE_070.md. Modelos espaço-temporais conjuntos, LMC geral, CWT e otimização contínua permanecem em backlog. Próxima etapa: 0.9.0 (55–60), auditoria acumulada, benchmarks com dados reais licenciados, documentação e vinhetas.

## Consolidation snapshot 0.9.0
Blocks 55–60: structural audit and independent simulation executed; R validation, external comparisons, GEMAS, vignettes/site build and release certification pending. No expansion into DRIS/CND. Blocks 61–64 require the release gate before a public stable release.
