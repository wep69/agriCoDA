from pathlib import Path
import numpy as np,pandas as pd,matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from scipy.linalg import helmert
from scipy.spatial.distance import pdist,squareform
from sklearn.datasets import load_iris
P=Path(__file__).resolve().parents[1]; V=P/'vignettes'; F=V/'figures'; F.mkdir(exist_ok=True)
plt.rcParams.update({'font.size':11,'axes.spines.top':False,'axes.spines.right':False,'figure.dpi':150,'savefig.dpi':180,'figure.facecolor':'white','axes.labelsize':11,'axes.titlesize':12,'font.family':'DejaVu Sans'})
def save(fig,name):
 fig.tight_layout();fig.savefig(F/(name+'.png'),bbox_inches='tight');plt.close(fig)
def read(name):return pd.read_csv(P/'inst/extdata'/name)
def close(x):return x/x.sum(axis=1,keepdims=True)
def clr(x):return np.log(x)-np.log(x).mean(axis=1,keepdims=True)
def ilr(x):return clr(x)@helmert(x.shape[1],full=False).T
# 1 ternary
x=close(read('soil_texture_example.csv').iloc[:,1:].values); fig,ax=plt.subplots(figsize=(6,4.4)); h=np.sqrt(3)/2; ax.plot([0,1,.5,0],[0,0,h,0],color='black');
for t in [.2,.4,.6,.8]:
 ax.plot([t,t/2],[0,h*t],color='.85');ax.plot([t,(1+t)/2],[0,h*(1-t)],color='.85');ax.plot([t/2,1-t/2],[h*t,h*t],color='.85')
xx=x[:,1]+x[:,2]/2; yy=x[:,2]*h;ax.scatter(xx,yy,s=55); 
for i,s in enumerate('ABCD'):ax.annotate(s,(xx[i],yy[i]),xytext=(5,6),textcoords='offset points')
ax.text(-.02,-.04,'Sand',ha='right');ax.text(1.02,-.04,'Silt');ax.text(.5,h+.025,'Clay',ha='center');ax.set_aspect('equal');ax.set_xlim(-.15,1.15);ax.set_ylim(-.09,.98);ax.axis('off');ax.set_title('Four synthetic soil texture samples');save(fig,'01-ternary')
# 2 zeros, positive power
fig,ax=plt.subplots(figsize=(7,4));delta=np.geomspace(.0001,.15,100); ax.plot(delta,np.log((1-delta)*.4/delta),label='log(A/B)');ax.plot(delta,np.repeat(np.log(2/3),len(delta)),label='log(A/C)');ax.set(xscale='log',xlabel='Replacement fraction for B',ylabel='Logratio',title='Sensitivity of zero replacement: raw (2, 0, 3)');ax.legend();save(fig,'02-zero-sensitivity')
# 3 PCA
r=read('reference_030.csv'); print('ref030',r.columns.tolist()); x=r[['A','B','C','D']].values
z=clr(x); u,s,v=np.linalg.svd(z-z.mean(0),full_matrices=False); scores=u[:,:2]*s[:2];fig,ax=plt.subplots(figsize=(6,4));ax.scatter(scores[:,0],scores[:,1],alpha=.8);ax.set(xlabel=f'PC1 ({100*s[0]**2/(s@s):.1f}%)',ylabel=f'PC2 ({100*s[1]**2/(s@s):.1f}%)',title='Covariance PCA of positive synthetic compositions');save(fig,'03-pca')
# 4 observed group scatter with centers
r=read('reference_040.csv'); z=ilr(r[['A','B','C']].values);fig,ax=plt.subplots(figsize=(6,4));
for g in r.group.unique():
 a=z[r.group==g];ax.scatter(*a.T,alpha=.6,label=f'Group {g}');ax.scatter(*a.mean(0),marker='X',s=120,edgecolor='black')
ax.set(xlabel='ILR 1',ylabel='ILR 2',title='Observed synthetic groups and ILR means');ax.legend();save(fig,'04-experiment')
# 5 equivalence power
r=pd.read_csv(P/'docs/equivalence_100.csv');fig,ax=plt.subplots(figsize=(7,4));
for d in [3,6]:
 a=r[(r.D==d)&(r.delta==.25)].sort_values('n');ax.errorbar(a.n,100*a.rate,yerr=[100*(a.rate-a.wilson_lower),100*(a.wilson_upper-a.rate)],marker='o',capsize=3,label=f'{d} parts')
