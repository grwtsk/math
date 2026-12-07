"""Reconstruct the first whole-window certificate in Martone, Schur exhaustion, §8.

grwtsk contributors. Run with python-flint 0.9.0. The manuscript supplied
on 5 December 2026 has SHA-256
81e4457a433c64943a13448434ef4fb3723b785a81fa67710c68c30f901240c0.
Arb encloses the elementary integrals. An integer-only, outward-rounded LDL
test decides positive definiteness of the enclosed corrected matrix. A
separate calculation on the next window tests one compactly supported tent.
"""

from fractions import Fraction

from flint import arb, ctx

from replay_centered_cosine_schur import positive_integer_ldl


def _ball(value):
    value = Fraction(value)
    return arb(value.numerator) / value.denominator


def _cell_moments(a, h):
    """Integrals of the left and right linear shape functions times exp(-ax)."""
    decay = (-a * h).exp()
    zeroth = (1 - decay) / a
    right = (1 - (1 + a * h) * decay) / (h * a**2)
    return zeroth - right, right


def _same_cell(a, h, moments):
    """Two triangles of the integral with kernel exp(-a|x-y|), §8.2."""
    def triangle(i, j):
        intercept = 1 - j
        slope = (2 * j - 1) / h
        x_moment = (i + 1) * h**2 / 6
        constant = intercept / a - slope / a**2
        return slope / a * x_moment + constant * (h / 2 - moments[i])

    return [[triangle(i, j) + triangle(j, i) for j in range(2)] for i in range(2)]


def hat_matrices(A: Fraction, M: int, N: int):
    """Return alpha_M, mass Gram G, and compact block V=R-sum(C_a).

    Endpoint-inclusive nodal hats live on [-A,A], with N equal cells and
    N+1 nodes. The caller sets ctx.prec. No prime operator or correction
    is included in V. The lower filter compression is alpha_M G + V - P.
    """
    if not (isinstance(A, (int, Fraction)) and A > 0 and
            isinstance(M, int) and M >= 0 and isinstance(N, int) and N >= 1):
        raise ValueError("Require a positive rational A, M >= 0 and N >= 1.")
    h = _ball(2 * Fraction(A) / N)
    rates = [_ball(Fraction(4 * j + 1, 2)) for j in range(M)]
    contact = arb.const_euler() + (8 * arb.pi()).log() + arb.pi() / 2
    alpha = sum((2 / a for a in rates), arb(0)) - contact

    # Sum all filter kernels for each shape pair and each cell separation.
    # Rectangles with the opposite orientation supply the transposed entry.
    blocks = [[[arb(0) for _ in range(2)] for _ in range(2)] for _ in range(N)]
    for a in rates:
        moments = _cell_moments(a, h)
        diagonal = _same_cell(a, h, moments)
        decay = (-a * h).exp()
        for i in range(2):
            for j in range(2):
                blocks[0][i][j] += diagonal[i][j]
                separated = moments[1 - i] * moments[j]
                for distance in range(1, N):
                    blocks[distance][i][j] += separated
                    separated *= decay

    # R(x,y)=exp((x-y)/2)+exp((y-x)/2). Form both signed pole orientations.
    def pole_moments(a):
        moments = _cell_moments(a, h)
        weights = [arb(0) for _ in range(N + 1)]
        for cell in range(N):
            x = -_ball(A) + cell * h
            factor = (-a * x).exp()
            for i in range(2):
                weights[cell + i] += moments[i] * factor
        return weights

    plus, minus = pole_moments(_ball(Fraction(-1, 2))), pole_moments(_ball(Fraction(1, 2)))
    mass = [[arb(0) for _ in range(N + 1)] for _ in range(N + 1)]
    compact = [[plus[i] * minus[j] + minus[i] * plus[j] for j in range(N + 1)]
               for i in range(N + 1)]
    for cell in range(N):
        for i in range(2):
            for j in range(2):
                mass[cell + i][cell + j] += h / (3 if i == j else 6)
                compact[cell + i][cell + j] -= blocks[0][i][j]
                for other in range(cell + 1, N):
                    entry = blocks[other - cell][i][j]
                    compact[cell + i][other + j] -= entry
                    compact[other + j][cell + i] -= entry
    return alpha, mass, compact


def dyadic_endpoints(x, scale):
    """Integer endpoints for scale*x, rounding down and up from exact Arb endpoints."""
    lo = (x.lower() * scale).floor().unique_fmpz()
    hi = (x.upper() * scale).ceil().unique_fmpz()
    if lo is None or hi is None:
        raise ArithmeticError("Could not export finite dyadic interval endpoints.")
    return int(lo), int(hi)


def dyadic_triangle(matrix, bits):
    """Enclose the symmetric matrix by a lower triangle of integer endpoint pairs.

    The caller supplies enclosures of a mathematically symmetric matrix. Both
    triangles must agree within their errors; intersect them before elimination.
    """
    if bits <= 0 or not matrix or any(len(row) != len(matrix) for row in matrix):
        raise ValueError("Expected positive precision and a nonempty square matrix.")
    scale = 1 << bits

    lower = []
    for i, row in enumerate(matrix):
        entries = []
        for j in range(i + 1):
            direct = dyadic_endpoints(row[j], scale)
            reverse = dyadic_endpoints(matrix[j][i], scale)
            lo, hi = max(direct[0], reverse[0]), min(direct[1], reverse[1])
            if lo > hi:
                raise ArithmeticError(f"Disjoint symmetric enclosures at ({i},{j}).")
            entries.append((lo, hi))
        lower.append(entries)

    return lower


