"""Check symmetric dyadic matrix enclosures with exact integer arithmetic."""
from fractions import Fraction
from pathlib import Path
import json
import sys


def check_triangle(tri,bits):
    n=len(tri)
    if not n or [len(r) for r in tri]!=list(range(1,n+1)):
        raise ValueError("invalid symmetric triangle")
    a=[[0]*n for _ in range(n)]
    errs=[0]*n
    for i,row in enumerate(tri):
        for j,(lo,hi) in enumerate(row):
            if not all(isinstance(x,int) for x in (lo,hi)) or lo>hi:
                raise ValueError("invalid enclosure")
            y=(lo+hi)//2
            rad=max(hi-y,y-lo)
            errs[i]+=rad
            if j!=i:
                errs[j]+=rad
            a[i][j]=a[j][i]=y
    eta=max(errs)
    for i in range(n):
        a[i][i]-=eta
    # Bareiss on a symmetric matrix. The diagonal pivot at step k is
    # the (k+1)-st leading principal minor of the integer lower matrix.
    prev=1
    pivots=[]
    for k in range(n):
        det=a[k][k]
        if det<=0:
            raise ArithmeticError(f"nonpositive leading minor at {k+1}")
        pivots.append(Fraction(det,prev*(1<<bits)))
        for i in range(k+1,n):
            for j in range(k+1,i+1):
                q,r=divmod(det*a[i][j]-a[i][k]*a[j][k],prev)
                if r:
                    raise ArithmeticError("nonexact Bareiss division")
                a[i][j]=q
        prev=det
    return {"pivots":n,"smallest_pivot_lower_in_trillionths":int(min(pivots)*10**12),
            "matrix_radius_in_dyadic_units":eta}


def verify_decision(report):
    if report["outside_margin"][0]<=0:
        raise ArithmeticError("nonpositive complement")
    return {name:check_triangle(tri,report["fraction_bits"])
            for name,tri in report["corrected"].items()}


if __name__=="__main__":
    path=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).with_name("whole_window.json")
    print(verify_decision(json.loads(path.read_text())))
