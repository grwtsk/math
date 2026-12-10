"""Exact finite checks for the cubic pivot rule and its affine direction search."""

from itertools import combinations
from random import Random


def bits(mask):
    """Yield single-bit masks in increasing order."""
    while mask:
        bit = mask & -mask
        yield bit
        mask ^= bit


def parity(mask):
    return bin(mask).count("1") % 2


def toggle(terms, term):
    if term in terms:
        terms.remove(term)
    else:
        terms.add(term)


def affine_direction(active, terms):
    """Find a nonzero direction in the kernel of the third derivative."""
    rows = {}
    for term in terms:
        if bin(term).count("1") == 3:
            for bit in bits(term):
                pair = term ^ bit
                rows[pair] = rows.get(pair, 0) ^ bit
    pivots = {}
    for row in rows.values():
        while row:
            pivot = 1 << (row.bit_length() - 1)
            if pivot not in pivots:
                pivots[pivot] = row
                break
            row ^= pivots[pivot]
    free = active & ~sum(pivots)
    if not free:
        return 0
    solution = free & -free
    for pivot, row in sorted(pivots.items()):
        if parity(row & solution):
            solution |= pivot
    return solution


def align(terms, direction, source):
    """Change coordinates so the source axis acts by the requested shift."""
    for target in bits(direction ^ source):
        # Substitute x_target + x_source for x_target in all old monomials.
        extra = [(term ^ target) | source for term in terms if term & target]
        for term in extra:
            toggle(terms, term)
    return terms


def eliminate(terms, active):
    """Return (residual terms, active bits, pair steps, free steps), or None for zero."""
    terms = set(terms)
    pairs = free = 0
    while active:
        direction = affine_direction(active, terms)
        if not direction:
            break
        source = direction & -direction
        align(terms, direction, source)
        cofactor = {term ^ source for term in terms if term & source}
        assert all(bin(term).count("1") <= 1 for term in cofactor)
        terms = {term for term in terms if not term & source}
        active ^= source
        variables = sum(cofactor)
        if not variables:
            if 0 in cofactor:
                return None
            free += 1
            continue

        pivot = variables & -variables
        residual = set()
        for term in terms:
            if not term & pivot:
                toggle(residual, term)
                continue
            factor = term ^ pivot
            if 0 in cofactor:
                toggle(residual, factor)
            for bit in bits(variables ^ pivot):
                toggle(residual, factor | bit)
        terms = residual
        active ^= pivot
        pairs += 1
    return terms, active, pairs, free


def sign(terms, x):
    return -1 if sum((term & x) == term for term in terms) % 2 else 1


def direct_gap(terms, active):
    x = active
    total = sign(terms, x)
    while x:
        x = (x - 1) & active
        total += sign(terms, x)
    return total


def check(terms, width):
    active = (1 << width) - 1
    expected = direct_gap(terms, active)
    reduced = eliminate(terms, active)
    if reduced is None:
        assert expected == 0
        return
    residual, remaining, pairs, free = reduced
    assert bin(remaining).count("1") == width - 2 * pairs - free
    assert direct_gap(residual, remaining) << (pairs + free) == expected
    # Any direction left at termination must have a nonaffine difference.
    for direction in range(1, 1 << width):
        if direction & ~remaining:
            continue
        def derivative(x):
            return sign(residual, x) * sign(residual, x ^ direction)
        affine_constant = derivative(0)
        negative_slopes = sum(bit for bit in bits(remaining) if derivative(bit) != affine_constant)
        assert any(derivative(x) != affine_constant * (-1) ** parity(negative_slopes & x)
                   for x in range(1 << width) if not x & ~remaining)


def main():
    monomials = [i for i in range(8)]
    for subset in range(1 << len(monomials)):
        check({term for index, term in enumerate(monomials) if subset >> index & 1}, 3)

    rng = Random(13084)
    for width in range(4, 8):
        monomials = [sum(c) for degree in range(4)
                     for c in combinations(bits((1 << width) - 1), degree)]
        for _ in range(50):
            check({term for term in monomials if rng.randrange(4) == 0}, width)

    # Encode an HH insertion as y*(x+z). This scheduled equality gives twice
    # the old gap, even when both sides of the split enter cubic monomials.
    for left in range(16):
        for right in range(16):
            old = {term for term in range(4) if left >> term & 1}
            tail = {term << 1 for term in range(4) if right >> term & 1}
            old_gap = direct_gap(old ^ tail, 7)
            split = {(term ^ 2) | 8 if term & 2 else term for term in tail}
            new = old ^ split ^ {16 | 2, 16 | 8}
            assert direct_gap(new, 31) == 2 * old_gap
    # Split the shared bit in two nonidentical cubic terms.
    assert direct_gap({7, 8 | 16 | 32, 64 | 1, 64 | 32}, 127) == 2 * direct_gap({7, 25}, 31)
    hidden = {1 | 4 | 8, 2 | 4 | 8}  # (x0+x1)*x2*x3
    assert affine_direction(15, hidden) == 3
    check(hidden, 4)
    print("457 exact gap/remainder checks and 257 Hadamard-pair scaling checks passed.")


if __name__ == "__main__":
    main()
