"""Reconstruct the fixed Riemann Weil certificates in Martone (5 Dec 2026), §§5–8.

Local attribution is grwtsk contributors.
Run with python-flint 0.9.0. All transcendental evaluations below use 192-bit
Arb balls. Exact dyadic interval determinant checks provide a separate algebraic
check of both 5-by-5 matrices. The input is the manuscript's formulas and
printed outer zero regions, SHA-256
0e4df1103b2a0a7ba535ad63109b790587b55c992d6287dec57bda161d2cd981.
"""

from fractions import Fraction
from itertools import permutations
from math import comb, factorial

from flint import acb, arb, ctx


def check(condition, label):
    if not condition:
        raise ArithmeticError(label)


def contact():
    return arb.const_euler() + (8 * arb.pi()).log() + arb.pi() / 2


def short_window():
    """Evaluate the four integrated positive shift bands in (5.6)."""
    diameter = arb(3) / 10

    def tail(u):
        z = (-u / 2).exp()
        return z.atanh() + z.atan()

    kernel = (-diameter / 2).exp() / (1 - (-2 * diameter).exp())
    check(diameter < arb(2).log() and kernel < 2, "short-window prime and mean bounds")
    pole_error = 4 * (diameter / 2).sinh() - 2 * diameter
    bound = 2 * tail(diameter) - contact() + 2 * diameter * kernel - pole_error
    for j in range(1, 5):
        gap = 2 * (1 - (arb.pi() / (j + 2)).cos())
        band = tail(diameter / (j + 1)) - tail(diameter / j)
        bound += gap * (band - diameter * kernel / (j * (j + 1)))
    lo = arb(996345151001795741393026937) / 79228162514264337593543950336
    hi = arb(134209831137865935019283485) / 9903520314283042199192993792
    check(arb(1) / 100 < lo and lo < bound < hi, "four-band lower bound (5.7)")
    return bound


HAT_WIDTH = Fraction(1, 3)
PRIME_POWERS = ((2, 2), (3, 3), (4, 2), (5, 5), (7, 7))


def ball(q):
    return arb(q.numerator) / q.denominator


def correlation(u, offset):
    """The signed truncated-cube expansion of h C₃((u−offset*h)/h)."""
    h = ball(HAT_WIDTH)
    terms = []
    for k in range(5):
        distance = u - (offset + k - 2) * h
        # Arb max also encloses an argument whose ball crosses the knot.
        terms.append((-1) ** k * comb(4, k) * distance.max(arb(0)) ** 3)
    return sum(terms) / (6 * h**2)


def laplace_correlation(a, offset):
    """Integrate the complete shifted cubic spline on [0,∞) against exp(−au).

    For b>=0 the integral of (u-b)_+³ is 6 exp(−ab)/a⁴. For b<0
    integrate the four terms of (u-b)³ starting at zero. The knot sign is
    decided on the exact integer, before conversion to an arithmetic ball.
    """
    h = ball(HAT_WIDTH)
    total = arb(0)
    for k in range(5):
        knot = offset + k - 2
        b = knot * h
        if knot >= 0:
            integral = 6 * (-a * b).exp() / a**4
        else:
            integral = 6 / a**4 - 6 * b / a**3 + 3 * b**2 / a**2 - b**3 / a
        total += (-1) ** k * comb(4, k) * integral
    return total / (6 * h**2)


def arithmetic_row():
    """Both lag orientations enter the energy and the prime term. Pole moments
    give 2B_h² cosh(δ/2). The contact is charged once against the mass matrix.
    """
    h = ball(HAT_WIDTH)
    check(7 < arb(2).exp() < 8, "complete prime-power range")
    pole_moment = 8 * ((h / 2).cosh() - 1) / h
    gram = [2 * h / 3, h / 6, arb(0), arb(0), arb(0)]
    row = []
    for offset, mass in enumerate(gram):
        value = -contact() * mass + 2 * pole_moment**2 * (offset * h / 2).cosh()
        for q, p in PRIME_POWERS:
            lag = arb(q).log()
            value -= arb(p).log() / arb(q).sqrt() * (
                correlation(lag, offset) + correlation(lag, -offset)
            )
        for j in range(1024):
            rate = arb(2 * j) + arb(1) / 2
            value += 2 * mass / rate - laplace_correlation(rate, offset) - laplace_correlation(rate, -offset)
        row.append(value)
    return row, gram


def signed_witness(row):
    """Check the source's signed-vector enclosure, including all omitted rates."""
    x = (1, -2, 3, -2, 1)
    h = HAT_WIDTH
    mass_row = (2*h/3, h/6, 0, 0, 0)
    stiffness_row = (2/h, -1/h, 0, 0, 0)

    def quadratic(entries):
        return sum(c * b * entries[abs(j-k)]
                   for j, c in enumerate(x) for k, b in enumerate(x))

    mass, stiffness = quadratic(mass_row), quadratic(stiffness_row)
    check(mass == Fraction(22, 9) and stiffness == 210, "signed vector norms")
    count = 1024
    remainder = Fraction(8 * count + 18, (4 * count + 1)**3)
    check(remainder == Fraction(8210, 68769820673), "signed vector omitted rates")
    lower = quadratic(row) / ball(mass)
    upper = lower + ball(remainder * stiffness / mass)
    check(ball(Fraction("0.01071580723845")) < lower
          and upper < ball(Fraction("0.01072606338904")), "signed vector (6.5)")
    return lower, upper


