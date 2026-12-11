"""Full formal periods of a binary-coefficient polynomial over GF(2^r).

FrobeniusModule takes an explicitly based binary extension field. Its callbacks
test a candidate additive period or a candidate shift between two formal
polynomials with coefficients in GF(2). The field preprocessing, binary search
and returned basis never enumerate the field; enumeration is confined to main's
independent checks. Integers encode binary polynomials and binary field vectors.
"""

from itertools import product

from formal_shift_spectrum import translate
from frobenius_period_descent import preimage, span
from sparse_shift_coset import FiniteField


def binary_divmod(a, b):
    """Polynomial division in GF(2)[z], with bit i the coefficient of z^i."""
    if not b:
        raise ZeroDivisionError
    quotient = 0
    while a.bit_length() >= b.bit_length():
        j = a.bit_length() - b.bit_length()
        quotient ^= 1 << j
        a ^= b << j
    return quotient, a


def binary_product(a, b):
    result = 0
    while b:
        if b & 1:
            result ^= a
        b >>= 1
        a <<= 1
    return result


def binary_gcd(a, b):
    while b:
        a, b = b, binary_divmod(a, b)[1]
    return a


def squarefree_factors(poly):
    """Berlekamp's fixed algebra splits a squarefree binary polynomial."""
    axes = [1 << j for j in range(poly.bit_length() - 1)]

    def difference(x):
        return binary_divmod(binary_product(x, x), poly)[1] ^ x

    separators = preimage(axes, [], difference)
    factors = [poly]
    for element in separators:
        refined = []
        for factor in factors:
            divisor = binary_gcd(factor, element)
            if divisor not in (1, factor):
                refined.extend((divisor, binary_divmod(factor, divisor)[0]))
            else:
                refined.append(factor)
        factors = refined
    return sorted(factors)


def apply_binary_map(columns, v):
    result = 0
    while v:
        bit = v & -v
        result ^= columns[bit.bit_length() - 1]
        v ^= bit
    return result


def polynomial_action(poly, v, frobenius):
    """Apply poly(Frobenius) to the binary field vector v."""
    result = 0
    while poly:
        if poly & 1:
            result ^= v
        v = frobenius(v)
        poly >>= 1
    return result


def iterates(action, start, length):
    for _ in range(length):
        yield start
        start = action(start)


class FrobeniusModule:
    """Cyclic Frobenius module with one generator chain per primary factor."""

    def __init__(self, field):
        if field.p != 2:
            raise ValueError("the coefficient field must be binary")
        r = field.m
        self.multiplicity = r & -r
        odd_part = r // self.multiplicity
        axes = [1 << j for j in range(r)]
        self._squares = [field.mul(x, x) for x in axes]
        self.chains = {}
        for factor in squarefree_factors((1 << odd_part) ^ 1):
            # Raising a binary polynomial to a power of two dilates exponents.
            primary = sum(1 << (j * self.multiplicity)
                          for j in range(factor.bit_length()) if (factor >> j) & 1)
            component = preimage(axes, [], lambda x: polynomial_action(primary, x, self.square))
            columns = [polynomial_action(factor, x, self.square) for x in axes]
            for seed in component:
                chain = tuple(iterates(lambda x: apply_binary_map(columns, x),
                                       seed, self.multiplicity + 1))
                if chain[-2]:
                    assert chain[-1] == 0
                    self.chains[factor] = chain
                    break
            else:
                raise ArithmeticError("primary component has no cyclic generator")

    def square(self, x):
        return apply_binary_map(self._squares, x)

    def fixed_witnesses(self):
        """Input-independent shifts meeting every nonempty binary-defined coset."""
        return self.chains[0b11]  # z+1 is the unique factor where z−1 is not a unit.

    def period_basis(self, is_period):
        """Return an independent binary period basis and at most two shift candidates."""
        result = []
        candidates = (0,)
        for factor, chain in self.chains.items():
            # The period ideal is (factor^j), so membership is a terminal interval.
            no, yes = -1, self.multiplicity
            while yes - no > 1:
                mid = (yes + no) // 2
                if is_period(chain[mid]):
                    yes = mid
                else:
                    no = mid
            dimension = (self.multiplicity - yes) * (factor.bit_length() - 1)
            result.extend(iterates(self.square, chain[yes], dimension))
            if factor == 0b11 and yes > 0:
                candidates = (0, chain[yes - 1])
        return tuple(result), candidates

    def solve(self, is_period, is_shift):
        """Return the full period basis and a shift witness, or None if none exists."""
        basis, candidates = self.period_basis(is_period)
        return basis, next((s for s in candidates if is_shift(s)), None)


