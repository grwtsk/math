"""Exact small full-space checks over Z[z]/(z^4+1), with z=exp(i*pi/4)."""

from fractions import Fraction
from functools import lru_cache

from two_point_reflection import gate_permutation, mcx, zero_reflection


ZERO = (0, 0, 0, 0)
ONE = (1, 0, 0, 0)


def add(x, y):
    return tuple(a + b for a, b in zip(x, y))


def scale(x, n):
    return tuple(a * n for a in x)


def product(x, y):
    terms = [0] * 4
    for i, a in enumerate(x):
        for j, b in enumerate(y):
            power = i + j
            terms[power % 4] += a * b if power < 4 else -a * b
    return tuple(terms)


def conjugate(x):
    a, b, c, d = x
    return a, -d, -c, -b


def run(gates, state):
    # Track sparse numerators, postponing the common Hadamard normalization.
    state = dict(state)
    hadamards = 0
    for gate in gates:
        op, *wires = gate
        mask = 1 << wires[-1]
        if op == 'H':
            hadamards += 1
            result = {}
            for lo in {i & ~mask for i in state}:
                x, y = state.get(lo, ZERO), state.get(lo | mask, ZERO)
                plus, minus = add(x, y), add(x, scale(y, -1))
                if plus != ZERO:
                    result[lo] = plus
                if minus != ZERO:
                    result[lo | mask] = minus
            state = result
        elif op == 'T':
            state = {i: (-x[3], x[0], x[1], x[2]) if i & mask else x for i, x in state.items()}
        else:
            state = {gate_permutation(gate, i): x for i, x in state.items()}
    assert hadamards % 2 == 0
    return state, 1 << (hadamards // 2)


def native_words(k, m):
    flags = tuple(range(k))
    scratch, target, tag = range(k + m, k + m + 3)
    flag_h = [('H', f) for f in flags]
    w = flag_h + zero_reflection((*flags, target), tag) + flag_h
    for data in range(k, k + m):
        toggle = ('CCX', 0, data, scratch)
        w.extend([('H', data), toggle, ('T', scratch), toggle, ('H', data)])
    work = tuple(range(scratch + 1))
    invert = [('X', wire) for wire in work]
    perm = invert + mcx(work, tag, target) + invert
    inverse = [g for g in reversed(w) for _ in range(7 if g[0] == 'T' else 1)]
    return w, inverse + perm + w


@lru_cache(maxsize=None)
def data_amplitude(m, ones):
    # Numerator of ((1+z)|0>+(1-z)|1>)^tensor m / 2^m.
    result = ONE
    for i in range(m):
        result = product(result, (1, -1 if i < ones else 1, 0, 0))
    return result


def check(k, m, full):
    w, endpoint = native_words(k, m)
    scratch, target, tag = range(k + m, k + m + 3)
    dim = 1 << (tag + 1)
    flag_size = 1 << k
    w0 = {}
    for i in range(dim):
        if i & ((1 << target) | (1 << scratch)):
            continue
        flags = i % flag_size
        data = (i >> k) % (1 << m)
        if flags & 1:
            value = scale(data_amplitude(m, bin(data).count("1")), -2)
        elif data == 0:
            value = scale(ONE, ((flag_size if flags == 0 else 0) - 2) * (1 << m))
        else:
            continue
        if value != ZERO:
            w0[i] = scale(value, -1 if i & (1 << tag) else 1)
    denom = flag_size * (1 << m)
    initial = {0: ONE, 1 << tag: scale(ONE, -1)}  # sqrt(2) times v_0
    v1 = {i | (1 << target): x for i, x in initial.items()}
    for source, expected, divisor in [(initial, w0, denom), (v1, v1, 1)]:
        actual, normalization = run(w, source)
        assert actual.keys() == expected.keys()
        assert all(scale(x, divisor) == scale(expected[i], normalization) for i, x in actual.items())
    squared = ZERO
    for i, x in w0.items():
        if i & 1:
            squared = add(squared, product(x, conjugate(x)))
    assert scale(squared, flag_size) == scale(ONE, 4 * denom ** 2)
    overlap = Fraction(w0[0][0], denom)
    assert overlap == 1 - Fraction(2, flag_size)
    if k == 10:
        assert 4 * (1 - overlap ** 2) == Fraction(1023, 256 ** 2) < Fraction(1, 16)

    if full:
        for j in range(dim):
            actual, normalization = run(endpoint, {j: ONE})
            for i in range(dim):
                diagonal = denom ** 2 if i == j else 0
                tag_term = v1.get(i, ZERO)[0] * v1.get(j, ZERO)[0] * denom ** 2
                outer = product(w0.get(i, ZERO), conjugate(w0.get(j, ZERO)))
                expected = add(scale(ONE, diagonal - tag_term), scale(outer, -1))
                assert scale(actual.get(i, ZERO), denom ** 2) == scale(expected, normalization)
    return dim ** 2 if full else 0


if __name__ == '__main__':
    entries = sum(check(k, m, full) for k, m, full in [(2, 1, True), (2, 2, True), (10, 2, False)])
    print(f'Checked {entries} exact endpoint entries and both distinguished vectors at three widths.')
