"""Replay the two dyadic Schur gates for width one using Python's standard library.

grwtsk contributors. The analytic generator proves entry coverage. This replay
proves the finite matrix inequalities from the stored rational enclosures.
"""

import argparse
from fractions import Fraction
import json
from pathlib import Path


WITNESS = (Path(__file__).resolve().parents[1] / "GRWTSK" / "NumberTheory"
           / "ZetaAndLFunctionsAnalyticTheory" / "WeilCenteredCosineSchur.json")


def positive_integer_ldl(triangle, bits):
    """Return exact pivot intervals for a symmetric matrix stored by lower rows."""
    if type(bits) is not int or bits < 1 or not triangle:
        raise ValueError("Expected a positive dyadic precision and nonempty triangle.")
    scale = 1 << bits
    lower = []
    for i, row in enumerate(triangle):
        if len(row) != i + 1:
            raise ValueError(f"Incorrect lower-row length at row {i}.")
        for entry in row:
            if (len(entry) != 2 or any(type(x) is not int for x in entry)
                    or entry[0] > entry[1]):
                raise ValueError("Expected ordered integer endpoints.")
        lower.append(list(row))

    def product(x, y):
        products = [a * b for a in x for b in y]
        return min(products) // scale, -(-max(products) // scale)

    def divide(x, y):
        lo_denom = y[1] if x[0] >= 0 else y[0]
        hi_denom = y[0] if x[1] >= 0 else y[1]
        return (scale * x[0]) // lo_denom, -((-scale * x[1]) // hi_denom)

    pivots = []
    for k in range(len(lower)):
        pivot = lower[k][k]
        if pivot[0] <= 0:
            raise ArithmeticError(f"Pivot {k + 1} fails the strict lower bound.")
        pivots.append((Fraction(pivot[0], scale), Fraction(pivot[1], scale)))
        for i in range(k + 1, len(lower)):
            multiplier = divide(lower[i][k], pivot)
            for j in range(k + 1, i + 1):
                lo, hi = product(multiplier, lower[j][k])
                entry = lower[i][j]
                lower[i][j] = entry[0] - hi, entry[1] - lo
    return pivots


def replay(witness):
    """Check parameter identity, complementary floor, and both finite inequalities."""
    expected = {"operator": "bounded centered Riemann Weil truncation",
                "interval": ["0", "1"], "margin": "1/2000000", "filters": 4096,
                "last_low_cosine": 24, "last_explicit_residual_cosine": 4096,
                "active_prime_powers": [2], "arb_bits": 192, "dyadic_bits": 160}
    for key, value in expected.items():
        if witness[key] != value:
            raise ValueError(f"Unexpected width-one certificate parameter {key}.")
    floor = witness["complement_floor_numerator"]
    if type(floor) is not int or floor <= 0:
        raise ValueError("Expected a positive complementary lower bound.")
    result = {}
    for sector, size in (("even", 13), ("odd", 12)):
        triangle = witness["corrected_lower_triangles"][sector]
        if len(triangle) != size:
            raise ValueError(f"Unexpected {sector} sector dimension.")
        result[sector] = positive_integer_ldl(triangle, witness["dyadic_bits"])
    return result


def report(witness):
    pivots = replay(witness)
    print("Entire support width 1, Weil form margin:", witness["margin"])
    floor = Fraction(witness["complement_floor_numerator"], 1 << witness["dyadic_bits"])
    print("Complement lower bound after charging margin:", floor)
    for sector, values in pivots.items():
        print(f"{sector.capitalize()} reflection sector: {len(values)} positive dyadic LDL pivots.")
        print("Smallest pivot lower endpoint:", min(x[0] for x in values))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("witness", nargs="?", type=Path, default=WITNESS)
    report(json.loads(parser.parse_args().witness.read_text()))
