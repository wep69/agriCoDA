"""Independent numerical reference for the 0.4.0 statistical specification, not R code execution."""
from pathlib import Path
import numpy as np
from scipy.linalg import helmert
from scipy.stats import f
import csv
root=Path(__file__).resolve().parents[1]
rng=np.random.default_rng(4040)
def close_log(z):
    x=np.exp(z-z.max(1,keepdims=True)); return x/x.sum(1,keepdims=True)
def fit(X,Z):
    B=np.linalg.lstsq(X,Z,rcond=None)[0]; E=Z-X@B; df=len(X)-X.shape[1]; S=E.T@E/df
    return B,S,df

def contrast(X,Z,L):
    B,S,df=fit(X,Z); q=Z.shape[1]; z=L@B; h=L@np.linalg.solve(X.T@X,L); cov=h*S
    t2=z@np.linalg.solve(cov,z); ff=t2*(df-q+1)/(q*df)
    return np.linalg.norm(z),ff,f.sf(ff,q,df-q+1),z

errors={k:0. for k in ['zero_sum','scalar_basis_invariance','scalar_covariance_invariance','scale_invariance','center_invariance','center_closure','contrast_distance_invariance','contrast_F_invariance','contrast_p_invariance','contrast_QR_variance']}
for D in [2,3,5,10,20]:
    V=helmert(D,full=False).T; q=D-1
    for _ in range(20):
        n=80; z=rng.normal(size=(n,q)); x=close_log(z@V.T); R=np.linalg.qr(rng.normal(size=(q,q)))[0]; W=V@R
        y=z@rng.normal(size=q)+rng.normal(size=n); t=rng.normal(size=n)
        A=np.column_stack([np.ones(n),t,z]); A2=np.column_stack([np.ones(n),t,z@R]); b=np.linalg.lstsq(A,y,rcond=None)[0]; b2=np.linalg.lstsq(A2,y,rcond=None)[0]
        p=V@b[2:]; p2=W@b2[2:]; s=np.sum((y-A@b)**2)/(n-A.shape[1]); c1=V@(np.linalg.inv(A.T@A)[2:,2:]*s)@V.T; c2=W@(np.linalg.inv(A2.T@A2)[2:,2:]*s)@W.T
        X=np.column_stack([np.ones(n),t]); L=np.array([0.,1.]); B,S,df=fit(X,z); B2,S2,df2=fit(X,z@R)
        c=close_log(X@B@V.T); c_rot=close_log(X@B2@W.T); d,F,P,_=contrast(X,z,L); d2,F2,P2,_=contrast(X,z@R,L)
        scaled=x*np.exp(rng.normal(size=(n,1))); z2=np.log(scaled)@V
        Q,U=np.linalg.qr(X); h1=np.sum(np.linalg.solve(U.T,L)**2); h2=L@np.linalg.solve(X.T@X,L)
        vals=[abs(p.sum()),np.max(abs(p-p2)),np.max(abs(c1-c2)),np.max(abs(z-z2)),np.max(abs(c-c_rot)),np.max(abs(c.sum(1)-1)),abs(d-d2),abs(F-F2),abs(P-P2),abs(h1-h2)]
        for k,a in zip(errors,vals): errors[k]=max(errors[k],float(a))
assert all(v<1e-9 for v in errors.values()),errors
for k,v in errors.items(): print(f'{k}: {v:.12g}')
# Calibration of global contrast under exact Gaussian independent-unit model.
B=2000; n=40; q=2; X=np.column_stack([np.ones(n),np.repeat([0.,1.],n//2)]); L=np.array([0.,1.]); S=np.array([[1.,.6],[.6,1.5]])
pvals=np.array([contrast(X,rng.multivariate_normal(np.zeros(q),S,n),L)[2] for _ in range(B)])
rate=np.mean(pvals<.05); mcse=np.sqrt(rate*(1-rate)/B)
print(f'null_calibration: B={B}, rejection_rate={rate:.6f}, MCSE={mcse:.6f}')
# Fixture matches coda_basis convention: scipy Helmert rows +,+,-.
V=helmert(3,full=False).T; group=np.repeat(['A','B'],30); X=np.column_stack([np.ones(60),group=='B']); Z=rng.multivariate_normal([0,0],S,60)+X[:,1,None]*[.7,-.3]; Y=close_log(Z@V.T)
# R pairwise order A-B; F and norm unchanged by sign.
d,ff,p,_=contrast(X,Z,np.array([0.,-1.]));
with (root/'inst/extdata/reference_040.csv').open('w',newline='') as g:
    w=csv.writer(g); w.writerow(['A','B','C','group']); w.writerows([list(a)+[b] for a,b in zip(Y,group)])
with (root/'inst/extdata/reference_040_expected.csv').open('w',newline='') as g:
    w=csv.writer(g); w.writerow(['distance','F','p']); w.writerow([d,ff,p])
print(f'fixture: distance={d:.10g}, F={ff:.10g}, p={p:.10g}')
print('PASS: independent numerical specification only; R implementation not executed.')
