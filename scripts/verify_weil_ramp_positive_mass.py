"""Check the finite principal-ramp estimate with python-flint 0.9.0.

grwtsk contributors.

P(v) is the integral of the positive part of the normalized principal
prime ramp R over [v, 3v/2]. The test below proves the numerical inequalities
in the finite-height estimate. The zero-count bound proves 2P(v)/v < 0.01
for 16 <= v <= 30. Zero densities and a Gaussian mean square extend the
bound to 2P(v)/v < 0.009982862 throughout [12.5, 58.125].
The 27-fold local prime kernel gives 2P(v)/v < 0.01 throughout [12.5, 66.5]
by equation (3) of WeilCenteredRampLocalPrimeKernel.md.
On [77,80] the critical-strip calculation bounds both the full intermediate
sum's positive mass and P(v) by 607056. A sharper calculation uses the 7/8 zero-free strip
(OAI.NumberTheory.DirichletL.Nonvanishing, upstream revision
7ef5c0cc5ca4b0e072b7a050fca09ab24bc6fa3a). It bounds the positive mass of
the full ramp and of its right-hand intermediate sum separately.

The dyadic cells come from R.A. Jacob Martone, Certified Riemann Zero Counts
Through Height 100, 4 December 2026, §4, pp. 3–4, certified_zeta_zero_report.pdf
SHA-256 3a11f30b63851f94411c04e0c8812ef0e4c0845175a72ec88dd0881a01a5bd18.
We check the cells by ordinal with FLINT and use their full widths in the bound.
The large-height inputs used as published are Platt–Trudgian, Theorem 1
(https://arxiv.org/pdf/2004.09765#page=2), and Bellotti–Wong, v2, Theorem 1.1
(https://arxiv.org/pdf/2412.15470v2#page=2). The density refinement uses
Kadiri–Lumley–Ng, Explicit zero density for the Riemann zeta function, Lemma
4.14 (4.71) and Table 1 (https://arxiv.org/pdf/2101.12263v1#page=23), PDF
SHA-256 fb11226af17a06d9246120d827abe98bec817ecec23554573d6b84110b4c3303.
Its critical-line input is restored by Hiary–Patel–Yang, Theorem 1.1
(https://arxiv.org/pdf/2207.02366v1#page=2) and the compact check below.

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

# Table 1, k=1 rows from sigma=0.80 through 0.99. Entries are exact
# decimal transcriptions of 100*sigma, 1000*A, 1000*B as integers.
KLN_ROWS = (
    (80, 6918, 3997), (85, 8975, 3588), (86, 9441, 3514),
    (87, 9926, 3430), (88, 10431, 3346), (89, 10955, 3262),
    (90, 11499, 3186), (91, 12063, 3102), (92, 12646, 3017),
    (93, 13250, 2941), (94, 13872, 2856), (95, 14513, 2772),
    (96, 15173, 2694), (97, 15850, 2609), (98, 16544, 2532),
    (99, 17253, 2446),
)

HEIGHT = 3 * 10**12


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


def zero_count_error(t):
    """Bellotti–Wong's remainder in the positive-ordinate counting function."""
    return arb("0.10076") * t.log() + arb("0.24460") * t.log().log() + arb("8.08344")


def tail_mass():
    h = arb(HEIGHT)
    # E(H exp(w)) <= E(H) + c w. Integrate 2 t^(-2) dN(t) on (H,infinity),
    # retaining the lower-end subtraction -2 N(H)/H^2.
    c = arb("0.10076") + arb("0.24460") / h.log()
    return ((h / (2 * arb.pi())).log() + 1) / (arb.pi() * h) + (4 * zero_count_error(h) + c) / h**2