def positive_dyadic_ldl(matrix, bits=160):
    """Certify every pivot outward in integer arithmetic and return Fraction pairs."""
    return positive_integer_ldl(dyadic_triangle(matrix, bits), bits)


def _laplace_moments(a, length):
    """Integrals of r^k exp(-ar), k=0,...,3, on [0,length]."""
    decay = (-a * length).exp()
    moments = [(1 - decay) / a]
    for k in range(1, 4):
        moments.append((k * moments[-1] - length**k * decay) / a)
    return moments


def _check_linear_controls(A, M, N, mass, compact):
    """Compare the assembled form on 1 and x to independent integrals on the full window."""
    A = _ball(A)
    length = 2 * A
    nodes = [-A + length * j / N for j in range(N + 1)]
    expected_constant = 2 * (4 * (A / 2).sinh())**2
    expected_linear = -2 * (4 * A * (A / 2).cosh() - 8 * (A / 2).sinh())**2
    for j in range(M):
        a = _ball(Fraction(4 * j + 1, 2))
        J = _laplace_moments(a, length)
        expected_constant -= 2 * (length * J[0] - J[1])
        expected_linear -= 2 * (2 * A**3 / 3 * J[0] - A**2 * J[1] + J[3] / 6)

    for matrix, constant, linear in [
        (mass, length, 2 * A**3 / 3), (compact, expected_constant, expected_linear)
    ]:
        actual_constant = sum(map(sum, matrix))
        actual_linear = sum(nodes[i] * nodes[j] * entry for i, row in enumerate(matrix)
                            for j, entry in enumerate(row))
        if not (actual_constant.overlaps(constant) and actual_linear.overlaps(linear)):
            raise ArithmeticError("Independent constant or odd linear form controls disagree.")


def first_window():
    """Check (8.1)–(8.5) for every test via the finite block and its complement."""
    A, M, N = Fraction(1, 4), 16, 64
    h, mu = 2 * A / N, Fraction(1, 200)
    if not (2 * _ball(A)).exp() < 2:
        raise ArithmeticError("Prime operator may be nonzero at this support width.")
    if not (arb.pi() > 3 and 2 * _ball(A) + 2 * _ball(A).sinh() < 2):
        raise ArithmeticError("Pole norm or interpolation constant exceeds its rational bound.")
    sum_rates = sum(Fraction(4 * j + 1, 2) for j in range(M))
    eta = 2 * h**2 / 9 * (2 * sum_rates + Fraction(2, 4))
    if sum_rates != 248 or eta != Fraction(331, 49152):
        raise ArithmeticError("Unexpected compact projection allowance.")
    alpha, mass, compact = hat_matrices(A, M, N)
    _check_linear_controls(A, M, N, mass, compact)
    complement = alpha - _ball(eta + mu)
    if not complement > 0:
        raise ArithmeticError("The infinite-dimensional complement lacks the required margin.")
    corrected = [[complement * mass[i][j] + compact[i][j] for j in range(N + 1)]
                 for i in range(N + 1)]
    pivots = positive_dyadic_ldl(corrected)
    print(f"Entire support width {2*A}, margin {mu}, complete projection charge {eta}.")
    print("Complement lower bound after charging margin:", complement.str(15))
    print(f"Positive dyadic LDL pivots: {len(pivots)} of {N + 1}.")
    print("Smallest pivot lower endpoint:", min(p[0] for p in pivots))


def second_window_tent():
    """Test H_M on f=(1−2|x|)₊, independently of the hat and prime block routines.

    The autocorrelation for r≥0 is 1/3−2r²+2r³ on [0,1/2] and
    2(1−r)³/3 on [1/2,1]. The pole contribution is twice the square of
    the exponential moment since f is even. Only the prime 2 contributes.
    """
    half = arb(1) / 2
    u = arb(2).log()
    if not (half < u and u < 1 and arb(3).log() > 1):
        raise ArithmeticError("Prime support or overlap polynomial was not certified.")
    weight = u / arb(2).sqrt()
    pole = 2 * (16 * ((half / 2).cosh() - 1))**2
    prime = 2 * weight * (2 * (1 - u)**3 / 3)
    contact = arb.const_euler() + (8 * arb.pi()).log() + arb.pi() / 2
    value = pole - prime - contact / 3
    checkpoints = {}
    for j in range(256):
        a = arb(4 * j + 1) / 2
        J = _laplace_moments(a, half)
        left = J[0] / 3 - 2 * J[2] + 2 * J[3]
        right = (-a * half).exp() * (J[0] / 8 - 3 * J[1] / 4 + 3 * J[2] / 2 - J[3]) * 2 / 3
        value += 2 / (3 * a) - 2 * (left + right)
        if j + 1 in (16, 32, 256):
            checkpoints[j+1] = value
    if not (checkpoints[16] < -arb(1) / 1000 and checkpoints[32] > arb(1) / 5000):
        raise ArithmeticError("The strict lower-filter sign checks did not separate.")
    # The H¹ transfer bound is 2 ||f′||²/a³ per omitted rate. Here ||f′||²=4.
    # Bound the decreasing series by its first term plus its continuous integral.
    next_rate = arb(4 * 256 + 1) / 2
    tail = 8 / next_rate**3 + 2 / next_rate**2
    if not (checkpoints[256] > arb(1) / 1400 and checkpoints[256] + tail < arb(1) / 1370):
        raise ArithmeticError("The two-sided full-form enclosure failed.")
    print("Width-one tent, H_16 and H_32:", checkpoints[16].str(16), checkpoints[32].str(16))
    print("Width-one tent, complete Weil form: 1/1400 < Q(f) < 1/1370.")


if __name__ == "__main__":
    ctx.prec = 192
    first_window()
    second_window_tent()
