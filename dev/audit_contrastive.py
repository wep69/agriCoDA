from pathlib import Path
import re,csv,collections
root=Path(__file__).resolve().parents[1]
folder=root/'inst/examples/contrastive'
rows=list(csv.DictReader((folder/'cases.csv').open()))
exports=set(re.findall(r'^export\(([^)]+)\)',(root/'NAMESPACE').read_text(),re.M))
counts=collections.Counter(r['function_name'] for r in rows)
assert set(counts)==exports and set(counts.values())=={3}
assert len(exports)==147 and len(rows)==441 and len({r['case_id'] for r in rows})==441
manual=(folder/'manual.md').read_text()
assert manual.count('#### Example ') == 441
for name in exports:
 rr=[r for r in rows if r['function_name']==name]
 assert len({r['code'] for r in rr})==3 and len({r['scenario'] for r in rr})==3
 rd=(root/'man'/f'{name}.Rd').read_text()
 for r in rr:
  assert r['code'] in manual
  assert r['code'].replace('\\','\\\\').replace('%','\\%') in rd
  assert f'# {r["case_id"]}: ' in rd
  assert re.search(r'\b'+name+r'\s*\(',r['code'])
 assert rd.count('# '+name+'-')==3
print(f'PASS: {len(exports)} exports, {len(rows)} distinct case IDs, three scenarios and code blocks per function; all cases in manual and Rd.')
print('Optional-backend cases:',sum(bool(r['optional_dependency']) for r in rows))
print('Runtime status: NOT_RUN for all cases; no R execution or semantic validation implied.')
