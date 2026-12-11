"""Check the finite identities underlying the succinct coefficient reductions."""

from collections import Counter
from itertools import product
from random import Random


def subset_sum_instance(n, clauses):
    """Use decimal columns; clause occurrences are counted with multiplicity."""
    choices = []
    for variable in range(1, n + 1):
        for literal in (variable, -variable):
            clause_digits = sum(clause.count(literal) * 10 ** (n + j)
                                for j, clause in enumerate(clauses))
            choices.append(10 ** (variable - 1) + clause_digits)
    for j in range(len(clauses)):
        unit = 10 ** (n + j)
        choices.extend((unit, 2 * unit))
    target = sum(10 ** j for j in range(n)) + sum(4 * 10 ** (n + j)
                                                  for j in range(len(clauses)))
    return choices, target


def subset_counts(weights):
    counts = Counter({0: 1})
    for a in weights:
        counts += Counter({e + a: count for e, count in counts.items()})
    return counts


def check_digit_query(counts, target):
    # Explicit finite support models the coefficient array in characteristic two.
    support = {i for i, c in counts.items() if c % 2}
    power = 1 << (max(counts) + target + 1).bit_length()
    shift = power - 1 - target
    shifted = {i + shift for i in support}
    polynomial = shifted ^ {i + 1 for i in shifted}
    assert max(polynomial) < 2 * power
    # On digit inputs 1,...,1,0 a monomial survives iff its high bit is zero.
    digit_value = sum(1 for i in polynomial if not i & power) % 2
    isolated = {i + power - target for i in support}
    assert digit_value == (power in isolated) == (counts[target] % 2)
    return min(polynomial), max(polynomial), digit_value


def check_formula(n, clauses):
    def satisfied(x):
        return int(all(any(bool((x >> (abs(lit) - 1)) & 1) == (lit > 0)
                           for lit in clause) for clause in clauses))

    table = [satisfied(x) for x in range(1 << n)]
    weights, target = subset_sum_instance(n, clauses)
    counts = subset_counts(weights)
    assert counts[target] == sum(table)
    _, _, digit_value = check_digit_query(counts, target)
    differences = table.copy()
    for i in range(n):
        differences = [value ^ differences[x ^ (1 << i)]
                       for x, value in enumerate(differences)]
    assert differences == [digit_value] * len(table)
    orbit_product = 1
    for value in table:
        orbit_product *= 1 ^ value
    assert orbit_product == (sum(table) == 0)


def main():
    rng = Random(31337)
    cases = 0
    for n in range(1, 4):
        literals = tuple(s * i for i in range(1, n + 1) for s in (1, -1))
        clauses = list(product(literals, repeat=3))
        for clause in clauses:
            check_formula(n, (clause,))
            cases += 1
        for _ in range(30):
            check_formula(n, tuple(rng.choice(clauses) for _ in range(3)))
            cases += 1
        # Include the empty conjunction, an empty clause and an unsatisfiable pair.
        for formula in ((), ((),), ((1,), (-1,))):
            check_formula(n, formula)
            cases += 1
    a = check_digit_query(subset_counts([1, 4]), 1)
    b = check_digit_query(subset_counts([2, 3]), 1)
    assert a[:2] == b[:2] and a[2] != b[2]
    # The two sparse high-order queries have 4,097-bit indices.
    hi = 1 << 4096
    for target in (hi, hi + 1):
        check_digit_query(subset_counts([1, hi, hi + 1]), target)
    print(f"{cases} CNFs passed exact subset counts, digit queries, finite differences "
          "and orbit products; degree/valuation counterexample and two large indices passed")


if __name__ == "__main__":
    main()