def check_periods(module, images, reference):
    """images[s] is the independent exact output for shift s."""
    requested = []
    answers = {s for s, value in enumerate(images) if value == reference}

    def query(s):
        requested.append(s)
        return s in answers

    basis, candidates = module.period_basis(query)
    assert len(requested) <= len(module.chains) * module.multiplicity.bit_length()
    values = span(basis)
    assert len(set(values)) == len(values) and set(values) == answers
    return basis, candidates


def check_coset(module, basis, candidates, images, target):
    answers = {s for s, value in enumerate(images) if value == target}
    witness = next((s for s in candidates if images[s] == target), None)
    assert (witness is not None) == bool(answers)
    assert any(images[s] == target for s in module.fixed_witnesses()) == bool(answers)
    if witness is not None:
        assert answers == {witness ^ h for h in span(basis)}


def check_linearized(field, module):
    # Every Frobenius-stable subspace occurs: ker A(F) for A a divisor of z^r−1.
    # Identity membership for the formal linearized polynomial changes only the
    # constant term. Compute that constant by field operations independently.
    factors = tuple(module.chains)
    count = 0
    for powers in product(range(module.multiplicity + 1), repeat=len(factors)):
        divisor = 1
        for factor, exponent in zip(factors, powers):
            for _ in range(exponent):
                divisor = binary_product(divisor, factor)
        degrees = [1 << i for i in range(divisor.bit_length()) if (divisor >> i) & 1]
        images = []
        for s in range(field.size):
            value = 0
            for degree in degrees:
                value ^= field.power(s, degree)
            images.append(value)
        basis, candidates = check_periods(module, images, 0)
        assert len(basis) == divisor.bit_length() - 1
        for target in (0, 1):
            check_coset(module, basis, candidates, images, target)
            recovered, witness = module.solve(lambda s: images[s] == 0,
                                              lambda s: images[s] == target)
            assert recovered == basis
            assert (witness is not None) == (target in images)
        count += 1
    return count


def main():
    # For degree 6 both z+1 and z²+z+1 have multiplicity 2. For degree 7
    # there are two distinct irreducible cubic constituents.
    moduli = [(0, 1), (1, 1, 0, 1), (1, 1, 0, 0, 1),
              (1, 1, 0, 0, 0, 0, 1), (1, 1, 0, 0, 0, 0, 0, 1)]
    examples = 0
    pairs = 0
    for modulus in moduli:
        field = FiniteField(2, modulus)
        module = FrobeniusModule(field)
        if field.m == 6:
            assert set(module.chains) == {0b11, 0b111} and module.multiplicity == 2
        if field.m == 7:
            assert set(module.chains) == {0b11, 0b1011, 0b1101}
        examples += check_linearized(field, module)
        polys = [{i: 1 for i in range(4) if (mask >> i) & 1} for mask in range(16)]
        if field.m == 6:
            # (X + X² + X⁴)^3 has a nontrivial non-fixed primary period space.
            cubic = {3: 1, 4: 1, 5: 1, 8: 1, 9: 1, 10: 1, 12: 1}
            polys.extend((cubic, translate(cubic, 1, field)))
            assert len(module.period_basis(lambda s: translate(cubic, s, field) == cubic)[0]) == 2
            # Same field function as zero, with a different *formal* translate.
            polys.append({field.size: 1, 1: 1})
        for f in polys:
            images = [translate(f, s, field) for s in range(field.size)]
            basis, candidates = check_periods(module, images, f)
            for g in polys:
                check_coset(module, basis, candidates, images, g)
                pairs += 1
    print(f"Verified every Frobenius-stable period space in five fields "
          f"({examples} linearized examples), and {pairs} formal source/target pairs.")


if __name__ == "__main__":
    main()
