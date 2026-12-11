"""Exact weight counts modulo eight of the kernel of a binary parity-check matrix.

Each nonnegative integer is one column, with bit j the entry in row j. A binary
tree has pairs as internal nodes and coordinate indices as leaves. The empty
matrix uses tree None. Run this file to compare with exhaustive codeword counts.
"""

from itertools import product
from math import comb
from random import Random
from typing import NamedTuple

from simon_polynomial_periods import basis


class BranchCounts(NamedTuple):
    residues: tuple         # Entry r counts words with weight r modulo eight.
    width: int              # Largest cut rank without the +1 convention.
    max_syndromes: int      # Largest number of syndromes stored at one node.


def _postorder(tree, length):
    """Flatten the supplied tree and verify its leaves cover all coordinates."""
    nodes = []
    completed = []
    leaves = set()
    active = set()
    stack = [(tree, False)]
    while stack:
        node, closing = stack.pop()
        if closing:
            active.remove(id(node))
            right = completed.pop()
            left = completed.pop()
            nodes.append((left, right))
        elif type(node) is int:
            if not 0 <= node < length or node in leaves:
                raise ValueError("each coordinate must occur exactly once")
            leaves.add(node)
            nodes.append(node)
        else:
            if not isinstance(node, (tuple, list)) or len(node) != 2 or id(node) in active:
                raise ValueError("an internal node must have two children in a finite tree")
            active.add(id(node))
            stack.extend(((node, True), (node[1], False), (node[0], False)))
            continue
        completed.append(len(nodes) - 1)
    if len(leaves) != length:
        raise ValueError("tree does not cover all coordinates")
    return nodes


def _in_span(syndrome, rows):
    """The shared basis routine returns rows in increasing leading-bit order."""
    for row in reversed(rows):
        if syndrome == 0:
            return True
        if syndrome & (1 << (row.bit_length() - 1)):
            syndrome ^= row
    return syndrome == 0


def _merge_counts(left, right, outside):
    table = {}
    for s, left_counts in left.items():
        for t, right_counts in right.items():
            combined = s ^ t
            if not _in_span(combined, outside):
                continue
            if combined not in table:
                table[combined] = [0] * 8
            counts = table[combined]
            for i, a in enumerate(left_counts):
                if a:
                    for j, b in enumerate(right_counts):
                        counts[(i + j) % 8] += a * b
    return table


def branch_counts(columns, tree):
    """Return eight exact counts and two width diagnostics for the given tree.

    For a cut with coordinate set A, a syndrome already produced by A is
    extendable precisely when it lies in the span of the complement's columns.
    We test that by elimination and never list either entire side's span.
    """
    columns = tuple(columns)
    if any(type(c) is not int or c < 0 for c in columns):
        raise ValueError("columns must be nonnegative binary masks")
    if not columns and tree is None:
        return BranchCounts((1, 0, 0, 0, 0, 0, 0, 0), 0, 1)
    nodes = _postorder(tree, len(columns))
    inside = []
    for node in nodes:
        if type(node) is int:
            col = columns[node]
            inside.append([col] if col else [])
        else:
            left, right = node
            inside.append(basis(inside[left] + inside[right]))
    total_rank = len(inside[-1])

    outside = [None] * len(nodes)
    outside[-1] = []
    for i in reversed(range(len(nodes))):
        node = nodes[i]
        if type(node) is not int:
            left, right = node
            outside[left] = basis(outside[i] + inside[right])
            outside[right] = basis(outside[i] + inside[left])

    tables = {}
    width = 0
    max_syndromes = 0
    for i, node in enumerate(nodes):
        cut_rank = len(inside[i]) + len(outside[i]) - total_rank
        width = max(width, cut_rank)
        if type(node) is int:
            table = {0: [1, 0, 0, 0, 0, 0, 0, 0]}
            col = columns[node]
            if _in_span(col, outside[i]):
                if col not in table:
                    table[col] = [0] * 8
                table[col][1] += 1
        else:
            left, right = node
            table = _merge_counts(tables.pop(left), tables.pop(right), outside[i])
        max_syndromes = max(max_syndromes, len(table))
        tables[i] = table
    return BranchCounts(tuple(tables[len(nodes) - 1][0]), width, max_syndromes)


def _balanced(leaves):
    if len(leaves) == 1:
        return leaves[0]
    mid = len(leaves) // 2
    return _balanced(leaves[:mid]), _balanced(leaves[mid:])


def _exhaustive(columns):
    counts = [0] * 8
    for bits in product((0, 1), repeat=len(columns)):
        syndrome = 0
        for b, col in zip(bits, columns):
            if b:
                syndrome ^= col
        if syndrome == 0:
            counts[sum(bits) % 8] += 1
    return tuple(counts)


def _check_small(columns, rng):
    expected = _exhaustive(columns)
    coords = list(range(len(columns)))
    first = _balanced(coords)
    rng.shuffle(coords)
    second = coords[0]
    for i in coords[1:]:
        second = (second, i)
    for tree in (first, second):
        result = branch_counts(columns, tree)
        assert result.residues == expected
        assert result.max_syndromes == 1 << result.width


def main():
    rng = Random(17732)
    cases = 0
    for length in range(1, 5):
        for columns in product(range(4), repeat=length):
            _check_small(columns, rng)
            cases += 1
    for length in range(5, 11):
        for _ in range(30):
            columns = [rng.randrange(1 << rng.randrange(1, 6)) for _ in range(length)]
            _check_small(columns, rng)
            cases += 1

    # A zero column allows a single one. An independent column forces a zero.
    empty = (1, 0, 0, 0, 0, 0, 0, 0)
    assert branch_counts([], None) == BranchCounts(empty, 0, 1)
    assert branch_counts([1], 0) == BranchCounts(empty, 0, 1)
    assert branch_counts([0], 0) == BranchCounts((1, 1, 0, 0, 0, 0, 0, 0), 0, 1)

    # Each pair enforces equality. The root has rank 256 but no node needs
    # more than two syndromes. Independent pairs contribute (1 + z^2)^256.
    rank = 256
    columns = [1 << j for j in range(rank) for _ in range(2)]
    tree = _balanced([(2 * j, 2 * j + 1) for j in range(rank)])
    expected = [0] * 8
    for j in range(rank + 1):
        expected[2 * j % 8] += comb(rank, j)
    assert branch_counts(columns, tree) == BranchCounts(tuple(expected), 1, 2)

    cycle = [0, None]
    cycle[1] = cycle
    for bad_tree in ((0, 0), 0, (0, 2), (0, 1, 2), cycle):
        try:
            branch_counts([1, 2], bad_tree)
        except ValueError:
            continue
        raise AssertionError("invalid coordinate tree was accepted")
    print(f"Verified {cases} small matrices on two tree layouts each, empty/loop/coloop "
          f"cases, and {2*rank} columns of rank {rank} at width one (two syndromes).")


if __name__ == "__main__":
    main()
