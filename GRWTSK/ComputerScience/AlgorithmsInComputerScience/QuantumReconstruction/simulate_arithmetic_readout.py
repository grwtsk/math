#!/usr/bin/env python3
"""Ideal coherent readout of the actual exported arithmetic port amplitudes.

Local attribution: grwtsk contributors.
This uses arbitrary-real Householder state preparation in binary64. It is not
an H/T/CNOT compilation, an efficient implementation, or an asymptotic proof.
The original arithmetic inventory and coefficients come from the input packet.
"""
from __future__ import annotations

import argparse
from collections import defaultdict
import hashlib
import json
import math
from pathlib import Path

import numpy as np


def dimension(n):
    return 1 << max(0, (n-1).bit_length())


def householder_prepare(a):
    """A symmetric real unitary taking e_0 to the supplied real unit vector."""
    a = np.asarray(a, dtype=np.float64)
    assert abs(float(a @ a)-1) < 2e-13
    e0 = np.zeros(len(a))
    e0[0] = 1
    v = e0-a
    norm = float(np.linalg.norm(v))
    if norm == 0:
        U = np.eye(len(a))
    else:
        v = v/norm
        U = np.eye(len(a))-2*np.outer(v, v)
    assert float(np.max(np.abs(U[:, 0]-a))) < 2e-13
    return U


