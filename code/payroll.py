"""Geometry of independent hiring. Currency shares use the full industry denominator.
Python 3 and NumPy. No worker records or estimated payroll shares are used."""
from math import sqrt, ceil
from itertools import combinations_with_replacement
from pathlib import Path
import numpy as np
out=Path(__file__).resolve().parents[1]/'results'
out.mkdir(exist_ok=True)
def budget(ns,qs,H):
    n=np.array(ns); q=np.array(qs)
    assert np.all(n>0) and np.all(q>0) and abs(q.sum()-1)<1e-9
    l=q*q/n; u=q*q
    assert l.sum()<=H+1e-10 and H<=u.sum()+1e-10
    return np.maximum(l,H-u.sum()+u),np.minimum(u,H-l.sum()+l)
def endpoints(n,q,J):
    """Minimizer and maximizer of sum log(1+d*s), d>0, given total and squares."""
    assert n>=1 and q>0 and q*q/n-1e-12<=J<=q*q+1e-12
    J=max(q*q/n,min(q*q,J))
    if n==1 or J>=q*q:
        v=np.r_[q,np.zeros(n-1)]
        return v,v
    k=min(n,max(2,ceil(q*q/J-1e-11)))
    r=sqrt(max(0,(k*J-q*q)/(k-1)))
    small=max(0,(q-(k-1)*r)/k)
    low=np.r_[np.full(k-1,(q+r)/k),small,np.zeros(n-k)]
    r=sqrt(max(0,(n*J-q*q)/(n-1)))
    high=np.r_[(q+(n-1)*r)/n,np.full(n-1,max(0,(q-r)/n))]
    return low,high
def logbounds(n,q,J,d):
    return tuple(np.log1p(d*v).mean() for v in endpoints(n,q,J))
def contrastmax(ns,qs,H,d):
    """Max F_0 - F_1. The other groups absorb residual sums of squares."""
    lo,hi=budget(ns,qs,H)
    return logbounds(ns[0],qs[0],lo[0],d)[1]-logbounds(ns[1],qs[1],hi[1],d)[0]
def verify():
    count=0
    for n in range(2,8):
        for parts in combinations_with_replacement(range(21),n):
            if sum(parts)!=20: continue
            v=np.array(parts)/20
            for d in [.5,2.3,18]:
                l,h=logbounds(n,1,v@v,d)
                assert l-1e-11<=np.log1p(d*v).mean()<=h+1e-11
                count+=1
    print("Log checks on partitions of 20, including zero shares:",count)
    rng=np.random.default_rng(15122026)
    for _ in range(4000):
        n=int(rng.integers(2,40))
        s=rng.dirichlet(np.full(n,rng.uniform(.1,4))) * rng.uniform(.02,1)
        J=s@s; q=s.sum(); d=rng.uniform(.1,20)
        l,h=endpoints(n,q,J)
        for v in [l,h]:
            assert min(v)>=-1e-12 and abs(v.sum()-q)<1e-9 and abs(v@v-J)<1e-10
        assert np.log1p(d*l).mean()-1e-10<=np.log1p(d*s).mean()<=np.log1p(d*h).mean()+1e-10
    print('4000 random positive groups and sharp witnesses passed')
    for _ in range(3000):
        ns=rng.integers(1,9,size=int(rng.integers(2,6)))
        qs=rng.dirichlet(np.ones(len(ns)))
        ss=[rng.dirichlet(np.ones(n))*q for n,q in zip(ns,qs)]
        H=sum(s@s for s in ss)
        lo,hi=budget(ns,qs,H)
        res=H-lo[0]-hi[1]
        assert sum(qs[2:]**2/ns[2:])-1e-10<=res<=sum(qs[2:]**2)+1e-10
        diff=np.log1p(3*ss[0]).mean()-np.log1p(3*ss[1]).mean()
        assert diff<=contrastmax(ns,qs,H,3)+1e-10
    print('3000 joint allocations including leftover groups passed')
    lo,hi=budget([2,2],[.5,.5],.29)
    np.testing.assert_allclose([lo[0],hi[0]],[.125,.165])
    print('Four employer gap and minimum internalization',.48-(.2+.8*hi[0]/.5),(.175-hi[0])/(.25-hi[0]))

if __name__=='__main__':verify()
