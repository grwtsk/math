"""Nonadaptive coefficient coordinates for the translation orbit of a sparse polynomial.

The questions depend only on the reference polynomial. A question requests
one prime-field digit of one original monomial coefficient of the target.
"""

from dataclasses import dataclass
from itertools import product
from math import comb

from sparse_shift_coset import (
    Echelon, FiniteField, ShiftCoset, _expand_small, _lift_terms, _points,
    _solve, combine_vectors, degree_witness_rows,
)


@dataclass(frozen=True)
class Question:
    powers: tuple
    coordinate: int


@dataclass
class Layer:
    directions: tuple
    questions: list
    digit_monomials: list
    matrix: list


def one_coefficient(field, terms, point, monomial):
    """Compute a coefficient of one sparse digit polynomial translated by point."""
    out = 0
    for original, coefficient in terms:
        value = coefficient
        for a, b, u in zip(original, monomial, point):
            if b > a:
                value = 0
                break
            value = field.mul(value, comb(a, b) % field.p)
            value = field.mul(value, field.power(u, a - b))
        out = field.add(out, value)
    return out


class TranslationCoordinates:
    """Parts of a translate sufficient to recover its shift modulo all periods."""

    def __init__(self, field, n, reference):
        if n < 0:
            raise ValueError("n must be nonnegative")
        self.field = field
        self.zero = (0,) * n
        self.positions, (self.terms, _) = _lift_terms(reference, {}, n, field)
        self.layers = []
        prime = FiniteField(field.p)
        directions = [tuple(field.p**j if i == axis else 0 for i in range(n))
                      for axis in range(n) for j in range(field.m)]
        maximum = max((sum(d) for d, _ in self.terms), default=0)
        for degree in range(maximum, -1, -1):
            if not directions:
                break
            blocks = [(self.terms, h) for h in directions] + [(self.terms, self.zero)]
            independent = Echelon(prime)
            layer = Layer(tuple(directions), [], [], [])
            for monomial, values in degree_witness_rows(field, self.positions, blocks, degree):
                differences = [field.add(x, field.neg(values[-1])) for x in values[:-1]]
                rows = zip(*(field.coordinates(d) for d in differences))
                for coordinate, row in enumerate(rows):
                    if not independent.insert(row):
                        continue
                    powers = [0] * n
                    for (axis, j), digit in zip(self.positions, monomial):
                        powers[axis] += digit * field.p**j
                    layer.questions.append(Question(tuple(powers), coordinate))
                    layer.digit_monomials.append(monomial)
                    layer.matrix.append(row)
            if layer.questions:
                self.layers.append(layer)
                homogeneous = {i: row + [0] for i, row in independent.rows.items()}
                _, kernel = _solve(homogeneous, len(directions), field.p)
                directions = [combine_vectors(field, self.zero, x, directions) for x in kernel]
        self.periods = tuple(directions)
        self.questions = tuple(q for layer in self.layers for q in layer.questions)

    def decode(self, answers):
        """Return the unique shift coset consistent with these digits on the orbit."""
        answers = tuple(answers)
        p = self.field.p
        if len(answers) != len(self.questions) or any(type(d) is not int or not 0 <= d < p
                                                      for d in answers):
            raise ValueError("supply one canonical prime-field digit per question")
        prime = FiniteField(p)
        offset = self.zero
        index = 0
        for layer in self.layers:
            point = [self.field.power(offset[i], p**(j % self.field.m)) for i, j in self.positions]
            equations = Echelon(prime)
            for question, monomial, row in zip(layer.questions, layer.digit_monomials, layer.matrix):
                value = one_coefficient(self.field, self.terms, point, monomial)
                current = self.field.coordinates(value)[question.coordinate]
                equations.insert([*row, (current - answers[index]) % p])
                index += 1
            step, _ = _solve(equations.rows, len(layer.directions), p)
            offset = combine_vectors(self.field, offset, step, layer.directions)
        return ShiftCoset(offset, self.periods)


def check_case(field, n, f):
    coords = TranslationCoordinates(field, n, f)
    assert len(coords.questions) == n*field.m - len(coords.periods)
    observed = {}
    for shift in product(range(field.size), repeat=n):
        g = _expand_small(field, f, shift)
        digits = tuple(field.coordinates(g.get(q.powers, 0))[q.coordinate] for q in coords.questions)
        observed.setdefault(digits, set()).add(shift)
    assert len(observed) == field.p**len(coords.questions)
    for digits, expected_shifts in observed.items():
        assert _points(field, coords.decode(digits)) == expected_shifts
    return len(observed)


def check_evaluation_readout():
    # f = X0 X1 + X2 X3 is bent and has no nonzero period. Query only the
    # unknown shifted Boolean truth table, with ANF coefficients from subcubes.
    n = 4
    f = {(1, 1, 0, 0): 1, (0, 0, 1, 1): 1}
    key = TranslationCoordinates(FiniteField(2), n, f)
    for hidden in product(range(2), repeat=n):
        def target(x):
            y = [a ^ b for a, b in zip(x, hidden)]
            return (y[0] & y[1]) ^ (y[2] & y[3])

        answers = []
        for q in key.questions:
            terms = (target(x) for x in product(*(range(e+1) for e in q.powers)))
            answers.append(sum(terms) % 2)
        assert key.decode(answers) == ShiftCoset(hidden, ())
    return 2**n


if __name__ == "__main__":
    fields = [FiniteField(2), FiniteField(3), FiniteField(2, (1, 1, 1)), FiniteField(3, (1, 0, 1))]
    cases = 0
    signatures = 0
    for field in fields:
        for f in [{}, {(0, 0): 1}, {(3, 1): 1, (0, 3): 1},
                  {(field.p, 0): 1, (1, 0): field.neg(1)},
                  {(1, 1): 1, (2, 1): field.size-1, (1, 3): 1}]:
            signatures += check_case(field, 2, f)
            cases += 1
    # A huge formal exponent can encode Frobenius even in one digit position.
    gf4 = FiniteField(2, (1, 1, 1))
    high = TranslationCoordinates(gf4, 1, {(2**4097,): 1})
    assert all(q.powers == (0,) for q in high.questions)
    for a in range(gf4.size):
        coefficient = gf4.coordinates(gf4.power(a, 2))
        assert high.decode([coefficient[q.coordinate] for q in high.questions]).offset == (a,)
    bent = check_evaluation_readout()
    print(f"Verified {signatures} coordinate strings across {cases} translation orbits, "
          f"four high-exponent shifts and {bent} bent-function shifts.")
