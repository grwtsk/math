"""Factorization-free order recovery from smooth residue-field orders.

The default pass recognizes exactly the stated smoothness condition. Optional
saturation also uses principal prime-power components exposed by earlier
passes. Only the independent finite checks factor the input or its order.
"""

from functools import lru_cache
from math import gcd, lcm, prod
from typing import NamedTuple, Optional

from modular_order_via_pell import multiplication_order


@lru_cache(maxsize=16)
def primes_through(bound):
    sieve = bytearray([1]) * (bound + 1)
    for prime in range(2, bound + 1):
        if sieve[prime]:
            for multiple in range(prime * prime, bound + 1, prime):
                sieve[multiple] = 0
    return tuple(p for p in range(2, bound + 1) if sieve[p])


class Result(NamedTuple):
    order: Optional[int]
    rough_divisor: int
    # Each pair records the supported odd modulus and its residual local order.
    steps: tuple


def strip_known_multiple(modulus, value, multiple, primes):
    if pow(value, multiple, modulus) != 1:
        raise ValueError("the supplied exponent does not kill this value")
    order = multiple
    for p in primes:
        while order % p == 0 and pow(value, order // p, modulus) == 1:
            order //= p
    return order


def recover_order(modulus, base, bound, *, saturate=False):
    """Return a verified order, or an obstruction with a known rough divisor.

    The bit cost is polynomial in the numerical bound and modulus bit length.
    The base can be any integer representative of a unit.
    """
    if modulus < 2 or bound < 2 or gcd(base, modulus) != 1:
        raise ValueError("supply a valid modular unit and a smoothness bound >= 2")
    base %= modulus
    bits = modulus.bit_length()
    primes = primes_through(bound)
    exponent = prod(p**bits for p in primes)
    residual = pow(base, exponent, modulus)
    odd = modulus // (modulus & -modulus)
    accumulated = 1
    steps = []
    while True:
        # Includes odd=1. gcd(1,pow(...,1))=1 even at residual=1.
        supported = gcd(odd, pow(residual - 1, bits, odd))
        local = supported // gcd(supported, residual - 1)
        steps.append((supported, local))
        accumulated *= local
        if supported == odd:
            smooth = strip_known_multiple(modulus, pow(base, accumulated, modulus), exponent, primes)
            return Result(accumulated * smooth, accumulated, tuple(steps))
        if not saturate or local == 1:
            return Result(None, accumulated, tuple(steps))
        residual = pow(residual, local, modulus)


@lru_cache(maxsize=None)
def trial_factors(n):
    """Independent reference for small inputs, outside the order algorithm."""
    factors = {}
    p = 2
    while p * p <= n:
        while n % p == 0:
            factors[p] = factors.get(p, 0) + 1
            n //= p
        p += 1
    if n > 1:
        factors[n] = 1
    return factors


def crt(congruences):
    modulus = prod(m for _, m in congruences)
    base = sum(b * (modulus//m) * pow(modulus//m, -1, m) for b, m in congruences)
    return modulus, base % modulus


def main():
    inputs = successes = saturations = 0
    for modulus in range(2, 181):
        powers = {p: p**e for p, e in trial_factors(modulus).items()}
        for base in range(1, modulus):
            if gcd(base, modulus) != 1:
                continue
            order = multiplication_order(modulus, base)
            local_fields = {p: multiplication_order(p, base) for p in powers}
            local_rings = {p: multiplication_order(q, base) for p, q in powers.items()}
            for bound in (2, 3, 5, 7):
                strict = recover_order(modulus, base, bound)
                saturated = recover_order(modulus, base, bound, saturate=True)
                good_primes = {p for p, r in local_fields.items()
                               if p > 2 and all(q <= bound for q in trial_factors(r))}
                support = prod(powers[p] for p in good_primes)
                assert strict.steps[0][0] == support
                available = all(p <= bound or p in local_rings and local_rings[p] % p**e == 0
                                for p, e in trial_factors(order).items())
                all_supported = all(p == 2 or p in good_primes for p in powers)
                assert strict.order == (order if all_supported else None)
                assert saturated.order == (order if available else None)
                for result in (strict, saturated):
                    assert order % result.rough_divisor == 0
                    assert all(p > bound for p in trial_factors(result.rough_divisor))
                if strict.order is None:
                    assert order > bound
                if saturated.order is None:
                    assert any(p > bound for p in trial_factors(order//saturated.rough_divisor))
                assert len(saturated.steps) <= modulus.bit_length() + 1
                successes += strict.order is not None
                saturations += saturated.order is not None
                inputs += 1

    # An arbitrary large B-rough order does not require its factorization:
    # (1+t)^i = 1+i*t mod t^2, including for composite t.
    t = (1 + (1 << 113) * prod(primes_through(31)))**2
    lifted = recover_order(t*t, 1+t, 31)
    assert (lifted.order, lifted.rough_divisor, lifted.steps) == (t, t, ((t*t, t),))

    # Three successive rough primes. The small-order bound is five, irrespective
    # of the size of the order in the 2-power and 3-power components.
    factors = [(5, 2**19), (4, 3**7), (12, 11**2), (2, 23**2), (2, 47**2)]
    modulus, base = crt(factors)
    one_pass = recover_order(modulus, base, 5)
    many_passes = recover_order(modulus, base, 5, saturate=True)
    assert one_pass.order is None and one_pass.rough_divisor == 11
    assert [d for _, d in many_passes.steps] == [11, 23, 47]
    assert many_passes.order == lcm(2**17, 3**6, 11, 11*23, 23*47)

    # The own component contributes 3, but the other component needs 9.
    incomplete = recover_order(9*19, 4, 2, saturate=True)
    assert incomplete.order is None and incomplete.rough_divisor == 3
    # The two-adic part is killed even for negative representatives.
    assert recover_order(2**100, -1, 2).order == 2
    assert recover_order(3**100, 1, 2).order == 1
    for modulus, base, bound in [(1, 1, 2), (4, 2, 2), (9, 2, 1)]:
        try:
            recover_order(modulus, base, bound)
        except ValueError:
            continue
        raise AssertionError("malformed input accepted")
    print(f"{inputs} exhaustive unit/bound instances, {successes} strict successes and "
          f"{saturations} saturation successes; large rough and three-stage CRT cases passed.")


if __name__ == "__main__":
    main()
