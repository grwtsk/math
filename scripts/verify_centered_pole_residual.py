"""Bound the complete centered Weil form by a measured odd pole residual.

grwtsk contributors. The input is the physical support radius A. Computation
uses python-flint 0.9.0 and the panel proof in WeilCenteredPhysicalPrimeBound.md.
"""

import argparse
import json

from flint import arb, ctx

from search_centered_weil_schur import (
    Unresolved, ball, prime_profile_endpoints, prime_translations, rational,
)


def block_cost(p, residual):
    return (p + residual + ((p-residual)**2 + 4*residual**2).sqrt())/2


def certify(radius, bits):
    if radius <= 0 or bits < 32:
        raise ValueError("a positive radius and at least 32 working bits are required")
    with ctx.workprec(bits):
        A = ball(radius)
        width = 2*A
        sinh_A = A.sinh()
        if not sinh_A > A:
            raise Unresolved("odd profile norm needs higher precision")
        eigenvalue = 2*(A-sinh_A)
        terms, path_bound = prime_translations(width)
        p = arb(0)
        error = arb(0)
        p_lo = arb(0)
        error_lo = arb(0)
        for left, right, odds in prime_profile_endpoints(terms, width):
            even = (left+right*odds)/(1+odds)
            p = max(p, even.upper())
            p_lo = max(p_lo, even.lower())
            # s = b-a, h = a+b, b/a = odds. Bound |(R-P)s|/h.
            signed = ((left-eigenvalue)+(eigenvalue-right)*odds)/(1+odds)
            absolute = abs(signed)
            error = max(error, absolute.upper())
            error_lo = max(error_lo, absolute.lower())
        p = min(p, path_bound)
        norm_ratio = ((sinh_A+A)/(sinh_A-A)).sqrt()
        residual = (error * norm_ratio).upper()
        contact_cost = arb.const_euler() + (8*arb.pi()).log() + arb.pi()/2
        # Lower eigenvalue of the two-block comparison (unit odd pole and its
        # orthogonal complement), using the measured residual for both entries.
        deficit = (contact_cost + block_cost(p, residual)).upper()
        # Bound excess over the exact weighted prescription. The path bound
        # can reduce the output further; this lower comparison concerns the
        # weighted prescription only, never the true negative edge.
        weighted_lo = (contact_cost + block_cost(p_lo, (error_lo * norm_ratio).lower())).lower()
        if not deficit <= weighted_lo + 1:
            raise Unresolved("pole residual rounding exceeds one energy unit")
        return {
            "radius": str(radius), "bits": bits, "prime_powers": len(terms),
            "prime_norm_upper": str(p.fmpq()),
            "odd_unit_residual_upper": str(residual.fmpq()),
            "margin": str((-deficit).fmpq()), "certifies_nonnegativity": False,
        }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("radius", type=rational)
    parser.add_argument("--bits", type=int, default=128, help="initial Arb precision (doubled if unresolved)")
    args = parser.parse_args()
    if args.bits < 32 or args.radius <= 0:
        parser.error("a positive radius and at least 32 working bits are required")
    bits = args.bits
    while True:
        try:
            result = certify(args.radius, bits)
            break
        except Unresolved:
            bits *= 2
    print(json.dumps(result, indent=2))
