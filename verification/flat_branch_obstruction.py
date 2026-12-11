"""Exact finite checks of the disjoint-product obstruction to flat branch coverage.

The cube averages use Gowers, A New Proof of Szemerédi’s Theorem, §3
(https://www.cs.umd.edu/~gasarch/TOPICS/vdw/sz-thm-gowers-proof.pdf#page=19).
The groups here are binary vector spaces. Every comparison uses integers
or fractions, including overlap normalizations at odd codimension.
"""

from collections import Counter
from fractions import Fraction
from itertools import product
from math import prod
from random import Random


def block_phase(x, degree, blocks):
    mask = (1 << degree) - 1
    return sum(((x >> (degree*j)) & mask) == mask for j in range(blocks)) % 2


def det_binary(rows):
    pivots = {}
    for row in rows:
        while row:
            j = row.bit_length() - 1
            if j not in pivots:
                pivots[j] = row
                break
            row ^= pivots[j]
        else:
            return 0
    return 1


def cube_difference(table, origin, directions):
    points = [origin]
    for h in directions:
        points += [x ^ h for x in points]
    return sum(table[x] for x in points) % 2


def determinant_bias(degree):
    size = 1 << degree
    invertible = prod(size - (1 << i) for i in range(degree))
    return 1 - 2 * Fraction(invertible, size**degree)


def check_determinants():
    checked = 0
    for degree in range(1, 5):
        size = 1 << degree
        monomial = [int(x == size-1) for x in range(size)]
        nonsingular = 0
        for i, rows in enumerate(product(range(size), repeat=degree)):
            value = det_binary(rows)
            assert value == cube_difference(monomial, i % size, rows)
            nonsingular += value
            checked += 1
        bias = 1 - 2 * Fraction(nonsingular, size**degree)
        assert bias == determinant_bias(degree) and 0 <= bias < Fraction(1, 2)
    return checked


def algebraic_degree(table):
    coefficients = table[:]
    for i in range((len(table)-1).bit_length()):
        bit = 1 << i
        for x in range(len(table)):
            if x & bit:
                coefficients[x] ^= coefficients[x ^ bit]
    return max((bin(x).count('1') for x, value in enumerate(coefficients) if value), default=0)


def packed_truth(table):
    return sum(value << x for x, value in enumerate(table))


def translate_table(table, h, low_masks):
    """Permute packed truth bits by XOR-translation using binary half swaps."""
    while h:
        step = h & -h
        low = low_masks[step.bit_length()-1]
        table = ((table & low) << step) | ((table >> step) & low)
        h ^= step
    return table


def gowers_stages(table, degree):
    """All successive Cauchy–Schwarz averages, consolidating identical derivatives."""
    size = len(table)
    masks = [sum(1 << x for x in range(size) if not (x >> i & 1))
             for i in range((size-1).bit_length())]
    counts = {packed_truth(table): 1}
    stages = []
    for order in range(degree+1):
        power = 1 << (degree-order)
        num = sum(multiplicity*(size - 2*bin(t).count('1'))**power
                  for t, multiplicity in counts.items())
        stages.append(Fraction(num, size**(order+power)))
        if order < degree:
            next_counts = Counter()
            for t, multiplicity in counts.items():
                for direction in range(size):
                    next_counts[t ^ translate_table(t, direction, masks)] += multiplicity
            counts = next_counts
    return stages


def check_gowers():
    rng = Random(147)
    checked = 0
    for degree, blocks in ((2, 1), (2, 2), (3, 1), (3, 2), (4, 1)):
        n = degree*blocks
        mask_limit = 1 << n
        monomials = [j for j in range(mask_limit) if bin(j).count('1') < degree]
        configs = (range(1 << len(monomials)) if len(monomials) <= 7 else
                   [0] + [rng.getrandbits(len(monomials)) for _ in range(12)])
        for config in configs:
            terms = [j for i, j in enumerate(monomials) if config >> i & 1]
            phase = [block_phase(x, degree, blocks) ^ (sum((x & j) == j for j in terms) % 2)
                     for x in range(mask_limit)]
            stages = gowers_stages(phase, degree)
            assert all(x <= y for x, y in zip(stages, stages[1:]))
            assert stages[-1] == determinant_bias(degree)**blocks
            assert stages[0] <= Fraction(1, 1 << blocks)
            checked += 1
    return checked