def verify_local_prime_kernel(mass, slope, intercept):
    """Check the two endpoint gates in WeilCenteredRampLocalPrimeKernel (3)."""
    n = 27
    a = arb(3) / HEIGHT
    s = a / 2
    s_coth_s = s * s.cosh() / s.sinh()
    multiplier = arb("0.334")
    # M(z)=sinh(a*z)/(a*z*m), m=sinh(s)/s. Above H, |a*z|>=3
    # and |sinh(a*z)|<=cosh(s), so |M(z)|<=s*coth(s)/3.
    require(s_coth_s / 3 < multiplier, "high-zero multiplier of the local kernel")
    # Below H the verified zeros are on the line, and a*H=3<pi.
    # Hence 0 <= M(i*gamma)^n <= 1. The original head estimate before
    # linearizing its square root is increasing in each cosine coefficient.
    require(3 < arb.pi(), "positive sinc on the verified head")
    # The positive charge in (2) costs at most 2*n*k*exp(3*v/4)
    # after time integration, with k=2(s*coth(s)-1) <= a^2/6.
    charge = 2 * (s_coth_s - 1)
    require(0 < charge < a**2 / 6, "local kernel charge")
    growing = mass * multiplier**n + n * a**2 / 3
    print("High-zero multiplier upper bound for the local kernel:", (s_coth_s / 3).str(16))
    # The reflected high-zero integral costs W*multiplier^n*exp(3*v/4).
    # Discarding the nonnegative prime-power sum gives (3). After division
    # by v, every nonconstant term is a positive multiple of exp(c*v)/v,
    # which is convex on v>0. The two endpoint values bound the whole window.
    for v, cap in ((arb(25) / 2, "0.009943396"), (arb(133) / 2, "0.009539536")):
        head_and_error = 2 * intercept + 4 * (2 * arb.pi()).log() * (-v / 2).exp()
        bound = 2 * slope + (head_and_error + 2 * (3 * v / 4).exp() * growing) / v
        require(bound < arb(cap) < arb("0.01"), "local prime kernel endpoint")
        print(f"Local prime kernel majorant at v={v.str(3)}: {bound.str(16)}")


def kln_tail_mass(sigma, a, b):
    """Two-sided coefficient mass with |gamma|>H and |beta-1/2|>sigma-1/2."""
    # KLN count only beta>sigma, gamma>0. Reflection and conjugation
    # supply a factor four. Summation by parts costs a further factor two.
    # N(sigma,H)=0 by Platt–Trudgian. KLN's original H0 is smaller than H.
    h = arb(HEIGHT)
    log_h = h.log()
    p, q = 8 * (1 - sigma) / 3, 5 - 2 * sigma
    # At T=H exp(w), log(T)^q <= log(H)^q exp(q*w/log(H)).
    decay = 2 - p - q / log_h
    require(decay > 0, "convergence of the KLN tail integral")
    return 8 / h**2 * (a * h**p * log_h**q / decay + b * log_h**2 / (2 - 2 / log_h))


def verify_kln_low_height_input():
    # KLN Lemma 3.2 uses max_{|t|<=T}|zeta(1/2+it)| <= 2.851 + .63*T^(1/6)*log(T).
    # Hiary–Patel–Yang give .618*T^(1/6)*log(T) for T>=3. At low height,
    # verify the missing rounding slack since min_{T>0} T^(1/6)*log(T)=-6/e.
    cap = arb("1.4604")
    require(cap < arb("2.851") - 6 * arb(".63") / arb(1).exp(), "KLN low-height slack")
    cells = [(0, 0)]
    while cells:
        k, depth = cells.pop()
        t = arb(3 * (2 * k + 1), 3) / 2**(depth + 1)
        if abs(acb(arb(1) / 2, t).zeta()) < cap:
            continue
        require(depth < 24, "KLN zeta enclosure on [0,3]")
        cells.extend([(2 * k, depth + 1), (2 * k + 1, depth + 1)])


