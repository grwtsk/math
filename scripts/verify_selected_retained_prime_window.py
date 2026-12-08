"""Enclose two Gaussian zero sums for the selected ordinary-prime window.

grwtsk contributors. Requires python-flint. Supply the unmodified 5,000-row
LMFDB text export specified in WeilCenteredSelectedRetainedPrimeWindow.md.
"""

import argparse
from hashlib import sha256
from pathlib import Path

from flint import acb, arb, ctx


TABLE_SHA256 = "306c5e211e203cd9505078a60ef2de86754defa0c4e0c90ffadecbc4b68fea20"


def require(test, message):
    if not test:
        raise SystemExit(f"Verification failed: {message}")


def hardy_z(t, log_pi):
    s = acb(arb(1) / 2, t)
    theta = (s / 2).lgamma().imag - t * log_pi / 2
    return (acb(0, theta).exp() * s.zeta()).real


def verify(table, precision):
    ctx.prec = precision
    data = table.read_bytes()
    require(sha256(data).hexdigest() == TABLE_SHA256, "LMFDB export digest")
    alpha, cutoff, verified = map(arb, (600000, 5400, 200000))
    centers = (arb("22123.71824"), arb(22127))
    sums = [arb(0), arb(0)]
    radius = arb(2) ** -98
    padding = arb(0, radius)
    log_pi = arb.pi().log()
    rows = data.decode("ascii").splitlines()
    require(len(rows) == 5000, "row count")
    previous = arb(0)
    included = 0
    for i, row in enumerate(rows, start=1):
        index, midpoint = row.split()
        center_ball = arb(midpoint)
        ordinate = center_ball + padding
        require(int(index) == i and previous < ordinate, "index and strict increase")
        previous = ordinate
        if ordinate > cutoff:
            continue
        require(ordinate < cutoff, "separation from the finite cutoff")
        left = hardy_z(center_ball - radius, log_pi)
        right = hardy_z(center_ball + radius, log_pi)
        require(left * right < 0, f"Hardy Z endpoint signs at index {i}")
        included += 1
        square = ordinate ** 2
        weight = (-square / (2 * alpha)).exp() / (square + arb(1) / 4)
        for j, center in enumerate(centers):
            sine, cosine = (center * ordinate).sin_cos()
            sums[j] -= weight * (cosine + 2 * ordinate * sine)
    require(included == 4948 and cutoff.zeta_nzeros() == included,
            "total zero count through the cutoff")
    require(arb("1.01568") < sums[0] < arb("1.01569"), "positive-center zero sum")
    require(arb("-0.12004") < sums[1] < arb("-0.12003"), "negative-center zero sum")

    s = arb("0.047")
    mid = s * cutoff * (-cutoff ** 2 / (2 * alpha)).exp()
    high = s * verified * (centers[1] / 2 + 1 / (8 * alpha)
                           - verified ** 2 / (2 * alpha)).exp()
    trunc = (4 * s * (alpha / (2 * arb.pi())).sqrt()
             * ((centers[1] + 1 - alpha) / 2).exp())
    elementary = 2 * (-(centers[0] - 1) / 2).exp()
    require(mid + high + trunc + elementary < arb("7.10e-9"), "two-sided explicit-formula error")
    require(arb("1.000000002") + 3 * (-(centers[0] - 1) / 6).exp() < arb("1.000001"), "prime-power correction")

    lower = centers[0] - 1 - arb("0.00001")
    upper = centers[1] + 1
    require(((centers[0] - 1).exp() - 1).log() > lower, "floor loss")
    require(3 * (lower + lower.log()) / 2 > 33199, "lower selected start")
    require(3 * (upper + upper.log()) / 2 < 33208, "upper selected start")
    v_min, v_max = arb(33199), arb(33208)
    b_max = 3 * v_max / 2
    # log(A/H) and log(p A), with A = h exp(b)/(4 b) and H = exp(.99 b).
    require(v_min / 100 - v_max.sqrt() - (4 * b_max).log() > arb(1000).log(), "uncentered short-separation loss")
    require(v_min - v_max.sqrt() - v_max / v_min.log() - (4 * b_max).log() > arb(1000).log(), "uncentered diagonal loss")
    require(v_min / v_max.log() - (240 * b_max ** 2).log() > 3160, "centered finite upper bound")
    print(f"{included} ordinates below {cutoff}, precision {precision} bits")
    print(f"Paired sums {sums[0]}, {sums[1]}")
    print(f"Uniform explicit-formula error below {mid + high + trunc + elementary}")
    print("33199 < v < 33208; the prime-mass and centered upper bounds hold")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("table", type=Path)
    parser.add_argument("--bits", type=int, default=128)
    args = parser.parse_args()
    verify(args.table, args.bits)
