"""Independent exact-integer reference replay, NOT a Lean proof.

Exhaust all addressed gate words on one qubit through length four and on
two qubits through length three, every basis input and both selected bits.
Replicates CircuitSource.stepPath. No floating-point or third-party package.
"""
from collections import defaultdict, Counter
from itertools import product


def step(g, paths):
    name, q, *rest = g
    out = []
    for x, j in paths:
        b = (x >> q) & 1
        if name == "H":
            out.extend(((x & ~(1 << q), j),
                        (x | (1 << q), (j + 4*b) % 8)))
        elif name == "X":
            out.append((x ^ (1 << q), j))
        elif name == "Y":
            out.append((x ^ (1 << q), (j + (6 if b else 2)) % 8))
        elif name in ("Z", "S", "SDG", "T", "TDG"):
            k = {"Z": 4, "S": 2, "SDG": 6, "T": 1, "TDG": 7}[name]
            out.append((x, (j + b*k) % 8))
        else:
            r = rest[0]
            c = (x >> r) & 1
            if name == "CNOT":
                out.append((x ^ (b << r), j))
            elif name == "CZ":
                out.append((x, (j + 4*b*c) % 8))
            elif name == "SWAP":
                out.append((x ^ ((b ^ c) << q) ^ ((b ^ c) << r), j))
            else:
                raise ValueError(g)
    return out


def run(gs, x):
    ps = [(x, 0)]
    for g in gs:
        ps = step(g, ps)
    return ps


def twist(gs):
    return tuple(g1 for g in gs for g1 in
                 ((g, ("Z", g[1])) if g[0] in ("T", "TDG") else (g,)))


def energy(ps, accept):
    """Return exact coefficients of total unnormalized selected energy."""
    by = defaultdict(lambda: [0]*4)
    for y, j in ps:
        if accept(y):
            by[y][j % 4] += 1 if j < 4 else -1
    a = b = 0
    for u, v, w, z in by.values():
        a += u*u + v*v + w*w + z*z
        b += u*(v-z) + w*(v+z)
    return a, b


def counts(ps, accept):
    by = defaultdict(Counter)
    for y, j in ps:
        if accept(y):
            by[y][j] += 1
    N = [0]*8
    for c in by.values():
        for i, ni in c.items():
            for j, nj in c.items():
                N[(i-j) % 8] += ni*nj
    return N


def nonneg(a, b):
    """Exact test of a+b*sqrt(2) >= 0."""
    if a >= 0 and b >= 0:
        return True
    if a < 0 and b <= 0:
        return False
    if a >= 0:
        return a*a >= 2*b*b
    return 2*b*b >= a*a


def run_suite(n, depth):
    gates = [(name, q) for q in range(n)
             for name in ("H", "X", "Y", "Z", "S", "SDG", "T", "TDG")]
    gates += [(name, q, r) for q in range(n) for r in range(n) if q != r
              for name in ("CNOT", "CZ", "SWAP")]
    words = instances = readouts = 0
    for d in range(depth + 1):
        for gs in product(gates, repeat=d):
            words += 1
            gt = twist(gs)
            h = sum(g[0] == "H" for g in gs)
            D = 1 << h
            assert sum(g[0] == "H" for g in gt) == h
            assert len(gt) <= 2*len(gs)
            for x in range(1 << n):
                instances += 1
                ps, qs = run(gs, x), run(gt, x)
                assert len(ps) == len(qs) == D
                assert qs == [(y, 5*j % 8) for y, j in ps]
                assert energy(ps, lambda y: True) == (D, 0)
                assert energy(qs, lambda y: True) == (D, 0)
                for w, bit in product(range(n), range(2)):
                    readouts += 1
                    accept = lambda y: (y >> w) & 1 == bit
                    N, M = counts(ps, accept), counts(qs, accept)
                    assert all(N[r] == N[-r % 8] and M[r] == N[5*r % 8]
                               for r in range(8))
                    a, b = N[0]-N[4], N[1]-N[3]
                    assert energy(ps, accept) == (a, b)
                    assert energy(qs, accept) == (a, -b)
                    assert 0 <= a <= D and 2*b*b <= min(a, D-a)**2
                    assert all(nonneg(a, s*b) and nonneg(D-a, -s*b)
                               for s in (-1, 1))
                    lo = 8*a + (11 if b >= 0 else 12)*b
                    hi = 8*a + (12 if b >= 0 else 11)*b
                    assert (hi-lo)*2 <= D
                    if nonneg(D-3*a, -3*b):
                        assert lo <= 4*D
                    if nonneg(3*a-2*D, 3*b):
                        assert lo > 4*D
    print(f"n={n}, depth<={depth}: {words} gate words, "
          f"{instances} basis-input instances, {readouts} readouts PASS")


if __name__ == "__main__":
    run_suite(1, 4)
    run_suite(2, 3)
