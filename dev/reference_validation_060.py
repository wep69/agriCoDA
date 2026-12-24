"""Independent Python mathematical references; does not execute the R implementation."""
from pathlib import Path
import numpy as np
from scipy.optimize import minimize
from scipy.linalg import helmert
from sklearn.model_selection import KFold, GroupKFold
from sklearn.neighbors import KNeighborsRegressor
from sklearn.metrics import mean_squared_error
ROOT=Path(__file__).resolve().parents[1]
rng=np.random.default_rng(6060)
def clr(x):
    l=np.log(x); return l-l.mean(1,keepdims=True)
def close(l):
    e=np.exp(l-l.max(1,keepdims=True));return e/e.sum(1,keepdims=True)
def prox(v,tau,ridge):
    if tau==0:return (v-v.mean())/(1+ridge)
    soft=lambda u:np.sign(u)*np.maximum(abs(u)-tau,0)
    lo,hi=v.min()-tau,v.max()+tau
    for _ in range(75):
        mid=lo+(hi-lo)/2
        if soft(v-mid).sum()>0:lo=mid
        else:hi=mid
    return soft(v-(lo+hi)/2)/(1+ridge)
def fit(x,y,lam,alpha):
    z=clr(x); c=z.mean(0); X=z-c; yc=y-y.mean(); n,d=X.shape
    step=1/max(np.linalg.norm(X,2)**2/n,1e-12)
    p=lambda v:prox(v-step*X.T@(X@v-yc)/n,step*lam*alpha,step*lam*(1-alpha))
    b=np.zeros(d);v=b.copy();t=1
    for i in range(10000):
        bn=p(v);res=np.max(abs(bn-p(bn)))/step
        if res<1e-9:return bn,y.mean()-c@bn,res
        tn=(1+np.sqrt(1+4*t*t))/2;v=bn+(t-1)/tn*(bn-b);b=bn;t=tn
    raise RuntimeError('convergence')
def obj(X,y,b,lam,alpha):return np.mean((y-X@b)**2)/2+lam*(alpha*abs(b).sum()+(1-alpha)*b@b/2)
def reference(x,y,lam,alpha):
    X=clr(x); X-=X.mean(0); y=y-y.mean(); d=X.shape[1]; n=len(y)
    def fn(u):
        b=u[:d]-u[d:]; return np.mean((y-X@b)**2)/2+lam*(alpha*u.sum()+(1-alpha)*b@b/2)
    def jac(u):
        b=u[:d]-u[d:]; g=X.T@(X@b-y)/n+lam*(1-alpha)*b;return np.r_[g,-g]+lam*alpha
    eq=np.r_[np.ones(d),-np.ones(d)]
    sol=minimize(fn,np.zeros(2*d),jac=jac,bounds=[(0,None)]*(2*d),constraints=[{'type':'eq','fun':lambda u:eq@u,'jac':lambda u:eq}],method='SLSQP',options={'ftol':1e-12,'maxiter':2000})
    if not sol.success:raise RuntimeError(sol.message)
    return sol.x[:d]-sol.x[d:]
errors=dict(constraint=0.,objective_gap=0.,scale_prediction=0.,ridge_rotation=0.,pivot_preservation=0.,amalgamation_closure=0.,balance_scale=0.,prox_residual=0.)
for d in (3,6,12,25):
    for rep in range(10):
        x=close(rng.normal(size=(50,d)));z=clr(x);y=z[:,0]-z[:,1]+rng.normal(size=50)*.4;lam=.08;alpha=[0,.5,1][rep%3]
        b,inter,r=fit(x,y,lam,alpha); br=reference(x,y,lam,alpha)
        X=z-z.mean(0);yc=y-y.mean()
        b2,i2,_=fit(x*rng.lognormal(size=(50,1)),y,lam,alpha)
        v=helmert(d).T;Q,_=np.linalg.qr(rng.normal(size=(d-1,d-1)))
        def ridge(W):
            C=W-W.mean(0);return y.mean()+C@np.linalg.solve(C.T@C+len(y)*.1*np.eye(C.shape[1]),C.T@yc)
        w=np.full(d,-1/np.sqrt(d*(d-1)));w[0]=np.sqrt((d-1)/d);s=z@w;zp=clr(close(z+np.outer(s[::-1]-s,w)))
        am=np.c_[x[:,0],x[:,1:].sum(1)]
        balance=(np.log(x[:,0])-np.log(x[:,1]))/np.sqrt(2); xx=x*rng.lognormal(size=(50,1));bal2=(np.log(xx[:,0])-np.log(xx[:,1]))/np.sqrt(2)
        vals=[abs(b.sum()),abs(obj(X,y,b,lam,alpha)-obj(X,y,br,lam,alpha)),max(abs(z@b+inter-clr(xx)@b2-i2)),max(abs(ridge(z@v)-ridge(z@v@Q))),np.max(abs((zp-z)@(np.eye(d)-np.outer(w,w)))),np.max(abs(am.sum(1)-1)),max(abs(balance-bal2)),r]
        for key,val in zip(errors,vals):errors[key]=max(errors[key],val)
for k,v in errors.items():print(f'{k}: {v:.12g}')
assert errors['objective_gap']<1e-8 and all(v<1e-6 for v in errors.values())
# Frozen fixture for exact R checks (positive composition with sparse true signal).
x=close(rng.normal(size=(48,5))); y=1+clr(x)@np.array([1,-1,0,0,0])+rng.normal(size=48)*.2
b,inter,r=fit(x,y,.08,.5)
np.savetxt(ROOT/'inst/extdata/reference_060.csv',np.c_[x,y],delimiter=',',header='A,B,C,D,E,y',comments='',fmt='%.17g')
np.savetxt(ROOT/'inst/extdata/reference_060_expected.csv',np.r_[inter,b][None,:],delimiter=',',header='intercept,A,B,C,D,E',comments='',fmt='%.17g')
print('fixture coefficients:', np.r_[inter,b])
# Illustrative group leakage using KNN in CLR space. No causal effect, group-specific outcomes.
g=np.repeat(np.arange(40),5); center=rng.normal(size=(40,8))*2; x=close(center[g]+rng.normal(size=(len(g),8))*.05); z=clr(x); y=rng.normal(size=40)[g]+rng.normal(size=len(g))*.1
for name,cv in [('row',KFold(5,shuffle=True,random_state=6060).split(z)),('group',GroupKFold(5).split(z,y,g))]:
    pred=np.empty(len(y)); overlap=0
    for train,test in cv:
        overlap+=len(set(g[train])&set(g[test])); pred[test]=KNeighborsRegressor(n_neighbors=1).fit(z[train],y[train]).predict(z[test])
    print(f'illustrative_{name}_cv_rmse: {np.sqrt(mean_squared_error(y,pred)):.8f}; group_overlap_sum: {overlap}')
print('PASS independent checks; no R execution.')
