"""Deterministic heavy-coordinate readout using exact real rational accessors."""

from fractions import Fraction


def select_frame(width, rank, column_width, mass, amplitude, defect_column, budget=None):
    """budget=None uses the exact defect. Otherwise assume op error <=1/32 and ||A'||F<=budget."""
    if budget is None:
        bound = max(1, rank * column_width)
        tau = Fraction(1, 64 * bound)
    else:
        # The fixture uses integer Frobenius upper bounds.
        draws = max(1, 1024 * rank * budget * budget)
        tau = Fraction(1, 256 * max(1, draws * column_width))
    parents = [0]
    for depth in range(1, width + 1):
        children = [2 * p + bit for p in parents for bit in (0, 1)]
        parents = [prefix for prefix in children if mass(depth, prefix) >= tau / 2]
        if not parents:
            break
    result = {}
    for label in parents:
        value = amplitude(label)
        for row, coefficient in defect_column(label):
            result[row] = result.get(row, 0) + value * coefficient
    return sum(v*v for v in result.values()) > 1, len(parents)


def trial(data_bits, endpoint, approximate):
    # One heavy atom and a uniform tail on a disjoint half-register.
    # The two negative ideal vectors are this state and the unused basis state |1>.
    assert data_bits % 2 == 0 and data_bits >= 10
    size = 1 << data_bits
    width = data_bits + 1
    a, b = Fraction(1023, 1025), Fraction(64, 1025)
    assert a*a + b*b == 1 and 2*b < Fraction(1, 4)

    def mass(depth, prefix):
        block = 1 << (width - depth)
        lo = prefix * block
        hi = lo + block
        occupied = max(0, hi - max(lo, size))
        return (a*a if lo == 0 else 0) + b*b * occupied / size

    def amplitude(label):
        if label == 0:
            return a
        return b / (1 << (data_bits // 2)) if label >= size else 0

    def column(label):
        # G flips the phases of 0 and 1 on the Pi side. Add extra small
        # diagonal terms to the oracle approximation on both sides.
        if endpoint and label in (0, 1):
            return [(label, -2)]
        if approximate and 2 <= label < 102:
            return [(label, Fraction(1, 64))]
        return []

    assert mass(0, 0) == 1
    label, retained = select_frame(width, 2, 1, mass, amplitude, column,
                                   budget=3 if approximate else None)
    assert label == endpoint
    if data_bits >= 32:
        assert retained == 1


if __name__ == "__main__":
    for bits in (10, 32, 256):
        for yes in (False, True):
            for rounded in (False, True):
                trial(bits, yes, rounded)
    print("12 exact and perturbed sparse readouts checked through 257 wires")
