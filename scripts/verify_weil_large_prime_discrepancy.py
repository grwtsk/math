"""Enclose the positive mass of the large-prime discrepancy on one full window.

Source: WeilCenteredRampLargePrimeBand.md, definition of D_N and the scalar
correction following (1). Fix N=16, X=256, and integrate in dt=dx/x on
[X,X^(3/2)]=[256,4096]. This is the stated scale for the fixed positive
B=log(4)/log(log(16))-1/2. Here theta(16)<16, so this is an unselected
cutoff. The two finite enclosures do not prove a cofinal estimate.

Run: uv run --no-project --with python-flint==0.9.0 scripts/verify_weil_large_prime_discrepancy.py

grwtsk contributors
"""

from math import isqrt

from flint import arb, ctx


CUTOFF = 16
X_MIN = 256
X_MAX = 4096
BISECTIONS = 18
CHECK_CELLS = {256, 257, 631, 1024, 2017, 4095}


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def prime_sieve(limit):
    prime = [True] * limit
    prime[:2] = [False, False]
    for p in range(2, isqrt(limit - 1) + 1):
        if prime[p]:
            for multiple in range(p * p, limit, p):
                prime[multiple] = False
    return prime


def positive_mass(intercept, slope, constant, left, right, depth):
    """Integrate the positive part of (intercept-slope*x)/sqrt(x)-constant."""
    cell = left.union(right)
    numerator = intercept - slope * cell - constant * cell.sqrt()
    if numerator < 0:
        return arb(0)
    if numerator > 0:
        lroot, rroot = left.sqrt(), right.sqrt()
        return (
            2 * intercept * (1 / lroot - 1 / rroot)
            - 2 * slope * (rroot - lroot)
            - constant * (right / left).log()
        )
    if depth == 0:
        # Even an unresolved tangency or endpoint zero is enclosed by this
        # supremum times the exact logarithmic length of the dyadic cell.
        bound = abs(numerator) * (right / left).log() / left.sqrt()
        return arb(0).union(bound)
    middle = (left + right) / 2
    return positive_mass(intercept, slope, constant, left, middle, depth - 1) + (
        positive_mass(intercept, slope, constant, middle, right, depth - 1)
    )


def check_direct(cell, intercept, slope, constant):
    """Independently evaluate the defining sums at an integer and inside its cell."""
    for offset in (0, 1):
        numerator = 3 * cell + offset
        x = arb(numerator) / 3
        integer_sum, prime_sum = arb(0), arb(0)
        for m in range(CUTOFF + 1, cell + 1):
            weight = 1 - arb(numerator % (3 * m)) / (3 * m)
            integer_sum += weight
            if all(m % d for d in range(2, isqrt(m) + 1)):
                prime_sum += arb(m).log() * weight
        direct = (integer_sum - prime_sum) / x.sqrt() - constant
        recurrence = (intercept - slope * x) / x.sqrt() - constant
        require(
            direct.overlaps(recurrence) and abs(direct - recurrence) < arb("1e-45"),
            f"direct sum disagrees with recurrence at x={numerator}/3",
        )


def main():
    ctx.prec = 192
    require(X_MAX**2 == X_MIN**3, "inconsistent full-window endpoints")
    exponent = (arb(4).log() / arb(CUTOFF).log().log()) - arb(1) / 2
    require(exponent > 0 and X_MIN**2 == 16 * CUTOFF**3, "scale mismatch")
    prime = prime_sieve(X_MAX)
    theta = sum(arb(p).log() for p in range(2, CUTOFF + 1) if prime[p])
    require(theta.overlaps(arb(30030).log()) and theta < CUTOFF, "cutoff mismatch")
    constant = 2 + (arb(1) / 2).zeta()
    correction = (CUTOFF - theta) / 2
    # For x in [k,k+1), w(x/m)=1+floor(k/m)-x/m. The intercept
    # gains c_k for the new index and c_m for each divisor m>N of k.
    weights = [1 - arb(m).log() if prime[m] else arb(1) for m in range(X_MAX)]
    jumps = [arb(0) for _ in range(X_MAX)]
    for m in range(CUTOFF + 1, X_MAX):
        for multiple in range(m, X_MAX, m):
            jumps[multiple] += weights[m]

    intercept, slope = arb(0), arb(0)
    raw, corrected = arb(0), arb(0)
    for k in range(CUTOFF + 1, X_MAX):
        intercept += weights[k] + jumps[k]
        slope += weights[k] / k
        if k < X_MIN:
            continue
        if k in CHECK_CELLS:
            check_direct(k, intercept, slope, constant)
        # Each right endpoint uses the left limit inside its cell primitive.
        # The jump at that one point does not affect the integral.
        left, right = arb(k), arb(k + 1)
        raw += positive_mass(intercept, slope, constant, left, right, BISECTIONS)
        corrected += positive_mass(
            intercept + correction, slope, constant, left, right, BISECTIONS
        )

    require(
        arb("0.28933723797716") < raw < arb("0.28933723797720"),
        f"raw positive mass outside the claimed enclosure: {raw}",
    )
    require(
        arb("0.48447351292831") < corrected < arb("0.48447351292833"),
        f"corrected positive mass outside the claimed enclosure: {corrected}",
    )
    print(f"N={CUTOFF}, x in [{X_MIN},{X_MAX}], t in [log {X_MIN},log {X_MAX}]")
    print(f"positive mass of D_N: {raw.str(18)}")
    print(f"positive mass of D_N+(N-theta(N))/(2 sqrt(x)): {corrected.str(18)}")
    print(f"direct sum checks: {2 * len(CHECK_CELLS)}")


if __name__ == "__main__":
    main()
