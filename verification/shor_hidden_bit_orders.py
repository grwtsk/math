"""Check bounded Fourier observations for two modular orders. Python 3, no packages."""

from collections import defaultdict
from itertools import combinations, product
from math import gcd, isqrt


def is_prime(n):
    if n < 2 or n % 2 == 0:
        return n == 2
    return all(n % d for d in range(3, isqrt(n) + 1, 2))


def selected_modes(width, cutoff):
    """Nonconstant signed integer frequencies in each finite Fourier factor."""
    window = 1 << width
    modes = []
    for bit in range(width):
        period = 1 << (bit + 1)
        if period <= cutoff:
            # Discrete half-period indicator: all odd residue classes. At
            # period two the single Nyquist representative has positive sign.
            harmonics = [j if 2*j <= period else j-period for j in range(1, period, 2)]
        else:
            # Continuous half-period factor smoothed by the order-cutoff Fejer kernel.
            harmonics = [j for j in range(1-cutoff, cutoff) if j % 2]
        modes.append([b*(window//period) for b in harmonics])
    return modes


def bad_frequency(frequency, window, p):
    t = frequency % window
    return t % p == 0 or (window-t) % p == 0


def third_term_index(modes, window, prime):
    """Index every potential third term, allowing all relevant Fourier wraps."""
    index = defaultdict(list)
    for bit, terms in enumerate(modes):
        for term in terms:
            for wrap in range(-2, 3):
                index[(wrap*window - term) % prime].append((bit, term))
    return index


def check_wrap_index():
    """Compare the lookup against direct triple enumeration, including actual hits."""
    window, prime = 64, 11
    modes = selected_modes(6, 8)
    index = third_term_index(modes, window, prime)
    brute, indexed = set(), set()
    for i, j, k in combinations(range(len(modes)), 3):
        for a, b, c in product(modes[i], modes[j], modes[k]):
            if bad_frequency(a+b+c, window, prime):
                brute.add((i, j, k, a, b, c))
    for i, j in combinations(range(len(modes)), 2):
        for a, b in product(modes[i], modes[j]):
            for k, c in index.get((a+b) % prime, ()):
                if k > j and bad_frequency(a+b+c, window, prime):
                    indexed.add((i, j, k, a, b, c))
    assert indexed == brute and brute
    wrapped = {(a+b+c) % window for _, _, _, a, b, c in brute}
    assert any(t % prime == 0 for t in wrapped)
    assert any((window-t) % prime == 0 for t in wrapped)
    return len(brute)


def check_support(modes, window, primes):
    indices = [third_term_index(modes, window, p) for p in primes]
    support = [1, 0, 0, 0]
    for terms in modes:
        for k in (3, 2, 1):
            support[k] += len(terms)*support[k-1]

    pairs = distinct = 0
    triple_candidates = [0, 0]
    for bit, terms in enumerate(modes):
        # A nonzero odd harmonic is odd times 2^(width-bit-1). With
        # distinct selected positions the largest bit determines the exact
        # 2-adic valuation of the total frequency, even after reducing mod Q.
        # Thus these sets of residues are disjoint between successive bits.
        residues = set()
        for term in terms:
            assert all(not bad_frequency(term, window, p) for p in primes)
            residues.add(term % window)
            for lower_bit in range(bit):
                for other in modes[lower_bit]:
                    freq = term + other
                    pairs += 1
                    residues.add(freq % window)
                    for index_no, (p, index) in enumerate(zip(primes, indices)):
                        assert not bad_frequency(freq, window, p)
                        # For |freq+w| <= 3Q/2, either divisibility test on
                        # the reduced residue implies freq+w == lQ (mod p)
                        # for some l in {-2,-1,0,1,2}. Index lookups check
                        # all such possibilities, and the actual wrapped
                        # residue below resolves any extraneous matches.
                        for third_bit, w in index.get(freq % p, ()):
                            if third_bit > bit:
                                triple_candidates[index_no] += 1
                                assert not bad_frequency(freq+w, window, p)
        stride = window >> (bit+1)
        assert all(t % (2*stride) == stride for t in residues)
        distinct += len(residues)
    assert pairs == support[2]
    return support, distinct, triple_candidates


def main():
    p, q = 1000000000039, 2000000000003
    cutoff = 8
    assert is_prime(p) and is_prime(q) and p < q
    modulus = (p*q)**2
    threshold = (p+q)//2
    for order, expected in ((p, False), (q, True)):
        base = 1 + modulus//order
        assert gcd(base, modulus) == 1 and 1 < base < modulus
        assert pow(base, order, modulus) == 1  # prime order, nonidentity base
        assert (order > threshold) == expected
    width = (2*modulus**2 - 1).bit_length()
    window = 1 << width
    assert window//2 < 2*modulus**2 <= window
    small_hits = check_wrap_index()
    modes = selected_modes(width, cutoff)
    support, distinct, candidates = check_support(modes, window, (p, q))
    print(f"p={p}, q={q}, common threshold={threshold}, N={modulus}, Q=2^{width}, H={cutoff}")
    print(f"Nonconstant mode tuples on exactly one, two and three positions: {support[1:]}")
    print(f"Distinct nonzero frequencies through two positions: {distinct}")
    print(f"Three-position potential wrap matches checked at p,q: {candidates}")
    print(f"Independent small-cube triple enumeration agreed on {small_hits} true hits.")
    print("All nonconstant supported characters vanish for both orders; "
          "the order-threshold answers are opposite.")


if __name__ == "__main__":
    main()
