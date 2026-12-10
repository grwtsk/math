"""Exact finite checks for the initialized-workspace and mixed-workspace readouts."""

from fractions import Fraction
from itertools import product


def dot(x, y):
    return sum(a * b for a, b in zip(x, y))


def check_copy_uncompute():
    # Columns of a rational work-qubit unitary. Tracking the input and output
    # work indices separately makes the final multiplication its transpose.
    amplitudes = ((Fraction(4, 5), Fraction(-3, 5)),
                  (Fraction(3, 5), Fraction(4, 5)))
    for work, target in product(range(2), repeat=2):
        final = {}
        for output_work, output_target in product(range(2), repeat=2):
            final[output_work, output_target] = sum(
                amplitudes[answer][work] * amplitudes[answer][output_work]
                for answer in range(2) if (answer ^ target) == output_target
            )
        assert sum(a * a for a in final.values()) == 1
        if work == 0:
            p_correct = amplitudes[0][0] ** 2
            assert final[0, target] == p_correct
            assert final[0, target] ** 2 == p_correct ** 2
    # A target in the minus state gives a factor of two on the wrong answer.
    work_after_phase = (amplitudes[0][0], -amplitudes[1][0])
    uncomputed = tuple(dot(column, work_after_phase) for column in zip(*amplitudes))
    assert (uncomputed[0] - 1) ** 2 + uncomputed[1] ** 2 == 4 * amplitudes[1][0] ** 2


def phase(which, address, low_width):
    high = address >> low_width
    marked = address % (1 << low_width) == 0
    return -1 if high ^ (which and marked) else 1


def check_mixed_budget(m, k):
    low_width = m - 1
    dirty_width = m - k
    count = 1 << dirty_width
    checked = 0
    for which in (0, 1):
        successes = [Fraction(0) for _ in range(count + 1)]
        for high, dirty in product(range(2), range(count)):
            original = (high << low_width) | dirty
            relative_phase = 1
            for q in range(count + 1):
                if dirty < q:
                    observed = int(relative_phase == -1)
                    successes[q] += int(observed == which)
                else:
                    assert relative_phase == 1
                    successes[q] += Fraction(1, 2)
                if q < count:
                    shifted = original ^ q
                    relative_phase *= phase(which, shifted, low_width) * phase(0, shifted, low_width)
        for q, successes_q in enumerate(successes):
            assert successes_q / (2 * count) == (1 + Fraction(q, count)) / 2
            checked += 1
    return checked


def matching_actions(dimension, edge_limit):
    """Basis permutations realizable by a reflection with edge_limit negative signs."""
    def generate(indices, remaining):
        if not indices:
            yield ()
            return
        first, rest = indices[0], indices[1:]
        yield from generate(rest, remaining)
        if remaining:
            for i, other in enumerate(rest):
                for pairs in generate(rest[:i] + rest[i + 1:], remaining - 1):
                    yield ((first, other),) + pairs

    for pairs in generate(tuple(range(dimension)), edge_limit):
        permutation = list(range(dimension))
        for left, right in pairs:
            permutation[left], permutation[right] = right, left
        yield tuple(permutation)


def check_spectral_formula():
    cases = 0
    for dimension in range(1, 7):
        for small_eigenspace in range(dimension // 2 + 1):
            moves = tuple(matching_actions(dimension, small_eigenspace))
            for weights in (tuple(range(dimension, 0, -1)),
                            tuple(int(i < (dimension + 1) // 2) for i in range(dimension)),
                            tuple(1 for _ in range(dimension))):
                reachable = {weights}
                for queries in range(4):
                    best_twice_distance = max(sum(abs(x - y) for x, y in zip(state, weights))
                                              for state in reachable)
                    pairs = min(queries * small_eigenspace, dimension // 2)
                    assert best_twice_distance == 2 * sum(
                        weights[i] - weights[-i - 1] for i in range(pairs)
                    )
                    cases += 1
                    if queries < 3:
                        reachable = {tuple(state[i] for i in move) for state in reachable for move in moves}
    return cases


if __name__ == "__main__":
    check_copy_uncompute()
    cases = sum(check_mixed_budget(m, k) for m in range(1, 8) for k in range(1, m + 1))
    print(f"Rational copy-uncompute checks passed. Verified {cases} mixed-workspace success probabilities.")
    print(f"Verified {check_spectral_formula()} query budgets and spectra by enumerating basis permutations.")
