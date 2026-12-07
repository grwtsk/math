"""Check the finite principal-ramp estimate with python-flint 0.9.0.

grwtsk contributors.

P(v) is the integral of the positive part of the normalized principal
prime ramp R over [v, 3v/2]. The test below proves the numerical inequalities
in the finite-height estimate, including 2P(v)/v < 0.01 for 16 <= v <= 30.

The dyadic cells come from R.A. Jacob Martone, Certified Riemann Zero Counts
Through Height 100, 4 December 2026, §4, pp. 3–4, certified_zeta_zero_report.pdf
SHA-256 3a11f30b63851f94411c04e0c8812ef0e4c0845175a72ec88dd0881a01a5bd18.
We check the cells by ordinal with FLINT and use their full widths in the bound.
The two large-height inputs used as published are Platt–Trudgian, Theorem 1
(https://arxiv.org/pdf/2004.09765#page=2), and Bellotti–Wong, v2, Theorem 1.1
(https://arxiv.org/pdf/2412.15470v2#page=2).

Run: uv run --no-project --with python-flint==0.9.0 scripts/verify_weil_ramp_positive_mass.py
"""

from flint import acb, arb, ctx


CENTERS = (
    73391688949682296765267649745047519,
    109152670376388167574877350208374714,
    129863797242652440594584179705522427,
    157974988729611627338039516761320121,
    171008616817669266838768604290835272,
    195158594778400884368802173709328563,
    212462136182042764545869993843485836,
    224967026486003219224150025056634673,
    249256994113774655831203134296511746,
    258440514011056670559700741261843895,
    275037633804316702442194705220631403,
    293085674593541013464797647417788911,
    308147470138040380523099095061651680,
    315856652532417907177937597010636396,
    338083657912064714713676384973939196,
    348298289483404050494758998605142778,
    361105563127329813066345740876351902,
    374194076396746502552552434292179208,
    393081227693204289863411617290251278,
    400558910741790347399342443025700576,
    411943203082040299577765997605473141,
    430495310048597013354491048548309250,
    439971834009138617242570476261290942,
    453937978730274746503028755033600406,
    461123269132670586770975758853844296,
    480245398022440533061866049962066898,
    491457876317690587653596938762040280,
    497788792929059640663554853209260603,
    513160899264372527847062822187341689,
)


def require(condition, message):
    if not condition:
        raise SystemExit(f"Verification failed: {message}")


def verified_ordinates():
    zeros = acb.zeta_zeros(1, 30)
    require(len(CENTERS) == 29 and len(zeros) == 30, "zero count")
    heights = []
    for i, numerator in enumerate(CENTERS):
        lower = arb(numerator - 1024) / 2**112
        upper = arb(numerator + 1024) / 2**112
        require(zeros[i].real == arb(1) / 2 and lower < zeros[i].imag < upper,
                f"ordinal {i + 1} outside its critical-line cell")
        heights.append(arb(numerator, 1024) / 2**112)
    require(heights[-1] < 100 < zeros[-1].imag, "height-100 endpoint")
    return heights


def head_coefficients(heights):
    pi = arb.pi()
    p = [2 / (g**2 + arb(1) / 4) for g in heights]
    # For L=v/2, S=sum p_j cos(g_j t), integrate each pair of cosines:
    # integral S^2 <= L Q + b. Integrating S itself costs <= 2 sum p_j/g_j.
    # Use 2 S_+ = S + |S| and sqrt(L^2 Q + L b) <= L sqrt(Q) + b/(2 sqrt(Q)).
    q = sum(a**2 / 2 for a in p)
    b = sum(a**2 / (2 * g) for a, g in zip(p, heights))
    for j, gj in enumerate(heights):
        for i in range(j):
            gi = heights[i]
            b += 2 * p[i] * p[j] * (1 / (gj - gi) + 1 / (gj + gi))
    # The Hadamard sum has positive real summands on taking real parts.
    # Its value minus sum p_j bounds the mass remaining in (100,H].
    remaining = 2 + arb.const_euler() - (4 * pi).log() - sum(p)
    require(remaining > 0, "remaining head coefficient mass")
    # A bounded primitive of (cos t)_+ - 1/pi has supremum norm D.
    d = (1 - 1 / pi**2).sqrt() - (1 / pi).acos() / pi
    slope = q.sqrt() / 4 + remaining / (2 * pi)
    intercept = sum(a / g for a, g in zip(p, heights)) + b / (4 * q.sqrt())
    return slope, intercept + remaining * 2 * d / 100


def tail_mass():
    h = arb(3 * 10**12)
    a, b = arb("0.10076"), arb("0.24460")
    error = a * h.log() + b * h.log().log() + arb("8.08344")
    # E(H exp(w)) <= E(H) + c w. Integrate 2 t^(-2) dN(t) on (H,infinity),
    # retaining the lower-end subtraction -2 N(H)/H^2.
    c = a + b / h.log()
    return ((h / (2 * arb.pi())).log() + 1) / (arb.pi() * h) + (4 * error + c) / h**2


def main():
    ctx.prec = 192
    slope, intercept = head_coefficients(verified_ordinates())
    mass = tail_mass()
    slope_bound = arb("0.004057136")
    intercept_bound = arb("0.004336149")
    mass_bound = arb("2.960e-12")
    require(slope < slope_bound and intercept < intercept_bound, "verified-head majorant")
    require(mass < mass_bound, "zero-tail coefficient mass")

    # Reflection bounds the tail by W cosh(t/2), with integral < W exp(3v/4).
    # The elementary ramp remainder integrates to at most 2 log(2 pi) exp(-v/2).
    # After division by v the constant and elementary bounds decrease; exp(3v/4)/v
    # increases for v > 4/3. These endpoint substitutions cover every real v in [16,30].
    v_min, v_max = arb(16), arb(30)
    average = 2 * slope_bound + 2 * intercept_bound / v_min
    average += 4 * (2 * arb.pi()).log() * (-v_min / 2).exp() / v_min
    average += 2 * mass_bound * (3 * v_max / 4).exp() / v_max
    require(average < arb("0.01"), "uniform normalized positive mass")
    print("Verified 29 dyadic ordinate cells and the height-100 endpoint.")
    print(f"Verified-head slope {slope.str(16)} and intercept {intercept.str(16)}")
    print(f"Tail mass upper bound {mass.str(16)}")
    print(f"Upper bound for 2P(v)/v on [16, 30]: {average.str(16)}")


if __name__ == "__main__":
    main()
