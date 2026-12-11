"""Regenerate the whole-window bound from the physical coefficients and exact integers."""
import argparse
import json
from dataclasses import dataclass
from pathlib import Path
from dyadic import BITS, S, I, integer as num, rat, exp, log, pi_interval, euler_interval, cis_sequence
from replay import verify_decision
from affine import physical_matrices

ROOT=Path(__file__).resolve().parent
M=1<<19
RAW=1536
N=56
T=3072
ORDER=4
MU=rat(1,10**10)
ZERO=num(0)
ONE=num(1)
TWO=num(2)
WIDTH=log(rat(7,2))
PI=pi_interval()
HALFEXP=exp(WIDTH/2)
COSH=(HALFEXP+1/HALFEXP)/2
POLE_MIN=WIDTH-(HALFEXP-1/HALFEXP)
CONTACT=euler_interval()+log(8*PI)+PI/2
PRIMES=[(log(num(p)),log(num(p))/num(p).sqrt()) for p in (2,3)]
w2,w3=[w for u,w in PRIMES]
PRIME_NORM=(w3+(w3*w3+4*w2*w2).sqrt())/2


@dataclass
class Group:
    a2: I
    a: I
    w: I
    g: I
    even: I
    odd: I


def groups():
    out=[]
    j=0
    while j<M:
        k=min(M,j+1 if j<RAW else (101*j)//100)
        if not j<k or 100*(4*(k-1)+1)>101*(4*j+1):
            raise ArithmeticError("rate-ratio bound")
        # 2/a_j=4/(4j+1). Sum exact outward dyadic roundings.
        lo=sum(4*S//(4*l+1) for l in range(j,k))
        hi=sum(-((-4*S)//(4*l+1)) for l in range(j,k))
        w=I(lo,hi)
        if k==j+1:
            a=rat(4*j+1,2)
            a2=a*a
            g=ONE
        else:
            a2=(k-j)*(2*(k+j)-1)/w
            a=a2.sqrt()
            g=w*a/2
        e=exp(-a*WIDTH)
        out.append(Group(a2,a,w,g,g*(1-e),g*(1+e)))
        j=k
    return out


def positive_sum(data,z):
    """Sum c*z/(a2+z); exploit monotonicity in all three variables."""
    if z.lo<0:
        raise ValueError("negative squared frequency")
    lo=hi=0
    for cl,ch,al,ah in data:
        lo+=(cl*z.lo)//(ah+z.lo)
        hi-=(-ch*z.hi)//(al+z.hi)
    return I(lo,hi)


def weighted_data(gs,field):
    data=[(getattr(g,field).lo,getattr(g,field).hi,g.a2.lo,g.a2.hi) for g in gs]
    if any(cl<0 or al<=0 for cl,_,al,_ in data):
        raise ArithmeticError("positive sum used outside its domain")
    return data


def beta(gs,z):
    return positive_sum(weighted_data(gs,"w"),z)-CONTACT


def triangle(n,fn):
    return [[fn(i,j) for j in range(i+1)] for i in range(n)]


def as_pairs(tri):
    return [[v.pair() for v in row] for row in tri]


def whole_gate(gs):
    t=[k*PI/WIDTH for k in range(T+1)]
    z=[x*x for x in t]
    v=[1/WIDTH.sqrt()]+[(2/WIDTH).sqrt()]*T
    phase=[cis_sequence(PI*u/WIDTH,T) for u,_ in PRIMES]
    cs=[weighted_data(gs,"even"),weighted_data(gs,"odd")]
    ell=[]
    for k in range(T+1):
        s=(-1)**k
        u=positive_sum(cs[k%2],z[k])
        prime=sum((w*t[k]*ph[k][1] for (_,w),ph in zip(PRIMES,phase)), ZERO)
        ell.append(u+prime-(s*COSH-1)/(2*(z[k]+rat(1,4))))
    d=beta(gs,z[N+1])+POLE_MIN-PRIME_NORM-MU
    if d.lo<=0:
        raise ArithmeticError("complement floor")
    dl=I(d.lo,d.lo)
    # The analytic tail uses |ell_k| <= B*t_k for k>T.
    lam=rat(101,100)
    B=3
    # Discard the sign of the exponential correction and use a geometric sum
    # starting at the smallest original rate divided by lambda.
    geom=lam*exp(-WIDTH/(2*lam))/(1-exp(-2*WIDTH/lam))
    t0=t[T]
    lead=PI*lam*lam/4+sum((w for _,w in PRIMES),ZERO)
    const=lam+geom+(COSH+1)/(2*(t0*t0+rat(1,4)))
    if (lead+const/t0).hi>=B*S:
        raise ArithmeticError("tail multiplier")
    out={}
    for parity in (0,1):
        s=(-1)**parity
        ix=list(range(parity,N+1,2))
        size=len(ix)
        def entry(k,j):
            if k!=j:
                return 2*v[k]*v[j]*(ell[k]-ell[j])/(z[k]-z[j])
            zz=z[j]
            bound=sum(((g.even if s==1 else g.odd)*g.a2/(g.a2+zz)**2 for g in gs),ZERO)
            diag=beta(gs,zz)+2*v[j]**2*bound
            diag+=v[j]**2*(s*COSH-1)/(zz+rat(1,4))**2
            for (u,w),ph in zip(PRIMES,phase):
                if j:
                    co,si=ph[j]
                    diag-=w*v[j]**2*((WIDTH-u)*co-si/t[j])
                else:
                    diag-=2*w*(WIDTH-u)/WIDTH
            return diag
        # Independent coefficient identities: rank-one gamma factors, the two
        # pole moments separately, and product-to-sum overlap on the support.
        for k,j in ([(0,0),(2,0),(48,14),(T,0)] if parity==0
                    else [(1,1),(3,1),(N+1,3),(T-1,1)]):
            direct=sum(((g.even if s==1 else g.odd)*g.a2/
                        ((g.a2+z[k])*(g.a2+z[j])) for g in gs),ZERO)*2*v[k]*v[j]
            if k==j:
                direct+=beta(gs,z[j])
            def pole_moments(n):
                return (v[n]*(s*HALFEXP-1)/(2*(z[n]+rat(1,4))),
                        v[n]*(1-s/HALFEXP)/(2*(z[n]+rat(1,4))))
            pk,mk=pole_moments(k)
            pj,mj=pole_moments(j)
            direct+=pk*mj+mk*pj
            for (u,w),ph in zip(PRIMES,phase):
                def panel(m,sign):
                    if m==0:
                        return (WIDTH-u)*ph[j][0]
                    return (((-1)**m)*sign*ph[j][1]-ph[k][1])/(m*PI/WIDTH)
                direct-=w*v[k]*v[j]*(panel(k-j,1)+panel(k+j,-1))
            other=entry(k,j)
            if other.lo>direct.hi or direct.lo>other.hi:
                raise ArithmeticError(f"physical coefficient check at ({k},{j})")
        K=triangle(size,lambda i,j:entry(ix[i],ix[j]))
        gram=triangle(size,lambda i,j:ZERO)
        for k in range(N+1,T+1):
            if k%2!=parity:
                continue
            row=[entry(k,j) for j in ix]
            for a,x in enumerate(row):
                ga=gram[a]
                for b in range(a+1):
                    ga[b]=ga[b]+x*row[b]
        # Weighted Cauchy for 2*ORDER leading moments and two remainders.
        rho=z[N]/z[T]
        weights=[rat(1,2**(m%2+1))*rat(9,50)**(m//2) for m in range(2*ORDER)]
        weights += [rat(1,100),rat(1,100)]
        total=sum(weights,ZERO)
        vecs=[]
        for m in range(ORDER):
            x=[v[j]*(z[j]/z[N])**m for j in ix]
            y=[xx*ell[j] for xx,j in zip(x,ix)]
            vecs.extend(((x,2*B/t0*rho**m,2*m+1),(y,2/z[T]*rho**m,2*m+2)))
        for (vec,c,e),weight in zip(vecs,weights):
            coeff=2*T/WIDTH/(2*e-1)*total/weight*c**2
            for a,x in enumerate(vec):
                for b in range(a+1):
                    gram[a][b]+=coeff*x*vec[b]
        xx=[v[j]*(z[j]/z[N])**ORDER for j in ix]
        yy=[x*ell[j] for x,j in zip(xx,ix)]
        err1=(2*B/t0*rho**ORDER/(1-rho))**2*sum((x*x for x in xx),ZERO)
        err2=(2/z[T]*rho**ORDER/(1-rho))**2*sum((x*x for x in yy),ZERO)
        tail_id=2*T/WIDTH*total*(err1/weights[-2]/(4*ORDER+1)+err2/weights[-1]/(4*ORDER+3))
        for a in range(size):
            gram[a][a]+=tail_id
        gate=triangle(size,lambda a,b:K[a][b]-(MU if a==b else ZERO)-gram[a][b]/dl)
        out["even" if parity==0 else "odd"]=as_pairs(gate)
    return {"fraction_bits":BITS,"width_exp":"7/2","floor":"1/10000000000",
            "original_rates":M,"group_count":len(gs),"single_prefix":RAW,
            "N":N,"T":T,"expansion_order":ORDER,"prime_norm":PRIME_NORM.pair(),
            "tail_multiplier_bound":B,"outside_margin":d.pair(),"corrected":out}


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--output",type=Path,help="write fresh records here (default compares bundled records)")
    args=ap.parse_args()
    gs=groups()
    report=whole_gate(gs)
    print(verify_decision(report))
    aff=physical_matrices(gs,WIDTH,PI,CONTACT,PRIME_NORM,POLE_MIN,MU,beta)
    from replay import check_triangle
    K,G=[aff["matrices"][key] for key in ("retained","mass")]
    charged=[[(I(*k)-MU*I(*g)).pair() for k,g in zip(kr,gr)] for kr,gr in zip(K,G)]
    print("Affine retained physical floor:",check_triangle(charged,BITS))
    for name,data in [("whole_window.json",report),("aligned_matrices.json",aff)]:
        if args.output:
            args.output.mkdir(exist_ok=True,parents=True)
            (args.output/name).write_text(json.dumps(data,separators=(",",":"))+"\n")
        elif json.loads((ROOT/name).read_text())!=data:
            raise ArithmeticError("record differs: "+name)
    print("Exact regeneration passed for both records.")


if __name__=="__main__":
    main()
