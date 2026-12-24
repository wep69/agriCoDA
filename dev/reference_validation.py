"""Independent numerical reference. Does not execute R or certify the package."""
from pathlib import Path
import numpy as np
import csv
rng=np.random.default_rng(20261128)

def close(x):
    z=x/x.max(axis=1, keepdims=True)
    return z/z.sum(axis=1,keepdims=True)
def clr(x):
    z=np.log(x)
    return z-z.mean(axis=1,keepdims=True)
def inv(z):
    z=np.exp(z-z.max(axis=1,keepdims=True))
    return z/z.sum(axis=1,keepdims=True)
def helmert(d):
    v=np.zeros((d,d-1))
    for k in range(1,d):
        v[:k,k-1]=1/np.sqrt(k*(k+1))
        v[k,k-1]=-k/np.sqrt(k*(k+1))
    return v
max_errors={k:0. for k in ['closure','scale','orthogonality','centered_basis','ilr_roundtrip','clr_roundtrip','isometry','variation_trace']}
for d in [2,3,10,30,100]:
    for _ in range(20):
        x=np.exp(rng.normal(0,3,(25,d))); v=helmert(d); c=clr(x); z=c@v
        T=np.var(c[:,:,None]-c[:,None,:],axis=0,ddof=1)
        check={'closure':np.max(np.abs(close(x).sum(1)-1)), 'scale':np.max(np.abs(clr(x*np.exp(rng.normal(0,2,(25,1))))-c)), 'orthogonality':np.max(np.abs(v.T@v-np.eye(d-1))), 'centered_basis':np.max(np.abs(v.sum(0))), 'ilr_roundtrip':np.max(np.abs(inv(z@v.T)-close(x))), 'clr_roundtrip':np.max(np.abs(inv(c)-close(x))), 'isometry':np.max(np.abs(np.linalg.norm(z[:,None]-z[None,:],axis=-1)-np.linalg.norm(c[:,None]-c[None,:],axis=-1))), 'variation_trace':abs(T.sum()/(2*d)-np.var(c,axis=0,ddof=1).sum())}
        for k,val in check.items(): max_errors[k]=max(max_errors[k],float(val))
assert max(max_errors.values()) < 1e-9, max_errors
print('Independent Python reference: 100 simulated matrices, seed 20261128')
for k,v in max_errors.items(): print(f'{k}: {v:.3e}')
# Frozen independent fixture for future R verification.
x=np.array([[2.,3.,5.],[4.,3.,3.],[1.,1.,8.]])
z=clr(x); i=z@helmert(3); a=np.log(x[:,:2]/x[:,2,None])
p=Path(__file__).resolve().parents[1]/'inst/extdata/reference_fixture.csv'
with p.open('w',newline='') as f:
    w=csv.writer(f);w.writerow(['A','B','C','clr_A','clr_B','clr_C','ilr1','ilr2','alr_A','alr_B']);w.writerows(np.column_stack([x,z,i,a]))
