"""Finite checks for AcceptanceSeparatorCalibration.md."""

from collections import Counter
from itertools import combinations, product


def rising_edge(label, left, right):
    assert not label(left) and label(right)
    while right - left > 1:
        mid = (left + right) // 2
        if label(mid):
            right = mid
        else:
            left = mid
    return right


def exhaustive_small_tables(denominator):
    limit = denominator // 16
    lo, hi = denominator // 4, 3 * denominator // 4
    free = range(denominator // 3 + 1, (2 * denominator + 2) // 3)
    table_count = 0
    for middle in product((False, True), repeat=len(free)):
        table = [3 * k >= 2 * denominator for k in range(denominator + 1)]
        table[free.start:free.stop] = middle
        edge = rising_edge(table.__getitem__, lo, hi)
        assert not table[edge - 1] and table[edge]
        first = next(k for k in range(lo, hi + 1) if table[k])
        for count in range(limit + 1):
            shifted = next(k for k in range(lo, hi + 1) if table[k + count])
            assert first - shifted == count
            for target in range(limit + 1):
                witness = any(table[z] != table[z - target + count] for z in range(lo, hi + 1))
                assert witness == (count != target)
        table_count += 1
    return table_count


def recover_with_few_edges(denominator, edge_bound, witness_space, query_shifted):
    lo, hi = denominator // 4, 3 * denominator // 4
    indices = range(edge_bound ** 2 + 1)
    offsets = [rising_edge(lambda k: query_shifted(k, j), lo, hi) for j in indices]
    slopes = set()
    for i, j in combinations(indices, 2):
        slope, rem = divmod(offsets[i] - offsets[j], j - i)
        if rem == 0 and 0 <= slope <= witness_space:
            slopes.add(slope)
    answers = []
    for slope in slopes:
        intercepts = Counter(k + j * slope for j, k in enumerate(offsets))
        if max(intercepts.values()) > edge_bound:
            answers.append(slope)
    assert len(answers) == 1
    return answers[0], offsets


def check_block_and_slope():
    witness_space, denominator = 8, 2048
    edge_bound = 3
    assert (edge_bound ** 2 + 1) * witness_space <= denominator // 16
    first, center, last = denominator // 2, denominator // 2 + 11, 2 * denominator // 3
    table = [first <= z < first + 4 or center <= z < center + 7 or last <= z
             for z in range(denominator + 1)]
    assert sum(table[i] and not table[i - 1] for i in range(1, denominator + 1)) == edge_bound
    cases = 0
    max_encountered = 0
    for mask in range(1 << witness_space):
        count = bin(mask).count("1")

        def query_shifted(k, j):
            # Evaluate the disjoint-block circuit directly on its variable part.
            assert k + j * witness_space <= denominator
            hits = sum((mask >> (u % witness_space)) & 1 for u in range(j * witness_space))
            return table[k + hits]

        result, offsets = recover_with_few_edges(denominator, edge_bound, witness_space, query_shifted)
        assert result == count
        max_encountered = max(max_encountered, len({k + j * count for j, k in enumerate(offsets)}))
        cases += 1
    assert max_encountered > 1
    return cases, max_encountered


if __name__ == "__main__":
    tables = sum(exhaustive_small_tables(d) for d in (16, 32))
    formulas, distinct = check_block_and_slope()
    print(f"{tables} separator tables; {formulas} Boolean functions; up to {distinct} distinct edges encountered")
