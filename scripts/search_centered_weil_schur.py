"""Generate whole-window Schur certificates for the full centered Riemann Weil form.

Local attribution is grwtsk contributors. Uses python-flint 0.9.0. Each accepted
tuple certifies its stated lower bound for every complex test on [-n/4,n/4].
The default search seeks strict positivity. The proof and the dependency
of all-window search termination are in WeilCenteredSchurExhaustion.md.
"""

import argparse
from fractions import Fraction
from itertools import count
from math import ceil, isqrt
import json
from pathlib import Path

from flint import arb, arb_mat, ctx

from replay_centered_cosine_schur import positive_integer_ldl
from verify_centered_schur_window import dyadic_triangle, hat_matrices


class Unresolved(ArithmeticError):
    """The tuple did not prove the requested inequality."""


def ball(q):
    return arb(q.numerator) / q.denominator


def prime_translations(width):
    """All active prime powers, weights, and an upper norm of the compressed sum."""
    bound = int(width.exp().upper().ceil().unique_fmpz())
    sieve = bytearray([1]) * (bound + 1)
    for i in range(2, isqrt(bound) + 1):
        if sieve[i]:
            sieve[i*i::i] = bytes((bound - i*i) // i + 1)
    terms = []
    norm = arb(0)
    for p in range(2, bound + 1):
        if not sieve[p]:
            continue
        q = p
        while q <= bound:
            u = arb(q).log()
            if u >= width:
                break
            if not u < width:
                raise Unresolved("prime cutoff not separated at this precision")
            w = arb(p).log() / arb(q).sqrt()
            # On each residue class modulo u the translation and its adjoint
            # give the path adjacency, of length at most ceil(width/u) a.e.
            length = int((width / u).upper().ceil().unique_fmpz())
            norm += 2 * w * (arb.pi() / (length + 1)).cos()
            terms.append((q, u, w))
            q *= p
    return terms, norm.upper()


def prime_profile_endpoints(terms, width):
    """One-sided profile coefficients and odds exp(x-width/2) at every panel end."""
    # P h has the same two exponential terms, with constant coefficients on
    # each panel. Their ratio to h is monotone between adjacent endpoints.
    left = arb(0)
    right = arb(0)
    events = []
    for q, shift, weight in terms:
        log_p = weight * arb(q).sqrt()
        divided = log_p / q
        left += divided
        right += log_p
        events.append((shift, log_p, divided))
        events.append((width-shift, -divided, -log_p))
    events.sort(key=lambda event: event[0].lower().fmpq())

    last = arb(0)
    yield left, right, (-width/2).exp()
    for location, delta_left, delta_right in events:
        if not last < location:
            raise Unresolved("weighted prime breakpoints need higher precision")
        odds = (location-width/2).exp()
        yield left, right, odds
        left += delta_left
        right += delta_right
        yield left, right, odds
        last = location
    if not last < width:
        raise Unresolved("weighted prime endpoint needs higher precision")
    yield left, right, (width/2).exp()


def weighted_prime_bound(terms, width):
    """Schur bound with h(x)=exp(-x/2)+exp((x-width)/2) on [0,width]."""
    return max(((left + right*odds)/(1+odds)).upper()
               for left, right, odds in prime_profile_endpoints(terms, width))


def hat_values(shift, weight, midpoint, left, right, cells):
    """One-sided limits of a zero-extended hat pair on this open panel."""
    where = midpoint + shift
    if where < 0 or where > cells:
        return ()
    floor = where.floor().unique_fmpz()
    if floor is None or not 0 <= int(floor) < cells:
        raise Unresolved("translated cells need a finer location enclosure")
    i = int(floor)
    a, b = left + shift - i, right + shift - i
    return ((i, weight*(1-a), weight*(1-b)), (i+1, weight*a, weight*b))


def add_products(matrix, v, w, scale):
    """Integral of products of piecewise affine functions from their endpoint limits."""
    for i, (a, b) in v.items():
        for j, (c, d) in w.items():
            matrix[i][j] += scale * (a * (2*c+d) + b * (c+2*d))


def prime_blocks(terms, width, cells, need_square):
    """Mass-coordinate matrices T*PT and T*P²T for the very same projection."""
    dimension = cells + 1
    def zeros():
        return [[arb(0) for _ in range(dimension)] for _ in range(dimension)]
    first = zeros()
    second = zeros() if need_square else None
    if not terms:
        return first, second
    h = width / cells
    shifts = [(direction*u/h, w) for _, u, w in terms for direction in (-1, 1)]
    panels = [arb(k) for k in range(dimension)]
    for shift, _ in shifts:
        for k in range(dimension):
            knot = k - shift
            if knot < 0 or knot > cells:
                continue
            if not (knot > 0 and knot < cells):
                raise Unresolved("translated endpoint needs higher precision")
            panels.append(knot)
    # Exact rational interval endpoints order the proposed list. A subsequent
    # rigorous separation check certifies every ordering decision.
    panels.sort(key=lambda x: x.lower().fmpq())
    for left, right in zip(panels, panels[1:]):
        if not left < right:
            raise Unresolved("translated breakpoints not separated")
        mid = (left + right) / 2
        source = {i: (a, b) for i, a, b in hat_values(0, 1, mid, left, right, cells)}
        image = {}
        for shift, weight in shifts:
            for i, a, b in hat_values(shift, weight, mid, left, right, cells):
                old_a, old_b = image.get(i, (0, 0))
                image[i] = (old_a+a, old_b+b)
        scale = (right-left)*h/6
        add_products(first, source, image, scale)
        if need_square:
            add_products(second, image, image, scale)
    return first, second


def corrected_gate(index, filters, cells, margin, mode, prime_bound="path"):
    """Return an interval enclosure of the complete mass-coordinate Schur minorant."""
    radius = Fraction(index, 4)
    A = ball(radius)
    h = 2*A/cells
    terms, p = prime_translations(2*A)
    if prime_bound == "best":
        p = min(p, weighted_prime_bound(terms, 2*A))
    elif prime_bound != "path":
        raise ValueError("unknown prime norm bound")
    eta = (2 * h**2 / arb.pi()**2 *
           (filters*(2*filters-1) + (2*A + 2*A.sinh())/4)).upper()
    mu = ball(margin)
    # Check the inexpensive complementary block before allocating the FE matrices.
    contact = arb.const_euler() + (8*arb.pi()).log() + arb.pi()/2
    alpha = sum(4/arb(4*j+1) for j in range(filters)) - contact
    one_sided = eta/2
    complement_error = one_sided if mode == "mixed" else eta
    d = (alpha.lower() - p - complement_error - mu).lower()
    if not d > 0:
        raise Unresolved("complementary floor is unresolved or nonpositive")
    alpha_fe, mass_values, compact = hat_matrices(radius, filters, cells)
    if not alpha.overlaps(alpha_fe):
        raise RuntimeError("inconsistent contact/rate normalization")
    mass = arb_mat(mass_values)
    use_gram = bool(terms) and mode in ("gram", "mixed")
    prime, square = prime_blocks(terms, 2*A, cells, use_gram)
    P = arb_mat(prime)
    finite_charge = mu if mode == "mixed" else mu + eta
    K = (alpha_fe-finite_charge)*mass + arb_mat(compact) - P
    if use_gram:
        # T is hat synthesis, Π=T G⁻¹ T*.  In coefficient coordinates
        # B*B = T*P²T − (T*PT)* G⁻¹ (T*PT).
        try:
            coefficients = mass.solve(P)
        except (ValueError, ZeroDivisionError) as error:
            raise Unresolved("mass solve could not be enclosed") from error
        residual_gram = arb_mat(square) - P.transpose()*coefficients
        if mode == "mixed":
            # Keep the compact block exact on the retained vectors. The
            # unprojected mixed compact block costs <= eta/2 in operator norm.
            penalty = 2*(residual_gram + (one_sided**2)*mass)/d
        else:
            penalty = residual_gram/d
    elif mode == "mixed":
        penalty = (one_sided**2/d)*mass
    else:
        penalty = (p**2/d)*mass
    gate = K - penalty
    return gate.tolist(), [q for q, _, _ in terms], eta, p, d


def tuples(floor=None):
    """Dovetail discretization and precision, shrinking a free positive target."""
    for level in count():
        for mesh in range(level+1):
            for rates in range(level-mesh+1):
                for precision in range(level-mesh-rates+1):
                    shrink = level-mesh-rates-precision
                    if floor is not None and shrink:
                        continue
                    margin = Fraction(1, 2**(shrink+1)) if floor is None else floor
                    yield 2**rates, 2**mesh, margin, 64*2**precision


def comparison_tuples(index):
    """One filter, unit-or-finer mesh, and a proved radius-dependent deficit."""
    radius = Fraction(index, 4)
    cells = ceil(2 * radius)
    with ctx.workprec(max(64, radius.numerator.bit_length() + 8)):
        exp_upper = int(ball(radius).exp().upper().ceil().unique_fmpz())
    floor = Fraction(-64 * exp_upper)
    for level in count():
        yield 1, cells, floor, 64 * 2**level


def certify(index, filters, cells, margin, bits, mode, include_matrix=False, prime_bound="path"):
    ctx.prec = bits
    corrected, primes, eta, p, d = corrected_gate(index, filters, cells, margin, mode, prime_bound)
    triangle = dyadic_triangle(corrected, bits)
    replay = positive_integer_ldl(triangle, bits)
    result = {
        "window_index": str(index), "radius": str(Fraction(index, 4)),
        "filters": filters, "cells": cells, "margin": str(margin), "bits": bits,
        "certifies_nonnegativity": margin >= 0,
        "prime_powers": primes, "correction": mode,
        "projection_error_upper": str(eta.fmpq()), "prime_norm_upper": str(p.fmpq()),
        "complement_floor_lower": str(d.fmpq()), "positive_pivots": len(replay),
        "minimum_pivot_lower": str(min(pair[0] for pair in replay)),
    }
    if prime_bound != "path":
        result["prime_bound"] = prime_bound
    if include_matrix:
        result["lower_triangle_dyadic_numerators"] = triangle
    return result


class RationalArgumentParser(argparse.ArgumentParser):
    def _parse_optional(self, arg_string):
        # argparse treats a negative fraction such as -1/3 as an option name.
        if arg_string.startswith("-") and "/" in arg_string:
            try:
                Fraction(arg_string)
            except (ValueError, ZeroDivisionError):
                pass
            else:
                return None
        return super()._parse_optional(arg_string)


def rational(value):
    try:
        return Fraction(value)
    except (ValueError, ZeroDivisionError) as error:
        raise argparse.ArgumentTypeError("expected a rational number") from error


def main():
    parser = RationalArgumentParser(description=__doc__)
    parser.add_argument("index", type=rational, help="positive integer or rational n for [-n/4,n/4]")
    target = parser.add_mutually_exclusive_group()
    target.add_argument("--candidate", nargs=4, metavar=("FILTERS", "CELLS", "MARGIN", "BITS"),
                        help="check a single tuple, e.g. 16 64 1/200 192")
    target.add_argument("--floor", type=rational, metavar="Q",
                        help="search a fixed rational lower bound; use --floor=-1 for a deficit")
    target.add_argument("--comparison", action="store_true",
                        help="certify the explicit radius-dependent negative floor with the scalar gate")
    parser.add_argument("--correction", choices=("gram", "scalar", "mixed"),
                        help="residual correction (default: gram, or scalar with --comparison)")
    parser.add_argument("--prime-bound", choices=("path", "best"), default="path",
                        help="use individual path bounds, or their minimum with the weighted Schur bound")
    parser.add_argument("--max-attempts", type=int,
                        help="stop search after this many tuples (default: continue to acceptance)")
    parser.add_argument("--certificate", type=Path, help="write full dyadic matrix and replay parameters to a new JSON file")
    args = parser.parse_args()
    if args.index <= 0 or (args.max_attempts is not None and args.max_attempts < 1):
        parser.error("index and attempt budget must be positive")
    if args.comparison and args.correction not in (None, "scalar"):
        parser.error("--comparison uses the scalar correction")
    mode = args.correction or ("scalar" if args.comparison else "gram")
    if args.candidate:
        try:
            m, n, mu, bits = args.candidate
            candidate = int(m), int(n), Fraction(mu), int(bits)
        except (ValueError, ZeroDivisionError):
            parser.error("invalid candidate tuple")
        if min(candidate[:2]) <= 0 or candidate[3] < 32:
            parser.error("positive filter and cell counts and at least 32 bits are required")
        sequence = (candidate,)
    elif args.comparison:
        sequence = comparison_tuples(args.index)
    else:
        # The first published tuple is a cheap starting point before the fair search.
        sequence = initial_then_fair(args.floor)
    for attempt, (m, n, mu, bits) in enumerate(sequence, 1):
        try:
            result = certify(args.index, m, n, mu, bits, mode, args.certificate is not None,
                             prime_bound=args.prime_bound)
        except ArithmeticError as error:
            if args.candidate or attempt == args.max_attempts:
                parser.exit(1, f"No certificate after {attempt} attempt(s): {error}\n")
            continue
        if args.certificate is not None:
            with args.certificate.open("x") as output:
                json.dump(result, output, separators=(",", ":"))
                output.write("\n")
            del result["lower_triangle_dyadic_numerators"]
        print(json.dumps(result, indent=2))
        return


def initial_then_fair(floor=None):
    yield 16, 64, Fraction(1, 200) if floor is None else floor, 192
    yield from tuples(floor)


if __name__ == "__main__":
    main()
