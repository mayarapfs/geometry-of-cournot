"""Numerical cross-checks for the static Cournot paper. Requires NumPy."""
from itertools import combinations, product
import numpy as np
from numpy.testing import assert_allclose as close
rng=np.random.default_rng(271828)
def vertices(M,b):
    """Enumerate the intersections on the adding-up plane independently."""
    n=M.shape[1]
    C=np.vstack([M,-np.eye(n)])
    rhs=np.r_[b,np.zeros(n)]
    out=[]
    for I in combinations(range(len(rhs)),n-1):
        A=np.vstack([np.ones(n),C[list(I)]])
        try:
            s=np.linalg.solve(A,np.r_[1,rhs[list(I)]])
        except np.linalg.LinAlgError:
            continue
        if np.all(C@s<=rhs+1e-9): out.append(s)
    return np.array(out)
def vmax(M,b):
    v=vertices(M,b)
    return (v**2).sum(axis=1).max()
def packed(x,b):
    k=np.floor(x/b)
    return (k*b*b+(x-k*b)**2).sum()
def groupmax(n,A,t,h):
    U=n*A/(t+n*h)
    cuts=[np.arange(i+1)*a/(c+np.arange(i+1)*d) for i,a,c,d in zip(n,A,t,h)]
    best=0.
    for i in range(len(n)):
        for assignment in product(*(cs if j!=i else [0.] for j,cs in enumerate(cuts))):
            S=np.array(assignment)
            S[i]=1-S.sum()
            if (S>=-1e-10).all() and (S<=U+1e-10).all():
                best=max(best,packed(S,(A-h*S)/t))
    return best
def groupmatrix(n,t,h):
    group=np.repeat(np.arange(len(n)),n)
    return np.diag(t[group])+h[group,None]*(group[:,None]==group)
M=groupmatrix([2,2],np.array([3.,3.]),np.array([.5,.5]))
s=np.array([.3,.3,.2+np.sqrt(.02),.2-np.sqrt(.02)])
close(s@s,.3)
assert s.max()<1.2/3.5
close(s@M@s,1.16)
assert (M@s).max()>1.2
a=np.array([.3,.3,1/3,1/15])
close(a@a,133/450)
close(2.2-M@a,[1,1,1,1.8])
close(vmax(M,np.full(4,1.2)),133/450)
print('Separate cap ceiling',packed(np.array([1.]),np.array([1.2/3.5])))
print('Pair ceilings', [.25+4/9*.2**2+25/9*x**2 for x in (0,.09,.1)])
print('Pair split and critical floor', .5+np.sqrt((.29-.25-4/9*.2**2)*9/25),1.2-6*np.sqrt(.05/41))
print('All/some/none thresholds',.25+.2**2/8.5,133/450)
for counts in [[2,2],[1,2,2],[2,3],[2,2,2],[1,3,2],[3,3]]:
    n=np.array(counts)
    for _ in range(12):
        t=rng.uniform(1.5,3.5,len(n))
        h=rng.uniform(0,1,len(n))
        U=rng.dirichlet(np.ones(len(n)))*rng.uniform(1.01,2.8)
        A=U*(t+n*h)/n
        close(groupmax(n,A,t,h),vmax(groupmatrix(n,t,h),np.repeat(A,n)),atol=1e-9)
print('72 group comparisons passed, including unequal group sizes and clipped vertices.')
for n in range(3,7):
    for _ in range(12):
        M=3*np.eye(n)+rng.uniform(.01,.25,(n,n))
        w=np.linalg.solve(M.T,np.ones(n))
        assert w.min()>0
        b=M@np.full(n,1/n)+rng.uniform(.002,.04,n)
        D=w@b-1
        candidates=np.linalg.solve(M,b[:,None]-np.diag(D/w))
        assert candidates.min()>0
        close(vmax(M,b),(candidates**2).sum(axis=0).max(),atol=1e-9)
print('48 asymmetric one-candidate-per-product comparisons passed.')
for m,k in [(2,2),(2,3),(3,2),(3,3),(4,2),(5,2)]:
    n=m*k
    t,h=3.,.5
    M=groupmatrix(np.full(k,m),np.full(k,t),np.full(k,h))
    Z=np.array(list(product([0.,1.],repeat=n)))
    x=np.linalg.solve(M,(Z-Z.mean(axis=1)[:,None]).T).T
    j=Z.sum(axis=1)
    jk=Z.reshape(-1,k,m).sum(axis=2)
    formula=j*(n-j)/(n*t*t)-(1/t**2-1/(t+m*h)**2)*((jk-j[:,None]/k)**2).sum(axis=1)/m
    close((x**2).sum(axis=1),formula,atol=1e-10)
    if m%2==0: close(formula.max(),n/(4*t**2))
print('Six families of binary cost assignments passed.')
close(packed(np.array([1.]),np.array([.3])),.28)
print('Revenue-share example passed.')