def test_branch(degree, blocks, k, inverse, branch_phase, free_coins=0):
    n = degree*blocks + free_coins
    size = 1 << n
    size_branch = 1 << k
    f = [block_phase(x, degree, blocks) for x in range(size)]
    physical = len(inverse)
    assert sorted(inverse) == list(range(physical)) and physical >= size
    forward = [0]*physical
    for x, y in enumerate(inverse):
        forward[y] = x
    # Physical labels above the live register have nonzero clean workspace.
    signed_sum = sum((-1)**(f[forward[u]] ^ branch_phase(u)) for u in range(size_branch)
                     if forward[u] < size)
    overlap_squared = Fraction(signed_sum**2, size*size_branch)

    total = 0
    exact_bias = determinant_bias(degree)**blocks
    for lam in range(physical//size_branch):
        q = [branch_phase(y % size_branch) ^ (bin(lam & (y >> k)).count('1') % 2)
             for y in inverse[:size]]
        assert algebraic_degree(q) < degree
        numerator = sum((-1)**(a ^ b) for a, b in zip(f, q))
        assert Fraction(numerator, size)**(1 << degree) <= exact_bias
        total += numerator
    assert total == (physical//size_branch)*signed_sum
    # Both branches of the minimum and the support-size-independent conclusion.
    assert overlap_squared <= Fraction(size_branch, size)
    assert (overlap_squared*Fraction(size_branch, size))**(1 << (degree-1)) <= exact_bias
    assert overlap_squared**(1 << degree) <= exact_bias
    assert overlap_squared**(1 << degree) <= Fraction(1, 1 << blocks)


def check_supports():
    checked = 0
    for degree, blocks in ((2, 3), (3, 2), (4, 2)):
        n = degree*blocks
        for nonlinear in range(1 if degree == 2 else 2):
            # A reversible shear, followed by an affine shift in inverse coordinates.
            target = degree-1
            controls = (1 << target)-1
            inverse = [x ^ ((int((x & controls) == controls) << target) if nonlinear else 0) ^ 1
                       for x in range(1 << n)]
            for k in range(n+1):
                mask = (1 << k)-1

                def branch_phase(u):
                    return ((u & 1) ^ int(degree >= 3 and (mask & 3) == 3 and (u & 3) == 3))

                test_branch(degree, blocks, k, inverse, branch_phase)
                checked += 1

    # Three data bits, two independent |+> coins, and two clean |0> ancillas.
    # Include k>5 and an affine shift that can make the direct overlap vanish.
    for shift in (0, 1 << 6):
        inverse = [x ^ (int((x & 3) == 3) << 5) ^ shift for x in range(128)]
        for k in range(8):
            test_branch(3, 1, k, inverse, lambda u: u & 1, free_coins=2)
            checked += 1

    # A nominal quadratic branch phase may reach cubic degree after inverse coordinates.
    inv = [x ^ (int((x & 3) == 3) << 2) for x in range(64)]
    assert algebraic_degree([int((y & 12) == 12) for y in inv]) == 3
    return checked


def diagonal_restrictions(degree, blocks, k, forward, phase):
    """Compare a literal diagonal fold with physical signs built in forward coordinates."""
    data_size = 1 << (degree*blocks)
    branch_size = 1 << k
    physical_size = len(forward)
    assert sorted(forward) == list(range(physical_size)) and len(phase) == branch_size
    inverse = [0]*physical_size
    for u, x in enumerate(forward):
        inverse[x] = u
    target = [block_phase(x, degree, blocks) for x in range(data_size)]
    anchors = [v for v in range(branch_size) if forward[v] < data_size]
    overlap_num = sum((-1)**(phase[v] ^ target[forward[v]]) for v in anchors)
    overlap_sq = Fraction(overlap_num**2, data_size*branch_size)
    if not anchors:
        assert overlap_sq == 0
        return None, 0, overlap_sq

    # Pack v into the low bits, then the physical data displacement z, then lambda.
    folded = []
    physical_phases = []
    for lam in range(physical_size//branch_size):
        for z in range(data_size):
            for v in range(branch_size):
                decoded = inverse[forward[v] ^ z]
                parity = bin(lam & (decoded >> k)).count('1') % 2
                folded.append(phase[v] ^ phase[decoded % branch_size] ^ parity)
        # Build q_lambda independently by placing each parametrized value at its
        # physical location, then restricting that table to zero clean workspace.
        physical = [None]*data_size
        for u, x in enumerate(forward):
            if x < data_size:
                physical[x] = phase[u % branch_size] ^ (bin(lam & (u >> k)).count('1') % 2)
        physical_phases.append(physical)

    joint_degree = algebraic_degree(folded)
    checks = 0
    for v in anchors:
        a = forward[v]
        for lam, physical in enumerate(physical_phases):
            start = (lam*data_size)*branch_size + v
            restricted = folded[start:start + data_size*branch_size:branch_size]
            assert restricted == [phase[v] ^ physical[a ^ z] for z in range(data_size)]
            assert algebraic_degree(physical) == algebraic_degree(restricted) <= joint_degree
            checks += 1
    if joint_degree < degree:
        for physical in physical_phases:
            corr = Fraction(sum((-1)**(a ^ b) for a, b in zip(target, physical)), data_size)
            assert corr**(1 << degree) <= determinant_bias(degree)**blocks
        assert overlap_sq**(1 << degree) <= Fraction(1, 1 << blocks)
    return joint_degree, checks, overlap_sq


def check_diagonal_restrictions():
    checks = 0
    # Both inverse coordinates and the parametrized phase can have degree five.
    # The physical sign is just the high bit; its full diagonal fold is linear.
    shear = [x ^ (int((x & 31) == 31) << 5) for x in range(64)]
    high_phase = [y >> 5 for y in shear]
    assert all(shear[shear[x]] == x for x in range(64))
    assert algebraic_degree(high_phase) == 5
    joint, count, _ = diagonal_restrictions(3, 2, 6, shear, high_phase)
    assert joint == 1
    checks += count

    # The clean slice meets this partial support on the nonlinear graph x3=x0*x1.
    forward = [x ^ (int((x & 3) == 3) << 3) ^ ((x & 4) << 2) for x in range(32)]
    phase = [int((u & 3) == 3) ^ (u & 1) for u in range(8)]
    assert {x for x in forward[:8] if x < 16} == {0, 1, 2, 11}
    joint, count, _ = diagonal_restrictions(4, 1, 3, forward, phase)
    assert joint == 3
    checks += count

    # Arbitrary lookup permutations still obey the restriction, even when the
    # resulting degree is too high to invoke the small-correlation implication.
    rng = Random(782)
    for _ in range(8):
        forward = list(range(32))
        rng.shuffle(forward)
        phase = [rng.randrange(2) for _ in range(8)]
        joint, count, _ = diagonal_restrictions(2, 2, 3, forward, phase)
        assert joint is not None and joint >= 2
        checks += count

    # The target itself has overlap one, and fails the strict degree hypothesis.
    target = [block_phase(x, 3, 2) for x in range(64)]
    joint, count, overlap = diagonal_restrictions(3, 2, 6, list(range(64)), target)
    assert joint == 3 and overlap == 1
    checks += count

    # Every ket point of this branch has the clean bit set to one.
    absent = [x ^ 16 for x in range(32)]
    assert diagonal_restrictions(2, 2, 3, absent, [0]*8) == (None, 0, 0)
    return checks


def robust_case(degree, blocks, forward, k, phase, generators, approximants):
    """Use every uniform (v,t,lambda), including t in redundant generator fibers."""
    n = degree*blocks
    data = 1 << n
    physical = len(forward)
    ket = 1 << k
    multipliers = physical//ket
    inverse = [0]*physical
    for x, label in enumerate(forward):
        inverse[label] = x
    assert sorted(forward) == list(range(physical))

    # Signed clean-compatible generators X^u on data, Z^b on workspace.
    shifts = [0]
    workspace_z = [0]
    for u, b in generators:
        shifts += [x ^ u for x in shifts]
        workspace_z += [z ^ b for z in workspace_z]
    selectors = len(shifts)
    assert len(set(shifts)) == data
    kernel = [t for t, u in enumerate(shifts) if u == 0]
    section = [0]
    for j in range(n):
        lift = shifts.index(1 << j)
        section += [t ^ lift for t in section]
    assert [shifts[t] for t in section] == list(range(data))
    assert sorted(t ^ h for t in section for h in kernel) == list(range(selectors))

    target = [block_phase(x, degree, blocks) for x in range(data)]
    clean = [v for v in range(ket) if forward[v] < data]
    eta = Fraction(len(clean), ket)
    numerator = sum((-1)**(phase[v] ^ target[forward[v]]) for v in clean)
    overlap_sq = Fraction(numerator**2, data*ket)

    def exact(v, t, lam):
        loc = forward[v]
        decoded = inverse[loc ^ shifts[t]]
        pauli = bin(workspace_z[t] & (loc >> n)).count('1') % 2
        indicator = bin(lam & (decoded >> k)).count('1') % 2
        return phase[v] ^ phase[decoded % ket] ^ indicator ^ pauli

    domains = [(v, t, lam) for lam in range(multipliers)
               for t in range(selectors) for v in range(ket)]
    truth = [exact(v, t, lam) for v, t, lam in domains]
    tested = []
    for approx in approximants:
        candidate = [approx(v, t, lam, shifts[t]) for v, t, lam in domains]
        assert algebraic_degree(candidate) < degree
        errors = [0]*ket
        for bit, want, (v, _, _) in zip(candidate, truth, domains):
            errors[v] += bit != want
        xi = Fraction(sum(errors), len(domains))
        assert xi > 0
        if clean:
            anchor = min(clean, key=errors.__getitem__)
            conditional = Fraction(errors[anchor], selectors*multipliers)
            assert conditional*eta <= xi
            exact_total = approx_total = 0
            for h in kernel:
                for lam in range(multipliers):
                    # Pull the selector back along every linear section plus h.
                    pulled = [candidate[(lam*selectors+(t ^ h))*ket+anchor] for t in section]
                    assert algebraic_degree(pulled) < degree
                    twist = [target[forward[anchor] ^ x] for x in range(data)]
                    local_corr = sum((-1)**(a ^ b) for a, b in zip(twist, pulled))
                    assert Fraction(local_corr, data)**(1 << degree) <= determinant_bias(degree)**blocks
                    approx_total += local_corr
                    exact_total += sum((-1)**(twist[x] ^ exact(anchor, t ^ h, lam))
                                       for x, t in enumerate(section))
            denominator = selectors*multipliers
            assert Fraction(exact_total, denominator) == Fraction((-1)**phase[anchor]*numerator, data)
            assert Fraction(abs(exact_total-approx_total), denominator) <= 2*conditional
        else:
            assert overlap_sq == 0
        # Clear the 2^L-th root of beta with the positive part on the left.
        remaining = max(0, overlap_sq - 2*xi)
        assert remaining**(1 << degree) <= eta**(1 << degree)*determinant_bias(degree)**blocks
        assert remaining**(1 << degree) <= eta**(1 << degree)*Fraction(1, 1 << blocks)
        needs_error = overlap_sq**(1 << degree) > eta**(1 << degree)*Fraction(1, 1 << blocks)
        tested.append((len(domains), remaining > 0, needs_error, xi))
    return tested


def check_robust_folds():
    results = []
    # Full support: the target branch itself has overlap one. Test a redundant
    # list with a product generator and a repeated generator.
    gens = [(1, 0), (2, 0), (4, 0), (5, 0), (1, 0)]
    results += robust_case(3, 1, list(range(8)), 3, [int(x == 7) for x in range(8)], gens,
                           [lambda v, t, w, s: 0,
                            lambda v, t, w, s: int((t & 24) == 24),
                            lambda v, t, w, s: (v & 1)*((t >> 4) & 1)])

    # The clean and dirty halves see different Pauli signs. A predictor can
    # agree on all dirty anchors, concentrating the errors on the clean half.
    gens = [(1, 1), (2, 0), (4, 0), (8, 0), (3, 0), (1, 0)]
    support_phase = [int(x == 15) for x in range(32)]

    def ancilla_sign(v, t):
        return (v >> 4)*(t & 1)

    half = robust_case(4, 1, list(range(32)), 5, support_phase, gens,
                       [lambda v, t, w, s: ancilla_sign(v, t),
                        lambda v, t, w, s: ancilla_sign(v, t) ^ int((t & 49) == 49)])
    assert half[0][-1] == Fraction(15, 256)
    results += half
    # Every clean anchor now has exactly the conditional error xi/eta.
    uniform_errors = robust_case(4, 1, list(range(32)), 5, [0]*32, gens,
                                 [lambda v, t, w, s: ancilla_sign(v, t)
                                  ^ ((1 ^ (v >> 4))*int((t & 48) == 48))])
    assert uniform_errors[0][-1] == Fraction(1, 8)
    results += uniform_errors

    # Partial nonlinear support (graph of x0*x1), nonempty multipliers and
    # independent selector bits that disappear under the displacement map.
    graph = [x ^ (int((x & 3) == 3) << 3) for x in range(32)]
    phase = [int(v == 7) for v in range(8)]

    def graph_fold(v, s, lam):
        new_v = (v ^ s) & 7
        tail = (int((v & 3) == 3) ^ ((s >> 3) & 1) ^ int((new_v & 3) == 3))
        return phase[v] ^ phase[new_v] ^ ((lam & 1)*tail)

    partial = robust_case(4, 1, graph, 3, phase, gens,
                          [lambda v, t, w, s: graph_fold(v, s, w) ^ ((v & 1)*(w >> 1)*((t >> 5) & 1)),
                           lambda v, t, w, s: graph_fold(v, s, w) ^ int((t & 49) == 49)])
    assert all(result[-1] == Fraction(1, 8) for result in partial)
    results += partial

    # A spanning, independent basis tests the same inequality without redundancy.
    results += robust_case(3, 1, list(range(8)), 3, [int(x == 7) for x in range(8)],
                           [(3, 0), (6, 0), (4, 0)], [lambda v, t, w, s: 0])
    # Two independent determinant blocks give the squared product in the Gowers bound.
    results += robust_case(2, 2, list(range(16)), 4,
                           [block_phase(x, 2, 2) for x in range(16)],
                           [(1, 0), (2, 0), (4, 0), (8, 0), (6, 0)],
                           [lambda v, t, w, s: 0])
    # Empty clean intersection gives zero actual overlap even with errors.
    results += robust_case(4, 1, [x ^ 16 for x in range(32)], 3, [0]*8, gens,
                           [lambda v, t, w, s: 0])
    return len(results), sum(r[0] for r in results), sum(r[1] for r in results), sum(r[2] for r in results)


def check_readout():
    checked = 0
    for degree in range(2, 6):
        for blocks in range(1, 4):
            n = degree*blocks
            gap = sum((-1)**block_phase(x, degree, blocks) for x in range(1 << n))
            probability = Fraction(gap, 1 << n)**2
            # Enumerate the AND of two independent fair coins and its XOR with the event.
            noisy = sum(1-probability if (a and b) else probability
                        for a, b in product(range(2), repeat=2)) / 4
            assert noisy == Fraction(1, 4) + probability / 2
            echo = 1-2*noisy
            assert echo == Fraction(1, 2)-probability
            assert echo.denominator == 1 << (2*blocks*(degree-1))
            checked += 1
    # Growing-degree choices: certify the uniform overlap bound beats n^-10.
    for degree in (10, 14, 20):
        blocks = 4**degree
        n = blocks*degree
        assert blocks // (1 << (degree+1)) >= 10*n.bit_length()
    return checked


if __name__ == '__main__':
    print(f'{check_determinants()} exact determinant/cube derivative checks')
    print(f'{check_gowers()} exact Gowers chains including disjoint blocks and lower-degree twists')
    print(f'{check_supports()} partial-support overlap and multiplier normalizations')
    print(f'{check_diagonal_restrictions()} anchor/multiplier diagonal fold restrictions and one missing slice')
    tests, seeds, positive, essential = check_robust_folds()
    print(f'{tests} positive-error folded bounds over {seeds} seed comparisons; '
          f'{positive} positive residuals, {essential} requiring the error allowance')
    print(f'{check_readout()} exact two-coin XOR scales and three growing-degree bounds')
