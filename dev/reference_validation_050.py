"""Independent numerical reference; does not execute R code."""
from pathlib import Path
import numpy as np
from scipy.linalg import helmert
from scipy.stats import invwishart, t, f
from scipy.special import softmax
import csv
root=Path(__file__).resolve().parents[1]
rng=np.random.default_rng(5050)
def post(X,Z,M0,V0,S0,nu0):
    P=np.linalg.inv(V0); V=np.linalg.inv(P+X.T@X); M=V@(P@M0+X.T@Z)
    E=Z-X@M; D=M-M0
    return M,V,S0+E.T@E+D.T@P@D,nu0+len(X)
errs=dict(posterior_scale_identity=0.,rotation_mean=0.,rotation_scale=0.,predictive_closure=0.,contrast_variance=0.,scalar_tost_identity=0.,joint_bound=0.)
for q in [1,2,4,9,19]:
    for _ in range(20):
        n=40;p=3;X=np.column_stack((np.ones(n),rng.normal(size=(n,p-1)))); Z=rng.normal(size=(n,q)); M0=rng.normal(size=(p,q)); V0=np.diag([10,3,2]); S0=np.eye(q);nu0=q+2
        M,V,S,nu=post(X,Z,M0,V0,S0,nu0)
        alt=S0+Z.T@Z+M0.T@np.linalg.solve(V0,M0)-M.T@np.linalg.solve(V,M)
        errs['posterior_scale_identity']=max(errs['posterior_scale_identity'],np.abs(S-alt).max())
        Q,_=np.linalg.qr(rng.normal(size=(q,q))); Mr,Vr,Sr,nur=post(X,Z@Q,M0@Q,V0,Q.T@S0@Q,nu0)
        errs['rotation_mean']=max(errs['rotation_mean'],np.abs(Mr-M@Q).max());errs['rotation_scale']=max(errs['rotation_scale'],np.abs(Sr-Q.T@S@Q).max())
        basis=helmert(q+1).T; c=softmax(X@M@basis.T,axis=1)
        errs['predictive_closure']=max(errs['predictive_closure'],np.abs(c.sum(1)-1).max())
        L=np.array([0.,1.,-1.]); A=L@V@L; cov=A*S/(nu-q-1)
        errs['contrast_variance']=max(errs['contrast_variance'],np.abs(Q.T@cov@Q-A*Sr/(nur-q-1)).max())
        se=.12; est=rng.normal(scale=.2); margin=.5;df=37;crit=t.ppf(.95,df);pval=max(t.sf((est+margin)/se,df),t.cdf((est-margin)/se,df))
        errs['scalar_tost_identity']=max(errs['scalar_tost_identity'],float((pval<.05)!=(abs(est)+crit*se<margin)))
        C=S/100; r2=q*df/(df-q+1)*f.ppf(.95,q,df-q+1); mu=M[0]; upper=np.linalg.norm(mu)+np.sqrt(r2*np.linalg.eigvalsh(C)[-1]); directions=rng.normal(size=(30,q));directions/=np.linalg.norm(directions,axis=1)[:,None]; pts=mu+np.sqrt(r2)*directions@np.linalg.cholesky(C).T
        errs['joint_bound']=max(errs['joint_bound'],max(0,np.linalg.norm(pts,axis=1).max()-upper))
assert max(errs.values())<1e-9
print('100 matrices; 7 numerical identities; absolute max error:')
for k,v in errs.items(): print(k,format(v,'.12g'))
# Freeze a training fixture for R posterior algebra.
n=36;q=2;X=np.column_stack((np.ones(n),np.linspace(-1,1,n))); Z=X@np.array([[.3,-.2],[.8,.1]])+rng.normal(size=(n,q))@np.linalg.cholesky(np.array([[.6,.2],[.2,.8]])).T
C=softmax(Z@helmert(3),axis=1); M,V,S,nu=post(X,Z,np.zeros((2,2)),10*np.eye(2),np.eye(2),4)
np.savetxt(root/'inst/extdata/reference_050.csv',np.column_stack((X[:,1],C)),delimiter=',',header='dose,A,B,C',comments='',fmt='%.17g')
with open(root/'inst/extdata/reference_050_expected.csv','w') as out:
    w=csv.writer(out);w.writerow(['quantity','index','value'])
    for nm,m in [('M',M),('V',V),('S',S),('nu',np.array([nu]))]:
        for i,v in enumerate(np.asarray(m).ravel(order='F'),1):w.writerow([nm,i,format(v,'.17g')])