ax.set(xlabel='Total sample size',ylabel='Equivalence declarations (%)',ylim=(-3,103),title='Independent simulation: true distance 0.25, margin 0.50');ax.axhline(80,ls=':',color='.5');ax.legend();save(fig,'05-equivalence')
# 6 penalized coefficients and observed relationship
r=read('reference_060.csv'); e=read('reference_060_expected.csv'); print('ref060',e.columns.tolist());fig,ax=plt.subplots(figsize=(6,4));ax.scatter(np.log(r.A/r.B),r.y,alpha=.7);v=e.iloc[0].values.astype(float); t=np.linspace(np.log(r.A/r.B).min(),np.log(r.A/r.B).max(),100);ax.plot(t,v[0]+v[1]*t,color='black',label='Independent sparse reference fit');ax.set(xlabel='log(A/B)',ylabel='Synthetic response',title='Sparse log-contrast fixture');ax.legend();save(fig,'06-sparse')
# 7 synthetic proportionality matrix based on five-part fixture
x=r[['A','B','C','D','E']].values; z=clr(x);S=np.cov(z,rowvar=False);rho=2*S/(np.diag(S)[:,None]+np.diag(S)[None,:]);fig,ax=plt.subplots(figsize=(5.5,4.5));im=ax.imshow(rho,vmin=-1,vmax=1,cmap='coolwarm');ax.set_xticks(range(5),list('ABCDE'));ax.set_yticks(range(5),list('ABCDE'));ax.set_title('CLR proportionality, synthetic fixture');fig.colorbar(im,ax=ax,label='rho');
for i in range(5):
 for j in range(5):ax.text(j,i,f'{rho[i,j]:.2f}',ha='center',va='center',color='white' if abs(rho[i,j])>.65 else 'black')
save(fig,'07-proportionality')
# 8 spatial prediction at frozen target sites
r=read('reference_070.csv');e=read('reference_070_expected.csv');print('ref070',e.columns.tolist());fig,ax=plt.subplots(figsize=(6,4.5));sc=ax.scatter(r.x,r.y,c=r.C,vmin=0,vmax=1,cmap='viridis',edgecolor='black',label='Observed fixture');ax.scatter(e.iloc[:,0],e.iloc[:,1],c=e.iloc[:,4],vmin=0,vmax=1,cmap='viridis',marker='s',s=90,edgecolor='black',label='Independent prediction');fig.colorbar(sc,ax=ax,label='Part C (fraction)');ax.set(xlabel='Projected x (synthetic units)',ylabel='Projected y (synthetic units)',title='Spatial fixture: observed and predicted composition');ax.legend(loc='best');save(fig,'08-spatial')
# 9 mixture grid and objective
pts=np.array([(i/30,j/30,(30-i-j)/30) for i in range(31) for j in range(31-i)]);y=pts@np.array([2,3,4])+8*pts[:,0]*pts[:,1];fig,ax=plt.subplots(figsize=(6,4.5));sc=ax.scatter(pts[:,1]+pts[:,2]/2,h*pts[:,2],c=y,cmap='viridis',s=20);idx=y.argmax();ax.scatter(pts[idx,1]+pts[idx,2]/2,h*pts[idx,2],s=120,facecolors='none',edgecolors='black',linewidths=2);ax.set_aspect('equal');ax.axis('off');ax.text(-.02,-.03,'A');ax.text(1.02,-.03,'B');ax.text(.5,h+.02,'C',ha='center');fig.colorbar(sc,ax=ax,label='Hypothetical response');ax.set_title('Scheffé surface: best evaluated grid point');save(fig,'09-mixture')
# 10 real iris size/shape
iris=load_iris();x=iris.data;ls=np.log(x).mean(1);z=clr(x);u,s,v=np.linalg.svd(z-z.mean(0),full_matrices=False);fig,axs=plt.subplots(1,2,figsize=(9,4));
for i,g in enumerate(iris.target_names):
 m=iris.target==i;axs[0].scatter(np.repeat(i,m.sum())+np.linspace(-.13,.13,m.sum()),np.exp(ls[m]),s=14,alpha=.65,label=g);axs[1].scatter(u[m,0]*s[0],u[m,1]*s[1],s=18,alpha=.7,label=g)
axs[0].set_xticks(range(3),iris.target_names,rotation=20);axs[0].set(ylabel='Geometric size (cm)',title='Size');axs[1].set(xlabel='Shape PC1',ylabel='Shape PC2',title='Shape');axs[1].legend(fontsize=8);save(fig,'10-iris')
# 11 simulation calibration with Wilson intervals
r=pd.read_csv(P/'docs/simulation_090.csv');r=r[(r.metric=='type_I')&(r.distribution=='gaussian')];fig,ax=plt.subplots(figsize=(7,4));
for d in [3,6]:
 a=r[r.D==d].sort_values('n');ax.errorbar(a.n,100*a.rate,yerr=[100*(a.rate-a.wilson_low),100*(a.wilson_high-a.rate)],marker='o',capsize=3,label=f'{d} parts')