def smoothing_budget():
    """Verify the numerical inputs to the analytic mollification in §6.1."""
    h = HAT_WIDTH
    mass_min = 2*h/3 - 2*h/6
    # Absolute row sums bound the two Toeplitz matrices and the slope-jump map.
    check(mass_min == Fraction(1, 9) and h + 4/h < 4**2 and 4/h == 12,
          "mass, H1 and jump bounds")
    a = arb(3)/2
    check((2*a).exp() < 21, "diameter-three prime enumeration bound")
    # For 2 <= q <= 20, von Mangoldt(q)/sqrt(q) <= log(20).
    continuity = arb(131)/8 + contact() + 4*a.sinh() + 38*arb(20).log()
    check(continuity < 150, "polarized continuity bound")
    sqrt_epsilon = Fraction(1, 10**12)
    error = 150 * 16 * 8 * sqrt_epsilon
    check(error < mass_min / 200000 and 16 * sqrt_epsilon < Fraction(1, 3),
          "mollification margin and injectivity")


ZERO_NUMERATORS = (
    60708182221, 90288972743, 107420815351, 130673847945, 141455012411,
    161431405973, 175744559951, 186088362772, 206180553074, 213776982688,
)


def zero_head():
    """Index, critical line, collar counts, disjointness, multiplicity and N(50)."""
    heights = []
    previous = arb(0)
    for index, numerator in enumerate(ZERO_NUMERATORS, 1):
        lo, hi = arb(numerator) / 2**32, arb(numerator + 1) / 2**32
        zero = acb.zeta_zero(index)
        check(zero.real == arb(1) / 2 and previous < lo < zero.imag < hi < 50,
              f"zero {index} isolation")
        check(lo.zeta_nzeros() == index - 1 and hi.zeta_nzeros() == index,
              f"zero {index} strip counts")
        heights.append(zero.imag)
        previous = hi
    check(arb(50).zeta_nzeros() == len(heights), "critical-strip exhaustion below 50")
    h = ball(HAT_WIDTH)
    features = [2 * (1 - (t * h).cos()) / (h * t**2) for t in heights]
    return [2 * sum(b**2 * (t * d * h).cos() for t, b in zip(heights, features))
            for d in range(5)]


def interval_product(x, y):
    ends = [a * b for a in x for b in y]
    return min(ends), max(ends)


def exact_minors(row):
    """Sylvester's criterion from exact outward dyadic entry bounds.

    Direct Leibniz expansion is feasible at dimension five. This check has
    different arithmetic and control flow from the ball LDL factorization.
    """
    scale = 2**120
    intervals = []
    for x in row:
        lo = int((x.lower() * scale).floor().unique_fmpz())
        hi = int((x.upper() * scale).ceil().unique_fmpz())
        intervals.append((Fraction(lo, scale), Fraction(hi, scale)))
    for size in range(1, 6):
        lower = 0
        for perm in permutations(range(size)):
            inversions = sum(perm[j] > perm[k] for j in range(size) for k in range(j + 1, size))
            sign = (-1) ** inversions
            term = (sign, sign)
            for j, k in enumerate(perm):
                term = interval_product(term, intervals[abs(j - k)])
            lower += term[0]
        check(lower > 0, f"exact leading minor {size}")


def positive_pivots(row):
    """Unpivoted symmetric LDL update of the complete Toeplitz matrix."""
    matrix = [[row[abs(i-j)] for j in range(5)] for i in range(5)]
    pivots = []
    for k in range(5):
        pivot = matrix[k][k]
        check(pivot > 0, f"ball LDL pivot {k+1}")
        pivots.append(pivot)
        for i in range(k + 1, 5):
            for j in range(k + 1, 5):
                matrix[i][j] -= matrix[i][k] * matrix[k][j] / pivot
    exact_minors(row)
    return pivots


def complement():
    """Check (8.2), the 513-term rational digamma lower sum and (8.8)."""
    a = arb(1) / 4
    check(2 * a < arb(2).log(), "complement has no prime term")
    check(2 * (a.sinh() - a) < arb(1) / 12, "negative pole part")
    check(contact() < arb(411) / 70 < 6, "contact upper bound")
    b = 128
    xs = (Fraction(4 * k + 1, 4) for k in range(513))
    partial = sum(b**2 / (x * (x**2 + b**2)) for x in xs)
    check(partial > 9, "digamma difference lower bound")
    epsilon = Fraction(2 * 64**337, 3 * 337**2 * factorial(168)**2)
    check(epsilon < Fraction(1, 11), "168-moment complement leakage")
    return epsilon


def main():
    ctx.prec = 192
    print("B4(3/10):", short_window().str(16))
    row, mass = arithmetic_row()
    print("A1024 first row:", [x.str(14) for x in row])
    floor = [x - g / 100000 for x, g in zip(row, mass)]
    lo, hi = signed_witness(row)
    print("Signed-vector normalized bounds:", lo.str(16), hi.str(16))
    smoothing_budget()
    head = zero_head()
    for label, difference in (("A1024 - 1e-5 G", floor),
                              ("A1024 - Z50", [x - z for x, z in zip(row, head)])):
        print(label, "LDL pivots:", [x.str(12) for x in positive_pivots(difference)])
    print("Indexed positive zeros:", len(ZERO_NUMERATORS), "with N(50) = 10")
    print("168-moment complement leakage upper bound:", ball(complement()).str(12))


if __name__ == "__main__":
    main()
