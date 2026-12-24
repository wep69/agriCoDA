"""Independent numerical reference, not execution of the R implementation."""
import numpy as np
from scipy.linalg import helmert
from scipy.spatial.distance import cdist
from pathlib import Path
from itertools import combinations
import csv
rng=np.random.default_rng(7070)
root=Path(__file__).resolve().parents[1]
errors={}
def check(k,v): errors[k]=max(errors.get(k,0),float(np.max(np.abs(v))))
def close(z):
    e=np.exp(z-z.max(axis=1,keepdims=True));return e/e.sum(axis=1,keepdims=True)
def gp(z,xy,new,r=3,nug=.1):
    K=np.exp(-cdist(xy,xy)/r)+nug*np.eye(len(xy));C=np.exp(-cdist(xy,new)/r)
    u=np.linalg.solve(K,np.ones(len(xy))); W=np.linalg.solve(K,C);d=1-W.sum(axis=0);W+=np.outer(u,d)/u.sum()
    E=z-(u@z/u.sum()); S=E.T@np.linalg.solve(K,E)/(len(xy)-1)
    Q=np.exp(-cdist(new,new)/r)-C.T@np.linalg.solve(K,C)+np.outer(d,d)/u.sum()
    return W.T@z,W,S,Q
def var(z,lag=2,lam=.7,h=4):
    X=np.column_stack([np.ones(len(z)-lag)]+[z[lag-j:len(z)-j] for j in range(1,lag+1)])
    B=np.linalg.solve(X.T@X+np.diag([0]+[lam]*(X.shape[1]-1)),X.T@z[lag:]); hist=list(z.copy()); pred=[]
    for i in range(h):
        p=np.concatenate([[1],*[hist[-j] for j in range(1,lag+1)]])@B;pred.append(p);hist.append(p)
    return np.array(pred)
def haar(z):
    energy=[];a=z.copy()
    while len(a)>1:
        b=(a[::2]-a[1::2])/np.sqrt(2);energy.append(np.sum(b*b));a=(a[::2]+a[1::2])/np.sqrt(2)
    return np.array(energy),np.sum(a*a)
for D in (2,3,5,10):
    V=helmert(D,full=False).T
    for rep in range(20):
        q=D-1; n=32; z=rng.normal(size=(n,q));xy=rng.uniform(0,10,(n,2));new=rng.uniform(0,10,(5,2));O=np.linalg.qr(rng.normal(size=(q,q)))[0]
        p,W,S,Q=gp(z,xy,new);p2,W2,S2,Q2=gp(z@O,xy,new);check('kriging_weight_sum',W.sum(axis=0)-1);check('kriging_rotation',p@O-p2);check('kriging_covariance_rotation',O.T@S@O-S2);check('spatial_prediction_closure',close(p@V.T).sum(axis=1)-1)
        check('spatial_covariance_psd_violation',min(0,np.linalg.eigvalsh(Q).min()));check('kriging_interpolation',gp(z,xy,xy,nug=0)[0]-z)
        # compare weights to independently solved augmented ordinary kriging equations
        K=np.exp(-cdist(xy,xy)/3)+.1*np.eye(n); C=np.exp(-cdist(xy,new)/3); A=np.block([[K,np.ones((n,1))],[np.ones((1,n)),np.zeros((1,1))]]);ref=np.linalg.solve(A,np.vstack([C,np.ones((1,len(new)))]))[:-1];check('kriging_augmented_system',W-ref)
        f=var(z);f2=var(z@O);check('var_rotation',f@O-f2);check('forecast_closure',close(f@V.T).sum(axis=1)-1)
        en,ap=haar(z);en2,ap2=haar(z@O);check('haar_parseval',en.sum()+ap-np.sum(z*z));check('haar_rotation',en-en2)
        a=np.exp(z@V.T+rng.normal(size=(n,1)));L=np.log(a);sz=L.mean(axis=1);check('size_shape_reconstruction',np.exp(sz[:,None]+(L-sz[:,None]))-a)
        A=z-z.mean(axis=0); B=rng.normal(size=(n,2));B-=B.mean(axis=0);Z=np.column_stack([A/np.sqrt((A*A).sum()/(n-1)),B/np.sqrt((B*B).sum()/(n-1))]);check('equal_block_inertia',[(Z[:,:q]**2).sum()/(n-1)-1,(Z[:,q:]**2).sum()/(n-1)-1]);_,_,rot=np.linalg.svd(Z,full_matrices=False);check('block_loading_contribution',np.sum(rot**2,axis=1)-1)
g=np.array([[i,j,4-i-j] for i in range(5) for j in range(5-i)])/4
X=np.column_stack([g,*[g[:,i]*g[:,j] for i,j in combinations(range(3),2)] ]); truth=np.array([1,2,3,4,0,0]);y=X@truth;check('scheffe_parameter_recovery',np.linalg.lstsq(X,y,rcond=None)[0]-truth)
check('lattice_closure',g.sum(axis=1)-1)
assert all(v<1e-9 for v in errors.values()), errors
# Frozen fixture for R: known separable prediction in a three-part composition.
V=helmert(3,full=False).T;xy=rng.uniform(0,10,(16,2));z=rng.normal(size=(16,2));a=close(z@V.T);new=np.array([[2.,3.],[6.,7.],[9.,1.]])
p,W,S,Q=gp(z,xy,new);center=close(p@V.T)
for name,header,arr in [('reference_070.csv',['x','y','A','B','C'],np.column_stack([xy,a])),('reference_070_expected.csv',['x','y','A','B','C','variance_factor'],np.column_stack([new,center,np.diag(Q)]))]:
    with (root/'inst/extdata'/name).open('w',newline='') as f:
        w=csv.writer(f);w.writerow(header);w.writerows(arr)
print('80 matrices; seed 7070; D=2,3,5,10; n=32; NumPy/SciPy independent reference.')
for k,v in errors.items():print(f'{k}: {v:.12g}')
print(f'PASS: {len(errors)} identities, tolerance 1e-9. R implementation not executed.')
