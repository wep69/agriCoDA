# Plano de manuscrito científico

Título provisório: agriCoDA: An Integrated R Framework for Compositional Data Analysis in Agricultural and Environmental Sciences.

Objetivo: apresentar uma infraestrutura que integre a geometria composicional, decisões de preparação, delineamento experimental, inferência, aprendizado, espaço-tempo e relatórios. Não reivindicar originalidade dos métodos clássicos, nem desempenho superior sem comparação efetiva.

## Estrutura prevista
1. Introdução: problema científico, exemplos agrícolas, diferenças entre informação absoluta e relativa; revisar literatura e delimitar lacunas verificáveis.
2. Arquitetura/API: objetos S3, dependências opcionais, contrato de entrada/saída, auditoria, restrições de escopo.
3. Métodos: geometria, zeros, modelagem, contrastes, equivalência, bootstrap, Bayes, ML, espaço-tempo, multibloco, mistura. Explicitar métodos próprios versus adaptadores.
4. Validação: descrever testes executados efetivamente, comparadores com estimandos equivalentes, cenários geradores, incerteza Monte Carlo, custos e falhas. Não substituir R por validação Python.
5. Casos: Iris para forma/tamanho, GEMAS para solos; acrescentar experimento agrícola real com dados e autorização de distribuição. Não confundir exemplo sintético com campo.
6. Discussão: limitações da cokrigagem separável, modelo misto por coordenada, Gibbs de um nível, imputação determinística, aprendizagem de balanços, dependência espacial/temporal, conservadorismo da equivalência e escalabilidade.
7. Disponibilidade: repositório, versão/tag, licença aprovada, código de reprodução, sessão R, dados e respectivas permissões. DOI de software somente após depósito efetivo.

Periódicos candidatos: Journal of Statistical Software, SoftwareX ou Journal of Open Source Software; verificar escopo e normas atuais antes de definir o destino. Para artigo metodológico separado, avaliar a auditoria de pressupostos e a equivalência/planejamento composicional, mediante confronto com métodos publicados. A autoria deve refletir contribuições humanas reais; declarar assistência de IA de acordo com a política editorial. Não inventar resultados, DOI, financiamento ou autoria.
