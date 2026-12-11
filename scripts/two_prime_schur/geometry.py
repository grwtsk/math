"""Exact multiplicative-coordinate endpoint closures and cell pairs."""
from collections import deque
from fractions import Fraction as F
from pathlib import Path
import re


def partition(R, primes=(2,3), cap=20000):
    R=F(R)
    seen={F(1),R}
    todo=deque(sorted(seen))
    while todo:
        x=todo.popleft()
        for p in primes:
            for y in (x*p,x/p):
                if 1<=y<=R and y not in seen:
                    if len(seen)>=cap:
                        raise RuntimeError("diagnostic cap reached; infinitude undecided")
                    seen.add(y)
                    todo.append(y)
    return sorted(seen)


def prime_translations(E,p):
    cells=list(zip(E,E[1:]))
    index={c:i+1 for i,c in enumerate(cells)}
    pairs=[]
    for i,(l,r) in enumerate(cells,1):
        if p*l<E[-1]:
            if p*r>E[-1]:
                raise ArithmeticError("unresolved cutoff")
            pairs.append((i,index[p*l,p*r]))
    return pairs


def word(w):
    x=F(1)
    pref=[x]
    for step in w:
        x=x*step if step>0 else x/(-step)
        pref.append(x)
    return x,min(pref),max(pref)


def return_charts(relative_ceiling=None):
    """First-return motions on [1,27/25] inside [1,27/5]. Exact closed
    intervals admit a stop and a continuation at their common boundary.
    The resulting table contains all first returns, including endpoints.
    """
    from collections import defaultdict
    top, base = F(27,5), F(27,25)
    todo = deque([(F(1),F(1),base)])
    visited = defaultdict(list)
    returns = defaultdict(list)
    multipliers = tuple(F(p) for p in (2,3,5)) + tuple(F(1,p) for p in (2,3,5))
    while todo:
        f,l,r = todo.popleft()
        for step in multipliers:
            v = f*step
            if relative_ceiling is not None and v>=relative_ceiling:
                continue
            lo,hi = max(l,1/v), min(r,top/v)
            if lo>hi:
                continue
            end = min(hi,base/v)
            if lo<=end:
                returns[v].append((lo,end))
            cont = max(lo,base/v)
            if cont<=hi and not any(a<=cont and hi<=b for a,b in visited.get(v,())):
                visited[v].append((cont,hi))
                todo.append((v,cont,hi))
    def union(parts):
        joined=[]
        for lo,hi in sorted(parts):
            if joined and lo<=joined[-1][1]:
                joined[-1]=(joined[-1][0],max(hi,joined[-1][1]))
            else:
                joined.append((lo,hi))
        return joined
    return ({v:union(parts) for v,parts in visited.items()},
            {v:union(parts) for v,parts in returns.items()})


def return_domains(relative_ceiling=None):
    visited, returns = return_charts(relative_ceiling)
    return len(visited), returns


def check_lean_rows(name, rows, source):
    """Bind each stored Lean chart to the exhausted rational search."""
    block = re.search(r"def " + re.escape(name) + r" : List Chart := \[(.*?)\]", source, re.S)
    if block is None:
        raise ValueError(f"Missing chart table {name}")
    actual = [tuple(map(F, values.split(","))) for values in re.findall("⟨([^⟩]+)⟩", block[1])]
    expected = [(factor, lo, hi) for factor, parts in sorted(rows.items()) for lo, hi in parts]
    if actual != expected:
        raise ValueError(f"First-return chart mismatch in {name}")


def verify_threshold():
    a,b=F(16,15),F(81,80)
    entries,full=return_charts()
    short,clipped=return_charts(F(16,3))
    count,small_count=len(entries),len(short)
    repo=Path(__file__).resolve().parents[2]
    source=(repo/"GRWTSK/NumberTheory/ZetaAndLFunctionsAnalyticTheory/WeilPrimeReturnData.lean").read_text()
    for name,rows in (("fullEntries",entries),("fullReturns",full),
                      ("cappedEntries",short),("cappedReturns",clipped)):
        check_lean_rows(name,rows,source)
    expected={F(1):[(F(1),a*b)],b:[(F(1),a)],a:[(F(1),b)],a/b:[(F(1),b)]}
    for m,parts in list(expected.items()):
        if m>1:
            expected[1/m]=[(m*l,m*r) for l,r in parts]
    assert full==expected
    assert {m:parts for m,parts in clipped.items() if m>=1}=={
        F(1):[(F(1),a*b)], b:[(F(1),a)]}
    assert (count,small_count)==(61,41)
    print("return charts:",count,small_count,"; positive domains verified")


def diagnostics():
    for R in (F(301,100),F(16,5),F(7,2),F(399,100)):
        E=partition(R)
        assert E==[1,R/3,F(3,2),R/2,2,2*R/3,3,R]
        assert prime_translations(E,2)==[(1,5),(2,6),(3,7)]
        assert prime_translations(E,3)==[(1,7)]
    R=F(7,2)
    E=partition(R)
    print("endpoints:",*[str(x) for x in E])
    for p in (2,3):
        print(p,prime_translations(E,p))
    for R in (F(4),F(9,2),F(5),F(51,10),F(53,10)):
        E=partition(R,(2,3,5))
        assert E==partition(R,(2,3,4,5))
        print("endpoints at",str(R),len(E))
    a,la,ha=word((2,2,-3,2,2,-5))
    b,lb,hb=word((3,-2,3,-2,-2,3,-2,3,-5))
    assert (a,la,ha)==(F(16,15),1,F(16,3))
    assert (b,lb,hb)==(F(81,80),1,F(81,16))
    assert max(b*ha,a*hb)==F(27,5)
    print("irrational return rotations fit from",str(max(b*ha,a*hb)))


if __name__=="__main__":
    diagnostics()
    verify_threshold()
