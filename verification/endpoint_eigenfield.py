"""Exact reconstruction of a reduced dyadic numerator from its quadratic eigenfield.

The input to recover_numerator is L and the promised positive squarefree d
of Q(sqrt(-d)), where 2^(2L) - b^2 = d*c^2 for an odd 0 < b < 2^L.
Only the small exhaustive fixture factors integers to generate its inputs.
"""


def even_root(d, modulus):
    """Lift the even root of w²-w+(1+d)/4 from mod 2 to mod 2^v."""
    constant = (1 + d) // 4
    root, power = 0, 2
    while power < modulus:
        value = root * root - root + constant
        if value % (2 * power):
            root += power
        power *= 2
    assert (root * root - root + constant) % modulus == 0
    return root


def shortest_vector(first, second, d):
    """Gauss reduction in the integral binary metric diag(1,d)."""
    def inner(left, right):
        return left[0] * right[0] + d * left[1] * right[1]

    while True:
        if inner(second, second) < inner(first, first):
            first, second = second, first
        norm = inner(first, first)
        cross = inner(first, second)
        if abs(2 * cross) <= norm:
            return first
        # Closest integer to cross/norm, rounding exact ties upward.
        quotient = (2 * cross + norm) // (2 * norm)
        second = (second[0] - quotient * first[0], second[1] - quotient * first[1])


def recover_numerator(length, d):
    """Recover b using Hensel lifting and a shortest vector, without factoring d."""
    assert length >= 2 and d > 0 and d % 8 == 7
    modulus = 1 << (2 * length - 2)
    root = even_root(d, modulus)
    # (a,y)=(D,0),(-r,1) generate the kernel of a+r*y mod D.
    # In coordinates (2a+y,y), four times the element norm is x²+d*y².
    x, y = shortest_vector((2 * modulus, 0), (1 - 2 * root, 1), d)
    assert x * x + d * y * y == 4 * modulus
    assert x % 2 and y % 2
    return abs(x)


def squarefree_part(value):
    """Trial division for generating small independent reference fields."""
    result, factor = 1, 3
    while factor * factor <= value:
        odd_exponent = False
        while value % factor == 0:
            value //= factor
            odd_exponent = not odd_exponent
        if odd_exponent:
            result *= factor
        factor += 2
    return result * value


def check_small_fields(max_length):
    total = 0
    for length in range(2, max_length + 1):
        scale = 1 << length
        fields = set()
        for b in range(1, scale, 2):
            # These two odd factors are coprime because their sum is 2*scale.
            d = squarefree_part(scale - b) * squarefree_part(scale + b)
            assert d not in fields
            fields.add(d)
            assert recover_numerator(length, d) == b
            total += 1
    return total


def check_large_fields():
    # omega=(1+sqrt(-7))/2 has trace 1 and norm 2. Thus the trace
    # of omega^j satisfies this recurrence for arbitrarily large j.
    lengths = (32, 128, 512)
    for length in lengths:
        previous, trace = 2, 1
        for _ in range(2, 2 * length - 1):
            previous, trace = trace, trace - 2 * previous
        assert recover_numerator(length, 7) == abs(trace)
    return lengths


if __name__ == "__main__":
    print(f"Recovered {check_small_fields(14)} numerators for L=2 through 14.")
    print(f"Recovered the independent traces for d=7 at L={check_large_fields()}.")
