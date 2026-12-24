"""Independent simulation and real botanical case. No R execution."""
from pathlib import Path
import numpy as np
import pandas as pd
from scipy.stats import f, norm
from scipy.linalg import helmert
from sklearn.datasets import load_iris
import scipy, sklearn, sys
root=Path(__file__).resolve().parents[1]; out=root/'docs'; rng=np.random.default_rng(9090)
rows=[]; B=400
# Two independent balanced groups; pooled covariance, exact Gaussian F test.
for n in (24,60,120):
 for D in (3,6):
  q=D-1; cov=.5**np.abs(np.arange(q)[:,None]-np.arange(q)[None,:]); L=np.linalg.cholesky(cov)
  for dist in ('gaussian','t5'):
   for effect in (0.,.5):
    Z=rng.normal(size=(B,n,q))@L.T
    if dist=='t5': Z*=np.sqrt(3/rng.chisquare(5,size=(B,n,1))) # covariance preserved
    Z[:,n//2:,0]+=effect
    a,b=Z[:,:n//2],Z[:,n//2:]; d=b.mean(1)-a.mean(1); da=a-a.mean(1,keepdims=True);db=b-b.mean(1,keepdims=True)
    S=(da.transpose(0,2,1)@da+db.transpose(0,2,1)@db)/(n-2); C=S*(4/n)
    T=np.einsum('bi,bi->b',d,np.linalg.solve(C,d[...,None])[...,0]);p=f.sf(T*(n-2-q+1)/(q*(n-2)),q,n-2-q+1)
    k=int((p<.05).sum()); rate=k/B; z=norm.ppf(.975); den=1+z*z/B; mid=(rate+z*z/(2*B))/den; half=z*np.sqrt(rate*(1-rate)/B+z*z/(4*B*B))/den
    rows.append(dict(n=n,D=D,distribution=dist,effect_ilr1=effect,reps=B,rejections=k,rate=rate,mcse=np.sqrt(rate*(1-rate)/B),wilson_low=mid-half,wilson_high=mid+half,metric='type_I' if effect==0 else 'power'))
tab=pd.DataFrame(rows); tab.to_csv(out/'simulation_090.csv',index=False)
# Real observations from sklearn packaged dataset: same units, relative shape not physical total.
a=load_iris(); x=a.data; log=np.log(x); size=log.mean(axis=1); clr=log-size[:,None]; z=clr@helmert(4).T
_,s,v=np.linalg.svd(z-z.mean(0),full_matrices=False); ev=s*s/(len(x)-1)
res=[]
for i,name in enumerate(a.target_names):
 m=a.target==i;c=np.exp(clr[m].mean(0));c/=c.sum();res.append(dict(species=name,n=int(m.sum()),geometric_mean_size_cm=np.exp(size[m].mean()),**{f'shape_{j+1}':p for j,p in enumerate(c)}))
pd.DataFrame(res).to_csv(out/'iris_case_090.csv',index=False)
slope=np.linalg.lstsq(np.column_stack([np.ones(len(x)),size]),clr,rcond=None)[0][1]
pd.DataFrame({'measure':a.feature_names,'absolute_log_slope':1+slope}).to_csv(out/'iris_allometry_090.csv',index=False)
print(f'Python {sys.version.split()[0]}, NumPy {np.__version__}, SciPy {scipy.__version__}, sklearn {sklearn.__version__}')
print(f'{len(tab)} scenarios, {int(tab.reps.sum())} replications; seed 9090; no R runtime.')
for name,g in tab.groupby(['metric','distribution']): print(name,'range',g.rate.min(),g.rate.max())
print('Iris n=',len(x),'PCA fractions=',ev/ev.sum());print(pd.DataFrame(res).to_string(index=False));print('Pooled allometry slopes=',1+slope)
