"""Create a Markdown API catalog from the source Rd text (not an Rd renderer)."""
from pathlib import Path
import csv,re
root=Path(__file__).resolve().parents[1]
rows=list(csv.DictReader((root/'docs/FUNCTION_AUDIT_090.csv').open()))
def field(t,key):
 start=t.find('\\'+key+'{')
 if start<0:return ''
 i=start+len(key)+2; j=i; depth=1
 while j<len(t):
  if t[j]=='\\' and j+1<len(t) and t[j+1] in '{}': j+=2;continue
  if t[j]=='{':depth+=1
  if t[j]=='}':
   depth-=1
   if depth==0:return t[i:j].strip()
  j+=1
 return ''
lines=['# agriCoDA 1.0.0 | Manual técnico e catálogo da API','', 'Candidato a release. R/Rscript não disponíveis durante a elaboração; exemplos e vinhetas precisam ser executados em R. Este catálogo transcreve seções selecionadas dos arquivos Rd; `help()` é a referência para argumentos e métodos S3.','', '## Guia científico de utilização','', '1. Defina o todo, as partes, suas unidades e o mecanismo dos zeros; preserve a magnitude original quando cientificamente relevante.', '2. Use `coda_data()` e `coda_audit()`. Para logratios, trate zeros explicitamente; não substitua zeros estruturais.', '3. Escolha a geometria de acordo com a pergunta. ILR preserva distâncias de Aitchison; CLR é singular; Hellinger admite zeros mas tem outra geometria.', '4. Ajuste modelos respeitando o delineamento e a unidade de generalização. Modelos mistos por coordenada não são modelos multivariados conjuntos.', '5. Quantifique incerteza com reamostragem compatível com a dependência ou modelo bayesiano explicitamente definido.', '6. Na predição, treine todas as escolhas dentro dos folds. Não confunda explicação de modelo com causalidade.', '7. Para espaço/tempo, use coordenadas projetadas e séries regulares; a incerteza de parâmetros ainda não é incorporada nas previsões da 0.7.0.', '8. Registre resultados, pressupostos, versões e limitações com `coda_report()`.', '', '## Instalação e validação', '', '```sh','Rscript dev/validate_release.R full','```','', 'Execute a partir do diretório do pacote, com R, dependências sugeridas e Pandoc instalados. Consulte `validation-local/` e não trate o código de saída como certificação científica.','', '## Índice de módulos','']
for module in sorted(set(r['module'] for r in rows)):
 lines.append(f'- {module}: {sum(r["module"]==module for r in rows)} funções')
for module in sorted(set(r['module'] for r in rows)):
 lines+=['',f'## Módulo: {module}']
 for r in [a for a in rows if a['module']==module]:
  n=r['function_name'];t=(root/'man'/f'{n}.Rd').read_text()
  lines+=['',f'### `{n}()`', '',r['title'],'']
  for key,label in [('usage','Interface Rd'),('arguments','Argumentos (fonte Rd)'),('value','Retorno'),('details','Detalhes'),('examples','Exemplo R')]:
   s=field(t,key)
   if s:lines += [f'**{label}**','', '```r' if key=='examples' else '```text',s,'```','']
  lines += [f'Testes com chamada direta no código: `{r["direct_test_mentions"]}`. Estado: execução pendente.']
(root/'docs/MANUAL_100.md').write_text('\n'.join(lines)+'\n',encoding='utf-8')
