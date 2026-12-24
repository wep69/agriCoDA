from pathlib import Path
import re, csv, zipfile, sys
root=Path(__file__).resolve().parents[1]
# split at top-level commas, respecting strings/backticks/comments and brackets
# intentionally lexical only; not an R parser
def group(s,i):
 stack=['(']; q=None; esc=False; comment=False; start=i+1; args=[]
 for j in range(i+1,len(s)):
  c=s[j]
  if comment:
   if c=='\n':comment=False
   continue
  if q:
   if esc:esc=False
   elif c=='\\':esc=True
   elif c==q:q=None
   continue
  if c in "'\"`":q=c;continue
  if c=='#':comment=True;continue
  if c in '([{':stack.append(c)
  elif c in ')]}':
   if not stack or stack.pop()!=dict(zip(')]}','([{'))[c]:raise ValueError('unbalanced')
   if not stack:
    args.append(s[start:j].strip()); return args
  elif c==',' and len(stack)==1:
   args.append(s[start:j].strip());start=j+1
 raise ValueError('unterminated')
def formal(s,i):
 return [re.split(r'\s*=\s*',x,maxsplit=1)[0].strip() for x in group(s,i) if x]
ns=(root/'NAMESPACE').read_text(); exports=re.findall(r'^export\(([^)]+)\)',ns,re.M)
rows=[]; source={}
for f in sorted((root/'R').glob('*.R')):
 s=f.read_text()
 for m in re.finditer(r'^([\w.]+)\s*<-\s*function\s*\(',s,re.M):
  if m[1] in source:raise ValueError('duplicate '+m[1])
  source[m[1]]=(f.name,formal(s,m.end()-1))
for name in sorted(exports):
 t=(root/'man'/f'{name}.Rd').read_text(); match=re.search(r'\\usage\{\s*'+name+r'\s*\(',t)
 doc=formal(t,match.end()-1) if match else []
 args=source[name][1]; items=re.findall(r'\\item\{([^}]+)\}',t)
 argitems=[x.strip() for item in items for x in item.split(',')]
 rows.append(dict(function=name,module=source[name][0],source_formals=';'.join(args),rd_formals=';'.join(doc),formal_names_match=args==doc,undocumented_arguments=';'.join(a for a in args if a not in argitems),runtime='not_run'))
for row in rows:
 if not row['formal_names_match'] or row['undocumented_arguments']:print(row)
print('Totals',len(rows),'mismatch',sum(not r['formal_names_match'] for r in rows),'undocumented arguments',sum(bool(r['undocumented_arguments']) for r in rows))
with (root/'docs/FORMALS_AUDIT_100.csv').open('w',newline='') as f:
 w=csv.DictWriter(f,fieldnames=rows[0]);w.writeheader();w.writerows(rows)
