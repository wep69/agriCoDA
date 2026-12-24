# Relatório de entrega agriCoDA 0.2.0

**Status:** candidato de desenvolvimento, código escrito; execução em R pendente.

A versão 0.1.0.9000 foi preservada como origem e seus testes mantidos. A 0.2.0 contém 46 funções exportadas (20 novas), 46 páginas Rd, 10 arquivos R, testes `core.R` e `advanced.R`, 2 scripts de referência Python e fixtures congelados. O núcleo é S3/R base. Os módulos de diagnóstico DRIS/CND seguem fora do escopo.

## Módulos e entregáveis

| Bloco | Conteúdo | Estado |
|---|---|---|
| 11 | Substituição multiplicativa e censura simples | Código + testes escritos |
| 12 | NA e sensibilidade a zeros | Código + testes escritos |
| 13 | Alfa, ChiPower, inversão e parâmetros congelados | Código + testes escritos |
| 14 | CLR/ILR ponderadas | Código + testes escritos |
| 15 | Procrustes, stress, ranking ALR e benchmark | Código + testes escritos |
| 16 | Distribuições, simulação, densidade e outliers | Código + testes escritos |
| 17 | Documentação, fixture, auditoria | Auditoria estática e referência Python executadas |

O estágio de implementação não encerra a validação dos blocos. O script `dev/reference_validation_020.py` verifica independentemente as fórmulas em 100 matrizes positivas e outros cenários, incluindo zeros artificiais, score Dirichlet e jacobiano. Os valores exatos estão em `docs/reference_validation_020_output.txt`. Ele não carrega o código R e não certifica as funções R. `dev/static_audit.py` compara exportações, funções e aliases e verifica delimitadores, não substitui parser R nem parser Rd.

## Portões de qualidade

| Portão | Estado |
|---|---|
| Escopo e arquitetura | Especificados |
| Consulta bibliográfica | Parcial, fontes principais registradas |
| API e ajuda | 46 pares função/alias verificados estaticamente |
| Testes matemáticos independentes | Executados; tolerâncias satisfeitas |
| R CMD build/INSTALL/check | Não executados; R/Rscript indisponível |
| Testes R e exemplos Rd | Escritos, não executados |
| Backends e CI | Programados, não executados |
| Metadados autorais / nome / licenciamento | Provisórios |
| CRAN/R-universe | Não submetido |

O ZIP contém código-fonte, não pacote binário ou tarball oficial de R. Não chamar de release validado até concluir R CMD check e os testes, revisar resultados e corrigir eventuais problemas. Antes de 0.3.0, executar validação em R e ampliar testes com valores extremos, dados censurados e comparação com backends.