# Prior-predictive calibration: analytic marginal t interval for B[1,1].
# This is Bayesian prior-averaged coverage, not frequentist uniform coverage.
N=1000; covered=0; q=2;p=2;n=24; X=np.column_stack((np.ones(n),np.linspace(-1,1,n))); M0=np.zeros((p,q));V0=10*np.eye(p);S0=np.eye(q);nu0=q+2
for _ in range(N):
    sig=invwishart.rvs(df=nu0,scale=S0,random_state=rng); B=np.linalg.cholesky(V0)@rng.normal(size=(p,q))@np.linalg.cholesky(sig).T; Z=X@B+rng.normal(size=(n,q))@np.linalg.cholesky(sig).T
    M,V,S,nu=post(X,Z,M0,V0,S0,nu0); df=nu-q+1; half=t.ppf(.975,df)*np.sqrt(V[1,0+1]*S[0,0]/df); covered+=abs(B[1,0]-M[1,0])<=half
print(f'Prior-predictive 95% marginal interval coverage: {covered}/{N} = {covered/N:.4f}')
# Independent Monte Carlo MNIW sample moments for frozen fixture.
Xf=np.column_stack((np.ones(36),np.linspace(-1,1,36))); M,V,S,nu=post(Xf,np.log(C)@helmert(3).T,np.zeros((2,2)),10*np.eye(2),np.eye(2),4)
N=20000; sig=invwishart.rvs(df=nu,scale=S,size=N,random_state=rng); noise=rng.normal(size=(N,2,2)); Bs=M+np.linalg.cholesky(V)@noise@np.linalg.cholesky(sig).transpose(0,2,1)
print('Direct posterior sample mean max abs error B:',format(np.max(abs(Bs.mean(0)-M)),'.8g'))
print('Direct posterior sample mean max abs error Sigma:',format(np.max(abs(sig.mean(0)-S/(nu-3))),'.8g'))
# Random-intercept full conditional: exact precision and mean identity, then Gibbs smoke check.
G=12;m=4;n=G*m;q=2; ids=np.repeat(np.arange(G),m); X=np.column_stack((np.ones(n),np.tile([-1,-.3,.3,1],G))); Btrue=np.array([[.4,-.1],[.7,.3]]); Psi=np.array([[.5,.15],[.15,.4]]); Sig=np.array([[.3,.08],[.08,.45]])
U=rng.multivariate_normal(np.zeros(q),Psi,size=G); Z=X@Btrue+U[ids]+rng.multivariate_normal(np.zeros(q),Sig,size=n); pr=(np.zeros((2,q)),10*np.eye(2),np.eye(q),4)
Vn=np.linalg.inv(np.eye(2)/10+X.T@X); arrays=[]; min_eig=np.inf
for chain in range(4):
    S=invwishart.rvs(df=4,scale=np.eye(q),random_state=rng); T=invwishart.rvs(df=4,scale=np.eye(q),random_state=rng); B=np.zeros((2,q)); U=np.zeros((G,q)); store=[]
    for it in range(1100):
        Si=np.linalg.inv(S);Ti=np.linalg.inv(T); E=Z-X@B; Cg=np.linalg.inv(Ti+m*Si); mu=E.reshape(G,m,q).sum(1)@Si@Cg
        U=mu+rng.normal(size=(G,q))@np.linalg.cholesky(Cg).T
        M,V,Sp,nu=post(X,Z-U[ids],*pr); S=invwishart.rvs(df=nu,scale=Sp,random_state=rng); B=M+np.linalg.cholesky(Vn)@rng.normal(size=(2,q))@np.linalg.cholesky(S).T; T=invwishart.rvs(df=4+G,scale=np.eye(q)+U.T@U,random_state=rng)
        if it>=300:
            min_eig=min(min_eig,np.linalg.eigvalsh(S)[0],np.linalg.eigvalsh(T)[0]);store.append([B[1,0],B[1,1],S[0,0],T[0,0]])
    arrays.append(store)
a=np.array(arrays); print('Gibbs independent smoke test: 4 x 800 retained draws; minimum covariance eigenvalue:',format(min_eig,'.8g')); print('Gibbs posterior mean of slope and first variances:',np.round(a.mean((0,1)),5).tolist())
# Cluster bootstrap example: Monte Carlo illustration of incorrect row independence.
# Scalar first ILR coordinate, random intercept clusters of equal size.
N=300; R=399; G=20; m=5; naive=cluster=0
for _ in range(N):
    y=rng.normal(size=(G,1))+rng.normal(scale=.5,size=(G,m)); flat=y.ravel(); means=y.mean(1)
    rowb=flat[rng.integers(0,G*m,size=(R,G*m))].mean(1); clb=means[rng.integers(0,G,size=(R,G))].mean(1)
    lo,hi=np.quantile(rowb,[.025,.975]);naive+=lo<=0<=hi
    lo,hi=np.quantile(clb,[.025,.975]);cluster+=lo<=0<=hi
print(f'Clustered normal mean example (300 repetitions; 399 bootstrap replicates): row={naive}/{N}, cluster={cluster}/{N}')
