import re, csv, os
base='/home/hatch/workspace/projects/agriCoDA'
facts=open(f'{base}/facts.md').read()
entries={}
for m in re.finditer(r'\| \d+ \| `(coda_\w+)` \| ([^|]+) \| `([^`]+)` \|',facts):
    entries[m.group(1)]=(m.group(2).strip(),m.group(3).strip())
print('entries',len(entries))
plan=open(f'{base}/infographics-en/panel-plan.txt').read().splitlines()
out=['---','title: "agriCoDA 1.0.0 — Cheatsheet of exported functions"',
'subtitle: "147 exports | GPL-3 | R >= 4.1.0 | remotes::install_github(\\"wep69/agriCoDA\\", dependencies=TRUE, build_vignettes=TRUE)"',
'geometry: margin=1.4cm','fontsize: 9pt','header-includes:','  - \\usepackage{longtable}','---','']
rows=[]
for line in plan:
    head,funcs=line.split(': ',1)
    out.append(f'## {head}\n')
    out.append('| Function | Purpose | Signature (from Rd usage) |')
    out.append('|---|---|---|')
    for f in funcs.split():
        title,sig=entries[f]
        if len(sig)>170: sig=sig[:167]+'...'
        esc=lambda s:s.replace('|','\\|')
        out.append(f'| `{f}` | {esc(title)} | `{esc(sig)}` |')
        rows.append((head,f,title,sig))
    out.append('')
out.append('Declared limits: DRIS/CND nutritional diagnosis is out of scope; compositional analysis is relative and log-ratio methods require explicit zero treatment; optional backends run via requireNamespace() and estimands/assumptions differ across engines; bootstrap intervals, Bayesian summaries, permutation tests, diagnostics and spatial predictions are conditional on design, model, priors and covariance settings; simulated data and examples illustrate methods and are not agronomic recommendations; distribution is via GitHub (wep69/agriCoDA), not CRAN.')
os.makedirs(f'{base}/infographics-en/staging/cheatsheet',exist_ok=True)
open(f'{base}/infographics-en/staging/cheatsheet/cheatsheet.md','w').write('\n'.join(out))
with open(f'{base}/infographics-en/staging/cheatsheet/coverage_map.csv','w',newline='') as fh:
    w=csv.writer(fh); w.writerow(['panel','function','purpose','signature']); w.writerows(rows)
print(len(rows),'rows')
