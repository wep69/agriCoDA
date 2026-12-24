"""Independent validation of the conservative ILR equivalence rule (not R execution)."""
from pathlib import Path
import csv, platform
import numpy as np
from scipy.stats import f
from scipy.linalg import helmert
root=Path(__file__).resolve().parents[1]
rng=np.random.default_rng(10000)
rows=[]; B=2000; alpha=.05; margin=.5
for n in (30,100,300):
 for q in (2,5):
  S=.25*0.5**np.abs(np.arange(q)[:,None]-np.arange(q)[None,:])
  for norm in (0.,.25,.5,.75):
   delta=np.zeros(q);delta[0]=norm
   a=rng.multivariate_normal(np.zeros(q),S,size=(B,n//2))
   b=rng.multivariate_normal(delta,S,size=(B,n//2))
   d=b.mean(1)-a.mean(1); ac=a-a.mean(1,keepdims=True); bc=b-b.mean(1,keepdims=True)
   nu=n-2; C=(np.swapaxes(ac,1,2)@ac+np.swapaxes(bc,1,2)@bc)/nu*4/n
   r2=q*nu/(nu-q+1)*f.ppf(1-alpha,q,nu-q+1)
   upper=np.linalg.norm(d,axis=1)+np.sqrt(r2*np.linalg.eigvalsh(C)[:,-1])
   Q=np.linalg.qr(rng.normal(size=(q,q)))[0]; cr=Q.T@C@Q
   rotated=np.linalg.norm(d@Q,axis=1)+np.sqrt(r2*np.linalg.eigvalsh(cr)[:,-1])
   err=float(np.max(np.abs(rotated-upper)));assert err<1e-10
   rejects=int(np.sum(upper<margin));p=rejects/B;z=1.95996398454
   mid=(p+z*z/(2*B))/(1+z*z/B); half=z*np.sqrt(p*(1-p)/B+z*z/(4*B*B))/(1+z*z/B)
   rows.append(dict(n=n,D=q+1,delta=norm,margin=margin,replicates=B,equivalence=rejects,rate=p,wilson_lower=max(0.,mid-half),wilson_upper=min(1.,mid+half),rotation_error=err))
with (root/'docs/equivalence_100.csv').open('w',newline='') as h:
 w=csv.DictWriter(h,fieldnames=rows[0]);w.writeheader();w.writerows(rows)
print(f'Python {platform.python_version()}; numpy {np.__version__}; {len(rows)} scenarios, {B*len(rows)} replicates; seed 10000')
print('Max rotation error',max(r['rotation_error'] for r in rows))
print('Max false equivalence rate, norm >= margin:',max(r['rate'] for r in rows if r['delta']>=margin))
print('Power at norm zero:')
for r in rows:
 if r['delta']==0:print(r['n'],r['D'],r['rate'])
print('Independent reference only; not validation of R source execution.')
