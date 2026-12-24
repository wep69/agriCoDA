# Critérios de liberação | 1.0.0 candidata

| Gate | Evidência exigida | Estado nesta entrega |
|---|---|---|
| G01 Escopo e compatibilidade | API anterior preservada, sem DRIS/CND especializado | Auditoria estática concluída |
| G02 Código e documentação | 147 exportações com aliases, argumentos, exemplos, testes diretos | Auditoria textual concluída; parsing R/Rd pendente |
| G03 Validação matemática | Scripts independentes e fixtures | Nove scripts Python reexecutados; escopo limitado |
| G04 Instalação e execução | Build, instalação limpa e dez scripts R executados | Pendente |
| G05 R CMD check | Logs de Linux, Windows, macOS; avisos e notas resolvidos ou justificados | Pendente; gate automático exige Status: OK |
| G06 Backends | Oito comparações existentes e demais comparadores planejados; equivalência de estimandos | Pendente |
| G07 Aplicação agrária | Dados reais, proveniência, análise externa e interpretação | Iris em Python (0.9.0); GEMAS em R pendente |
| G08 Documentação | Renderizar vinhetas, manual de referência e site | Fontes preparadas; renderização pendente |
| G09 Autoria, licença e nome | Autor(es), mantenedor individual com e-mail real, consentimento, licença, verificação de nome, URL do repositório | Pendente; não adivinhar |
| G10 Artigo científico | Revisão de referências, resultados reproduzidos, limitações e revisão metodológica | Plano preparado, não submetido |
| G11 Distribuição | Tarball criado com R CMD build, SHA-256, tag, release, aprovação explícita | ZIP candidato entregue; tarball e publicação pendentes |

A execução automática não autoriza publicação. A situação `TECHNICAL_CHECKS_PASS_MANUAL_REVIEW_REQUIRED` exige revisão humana, confirmação de metadados e decisão explícita. O estado `BLOCKED_METADATA` significa que o mantenedor provisório foi detectado, não que outros requisitos estejam necessariamente cumpridos. `TECHNICAL_REVIEW_REQUIRED` indica falha, nota, warning, comparação ausente ou etapa parcial. `CORE_ONLY` não habilita publicação.

Referências de política: https://cran.r-project.org/web/packages/policies.html ; https://cran.r-project.org/web/packages/submission_checklist.html ; https://cran.r-project.org/doc/manuals/R-exts.html (consultadas em 28/11/2026).