def density_layers(mass, upper_sigma):
    rows = [row for row in KLN_ROWS if arb(row[0]) / 100 < upper_sigma]
    thresholds = [arb(row[0]) / 100 for row in rows]
    tails = [mass]
    for sigma, (_, a, b) in zip(thresholds, rows):
        # Widen the published A,B by one unit in their final printed place.
        tails.append(kln_tail_mass(sigma, arb(a + 1) / 1000, arb(b + 1) / 1000))
    tails.append(arb(0))
    # For increasing F the layer sum W_all F(theta_1) + sum W_i [F(theta_{i+1})-F(theta_i)]
    # equals the nonnegative combination below. Differences of upper bounds
    # are coefficients in this identity, not separate band-mass bounds.
    weights = [a - b for a, b in zip(tails, tails[1:])]
    require(all(w > 0 for w in weights), "decreasing cumulative mass bounds")
    offsets = [s - arb(1) / 2 for s in thresholds + [upper_sigma]]
    return list(zip(offsets, weights))


def gaussian_row_constant():
    pi = arb.pi()
    h = arb(HEIGHT)
    # Against the unit Gaussian, the Gram row is <=12 log(|gamma|+6).
    # Bellotti–Wong bounds a unit bin containing high ordinates by twice
    # log(upper endpoint+2). Grouping by integer distance and both sides gives
    # the row using sum exp(-k^2/4)<=1+sqrt(pi) and sum k exp(-k^2/4)<=2+sqrt(pi).
    log_h = h.log()
    bin_factor = 1 / pi + 2 * zero_count_error(h) / log_h
    require(log_h > arb(1).exp() and bin_factor < 2, "unit-bin zero count")
    row_factor = 4 * (1 + pi.sqrt() + (2 + pi.sqrt()) / ((h + 6) * (h + 6).log()))
    require(row_factor < 12, "Gaussian Gram row bound")
    return 12 * pi.sqrt() * (arb(1) / 2).exp() * (h + 6).log() / h**2


def gaussian_and_signed_bounds(layers, v, rate):
    """Return the squared absolute-integral majorant before reflection, and the signed bound."""
    require(0 < rate < 2 * layers[0][0], "summability of the weighted unit-cell bounds")
    # Cauchy–Schwarz with weights exp(-rate*(j+1/2)): each geometric sum
    # contributes 1/(2*sinh(rate/2)) at its own rate.
    square = sum(w * (3 * d * v).exp() / (2 * (d - rate / 2).sinh()) for d, w in layers)
    square *= gaussian_row_constant() / (2 * (rate / 2).sinh())
    signed = sum(2 * w * (3 * d * v / 2).exp() for d, w in layers) / HEIGHT
    return square, signed


def reflection_factor(layers, v_min):
    # Cover [v,3v/2] by unit cells from the right, extending the last partial
    # cell leftward. Each center x >= v-1/2. After reflection, bound
    # cosh(2*theta*x) <= reflection * exp(2*theta*x) at the positive band edges.
    return (1 + (-4 * layers[0][0] * (v_min - arb(1) / 2)).exp()) / 2


def density_refined_bounds(mass, slope, intercept):
    layers = density_layers(mass, arb(1))
    v_min, v_max = arb(25) / 2, arb(465) / 8
    reflection = reflection_factor(layers, v_min)
    rate = arb("0.47")
    bounds = []
    for v in (v_min, v_max):
        head = 2 * slope + 2 * intercept / v
        elementary = 4 * (2 * arb.pi()).log() * (-v / 2).exp() / v
        square, signed = gaussian_and_signed_bounds(layers, v, rate)
        # For the real high-zero sum F, 2F_+ = F + |F|. Integration of F
        # itself costs <= 2 exp(3*d*v/2)/H per unit of reflected mass.
        bounds.append(head + elementary + ((reflection * square).sqrt() + signed) / v)
    # sqrt(sum a_i exp(c_i*v))/v is the Euclidean norm of nonnegative
    # convex components sqrt(a_i)*exp(c_i*v/2)/v. The other terms are
    # convex as well, so the endpoints bound the whole interval.
    return bounds


