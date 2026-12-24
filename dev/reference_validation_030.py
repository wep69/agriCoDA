"""Independent reference calculations, not execution of the R implementation."""
from pathlib import Path
import numpy as np
from scipy.linalg import helmert
from scipy.spatial.distance import pdist, squareform
from scipy.cluster.hierarchy import linkage, cut_tree
from sklearn.metrics import silhouette_samples, adjusted_rand_score
import csv
root=Path(__file__).resolve().parents[1]
rng=np.random.default_rng(3030)
errs={key:0. for key in ('pca_total_variation','clr_reconstruction','pca_distance','pcoa_distance','basis_eigenvalues','basis_distance','biplot_reconstruction','rho_symmetry','rho_identity','center_closure')}
def record(k,v): errs[k]=max(errs[k],float(np.max(np.abs(v))))
for d in (2,3,5,10,30):
    for j in range(20):
        n=40; logx=rng.normal(size=(n,d)); x=np.exp(logx); x/=x.sum(1,keepdims=True)
        clr=logx-logx.mean(1,keepdims=True); V=-helmert(d).T; z=clr@V; Z=z-z.mean(0)
        U,s,T=np.linalg.svd(Z,full_matrices=False); ev=s*s/(n-1); scores=U*s; load=V@T.T
        A=clr-clr.mean(0); var=np.var(clr,axis=0,ddof=1); cov=np.cov(clr,rowvar=False); variation=var[:,None]+var[None,:]-2*cov
        record('pca_total_variation',ev.sum()-variation.sum()/(2*d));record('clr_reconstruction',scores@load.T-A)
        dist=pdist(clr);record('pca_distance',pdist(scores)-dist)
        J=np.eye(n)-np.ones((n,n))/n; K=-.5*J@(squareform(dist)**2)@J; eig,Q=np.linalg.eigh(K); idx=np.argsort(eig)[::-1][:d-1]; pcoa=Q[:,idx]*np.sqrt(np.maximum(eig[idx],0))
        record('pcoa_distance',pdist(pcoa)-dist)
        rot=np.linalg.qr(rng.normal(size=(d-1,d-1)))[0]; zr=z@rot; sr=np.linalg.svd(zr-zr.mean(0),compute_uv=False)
        record('basis_eigenvalues',sr**2/(n-1)-ev);record('basis_distance',pdist(zr)-dist)
        k=min(2,d-1); record('biplot_reconstruction',(U[:,:k]*np.sqrt(s[:k]))@(load[:,:k]*np.sqrt(s[:k])).T-scores[:,:k]@load[:,:k].T)
        rho=2*cov/(var[:,None]+var[None,:]); record('rho_symmetry',rho-rho.T);record('rho_identity',rho-(1-variation/(var[:,None]+var[None,:])))
        center=np.exp(clr.mean(0));center/=center.sum();record('center_closure',center.sum()-1)
assert all(v<1e-9 for v in errs.values()),errs
# Clearly separated synthetic groups, one reproducible scenario, not a general performance study.
V=-helmert(4).T; z=np.r_[rng.normal(loc=[-2,-1,0],scale=.18,size=(15,3)),rng.normal(loc=[2,1,0],scale=.18,size=(15,3))]
x=np.exp(z@V.T);x/=x.sum(1,keepdims=True);clr=np.log(x)-np.log(x).mean(1,keepdims=True); z=clr@V
labels=cut_tree(linkage(z,method='ward'),n_clusters=2).ravel(); ari=adjusted_rand_score(np.repeat([0,1],15),labels);sil=silhouette_samples(z,labels)
ev=np.linalg.svd(z-z.mean(0),compute_uv=False)**2/(len(z)-1); cov=np.cov(clr,rowvar=False);rho12=2*cov[0,1]/(cov[0,0]+cov[1,1])
assert ari==1 and sil.min()>.5
with (root/'inst/extdata/reference_030.csv').open('w',newline='') as f:
    w=csv.writer(f);w.writerow(['A','B','C','D','eigenvalue','rho12','silhouette1'])
    for i,row in enumerate(x): w.writerow([*row,ev[i] if i<len(ev) else 'NA',rho12 if i==0 else 'NA',sil[0] if i==0 else 'NA'])
print('Independent NumPy/SciPy reference, 100 matrices (40 rows, D=2,3,5,10,30); seed=3030')
for k,v in errs.items(): print(f'{k}: {v:.12g}')
print(f'One separated synthetic example: adjusted Rand index={ari:.6f}; mean silhouette={sil.mean():.6f}; minimum silhouette={sil.min():.6f}')
print('PASS: all 10 numerical identities within 1e-9. No R or optional backend runtime execution.')
