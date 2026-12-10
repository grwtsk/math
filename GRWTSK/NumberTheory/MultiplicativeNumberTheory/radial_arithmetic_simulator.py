#!/usr/bin/env python3
"""Finite simulation of the literal ShiftTwoRadialSource arithmetic.

Authors: grwtsk contributors

This is an exploratory numerical audit, not an asymptotic proof. Integer
factorizations, Mobius signs, Euler phi, masks, and port membership are exact.
The main sweep uses binary64 arithmetic and compensated sums. A separately
implemented mpmath interval evaluation encloses a selected finite case.
No quantum circuit or cancellation certificate is inferred from these data.
"""
from __future__ import annotations

import argparse
from array import array
from collections import defaultdict
from dataclasses import dataclass
import hashlib
import json
import math
import csv
from pathlib import Path
import platform
import sys
import time

import mpmath
from mpmath import mp, iv
import numpy as np

SOURCE_COMMIT = "da153571426c6e32a82964da26bcdc0a5cf515c6"
SOURCE_FILES = [
    "GRWTSK/NumberTheory/MultiplicativeNumberTheory/ShiftTwoRadialSource.lean",
    "GRWTSK/NumberTheory/MultiplicativeNumberTheory/ShiftTwoCofactorCollisions.lean",
    "GRWTSK/FunctionalAnalysis/QuinticRadialKernel.lean",
]


def endpoint(x, side):
    """Exact interval endpoint as an mpf (mp precision must exceed iv precision)."""
    return mp.mpf(x._mpi_[side])


def enclosure(x):
    """Human decimal bounds plus exact binary endpoints, for reproducibility.

    Exact endpoints are the primary machine-readable certificate. Decimal
    endpoints are padded by 10^(-digits+2) relative to guarantee outward text
    rounding despite mp.nstr's nearest rounding.
    """
    lo, hi = endpoint(x, 0), endpoint(x, 1)
    digits = 45
    pad = max(mp.mpf(1), abs(lo), abs(hi)) * mp.power(10, -digits + 2)
    return {
        "lower": mp.nstr(lo - pad, digits),
        "upper": mp.nstr(hi + pad, digits),
        "width": mp.nstr(hi - lo, 12),
        "exact_binary_endpoints": [list(y) for y in x._mpi_],
    }


def certified_int(x, operation, label):
    f = mp.ceil if operation == "ceil" else mp.floor
    a, b = int(f(endpoint(x, 0))), int(f(endpoint(x, 1)))
    if a != b:
        raise ArithmeticError(f"{label} ambiguous: {a} versus {b}; increase precision")
    return a


def integer_nth_root_floor(n, degree):
    lo,hi=0,1
    while hi**degree <= n:
        hi*=2
    while hi-lo>1:
        mid=(lo+hi)//2
        if mid**degree <= n:
            lo=mid
        else:
            hi=mid
    assert lo**degree <= n < (lo+1)**degree
    return lo


def exact_parameters(X, digits=90):
    if X < 16 or int(X) != X:
        raise ValueError("This finite audit specializes the source to integer X >=16")
    iv.dps = digits
    mp.dps = digits + 25
    Xi = iv.mpf(X)
    L = iv.log(Xi)
    h = L ** -32
    radius_real = iv.sqrt(Xi) * iv.exp(iv.log(L) ** 2)
    R = certified_int(radius_real, "ceil", "R")
    D = iv.mpf(R) * iv.exp(2 * h)
    D0 = certified_int(D, "floor", "D0")
    k = certified_int(L, "floor", "k-1") + 1
    V = integer_nth_root_floor(X,10)
    width = 8 * Xi * iv.log(L) / L
    return {
        "X": X, "L": float(mp.log(X)), "h": float(mp.log(X) ** -32),
        "R": R, "D0": D0, "k": k, "V": V,
        "H_X": float(8 * X * mp.log(mp.log(X)) / mp.log(X)),
        "R_over_X": R / X,
        "H_X_over_X": float(8 * mp.log(mp.log(X)) / mp.log(X)),
        "X2_over_log10": float(mp.mpf(X) ** 2 / mp.log(X) ** 10),
        "integer_rounding_certification": {
            "backend": "mpmath.iv", "decimal_precision": digits,
            "R_ceiling_argument": enclosure(radius_real),
            "D_floor_argument": enclosure(D),
            "k_floor_argument": enclosure(L),
            "V_floor_argument": enclosure(iv.exp(L / 10)),
            "V_floor_exact_integer_check":"V**10 <= X < (V+1)**10",
            "window_lower_endpoint": enclosure(Xi - width),
        },
    }


