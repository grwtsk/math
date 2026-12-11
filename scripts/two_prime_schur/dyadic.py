"""Closed dyadic intervals. Integer arithmetic except for correctly rounded Decimal exp/ln."""
from decimal import Decimal, Context, ROUND_FLOOR, ROUND_CEILING, ROUND_HALF_EVEN
from math import isqrt

BITS = 150
S = 1 << BITS
DEC = Context(prec=90, rounding=ROUND_HALF_EVEN)
DOWN = Context(prec=90, rounding=ROUND_FLOOR)
UP = Context(prec=90, rounding=ROUND_CEILING)


class I:
    __slots__ = ("lo", "hi")

    def __init__(self, lo, hi):
        if lo > hi:
            raise ArithmeticError("reversed interval")
        self.lo, self.hi = lo, hi

    def __neg__(self):
        return I(-self.hi, -self.lo)

    def __add__(self, b):
        if isinstance(b, int):
            return I(self.lo + b*S, self.hi + b*S)
        return I(self.lo + b.lo, self.hi + b.hi)

    __radd__ = __add__

    def __sub__(self, b):
        return self + (-b)

    def __rsub__(self, b):
        return -self + b

    def __mul__(self, b):
        if isinstance(b, int):
            x, y = self.lo*b, self.hi*b
            return I(min(x,y), max(x,y))
        terms = (self.lo*b.lo, self.lo*b.hi, self.hi*b.lo, self.hi*b.hi)
        return I(min(terms)//S, -((-max(terms))//S))

    __rmul__ = __mul__

    def __truediv__(self, b):
        if isinstance(b, int):
            if b < 0:
                return (-self) / (-b)
            return I(self.lo//b, -((-self.hi)//b))
        if b.lo <= 0 <= b.hi:
            raise ZeroDivisionError("denominator encloses zero")
        if b.hi < 0:
            return (-self) / (-b)
        return I((self.lo*S)//(b.hi if self.lo>=0 else b.lo),
                 -((-self.hi*S)//(b.lo if self.hi>=0 else b.hi)))

    def __rtruediv__(self, b):
        return integer(b) / self

    def __pow__(self, n):
        if n == 0:
            return integer(1)
        if not isinstance(n, int) or n < 0:
            raise ValueError("expected a nonnegative integer exponent")
        res = self
        for _ in range(1, n):
            res = res*self
        return res

    def sqrt(self):
        if self.lo < 0:
            raise ValueError("negative square root")
        upper = isqrt(self.hi*S)
        return I(isqrt(self.lo*S), upper + (upper*upper < self.hi*S))

    def pair(self):
        return [self.lo,self.hi]


def integer(n):
    return I(n*S, n*S)


def rat(n,d):
    return integer(n) / d


def elementary(x, name):
    # Monotonicity allows directed endpoint conversion. Decimal.exp and .ln
    # round correctly to nearest. One adjacent Decimal on each side encloses it.
    def endpoint(n, lower):
        if name == "exp" and n <= -BITS*S:
            return 0 if lower else 1
        cx = DOWN if lower else UP
        arg = cx.divide(Decimal(n), Decimal(S))
        val = getattr(DEC, name)(arg)
        val = DEC.next_minus(val) if lower else DEC.next_plus(val)
        return int(cx.multiply(val, Decimal(S)).to_integral_value(rounding=cx.rounding))
    return I(endpoint(x.lo,True), endpoint(x.hi,False))


def exp(x):
    return elementary(x,"exp")


def log(x):
    return elementary(x,"ln")


def pi_interval():
    def inv_atan(n):
        # Alternating series for atan(1/n).
        total=integer(0)
        for j in range(50):
            total += rat((-1)**j, (2*j+1)*n**(2*j+1))
        return total + I(0,rat(1,101*n**101).hi)
    return 16*inv_atan(5)-4*inv_atan(239)


def euler_interval():
    n=4096
    h=sum((rat(1,j) for j in range(1,n+1)), integer(0))
    low=h-log(integer(n))-rat(1,2*n)+rat(1,12*n**2)-rat(1,120*n**4)
    low+=rat(1,252*n**6)-rat(1,240*n**8)
    return low + I(0,rat(1,132*n**10).hi)


def cis(x):
    """Taylor enclosures on |x| <= 4, using 2m+2 and 2m+3 remainders."""
    if max(abs(x.lo),abs(x.hi)) > 4*S:
        raise ValueError("angle outside Taylor range")
    xx=x*x
    cc=ct=integer(1)
    ss=st=x
    for m in range(1,60):
        ct=-(ct*xx)/((2*m-1)*(2*m))
        st=-(st*xx)/((2*m)*(2*m+1))
        cc+=ct
        ss+=st
    # Include zero next Taylor coefficient at the intermediate degree.
    from math import factorial
    ec=rat(4**120,factorial(120)).hi
    es=rat(4**121,factorial(121)).hi
    return cc+I(-ec,ec), ss+I(-es,es)


def cis_sequence(angle, count):
    def prod(x,y):
        c,s=x
        d,t=y
        return c*d-s*t,s*d+c*t
    powers=[cis(angle)]
    for _ in range(1,count.bit_length()):
        powers.append(prod(powers[-1],powers[-1]))
    vals=[(integer(1),integer(0))]
    for n in range(1,count+1):
        bit=n & -n
        vals.append(prod(vals[n-bit],powers[bit.bit_length()-1]))
    return vals
