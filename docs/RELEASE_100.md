# agriCoDA 1.0.0 | Relatório de qualificação da candidata

Data: 28/11/2026. Continuidade da 0.9.0. Escopo: blocos 61–64, preparação para certificação e distribuição. Esta entrega não certifica uma versão estável nem realiza submissão ao CRAN.

## Resultados confirmados nesta execução

- 147 exportações preservadas e 27 arquivos R de implementação idênticos byte a byte à versão 0.9.0.
- 147 páginas individuais de ajuda Rd; 1 página adicional de visão geral do pacote. Os nomes e a ordem dos argumentos em `usage` coincidem com as definições das 147 funções; nenhuma ausência de documentação de argumento detectada. A auditoria lexical não verifica equivalência semântica, defaults, parsing real ou comportamento.
- 147 funções com chamada direta identificada nos dez scripts R; não se trata de cobertura executada.
- Nove scripts independentes Python executados em cópia temporária; todos retornaram código zero. Resultados anteriores preservados.
- Nova simulação de equivalência: 24 cenários, 2.000 repetições cada, 48.000 repetições; erro máximo de invariância rotacional 1,3323e-15. Nenhuma declaração falsa de equivalência em 12 cenários com distância verdadeira >= margem; 0/2.000 em cada cenário (limite superior Wilson 0,192%). Forte conservadorismo em algumas dimensões e amostras.
- YAML de CI e pkgdown lido por PyYAML; isso não comprova execução do GitHub Actions.
- Documentação de instalação, critérios de liberação, plano de artigo, fontes complementares e matriz de auditoria acrescentados.

## Correções de engenharia

O executor lê a versão em DESCRIPTION, cria diretório de logs novo, avalia o resumo de R CMD check em vez de apenas seu código de saída, registra skips explícitos e resultados dos comparadores, registra dependências e sessão, executa parsing R/Rd e impede aprovação técnica completa quando há etapa parcial. O modo completo usa --as-cran, exige dependências sugeridas e constrói pkgdown. A CI foi consolidada em três sistemas operacionais, mais teste de núcleo em R 4.1.3. A saída técnica não autoriza publicar: metadados e revisão manual constituem gates separados. O nome de registro interno methods_090.csv foi mantido por compatibilidade; a auditoria atualizada é de natureza estática.

## Limitações e decisões

R/Rscript não encontrados no ambiente. A resolução DNS de cloud.r-project.org falhou. Não houve R CMD build, install, check, parsing R/Rd, execução dos testes, benchmarks entre pacotes R, estudo GEMAS ou renderização de vinhetas e pkgdown. Nenhum tarball R-gerado ou bundle offline de dependências é fornecido. As simulações independentes não substituem esses procedimentos. Não foi feita revisão linha a linha de validade científica de todas as 147 funções; referências selecionadas foram verificadas, mas o acervo bibliográfico completo permanece pendente. Autoria e manutenção provisórias, GPL-3 proposta, nome e licença a confirmar. Nenhum repositório público ou DOI de software criado. O DRIS/CND especializado permanece fora do escopo. Não foram acrescentados novos estimadores. A versão em DESCRIPTION é 1.0.0 para avaliação, mas a distribuição é rotulada RC para evitar confundir com release certificado.

Veja `RELEASE_GATES_100.md`, `INSTALL_100.md`, `METHODS_100.md`, `MANUAL_100.md`, `MANUSCRIPT_PLAN_100.md`, `REFERENCE_VERIFICATION_100.md`, `FORMALS_AUDIT_100.csv`, `REFERENCE_RERUN_100.csv` e os logs desta execução.