class Arithmetic:
    """Exact linear sieve and exact integer factorizations."""
    def __init__(self, limit):
        self.limit = limit
        self.spf = array("I", [0]) * (limit + 1)
        self.mu = array("b", [0]) * (limit + 1)
        self.phi = array("I", [0]) * (limit + 1)
        self.mu[1] = self.phi[1] = self.spf[1] = 1
        primes = []
        for i in range(2, limit + 1):
            if self.spf[i] == 0:
                self.spf[i] = i
                self.mu[i] = -1
                self.phi[i] = i - 1
                primes.append(i)
            for p in primes:
                j = p * i
                if j > limit:
                    break
                self.spf[j] = p
                if i % p == 0:
                    self.phi[j] = self.phi[i] * p
                    self.mu[j] = 0
                    break
                self.phi[j] = self.phi[i] * (p - 1)
                self.mu[j] = -self.mu[i]

    def factor(self, n):
        out = []
        while n > 1:
            p = self.spf[n]
            e = 0
            while n % p == 0:
                n //= p
                e += 1
            out.append((p, e))
        return out

    def divisors(self, n):
        ds = [1]
        for p, e in self.factor(n):
            base = ds[:]
            power = 1
            for _ in range(e):
                power *= p
                ds.extend(d * power for d in base)
        return ds

    def beta_coefficients(self, n, V):
        out = []
        for p, e in self.factor(n):
            count, power = 0, 1
            for _ in range(e):
                power *= p
                count += power > V
            if count:
                out.append((p, count))
        return out


def stable_Q(x, h):
    """Proved positive piecewise form of the centered quintic difference."""
    if x <= -2 * h:
        return 0.0
    if x >= 2 * h:
        return x
    u = abs(x) / h
    if u >= 1:
        error = (2 - u) ** 5 / 120
    else:
        v = 1 - u
        error = (28*v**5 + 80*u*v**4 + 80*u*u*v**3
                 + 40*u**3*v*v + 10*u**4*v + u**5) / 120
    return max(x, 0.0) + h * error


class FloatSource:
    def __init__(self, params, arith):
        self.p = params
        self.a = arith
        self.X = X = params["X"]
        R, D0, h = params["R"], params["D0"], params["h"]
        ds = np.arange(1, D0 + 1, dtype=np.float64)
        # log1p avoids cancellation for divisors immediately below R.
        x = np.log1p((R - ds) / ds)
        self.q = np.zeros(D0 + 1, dtype=np.float64)
        self.q[1:] = np.where(x >= 2*h, x, 0)
        transition = np.nonzero(np.abs(x) < 2*h)[0]
        for j in transition:
            self.q[j + 1] = stable_Q(float(x[j]), h)
        mu = np.frombuffer(arith.mu, dtype=np.int8)
        phi = np.frombuffer(arith.phi, dtype=np.uint32)
        self.W = math.fsum(float(mu[d]) * self.q[d] / int(phi[d])
                           for d in range(1, D0 + 1, 2) if mu[d])
        self.ah = self.q.copy()
        self.ah[1] -= self.W
        self.beta = {}
        self.binom_den = math.comb(X, params["k"])

    def beta_at(self, n):
        if n not in self.beta:
            self.beta[n] = math.fsum(count * math.log(p)
                                    for p, count in self.a.beta_coefficients(n, self.p["V"]))
        return self.beta[n]

    def weight(self, t):
        if not (self.X - self.p["H_X"] < t <= self.X):
            return 0.0
        k = self.p["k"]
        if t < k:
            return 0.0
        # Both binomials are computed exactly before conversion of their ratio.
        return math.exp(-t / self.X) * (math.comb(t, k) / self.binom_den)


