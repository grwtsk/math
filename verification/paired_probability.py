"""Deterministic additive approximation for a predicate on complemented bit pairs.

For each independent pair, p = Pr[Y=1] and q = Pr[Z=1]. A valid pair with
Y=0 has mass (1-p)q, and one with Y=1 has mass p(1-q). The sum of their
square roots is at most one by Cauchy–Schwarz. Consequently, at every depth
the sum of square roots of all valid prefix masses is at most one. Keep
prefixes of mass at least epsilon²; there are at most floor(1/epsilon).
Every omitted valid leaf has mass w < epsilon², so all omitted leaves
together weigh at most epsilon * sum(sqrt(w)) <= epsilon.
Multiplying each surviving or omitted leaf by a conditional acceptance
probability in [0, 1] preserves this one-sided bound.
"""

from __future__ import annotations

from collections.abc import Callable, Iterable
from dataclasses import dataclass
from fractions import Fraction
from itertools import product
from math import gcd, prod
from numbers import Rational
from random import Random


@dataclass(frozen=True)
class PairedEstimate:
    probability: Fraction
    peak_prefixes: int
    relation_calls: int


def paired_probability(
    pairs: Iterable[tuple[Fraction | int, Fraction | int]],
    relation: Callable[[int], Fraction | int],
    epsilon: Fraction | int,
) -> PairedEstimate:
    """Lower-approximate E[1{Z = complement(Y)} * relation(Y)] to additive epsilon.

    The integer passed to relation encodes Y in pair order, most significant
    bit first. The empty tuple is encoded by zero. At a given depth all
    weights use a common denominator; its bit length is bounded by the sum
    of the input denominator bit lengths processed so far. Only surviving
    leaves trigger a call to relation, which returns a Boolean or a rational
    conditional acceptance probability in [0, 1]. The final denominator
    also accounts for the denominators returned by those calls.
    """
    epsilon = Fraction(epsilon)
    if not 0 < epsilon <= 1:
        raise ValueError('epsilon must be in (0, 1]')
    eps_num_sq = epsilon.numerator ** 2
    eps_den_sq = epsilon.denominator ** 2
    frontier = [(0, 1)]
    denominator = 1
    peak = 1
    for p, q in pairs:
        p, q = Fraction(p), Fraction(q)
        if not 0 <= p <= 1 or not 0 <= q <= 1:
            raise ValueError('Bernoulli biases must be in [0, 1]')
        if not frontier:
            continue
        zero = (p.denominator - p.numerator) * q.numerator
        one = p.numerator * (q.denominator - q.numerator)
        scale = p.denominator * q.denominator
        divisor = gcd(scale, gcd(zero, one))
        denominator *= scale // divisor
        factors = (zero // divisor, one // divisor)
        cutoff = (eps_num_sq * denominator + eps_den_sq - 1) // eps_den_sq
        children = []
        for prefix, weight in frontier:
            for bit, factor in enumerate(factors):
                child_weight = weight * factor
                if child_weight >= cutoff:
                    children.append((2 * prefix + bit, child_weight))
        frontier = children
        peak = max(peak, len(frontier))
    accepted = 0
    for y, weight in frontier:
        probability = relation(y)
        if not isinstance(probability, Rational) or not 0 <= probability <= 1:
            raise ValueError('terminal acceptance probability must be a rational in [0, 1]')
        accepted += weight * probability
    return PairedEstimate(Fraction(accepted, denominator), peak, len(frontier))


def joint_distribution(pairs):
    """Enumerate the independent, *unconditioned* 2n Bernoulli bits."""
    biases = [Fraction(v) for pair in pairs for v in pair]
    masses = [Fraction(0) for _ in range(1 << len(pairs))]
    for bits in product((0, 1), repeat=len(biases)):
        if any(y == z for y, z in zip(bits[::2], bits[1::2])):
            continue
        y = 0
        for bit in bits[::2]:
            y = 2 * y + bit
        masses[y] += prod(p if bit else 1 - p for bit, p in zip(bits, biases))
    return masses


def check(pairs, relation, epsilon, truth):
    calls = []

    def observe(y):
        calls.append(y)
        return relation(y)

    result = paired_probability(pairs, observe, epsilon)
    assert 0 <= truth - result.probability <= epsilon
    assert len(set(calls)) == len(calls) == result.relation_calls
    assert result.relation_calls <= result.peak_prefixes <= 1 / epsilon
    return result


def check_small(pairs):
    masses = joint_distribution(pairs)
    epsilons = [Fraction(1), Fraction(1, 2), Fraction(1, 5), Fraction(1, 32)]
    for eps in epsilons:
        relations = [lambda y: True, lambda y: False, lambda y: bin(y).count('1') % 2 == 1,
                     lambda y: y % 3 == 1, lambda y: masses[y] < eps**2,
                     lambda y: Fraction(y % 5, 4), lambda y: Fraction(1, 2*y+3)]
        for relation in relations:
            truth = sum(w * relation(y) for y, w in enumerate(masses))
            check(pairs, relation, eps, truth)
    return len(epsilons) * len(relations)


def main():
    half = Fraction(1, 2)
    grid = list(product([0, half, 1], repeat=2))
    small = sum(check_small(pairs) for n in range(3) for pairs in product(grid, repeat=n))
    rng = Random(541817)
    for n in range(3, 6):
        for _ in range(45):
            def bias():
                denominator = rng.randrange(1, 24)
                return Fraction(rng.randrange(denominator + 1), denominator)
            small += check_small([(bias(), bias()) for _ in range(n)])

    # Both constants are sharp. Equality at the cutoff retains all 2^n leaves.
    # Increasing epsilon by 4^-n prunes every leaf and loses nearly epsilon.
    sharp = 0
    for n in range(1, 12):
        pairs = [(half, half)] * n
        mass = Fraction(1, 2**n)
        exact = check(pairs, lambda y: True, mass, mass)
        pruned = check(pairs, lambda y: True, mass + mass**2, mass)
        assert exact.probability == mass and exact.relation_calls == 2**n
        assert pruned.probability == 0 and pruned.relation_calls == 0
        sharp += 2

    eps = Fraction(1, 100)
    n = 4096
    unique = int('01' * (n // 2), 2)
    deterministic = [(i % 2, 1 - i % 2) for i in range(n)]
    found = check(deterministic, lambda y: y == unique, eps, Fraction(1))
    assert found.probability == 1 and found.relation_calls == 1
    zero = check([(0, 0)] + deterministic, lambda y: True, eps, Fraction(0))
    assert zero.probability == 0 and zero.relation_calls == 0
    tail = Fraction(1, 2**24)
    n = 128
    nearly_deterministic = [(1 - tail, tail)] * n
    total = ((1 - tail)**2 + tail**2)**n
    approx = check(nearly_deterministic, lambda y: True, eps, total)
    assert approx.probability == (1 - tail)**(2 * n) < total and approx.relation_calls == 1

    for pairs, invalid_eps in [([], 0), ([], 2), ([(0, 0), (-1, 1)], eps), ([(1, 2)], eps)]:
        try:
            paired_probability(pairs, lambda y: True, invalid_eps)
        except ValueError:
            continue
        raise AssertionError('invalid parameter accepted')
    for invalid in [Fraction(-1, 7), Fraction(9, 8), '1/2']:
        try:
            paired_probability([], lambda y: invalid, eps)
        except ValueError as exc:
            assert 'terminal acceptance probability' in str(exc)
            continue
        raise AssertionError('invalid terminal probability accepted')
    print(f'{small} exact small comparisons; {sharp} sharp-bound comparisons; '
          '3 large comparisons (up to 4097 pairs); 7 invalid inputs rejected')


if __name__ == '__main__':
    main()