ax.axhline(5,ls=':',color='black');ax.set(xlabel='Total sample size',ylabel='Rejection rate (%)',ylim=(0,13),title='Independent null simulation (400 repetitions per cell)');ax.legend();save(fig,'11-calibration')
# Additional temporal plot with deterministic composition values, not a model output
n=32;t=np.arange(1,n+1);a=np.column_stack([np.exp(.6*np.sin(t*.4)),np.exp(.5*np.cos(t*.4)),np.exp(.4*(t>=17))]);a=close(a);fig,ax=plt.subplots(figsize=(7,3.8));ax.stackplot(t,a.T,labels=['A','B','C'],alpha=.8);ax.set(xlabel='Regular time index',ylabel='Fraction',ylim=(0,1),title='Deterministic teaching series: relative allocation');ax.legend(loc='upper left',ncol=3);save(fig,'08b-temporal')
# 13: independent mathematical posterior illustration, normal-normal, not MNIW fit
from scipy.stats import norm
x=np.linspace(-3,3,400);s0=1.5;n=20;obs=1.2;v=1/(n+1/s0**2);m=v*n*obs
fig,ax=plt.subplots(figsize=(7,4));ax.plot(x,norm.pdf(x,0,s0),label='Prior N(0, 1.5²)');ax.plot(x,norm.pdf(x,m,np.sqrt(v)),label='Posterior');a,b=norm.ppf([.025,.975],m,np.sqrt(v));ax.fill_between(x,0,norm.pdf(x,m,np.sqrt(v)),where=(x>=a)&(x<=b),alpha=.2);ax.set(xlabel='Illustrative ILR parameter',ylabel='Density',title='One-coordinate Gaussian update, known variance');ax.legend();save(fig,'05b-posterior')
# 14: deterministic fold matrix illustrates group isolation (not output from coda_grouped_cv)
mat=np.zeros((4,12));
for i in range(4):mat[i,np.arange(12)%4==i]=1
fig,ax=plt.subplots(figsize=(7,3.3));ax.imshow(mat,aspect='auto',vmin=0,vmax=1,cmap=matplotlib.colors.ListedColormap(['#dbe4eb','#31688e']));ax.set_xticks(range(12),[str(i+1) for i in range(12)]);ax.set_yticks(range(4),[f'Outer {i+1}' for i in range(4)]);ax.set_xlabel('Whole group ID');ax.set_title('Illustrative group-isolated outer folds');
for i in range(4):
 for j in range(12):ax.text(j,i,'test' if mat[i,j] else 'train',ha='center',va='center',fontsize=8,color='white' if mat[i,j] else 'black')
save(fig,'06b-folds')
# 15: actual energy of deterministic Haar series, rotate-invariant sum
n=32;t=np.arange(1,n+1);a=close(np.column_stack([np.exp(.6*np.sin(t*.4)),np.exp(.5*np.cos(t*.4)),np.exp(.4*(t>=17))]));z=ilr(a);v=z.copy();en=[]
while len(v)>1:
 en.append(np.sum(((v[::2]-v[1::2])/np.sqrt(2))**2));v=(v[::2]+v[1::2])/np.sqrt(2)
fig,ax=plt.subplots(figsize=(7,4));ax.bar([f'2^{i+1}' for i in range(len(en))]+['Approx.'],en+[np.sum(v*v)]);ax.set(xlabel='Dyadic scale (observation steps)',ylabel='Squared ILR energy',title='Independent Haar energy: deterministic teaching series');save(fig,'08c-haar')
# 16: Pareto nondominance on exact hypothetical response/cost grid
p=pts;yp=p@np.array([2,3,4])+8*p[:,0]*p[:,1];cost=p@np.array([600,300,150]);nondom=np.array([not np.any((cost<=cost[i])&(yp>=yp[i])&((cost<cost[i])|(yp>yp[i]))) for i in range(len(p))]);fig,ax=plt.subplots(figsize=(6.5,4));ax.scatter(cost,yp,s=13,alpha=.4,label='Feasible grid');ax.scatter(cost[nondom],yp[nondom],s=23,label='Nondominated');ax.set(xlabel='Hypothetical cost',ylabel='Hypothetical response',title='Finite-grid Pareto tradeoff');ax.legend();save(fig,'09b-pareto')
# 17: exact geometry for a one-part perturbation
f=np.geomspace(.25,4,100);base=np.array([.5,.3,.2]);raw=base[None,:]*np.column_stack([f,np.ones_like(f),np.ones_like(f)]);p=close(raw);fig,ax=plt.subplots(figsize=(7,4));
for j,l in enumerate(['Sand','Silt','Clay']):ax.plot(f,p[:,j],label=l)
ax.set(xscale='log',xlabel='Multiplicative factor on sand',ylabel='Closed fraction',title='Relative perturbation, initial (0.50, 0.30, 0.20)');ax.axvline(1,color='.5',ls=':');ax.legend();save(fig,'01b-perturbation')