@dataclass(frozen=True)
class Block:
    label: str
    M: int
    N: int
    m_modulus: int = 1
    m_residue: int = 0
    n_modulus: int = 1
    n_residue: int = 0

    def metadata(self):
        return dict(self.__dict__, m_interval="M <= m < 2M",
                    n_interval="N <= n < 2N", odd_m=True, odd_n=True,
                    mask_is_fixed_independently_of_signs=True)

    def rows(self):
        return [m for m in range(self.M, 2*self.M)
                if m % 2 == 1 and m % self.m_modulus == self.m_residue]

    def columns(self):
        return [n for n in range(self.N, 2*self.N)
                if n % 2 == 1 and n % self.n_modulus == self.n_residue]


def default_blocks(X):
    balanced_M = math.isqrt(X // 2)
    # Exact floors use interval certification so changing float precision
    # cannot silently change the source inventory.
    large_M = integer_nth_root_floor(X**7,10)
    blocks = []
    for prefix, M in (("balanced", balanced_M), ("larger_M", large_M)):
        N = X // (2*M)
        blocks.append(Block(prefix, M, N))
        blocks.append(Block(prefix + "_fixed_AP", M, N, 3, 1, 5, 1))
    return blocks


def finite_float(source, block, export_ports=False, literal=False):
    a, p, M = source.a, source.p, block.M
    row_sq, cofactor_sq, column_sq, diagonal = [], [], [], []
    absrow_sq, abscofactor_sq, abscolumn_sq = [], [], []
    source_errors = []
    ports_export = []
    port_count = nonzero_ports = active_pairs = 0
    input_pairs = support_pairs = 0
    max_fiber = 0
    literal_R_terms, literal_T_terms, literal_Dn_terms = [], [], []
    pair_count = 0
    potential_nonzero_pair_count = 0
    crt_fiber_counts = defaultdict(int)
    negative_coefficients = 0
    row_outputs = []
    for m in block.rows():
        row = []
        direct_column_terms = []
        for n in block.columns():
            input_pairs += 1
            t = m*n
            w = source.weight(t)
            if not w:
                continue
            support_pairs += 1
            beta = source.beta_at(n)
            if not beta:
                continue
            active_pairs += 1
            b = beta*w
            v = t+2
            divisors = a.divisors(v)
            direct_column_terms.append(b*a.mu[v]*(math.fsum(a.mu[d]*source.q[d]
                for d in divisors if d <= p["D0"]) - source.W))
            for d in sorted(divisors):
                if d > p["D0"] or not a.mu[d]:
                    continue
                u = v//d
                if math.gcd(d,u) != 1:
                    continue
                mu_u = int(a.mu[u])
                c = float(b*source.ah[d])
                f = c*mu_u
                port_count += 1
                nonzero_ports += int(f != 0)
                negative_coefficients += int(c < 0)
                row.append((n,d,u,c,mu_u,f))
                if export_ports:
                    ports_export.append({
                        "port_id": f"m{m}_n{n}_d{d}_u{u}",
                        "m": m,"n":n,"d":d,"u":u,
                        "c_p":c,"mu_u":mu_u,"f_p":f,
                        "beta_V":beta,"w_X":w,"a_h":float(source.ah[d]),
                        "beta_log_coefficients":a.beta_coefficients(n,p["V"]),
                        "binomial_weight_exact_rational": {
                            "numerator":str(math.comb(t,p["k"])),
                            "denominator":str(source.binom_den)},
                    })
        by_u, by_n = defaultdict(list), defaultdict(list)
        for n,d,u,c,mu_u,f in row:
            by_u[u].append(f)
            by_n[n].append(f)
        nz = [(n,u) for n,d,u,c,mu_u,f in row if mu_u != 0]
        nz_u,nz_n=defaultdict(int),defaultdict(int)
        for n,u in nz:
            nz_u[u]+=1; nz_n[n]+=1
        potential_nonzero_pair_count += (len(nz)**2-sum(v*v for v in nz_u.values())
                                        -sum(v*v for v in nz_n.values())+len(nz))
        z = math.fsum(r[5] for r in row)
        source_errors.append(abs(z-math.fsum(direct_column_terms)))
        row_sq.append(z*z)
        absrow_sq.append(math.fsum(abs(r[5]) for r in row)**2)
        cofactor_sq.extend(math.fsum(vals)**2 for vals in by_u.values())
        column_sq.extend(math.fsum(vals)**2 for vals in by_n.values())
        abscofactor_sq.extend(math.fsum(map(abs,vals))**2 for vals in by_u.values())
        abscolumn_sq.extend(math.fsum(map(abs,vals))**2 for vals in by_n.values())
        diagonal.extend(r[5]*r[5] for r in row)
        max_fiber = max([max_fiber]+[len(vals) for vals in by_u.values()])
        row_outputs.append({"m":m,"Z_m4":z,"port_count":len(row)})
        if literal:
            for i, left in enumerate(row):
                for right in row[i+1:]:
                    if left[0] == right[0] and left[2] != right[2]:
                        literal_Dn_terms.append(2*M*left[5]*right[5])
                    if left[0] != right[0] and left[2] != right[2]:
                        term = 2*M*left[5]*right[5]
                        literal_R_terms.append(term)
                        literal_T_terms.append(abs(term))
                        pair_count += 2
                        # Canonical unordered column/divisor pair labels.
                        key = tuple(sorted(((left[0],left[1]),(right[0],right[1]))))
                        crt_fiber_counts[key] += 1
                        n1,d1,u1 = left[:3]; n2,d2,u2 = right[:3]
                        g = math.gcd(d1,d2)
                        assert (n1-n2) % g == 0
                        ell = d1*d2//g
                        m0 = m % ell
                        alpha1, alpha2 = n1*ell//d1,n2*ell//d2
                        b1,b2 = (n1*m0+2)//d1,(n2*m0+2)//d2
                        assert (n1*m0+2)%d1 == (n2*m0+2)%d2 == 0
                        assert alpha1*b2-alpha2*b1 == 2*(n1-n2)//g != 0
        del row
    E = M*math.fsum(row_sq)
    Dcof = M*math.fsum(cofactor_sq)
    diag = M*math.fsum(diagonal)
    Dn = M*math.fsum((math.fsum(column_sq), -math.fsum(diagonal)))
    R = math.fsum((E,-Dcof,-Dn))
    B = M*math.fsum(absrow_sq)
    T = M*math.fsum((math.fsum(absrow_sq),-math.fsum(abscofactor_sq),
                     -math.fsum(abscolumn_sq),math.fsum(diagonal)))
    collision_subtraction_value = R
    if potential_nonzero_pair_count == 0:
        R=T=0.0
    scale = p["X2_over_log10"]
    result = {
        "block":block.metadata(),"X":p["X"],
        "counts":{"input_odd_mask_pairs":input_pairs,"window_support_pairs":support_pairs,
                  "active_pairs":active_pairs,"ports":port_count,
                  "nonzero_signed_ports":nonzero_ports,"negative_c_p":negative_coefficients,
                  "potential_nonzero_ordered_retained_pairs":potential_nonzero_pair_count,
                  "max_cofactor_fiber_size":max_fiber},
        "H44":E,"R_signed":R,"D_cofactor":Dcof,"D_same_n_distinct_u":Dn,
        "port_diagonal":diag,"total_variation_retained_pairs_T":T,
        "all_pair_absolute_energy_B":B,
        "R_over_T":R/T if T else None,"R_over_B":R/B if B else None,
        "arithmetic_sign_probability":(1+R/T)/2 if T else None,
        "target_X2_over_log10":scale,"R_over_target":R/scale,
        "abs_R_over_target":abs(R)/scale,"H44_over_target":E/scale,
        "target_over_T":scale/T if T else None,"target_over_B":scale/B if B else None,
        "probability_error_budget_for_unit_target":scale/(2*T) if T else None,
        "T_over_32_target":T/(32*scale),
        "T_over_16_target":T/(16*scale),
        "source_reconstruction_max_absolute_error":max(source_errors,default=0),
        "collision_identity_numerical_residual":collision_subtraction_value-R,
        "numerics":"binary64 transcendental functions and compensated finite sums; exploratory",
    }
    if literal:
        literal_R=math.fsum(literal_R_terms)
        literal_T=math.fsum(literal_T_terms)
        literal_Dn=math.fsum(literal_Dn_terms)
        result["literal_pair_crosscheck"]={
            "ordered_retained_pair_count":pair_count,
            "R":literal_R,"T":literal_T,"D_same_n_distinct_u":literal_Dn,
            "R_absolute_difference":abs(literal_R-R),
            "T_absolute_difference":abs(literal_T-T),
            "Dn_absolute_difference":abs(literal_Dn-Dn),
            "CRT_fibers_unordered":len(crt_fiber_counts),
            "CRT_singleton_fibers":sum(v==1 for v in crt_fiber_counts.values()),
            "CRT_max_observed_fiber_length":max(crt_fiber_counts.values(),default=0),
            "all_CRT_compatibilities_and_affine_determinants_checked_exactly":True,
        }
    if export_ports:
        packet={
            "source_commit":SOURCE_COMMIT,"source_files":SOURCE_FILES,
            "parameters":p,"W_h":source.W,"block":block.metadata(),
            "pair_rule":"ordered ports p,q; same m; n_p != n_q; u_p != u_q",
            "term_rule":"M * f_p * f_q, where f_p = c_p * mu(u_p)",
            "zero_mu_ports_retained_in_inventory":True,
            "sign_rule":"sign(c_p*c_q)*mu(u_p)*mu(u_q), not just mu(u_p)*mu(u_q)",
            "coefficient_rule":"c_p=beta_V(n)*w_X(m*n)*[Q_h(log(R/d))-W_h*1_(d=1)]",
            "rows":row_outputs,"ports":ports_export,"result":result,
        }
        return result,packet
    return result,None


def interval_case(params, arith, block, digits):
    """Independent outward interval evaluation of one *finite* inventory.

    The interval algorithm uses integer factorization and iv.log/iv.exp,
    exact rational binomial factors, and piecewise Q. Interval endpoint
    decisions are checked. It neither assumes nor proves Eq. (38).
    """
    iv.dps=digits
    mp.dps=digits+25
    X,R,D0,V,k=(params[key] for key in ("X","R","D0","V","k"))
    L=iv.log(iv.mpf(X)); h=L**-32
    width=8*X*iv.log(L)/L
    q=[iv.mpf(0)]*(D0+1)
    for d in range(1,D0+1):
        if d == R:
            q[d]=7*h/30
        else:
            x=iv.log(iv.mpf(R)/d)
            if endpoint(x,0) >= 2*endpoint(h,1):
                q[d]=x
            elif endpoint(x,1) <= -2*endpoint(h,1):
                q[d]=iv.mpf(0)
            else:
                raise ArithmeticError("Transition divisor other than R requires interval polynomial branch")
    W=iv.mpf(0)
    for d in range(1,D0+1,2):
        if arith.mu[d]:
            W += iv.mpf(arith.mu[d])/arith.phi[d]*q[d]
    ah=q[:]; ah[1]-=W
    betas={}
    H44,Dcof,Dn,T,B=map(iv.mpf,[0,0,0,0,0])
    literal_R=iv.mpf(0); literal_T=iv.mpf(0)
    literal_Dn=iv.mpf(0)
    direct_H=iv.mpf(0)
    ordered_pairs=0
    for m in block.rows():
        row=[]; direct=iv.mpf(0)
        for n in block.columns():
            t=m*n
            if t>X or t<k:
                continue
            lower=iv.mpf(X)-width
            if t <= endpoint(lower,0):
                continue
            if not (t > endpoint(lower,1)):
                raise ArithmeticError("Window membership undecided by intervals")
            coeff=arith.beta_coefficients(n,V)
            if not coeff:
                continue
            if n not in betas:
                betas[n]=sum((count*iv.log(iv.mpf(p)) for p,count in coeff),iv.mpf(0))
            w=iv.exp(-iv.mpf(t)/X)*iv.mpf(math.comb(t,k))/math.comb(X,k)
            b=betas[n]*w
            v=t+2; divs=arith.divisors(v)
            direct += b*arith.mu[v]*(sum((arith.mu[d]*q[d] for d in divs if d<=D0),iv.mpf(0))-W)
            for d in sorted(divs):
                if d>D0 or not arith.mu[d]:
                    continue
                u=v//d
                if math.gcd(d,u)!=1:
                    continue
                f=b*ah[d]*arith.mu[u]
                row.append((n,d,u,f))
        by_u,by_n=defaultdict(list),defaultdict(list)
        for n,d,u,f in row:
            by_u[u].append(f);by_n[n].append(f)
        z=sum((r[3] for r in row),iv.mpf(0))
        H44+=block.M*z**2
        direct_H+=block.M*direct**2
        Dcof+=block.M*sum((sum(vals,iv.mpf(0))**2 for vals in by_u.values()),iv.mpf(0))
        diag=sum((r[3]**2 for r in row),iv.mpf(0))
        Dn+=block.M*(sum((sum(vals,iv.mpf(0))**2 for vals in by_n.values()),iv.mpf(0))-diag)
        absrow=sum((abs(r[3]) for r in row),iv.mpf(0))**2
        B+=block.M*absrow
        T+=block.M*(absrow
            -sum((sum((abs(f) for f in vals),iv.mpf(0))**2 for vals in by_u.values()),iv.mpf(0))
            -sum((sum((abs(f) for f in vals),iv.mpf(0))**2 for vals in by_n.values()),iv.mpf(0))+diag)
        for j,left in enumerate(row):
            for right in row[j+1:]:
                term=2*block.M*left[3]*right[3]
                if left[0]==right[0] and left[2]!=right[2]:
                    literal_Dn+=term
                if left[0]!=right[0] and left[2]!=right[2]:
                    literal_R+=term;literal_T+=abs(term);ordered_pairs+=2
    residual=H44-Dcof-Dn
    scale=iv.mpf(X)**2/L**10
    out={"X":X,"block":block.metadata(),"precision_digits":digits,
         "backend":"mpmath.iv interval arithmetic; exact binary endpoints supplied",
         "scope":"Finite numerical enclosure under interval-library arithmetic, not a Lean proof or an asymptotic bound",
         "ordered_retained_pair_count":ordered_pairs}
    values=dict(W_h=W,H44=H44,D_cofactor=Dcof,D_same_n_distinct_u=Dn,
          R_signed=residual,R_literal=literal_R,T=T,T_literal=literal_T,B=B,
          H44_direct_source=direct_H,target=scale)
    if endpoint(literal_T,0)>0:
        values.update(R_over_T=literal_R/literal_T,
          arithmetic_sign_probability=(1+literal_R/literal_T)/2,
          target_over_T=scale/literal_T)
    else:
        out["R_over_T"]=out["arithmetic_sign_probability"]=out["target_over_T"]=None
    for name,value in values.items():
        out[name]=enclosure(value)
    def overlap(x,y):
        return endpoint(x,0)<=endpoint(y,1) and endpoint(y,0)<=endpoint(x,1)
    out["independent_reconstruction_interval_overlaps"]={
        "R_literal_vs_collision_identity":overlap(residual,literal_R),
        "T_literal_vs_partition_identity":overlap(T,literal_T),
        "H44_ports_vs_direct_divisor_source":overlap(H44,direct_H),
        "same_n_pair_partition":overlap(Dn,literal_Dn)}
    if not all(out["independent_reconstruction_interval_overlaps"].values()):
        raise AssertionError(out["independent_reconstruction_interval_overlaps"])
    return out


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--xs",nargs="+",type=int,default=[1024,4096,16384,65536,262144,1048576])
    parser.add_argument("--out",type=Path,default=Path(__file__).resolve().parent/"results")
    parser.add_argument("--interval-digits",nargs="+",type=int,default=[70,100])
    args=parser.parse_args()
    args.out.mkdir(parents=True,exist_ok=True)
    start=time.perf_counter()
    parameters=[exact_parameters(X) for X in args.xs]
    limit=max(max(p["D0"],p["X"]+2) for p in parameters)
    arith=Arithmetic(limit)
    print(f"Exact integer sieve built through {limit}",flush=True)
    sweep=[];packets=[]
    for p in parameters:
        source=FloatSource(p,arith)
        blocks=default_blocks(p["X"])
        for block in blocks:
            export=(p["X"]==min(args.xs) and block.label in ("balanced","balanced_fixed_AP"))
            result,packet=finite_float(source,block,export_ports=export,literal=export)
            result["parameters"]=p
            result["W_h"]=source.W
            sweep.append(result)
            if packet:
                target=args.out/f"ports_X{p['X']}_{block.label}.json"
                target.write_text(json.dumps(packet,indent=2)+"\n")
                packets.append(str(target))
            print(json.dumps({k:result[k] for k in ("X","block","H44","R_signed","D_cofactor","D_same_n_distinct_u","total_variation_retained_pairs_T","R_over_T","target_over_T")}),flush=True)
        (args.out/"arithmetic_sweep.json").write_text(json.dumps(sweep,indent=2)+"\n")
    interval_results=[]
    smallest=next(p for p in parameters if p["X"]==min(args.xs))
    for digits in args.interval_digits:
        for block in default_blocks(smallest["X"])[:2]:
            audit=interval_case(smallest,arith,block,digits)
            float_result=next(r for r in sweep if r["X"]==smallest["X"]
                              and r["block"]["label"]==block.label)
            audit["binary64_absolute_error_enclosures"]={}
            for source_key,interval_key in (("H44","H44"),("R_signed","R_literal"),
                   ("total_variation_retained_pairs_T","T_literal"),
                   ("all_pair_absolute_energy_B","B")):
                endpoints=audit[interval_key]["exact_binary_endpoints"]
                lo,hi=(mp.mpf(tuple(e)) for e in endpoints)
                difference=abs(iv.mpf(float_result[source_key])-iv.mpf([lo,hi]))
                audit["binary64_absolute_error_enclosures"][source_key]=enclosure(difference)
            interval_results.append(audit)
            print(f"Interval audit completed: X={smallest['X']}, {block.label}, dps={digits}",flush=True)
            (args.out/"interval_audit.json").write_text(json.dumps(interval_results,indent=2)+"\n")
    with (args.out/"summary.csv").open("w",newline="") as fh:
        fields=["X","label","M","N","R_signed","H44","D_cofactor",
                "D_same_n_distinct_u","total_variation_retained_pairs_T",
                "all_pair_absolute_energy_B","R_over_T","target_X2_over_log10","target_over_T"]
        writer=csv.DictWriter(fh,fieldnames=fields);writer.writeheader()
        for r in sweep:
            writer.writerow({key:(r["block"][key] if key in ("label","M","N") else r[key])
                             for key in fields})
    manifest={"author":"grwtsk contributors","source_commit":SOURCE_COMMIT,
      "source_files":SOURCE_FILES,"python":sys.version,"platform":platform.platform(),
      "numpy":np.__version__,"mpmath":mpmath.__version__,
      "command_arguments":sys.argv[1:],"elapsed_seconds":time.perf_counter()-start,
      "script_sha256":hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
      "files_sha256":{f.name:hashlib.sha256(f.read_bytes()).hexdigest()
                      for f in args.out.iterdir() if f.is_file() and f.name!="manifest.json"},
      "conclusion":"Finite exploratory simulation and finite interval enclosures only. The uniform Equation (38) arithmetic obligation is not discharged."}
    (args.out/"manifest.json").write_text(json.dumps(manifest,indent=2)+"\n")
    print(f"Finished in {manifest['elapsed_seconds']:.2f}s; results at {args.out}",flush=True)


if __name__=="__main__":
    main()