def moving_height(v):
    """The classical cutoff Y(v) in WeilCenteredRampMovingHeight."""
    # For v>e, V=(v/log(v))^(1/3)>1 and V'=(log(v)-1)/(3 V^2 log(v)^2)<1/3.
    # Thus (log Y)'=3/8 - V'/1000 > 0 on both intervals checked below.
    require(v > arb(1).exp(), "monotonicity range of the moving height")
    return (3 * v / 8 - (v / v.log()).root(3) / 1000).exp()


def verify_intermediate_range(mass, slope, intercept):
    # At every v in this short interval the height band has positive width,
    # but all enclosed zeros have beta=1/2 by Platt–Trudgian Theorem 1.
    h_star = 3_000_175_332_800
    lo = moving_height(arb("76.61930"))
    last_v = arb("76.61945")
    hi = moving_height(last_v)
    require(HEIGHT < lo < hi < h_star, "band inside the verified height")
    # The derivative of the smooth counting term is log(t/(2*pi))/(2*pi).
    # All phases have modulus one; two signs times the window length v/2
    # give v times the positive-ordinate count divided by H^2.
    h, two_pi = arb(HEIGHT), 2 * arb.pi()
    count = (hi - h) * (hi / two_pi).log() / two_pi + zero_count_error(h) + zero_count_error(hi)
    absolute_mass = last_v * count / h**2
    require(absolute_mass < arb("6.151e-15"), "complete on-line band's absolute integral")
    print("On [76.61930, 76.61945] the right-hand intermediate sum vanishes.")
    print("Complete intermediate sum, absolute integral upper bound:", absolute_mass.str(16))

    v_min, v_max = arb(77), arb(80)
    lo_ratio, hi_ratio = moving_height(v_min) / HEIGHT, moving_height(v_max) / HEIGHT
    require(arb("1.15345") < lo_ratio < hi_ratio < arb("3.553"), "active height interval")
    # The spectral upper bounds and the affine head bound increase with v;
    # the elementary remainder decreases with v.
    head_and_remainder = slope * v_max + intercept + 2 * two_pi.log() * (-v_min / 2).exp()
    print("Y(v)/H at 77 and 80:", lo_ratio.str(16), hi_ratio.str(16))
    for label, cap, rate, band_bound, full_bound in (
        ("Critical strip", arb(1), arb("0.50"), arb(607056), arb(607056)),
        ("7/8 strip", arb(7) / 8, arb("0.37"), arb("42.864"), arb("43.193")),
    ):
        layers = density_layers(mass, cap)
        square, signed = gaussian_and_signed_bounds(layers, v_max, rate)
        # Cutting off by height preserves reflection. The same cumulative
        # Gaussian and signed estimates cover both the band and the entire tail.
        band_mass = ((reflection_factor(layers, v_min) * square).sqrt() + signed) / 2
        full_mass = head_and_remainder + band_mass
        require(band_mass < band_bound and full_mass < full_bound, f"{label} positive-mass bounds")
        print(f"{label}, [77, 80]: complete band and full ramp positive-mass upper bounds",
              band_mass.str(16), full_mass.str(16))
        if cap < 1:
            # A selected right-hand subset has at most half the symmetric
            # mass at every threshold, by charging its matching left partners.
            right_mass = ((square / 2).sqrt() + signed / 2) / 2
            require(right_mass < band_bound, "7/8 strip right-hand positive mass")
            require((1 + full_mass).log() / v_min < arb(1) / 20, "window growth exponent")
            print("7/8 strip, right-hand intermediate positive-mass upper bound:", right_mass.str(16))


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
    verify_local_prime_kernel(mass_bound, slope_bound, intercept_bound)
    verify_kln_low_height_input()
    endpoints = density_refined_bounds(mass, slope_bound, intercept_bound)
    require(all(x < arb("0.009982862") for x in endpoints), "density-refined normalized mass")
    print("Gaussian/KLN convex majorant at v=12.5 and 58.125:", *(x.str(16) for x in endpoints))
    verify_intermediate_range(mass, slope_bound, intercept_bound)


if __name__ == "__main__":
    main()