def simulate(packet_path, output):
    packet_bytes = packet_path.read_bytes()
    packet = json.loads(packet_bytes)
    rows = defaultdict(list)
    for port in packet["ports"]:
        assert port["d"]*port["u"] == port["m"]*port["n"]+2
        assert math.gcd(port["d"], port["u"]) == 1
        assert port["f_p"] == port["c_p"]*port["mu_u"]
        rows[port["m"]].append(port)
    ms = sorted(rows)
    row_dim = dimension(len(ms))
    port_dim = dimension(max(map(len, rows.values()), default=1))
    M = packet["block"]["M"]
    absolute_masses = [math.fsum(abs(p["f_p"]) for p in rows[m]) for m in ms]
    mass_squared = math.fsum(A*A for A in absolute_masses)
    assert mass_squared > 0
    B = M*mass_squared

    row_amplitudes = np.zeros(row_dim)
    row_amplitudes[:len(ms)] = np.asarray(absolute_masses)/math.sqrt(mass_squared)
    row_prepare = householder_prepare(row_amplitudes)
    prepared_rows = row_prepare[:, 0]
    final_state = np.zeros((row_dim, port_dim))
    output_rows = []
    unitary_error = float(np.max(np.abs(row_prepare.T @ row_prepare-np.eye(row_dim))))
    amplitude_error = 0.0
    H44_terms, cofactor_terms, same_n_terms = [], [], []

    for j, (m, A) in enumerate(zip(ms, absolute_masses)):
        ports = rows[m]
        f = np.asarray([p["f_p"] for p in ports], dtype=np.float64)
        z = math.fsum(f)
        H44_terms.append(z*z)
        by_u, by_n = defaultdict(list), defaultdict(list)
        for port in ports:
            by_u[port["u"]].append(port["f_p"])
            by_n[port["n"]].append(port["f_p"])
        cofactor_terms.extend(math.fsum(v)**2 for v in by_u.values())
        same_n_terms.append(math.fsum(math.fsum(v)**2 for v in by_n.values())
                            -math.fsum(x*x for x in f))
        if A == 0:
            output_rows.append({"m": m, "absolute_mass": A, "sum_f": z,
                                "row_weight": 0, "zero_port_amplitude": 0,
                                "zero_row": True})
            continue
        a = np.zeros(port_dim)
        a[:len(f)] = np.sqrt(np.abs(f)/A)
        U = householder_prepare(a)
        signs = np.ones(port_dim)
        signs[:len(f)] = np.where(f < 0, -1, 1)
        # Exact mathematical operation: unprepare * actual sign phase * prepare.
        # Multiplying by the diagonal signs preserves amplitude magnitudes.
        psi = U.T @ (signs*U[:, 0])
        final_state[j, :] = prepared_rows[j]*psi
        unitary_error = max(unitary_error, float(np.max(np.abs(U.T @ U-np.eye(port_dim)))))
        amplitude_error = max(amplitude_error, abs(float(psi[0])-z/A))
        output_rows.append({"m": m, "ports": len(ports), "absolute_mass": A,
                            "sum_f": z, "row_weight": A*A/mass_squared,
                            "zero_port_amplitude": float(psi[0]),
                            "predicted_zero_port_amplitude": z/A,
                            "zero_row": False})

    H44 = M*math.fsum(H44_terms)
    Dcof = M*math.fsum(cofactor_terms)
    Dn = M*math.fsum(same_n_terms)
    R = math.fsum((H44, -Dcof, -Dn))
    probability = math.fsum(float(a*a) for a in final_state[:, 0])
    norm = float(np.sum(final_state*final_state))
    reconstructed_H44 = B*probability
    reconstructed_R = math.fsum((reconstructed_H44, -Dcof, -Dn))
    target = packet["result"]["target_X2_over_log10"]
    assert abs(norm-1) < 2e-13
    assert unitary_error < 2e-13
    assert amplitude_error < 2e-13
    assert abs(probability-H44/B) < 2e-13
    assert abs(R-packet["result"]["R_signed"]) < 1e-8
    assert abs(reconstructed_R-R) < 1e-8

    out = {
        "author": "grwtsk contributors",
        "status": "FINITE_IDEAL_COHERENT_READOUT_PASS",
        "script_sha256": hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
        "input_packet_sha256": hashlib.sha256(packet_bytes).hexdigest(),
        "arithmetic_source_commit": packet["source_commit"],
        "X": packet["parameters"]["X"], "block": packet["block"],
        "arithmetic_source": "All exported original ports, complete signed f_p, and the original row grouping",
        "implementation": "Binary64 arbitrary-real Householder state preparation; ideal controlled real unitaries",
        "ht_cnot_emitted_circuit": "NOT_CONSTRUCTED",
        "uniform_state_preparation_cost_or_error": "NOT_ESTABLISHED",
        "precision_scope": "Finite floating-point consistency check, not an outward interval or Lean certificate",
        "register_dimensions": {"rows": row_dim, "ports": port_dim,
                                "total_real_state_amplitudes": row_dim*port_dim},
        "state_norm_squared": norm,
        "max_unitarity_entrywise_error": unitary_error,
        "max_zero_amplitude_error": amplitude_error,
        "probability_zero_port": probability,
        "expected_probability_H44_over_B": H44/B,
        "B": B, "H44": H44, "D_cofactor": Dcof, "D_same_n_distinct_u": Dn,
        "R_signed": R, "H44_from_readout": reconstructed_H44,
        "R_from_readout": reconstructed_R,
        "R_reconstruction_absolute_error": abs(reconstructed_R-R),
        "target_X2_over_log10": target,
        "probability_error_budget_for_unit_target": target/B,
        "raw_error_at_probability_precision_1_over_32": B/32,
        "raw_error_1_over_32_divided_by_target": B/(32*target),
        "collision_center_probability": (Dcof+Dn)/B,
        "current_probability_excess_over_collision_center": R/B,
        "necessary_small_center_statement": "|B*p-Dcofactor-Dsame_n| <= C*X^2/(log X)^10 uniformly",
        "conclusion": "Coherent cancellation exactly re-encodes the same arithmetic energy; Equation (38) remains unproved",
        "rows": output_rows,
    }
    output.write_text(json.dumps(out, indent=2)+"\n")
    print(json.dumps({k: out[k] for k in (
        "status", "script_sha256", "input_packet_sha256", "probability_zero_port", "H44",
        "R_signed", "R_from_readout", "R_reconstruction_absolute_error",
        "probability_error_budget_for_unit_target", "max_unitarity_entrywise_error")}, indent=2))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("packet", type=Path, help="Actual-port JSON from radial_arithmetic_simulator.py")
    parser.add_argument("--output", type=Path, default=Path(__file__).with_name("arithmetic_coherent_readout.json"))
    args = parser.parse_args()
    simulate(args.packet, args.output)
