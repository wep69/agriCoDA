"""Independent NumPy/SciPy mathematical checks, not execution of R source."""
import numpy as np
from scipy.spatial.distance import pdist
from scipy.linalg import null_space
from scipy.special import gammaln, digamma, softmax
from scipy.optimize import minimize
from scipy.integrate import quad
from scipy.stats import norm
from pathlib import Path
rng=np.random.default_rng(20261128)
metrics={}
def check(key, a,b,tol=1e-8):
    e=float(np.max(np.abs(np.asarray(a)-np.asarray(b))))
    metrics[key]=max(metrics.get(key,0),e)
    assert e<tol,(key,e)
def close(x):return x/x.sum(axis=1,keepdims=True)
def clr(x):
    z=np.log(x);return z-z.mean(axis=1,keepdims=True)
def basis(d):
    v=np.zeros((d,d-1))
    for k in range(1,d):v[:k,k-1]=1/np.sqrt(k*(k+1));v[k,k-1]=-k/np.sqrt(k*(k+1))
    return v
for d in [2,3,10,30,100]:
    v=basis(d)
    for j in range(20):
        x=close(np.exp(rng.normal(0,1.2,(25,d))))
        w=rng.uniform(.2,4,d);w*=d/w.sum();s=np.sqrt(w);q=null_space(s[None,:]);c=np.log(x)-np.log(x)@w[:,None]/d;z=(c*s)@q
        check('weighted_center',c@w,0);check('weighted_isometry',pdist(z),pdist(c*s));check('weighted_inverse',softmax((z@q.T)/s,axis=1),x)
        for a in [-.5,.25,1]:
            p=close(x**a);z=(d*p-1)@v/a;back=close(np.maximum(1+a*(z@v.T),0)**(1/a));check('alpha_inverse',back,x)
        a=1e-6;p=close(x**a);z=(d*p-1)@v/a;check('alpha_limit',z,clr(x)@v,5e-5)
        # ChiPower with training-frozen masses and translation.
        a=.5;p=close(x**a);m=p.mean(0);raw=(np.sqrt(d)*p/np.sqrt(m)-1)/a;shift=raw.mean(0);z=raw+shift
        back=close(np.maximum(((z-shift)*a+1)*np.sqrt(m)/np.sqrt(d),0)**(1/a));check('chipower_inverse',back,x)
        check('chipower_frozen_apply',(np.sqrt(d)*close(x[:1]**a)/np.sqrt(m)-1)/a+shift,z[:1])
        a=1e-6;p=close(x**a);raw=(np.sqrt(d)*p/np.sqrt(p.mean(0))-1)/a;check('chipower_limit',raw+raw.mean(0),clr(x),5e-5)
        if d>=3:
            xx=x.copy();xx[:,1]=0;p=close(xx);p[:,[k for k in range(d) if k!=1]]*=.99;p[:,1]=.01
            check('replacement_ratio',p[:,0]/p[:,2],xx[:,0]/xx[:,2]);check('replacement_closure',p.sum(1),1)
# Dirichlet independent numerical score test on a fixed sample.
a=rng.dirichlet([2,4,6],size=1000);l=np.log(a).mean(0)
def fn(t):
    b=np.exp(t);return -(gammaln(b.sum())-gammaln(b).sum()+((b-1)*l).sum())
def gr(t):
    b=np.exp(t);return -b*(digamma(b.sum())-digamma(b)+l)
opt=minimize(fn,np.log([2,4,6]),jac=gr,method='L-BFGS-B',bounds=[(-20,20)]*3,options={'ftol':1e-13,'gtol':1e-9});assert opt.success
check('dirichlet_score',gr(opt.x),0,1e-5)
# D=2 Jacobian density integrates to one; evaluate D=3 determinant independently.
f=lambda x: norm.pdf(np.log(x/(1-x))/np.sqrt(2),.3,.8)/(np.sqrt(2)*x*(1-x))
check('logistic_normal_density_integral',quad(f,0,1,epsabs=1e-10)[0],1)
for x in rng.dirichlet([2,3,4],size=20):
    jac=basis(3).T@np.vstack([np.diag(1/x[:2]),np.full((1,2),-1/x[2])]);check('ilr_jacobian_relative',abs(np.linalg.det(jac))*np.sqrt(3)*x.prod(),1)
print('Independent mathematical reference: 100 positive matrices (25 rows; D=2,3,10,30,100), seed 20261128.')
for k,e in metrics.items(): print(f'{k}: {e:.6e}')
print('Dirichlet fitted concentrations on 1000 independent simulated observations:', np.exp(opt.x))
print('PASS: all specified reference tolerances. R implementation not executed.')
# Frozen fixture for testing equivalent formulas in R.
x=np.array([[2.,3.,5.],[4.,1.,3.],[1.,4.,8.],[3.,2.,1.]])
p=close(x**.5);v=basis(3);alpha=(3*p-1)@v/.5;raw=(np.sqrt(3)*p/np.sqrt(p.mean(0))-1)/.5;chi=raw+raw.mean(0)
w=np.array([1.,4.,2.])*3/7;wc=np.log(x)-np.log(x)@w[:,None]/3
np.savetxt(Path(__file__).resolve().parents[1]/'inst/extdata/reference_020.csv',np.column_stack([x,alpha,chi,wc]),delimiter=',',header='A,B,C,alpha1,alpha2,chiA,chiB,chiC,wclrA,wclrB,wclrC',comments='',fmt='%.17g')
