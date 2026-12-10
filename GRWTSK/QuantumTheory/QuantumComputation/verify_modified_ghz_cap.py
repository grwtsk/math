"""Replay the pinned finite tests accompanying ModifiedGHZCapAudit.md.

Authors: grwtsk contributors
"""

import argparse
from fractions import Fraction
import io
from pathlib import Path
import subprocess
import sys
import tarfile
import tempfile


REVISION = "09e01feedb3146ce9c05d5e69ca5ea2e8ccd9a8a"


def family(n):
    target = n - 1
    return [
        ("h", 0), ("t", 0), ("h", 0), ("t", 0), ("h", 0),
        *(("h", i) for i in range(n)), *(("cx", i, 0) for i in range(1, n)),
        *(("h", i) for i in range(n)), *(("t", i) for i in range(n)),
        *(("h", i) for i in range(n)), *(("cx", i, target) for i in range(target)),
    ]


def expected_probability(n, bits):
    # Entries for 4*<Z>, represented by the coefficients of 1 and sqrt(2).
    rows = [(0, 2), (2, -1), (-2, 0), (-2, -1),
            (0, -2), (-2, 1), (2, 0), (2, 1)]
    a, b = rows[(n - 2*bin(bits >> 1).count("1")) % 8]
    sign = -1 if bits & 1 else 1
    return Fraction(4 - sign*a, 8), Fraction(-sign*b, 8)


def snapshot(repository, work):
    # Read immutable Git blobs without touching the caller's working tree.
    archive = subprocess.check_output([
        "git", "-C", repository, "archive", REVISION, "--", "Cargo.lock", "Cargo.toml", "compiler",
    ])
    with tarfile.open(fileobj=io.BytesIO(archive)) as tree:
        for member in tree:
            if member.isfile():
                path = work / member.name
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_bytes(tree.extractfile(member).read())


def audit(work):
    build = work / "target" / "selfhost"
    subprocess.run([sys.executable, "-B", work / "compiler" / "selfhost" / "check.py",
                    "--out-dir", build], check=True)
    sys.path.insert(0, str(work / "compiler" / "analysis"))
    from acceptance import analyze, parse_qasm

    caps = basis_inputs = 0
    for n in range(1, 65):
        gates = family(n)
        source = "\n".join([f"width {n}", *(" ".join(map(str, gate)) for gate in gates)])
        program = subprocess.check_output([build / "stage2", "circuit"], input=source, text=True)
        width, operations = parse_qasm(program)
        decoded = [(op, a) if b is None else (op, a, b) for op, a, b in operations]
        assert width == n and len(gates) == 6*n + 3
        assert gates[4:6] == [("h", 0)]*2
        assert decoded == gates[:4] + gates[6:], (n, "native reduction")

        # Complete cap ladder through n=12; bounded probes at every native width.
        for m in range(n if n <= 12 else 4):
            cap = 1 << m
            report = analyze(program, n-1, 0, use_approximation=True, max_terms=cap)
            assert report["status"] == "inconclusive" and report["method"] == "sparse"
            assert report["cut"] == (0 if m == 0 else m + 3)
            assert report["overflow_gate"] == 4*n + 1 - m
            assert report["discarded_terms"] == 0 and report["peak_candidates"] == 2*cap
            charge = Fraction(**report["overflow_l1_bound"])
            remaining = Fraction(**report["remaining_l1_budget"])
            assert 2*charge**2 >= cap and charge > remaining and remaining < Fraction(1, 4)
            caps += 1
        if n <= 12:
            result = analyze(program, n-1, 0, use_approximation=True)
            assert result["status"] == "certified" and result["method"] == "sparse"
            assert result["max_terms"] == 1 << max(2, n)
            assert result["attempts"] == max(1, n-1)
        if n == 6:
            result = analyze(program, n-1, 0, max_terms=63)
            assert result["status"] == "certified" and result["discarded_terms"] == 1
            assert Fraction(**result["discarded_l1_bound"]) == Fraction(1, 8)
            center, radius = (Fraction(**result[key]) for key in ("estimate", "radius"))
            assert abs(Fraction(1, 4) - center) <= radius <= Fraction(1, 8)
        if n <= 8:
            for bits in range(1 << n):
                result = analyze(program, n-1, bits)
                a, b, k = (result["exact"][key] for key in ("a", "b", "k"))
                expected = expected_probability(n, bits)
                assert (Fraction(a, 1 << k), Fraction(b, 1 << k)) == expected, (n, bits)
                basis_inputs += 1

    print(f"{REVISION}: all 64 native widths; {caps} failing power-of-two probes; "
          f"12 adaptive endpoints; {basis_inputs} exact basis-input probabilities.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("repository", type=Path, help="local scaffold repository containing the pin")
    args = parser.parse_args()
    if not __debug__:
        parser.error("the audit uses assertions; run Python without -O")
    with tempfile.TemporaryDirectory() as temp:
        destination = Path(temp)
        snapshot(args.repository.resolve(), destination)
        audit(destination)
