# agriCoDA 0.4.0: relatório de desenvolvimento

Candidato de desenvolvimento; 28/11/2026. Base: ZIP 0.3.0 fornecido na conversa. Aplicação do fluxo Scientific Package Builder: escopo, API, implementação, documentação, testes, referência matemática e distribuição de fonte. Sem DRIS/CND.

## Entrega

19 novas funções públicas (80 no total); 16 arquivos R (13 anteriores preservados byte a byte), 80 páginas Rd. Novos módulos regression.R, experiment.R e inference.R. Métodos opcionais DirichletReg, nnet e nlme; núcleo stats. Objetos S3 mantidos para compatibilidade; S7 não necessário nesta etapa.

## Validação independente executada

100 matrizes sintéticas (n=80, D=2,3,5,10,20; 20 por dimensão), semente 4040. Dez identidades matemáticas com erro máximo abaixo de 1e-9. Simulação independente de calibração do teste global sob H0 com 2.000 repetições, n=40, q=2, erros gaussianos correlacionados: taxa de rejeição 0,047 (94/2.000) a 0,05, erro-padrão Monte Carlo 0,004732. Isso não certifica desempenho sob violações de pressupostos. Fixture sintética congelada reference_040.csv e reference_040_expected.csv: distância 1,035956679; F=14,20598507; p=9,866186269e-06. Scripts e log incluídos.

## Validação pendente

R/Rscript não estão disponíveis no ambiente. Não foram realizados parse R/Rd, R CMD build, instalação, R CMD check, execução de testes em R ou validação dos backends. A inspeção estática verifica correspondência de exportações, nomes e documentação, delimitadores e preservação dos arquivos anteriores. CI para execução futura está configurada, não executada. A distribuição ZIP contém fonte, não tarball CRAN ou binário. Metadados de autoria e licença permanecem provisórios. Não foi modificado repositório remoto.

## Blocos 25 a 32

25: regressão log-contraste linear e GLM. 26: resposta logístico-normal conjunta. 27: Dirichlet e multinomial (Dirichlet-multinomial adiada). 28: modelos mistos por coordenada (modelo conjunto adiado). 29: especificação DIC, DBC, DQL, fatorial. 30: parcelas subdivididas e medidas repetidas restritas. 31: médias em grade explícita, contrastes globais, efeitos e relevância pontual. 32: diagnósticos e comparação aninhada. Todos possuem código inicial, documentação e testes escritos; não são blocos certificados.

## Condições de liberação

Executar R CMD build/check, testes com os backends opcionais, confirmar exemplos Rd e corrigir falhas. Revisar inferência em delineamentos não ortogonais, simular potência, cobertura, efeitos de zeros e desequilíbrio, comparar modelos mistos com implementações conjuntas. Confirmar autoria, licença e nome antes de publicar. A versão 0.5.0 terá foco em bootstrap por unidade/estrato, métodos bayesianos e análise de sensibilidade; não deve presumir que o candidato 0.4.0 está validado.
