"""Static inventory; no claims about R syntax or scientific correctness."""
from pathlib import Path
import csv,re,zipfile,hashlib,sys
root=Path(__file__).resolve().parents[1]
ns=(root/'NAMESPACE').read_text(); names=re.findall(r'^export\(([^)]+)\)',ns,re.M)
source={}; s3={}; duplicates=[]
for f in sorted((root/'R').glob('*.R')):
    t=f.read_text()
    for name in re.findall(r'^([\w.]+)\s*<-\s*function\s*\(',t,re.M):
        if name in source: duplicates.append(name)
        source[name]=f.stem
    for name in re.findall(r'(\w+)::\w+',t): s3.setdefault(f.stem,set()).add(name)
assert not duplicates,duplicates
assert set(names)=={k for k in source if k.startswith('coda_')}
assert len(names)==len(set(names))
for generic,cls in re.findall(r'^S3method\(([^,]+),([^\)]+)\)',ns,re.M):
    assert f'{generic},{cls}' and generic+'.'+cls in source, (generic,cls)
tests={f.name:f.read_text() for f in sorted((root/'tests').glob('*.R'))}
rows=[]
for name in sorted(names):
    rd=root/'man'/f'{name}.Rd'; t=rd.read_text(); assert '\\alias{'+name+'}' in t
    matches=[k for k,v in tests.items() if re.search(r'\b'+name+r'\s*\(',v)]
    rows.append(dict(function_name=name,module=source[name],title=re.search(r'\\title\{([^}]+)\}',t).group(1),
                     has_usage=str('\\usage{' in t).lower(),has_examples=str('\\examples{' in t).lower(),
                     direct_test_mentions=';'.join(matches),module_namespaces=';'.join(sorted(s3.get(source[name],[]))),
                     structural_status='export_alias_present',runtime_status='not_run'))
assert all(r['has_usage']=='true' for r in rows)
for p in [root/'inst/extdata/methods_090.csv',root/'docs/FUNCTION_AUDIT_090.csv']:
    with p.open('w',newline='',encoding='utf-8') as f:
        w=csv.DictWriter(f,fieldnames=rows[0]);w.writeheader();w.writerows(rows)
print(f'Exported: {len(rows)}; R modules: {len(set(source.values()))}; documented examples: {sum(r["has_examples"]=="true" for r in rows)}')
print(f'Functions directly mentioned in tests: {sum(bool(r["direct_test_mentions"]) for r in rows)}; no direct mention: {sum(not r["direct_test_mentions"] for r in rows)}')
print('S3 registration definitions present; no duplicate top-level function definitions detected.')
if len(sys.argv)>1:
    with zipfile.ZipFile(sys.argv[1]) as z:
        old=[n for n in z.namelist() if re.fullmatch(r'agriCoDA/R/[^/]+\.R',n)]
        changed=[n for n in old if z.read(n)!=(root/n.removeprefix('agriCoDA/')).read_bytes()]
        print(f'Previous R files: {len(old)}; byte-identical: {len(old)-len(changed)}; changed: {changed}')
print('LIMIT: direct textual test mentions are not coverage; no R execution, Rd parsing or estimator certification.')
