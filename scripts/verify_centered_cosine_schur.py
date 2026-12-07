"""Verify a whole-window Schur bound on support width one, using python-flint 0.9.0.

grwtsk contributors. The cosine coefficient formulas, complement floor and
infinite residual bound are proved in WeilCenteredCosineSchur.md.
"""

import argparse
from fractions import Fraction
import json
from pathlib import Path

from flint import acb, arb, arb_mat, ctx

from replay_centered_cosine_schur import WITNESS, report
from verify_centered_schur_window import dyadic_endpoints, dyadic_triangle


def width_one():
    """Construct the complete dyadic matrix witness for the width-one gate."""
    filters, modes, last = 4096, 24, 4096
    margin = Fraction(1, 2_000_000)
    mu = arb(margin.numerator) / margin.denominator
    pi, half = arb.pi(), arb(1) / 2
    u = arb(2).log()
    w = u / arb(2).sqrt()
    if not (half < u and u < 1 and arb(3).log() > 1 and 2 * half.sinh() - 1 < arb(1) / 20):
        raise ArithmeticError("Prime support or the negative pole eigenvalue was not separated.")

    # s is reflection parity. v[k] cos(pi k x) is orthonormal on [0,1].
    t = [k * pi for k in range(last + 1)]
    z = [freq**2 for freq in t]
    v = [arb(1)] + [arb(2).sqrt()] * last
    s = [(-1)**k for k in range(last + 1)]
    rates = [arb(4 * j + 1) / 2 for j in range(filters)]
    a_squared = [a**2 for a in rates]
    rate_count = 32
    decay = [(-a).exp() for a in rates[:rate_count]]
    decay_tail = (-rates[rate_count]).exp() / (1 - arb(-2).exp())
    remainder_ball = arb(0, decay_tail.upper())
    contact = arb.const_euler() + (8 * pi).log() + pi / 2

    # U_s(z)=sum_a (1-s exp(-a)) z/(a²+z). Use the finite digamma
    # recurrence for the nonexponential part, and enclose the geometric tail.
    U = [arb(0)]
    quarter = arb(1) / 4
    for k in range(1, last + 1):
        arg = acb(quarter, t[k] / 2)
        unweighted = t[k] * (arg.digamma() - (arg + filters).digamma()).imag / 2
        weighted = sum(decay[j] * z[k] / (a_squared[j] + z[k]) for j in range(rate_count))
        U.append(unweighted - s[k] * weighted + remainder_ball)

    beta, deriv = [], []
    for k in range(modes + 2):
        beta.append(sum(2 * z[k] / (a * (a2 + z[k])) for a, a2 in zip(rates, a_squared)) - contact)
        weighted = sum(decay[j] * a_squared[j] / (a_squared[j] + z[k])**2 for j in range(rate_count))
        deriv.append(sum(a2 / (a2 + z[k])**2 for a2 in a_squared)
                     - s[k] * weighted + remainder_ball / a_squared[rate_count])
    # The complement uses monotonicity of beta in z, Neumann boundary
    # positivity and the full signed operators' certified lower bounds.
    bits = 160
    floor_numerator = dyadic_endpoints(beta[modes + 1] - w - arb(1) / 20 - mu, 1 << bits)[0]
    floor = arb(floor_numerator) / (1 << bits)
    if not floor > 0:
        raise ArithmeticError("No strictly positive complementary floor.")

    # High cosine rows consist of their endpoint functional plus an O(k^-2)
    # remainder. Bound all omitted rows by the two rational series integrals.
    ratio = arb(modes) / last
    u_norm = sum((v[k] * U[k])**2 for k in range(modes + 1)).sqrt()
    freq_norm = sum((v[k] * t[k])**2 for k in range(modes + 1)).sqrt()
    C = 2 * u_norm / (1 - ratio**2) + 2 * w * freq_norm / (1 - ratio) + 8
    # sum exp(-a) < 1 certifies U_s(z) <= filters+1.
    if not (-half).exp() / (1 - arb(-2).exp()) < 1:
        raise ArithmeticError("Boundary coefficient envelope failed.")
    A, B = 2 * (filters + 1), 2 * w
    tau_endpoint = 4 * (A**2 / (3 * pi**4 * last**3) + A * B / (pi**3 * last**2)
                        + B**2 / (pi**2 * last))
    tau_identity = 4 * C**2 / (3 * pi**4 * last**3)

    sin_u = [(freq * u).sin() for freq in t]
    pole_plus = [v[k] * half * (s[k] * half.exp() - 1) / (half**2 + z[k]) for k in range(last + 1)]
    pole_minus = [v[k] * half * (1 - s[k] * (-half).exp()) / (half**2 + z[k]) for k in range(last + 1)]

    def coefficient(k, j):
        if k == j:
            boundary = deriv[j]
            if j == 0:
                prime = 2 * w * (1 - u)
            else:
                prime = w * v[j]**2 * ((1 - u) * (t[j] * u).cos() - sin_u[j] / t[j])
        else:
            boundary = (U[k] - U[j]) / (z[k] - z[j])
            prime = 2 * w * v[k] * v[j] * (t[j] * sin_u[j] - t[k] * sin_u[k]) / (z[k] - z[j])
        pole = pole_plus[k] * pole_minus[j] + pole_minus[k] * pole_plus[j]
        return ((beta[j] if k == j else 0) + 2 * v[k] * v[j] * boundary + pole - prime)

    # Compare divided differences/digamma and the prime Wronskian with the
    # unaccelerated per-rate sum and product-to-sum overlap on [u,1].
    exp_a = [(-a).exp() for a in rates]

    def panel_cos(freq, phase):
        if freq == 0:
            return (1 - u) * phase.cos()
        return ((freq + phase).sin() - (u * freq + phase).sin()) / freq

    for k, j in ((0, 0), (1, 1), (4, 2), (25, 1), (last, 0), (last - 1, 3)):
        direct_boundary = sum(a2 * (1 - s[k] * ex) / ((a2 + z[k]) * (a2 + z[j]))
                              for a2, ex in zip(a_squared, exp_a))
        # Compute the frequency difference from integer indices for exact k=j.
        prime = w * v[k] * v[j] * (panel_cos((k - j) * pi, t[j] * u)
                                    + panel_cos((k + j) * pi, -t[j] * u))
        pole = pole_plus[k] * pole_minus[j] + pole_minus[k] * pole_plus[j]
        direct = (beta[j] if k == j else 0) + 2 * v[k] * v[j] * direct_boundary + pole - prime
        if not direct.overlaps(coefficient(k, j)):
            raise ArithmeticError(f"Direct filter and prime overlap control failed at ({k}, {j}).")
    constant = (2 * (4 * (half / 2).sinh())**2 - 2 * w * (1 - u) - contact
                + sum(2 * (1 - ex) / a2 for a2, ex in zip(a_squared, exp_a)))
    if not coefficient(0, 0).overlaps(constant):
        raise ArithmeticError("Independent autocorrelation of the unit constant disagrees.")

    triangles = {}
    for parity in range(2):
        low = list(range(parity, modes + 1, 2))
        high = [k for k in range(modes + 1, last + 1) if k % 2 == parity]
        finite = arb_mat([[coefficient(k, j) for j in low] for k in low])
        residual = arb_mat([[coefficient(k, j) for j in low] for k in high])
        error = arb_mat([[tau_endpoint * v[k] * v[j] + (tau_identity if k == j else 0)
                          for j in low] for k in low])
        charged = finite - (residual.transpose() * residual + error) / floor
        for j in range(len(low)):
            charged[j, j] -= mu
        triangles[("even", "odd")[parity]] = dyadic_triangle(charged.tolist(), bits)
    return {"operator": "bounded centered Riemann Weil truncation", "interval": ["0", "1"],
            "margin": str(margin), "filters": filters, "last_low_cosine": modes,
            "last_explicit_residual_cosine": last, "active_prime_powers": [2],
            "arb_bits": ctx.prec, "dyadic_bits": bits,
            "complement_floor_numerator": floor_numerator, "corrected_lower_triangles": triangles}


def encode(witness):
    """Store one complete lower-triangular row per line."""
    header = dict(witness)
    triangles = header.pop("corrected_lower_triangles")
    prefix = json.dumps(header, indent=2)[:-2]
    sectors = []
    for key, rows in triangles.items():
        body = ",\n".join("      " + json.dumps(row, separators=(",", ":")) for row in rows)
        sectors.append(f'    "{key}": [\n{body}\n    ]')
    return prefix + ',\n  "corrected_lower_triangles": {\n' + ",\n".join(sectors) + "\n  }\n}\n"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--export", type=Path, help="write the reconstructed dyadic witness here")
    args = parser.parse_args()
    ctx.prec = 192
    witness = width_one()
    report(witness)
    encoded = encode(witness)
    if args.export:
        args.export.write_text(encoded)
    elif json.loads(encoded) != json.loads(WITNESS.read_text()):
        raise ArithmeticError("Analytic assembly differs from the stored dyadic certificate.")
