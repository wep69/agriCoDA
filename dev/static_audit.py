from pathlib import Path
import re
root=Path(__file__).resolve().parents[1]
# Simple lexical delimiter scan, NOT a parser or R runtime check.
def balanced(s):
    stack=[]; quote=None; esc=False; comment=False
    for c in s:
        if comment:
            if c=='\n': comment=False
            continue
        if quote:
            if esc: esc=False
            elif c=='\\': esc=True
            elif c==quote: quote=None
            continue
        if c=='#': comment=True
        elif c in ['"',"'",'`']: quote=c
        elif c in '([{': stack.append(c)
        elif c in ')]}':
            assert stack and stack.pop()==dict(zip(')]}','([{'))[c], c
    assert not stack and not quote
rfiles=list((root/'R').glob('*.R'))
text='\n'.join(p.read_text() for p in rfiles)
exports=re.findall(r'^export\(([^)]+)\)',(root/'NAMESPACE').read_text(),re.M)
public=re.findall(r'^(coda_\w+)\s*<-\s*function\s*\(',text,re.M)
assert len(exports)==len(set(exports)) and set(exports)==set(public)
for n in exports:
    p=root/'man'/f'{n}.Rd'
    assert p.is_file() and '\\alias{'+n+'}' in p.read_text()
for p in rfiles+list((root/'tests').glob('*.R'))+list((root/'dev').glob('*.R')): balanced(p.read_text())
assert not any(re.search(r'coda_(?:dris|cnd|nutrient)',p.read_text()) for p in rfiles)
assert 'Package: agriCoDA' in (root/'DESCRIPTION').read_text()
print(f'PASS: {len(rfiles)} R modules; {len(exports)} exported functions match source and Rd aliases.')
print('PASS: lexical delimiter scan; no DRIS/CND-specific function in R source.')
print('LIMIT: no R parser, package build, Rd parser or R execution performed.')
