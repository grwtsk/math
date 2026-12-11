import GRWTSK.QuantumTheory.QuantumComputation.ThresholdEvidence

/-!
# Verified decision lemmas

The scaffold trainer proposed the proof bodies for candidate set `second-round`.
The definitions and exercise statements come from grwtsk/math at `3bfff5686d10ac70d70f56ee89010861b5396bca`.
This module gives the kernel-verified training and held-out results stable names.
Each declaration records the digest of its original, anonymous exercise file.
-/
set_option autoImplicit false

namespace GRWTSK.QuantumTheory.QuantumComputation.ThresholdDecisionLemmas

/-- Exercise `double-resolution`. Source stage: updated holdout. Verified candidate SHA-256 `8e58d5a54840732cb8ff9abeb3f90b33add45fc6a692557724bb6debe569de77`. -/
theorem double_resolution (ticks unit : Nat) : GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf (2 * ticks) (2 * unit) ↔ GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf ticks unit := by
  simp only [GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf] at *
  omega

/-- Exercise `lower-third-below-half`. Source stage: train. Verified candidate SHA-256 `0baaf88e2a5b506a4a16b2def50e4d2fbba9e52ed57affcc513cb454c9004545`. -/
theorem lower_third_below_half (mark scale : Nat) (low : 3 * mark ≤ scale) : ¬ GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf mark scale := by
  simp only [GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf] at *
  omega

/-- Exercise `perturbed-high-decision`. Source stage: incoming baseline. Verified candidate SHA-256 `c9c800120ffeaf8b455cbe1ec71d7bb5f2020c057198613eb9934e2e2de09a8e`. -/
theorem perturbed_high_decision (signal meter den drift : Nat) (high : 2 * den ≤ 3 * signal) (close : GRWTSK.QuantumComputation.ThresholdEvidence.WithinError signal meter drift) (room : GRWTSK.QuantumComputation.ThresholdEvidence.SafeRadius den drift) : GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf meter den := by
  simp only [GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf, GRWTSK.QuantumComputation.ThresholdEvidence.SafeRadius, GRWTSK.QuantumComputation.ThresholdEvidence.WithinError] at *
  omega

/-- Exercise `perturbed-low-decision`. Source stage: incoming baseline. Verified candidate SHA-256 `c62928e4707846f4a5d7612d0d676627957f4cd36806cf865f1fa0c3867abd13`. -/
theorem perturbed_low_decision (signal meter den drift : Nat) (low : 3 * signal ≤ den) (close : GRWTSK.QuantumComputation.ThresholdEvidence.WithinError signal meter drift) (room : GRWTSK.QuantumComputation.ThresholdEvidence.SafeRadius den drift) : ¬ GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf meter den := by
  simp only [GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf, GRWTSK.QuantumComputation.ThresholdEvidence.SafeRadius, GRWTSK.QuantumComputation.ThresholdEvidence.WithinError] at *
  omega

/-- Exercise `propagated-reading`. Source stage: updated holdout. Verified candidate SHA-256 `31e7bdf33ffe53a023ea8cb8433410605b5e6bb5f50d4a4d1697ade15bd6caac`. -/
theorem propagated_reading (truth first second e f : Nat) (one : GRWTSK.QuantumComputation.ThresholdEvidence.WithinError truth first e) (two : GRWTSK.QuantumComputation.ThresholdEvidence.WithinError first second f) : GRWTSK.QuantumComputation.ThresholdEvidence.WithinError truth second (e + f) := by
  simp only [GRWTSK.QuantumComputation.ThresholdEvidence.WithinError] at *
  omega

/-- Exercise `shrinking-radius`. Source stage: train. Verified candidate SHA-256 `1217afafb1c0042bbaa9b28f68e37349f1a247cca8bb59100d4e99a398b90780`. -/
theorem shrinking_radius (scale coarse fine : Nat) (safe : GRWTSK.QuantumComputation.ThresholdEvidence.SafeRadius scale coarse) (smaller : fine ≤ coarse) : GRWTSK.QuantumComputation.ThresholdEvidence.SafeRadius scale fine := by
  simp only [GRWTSK.QuantumComputation.ThresholdEvidence.SafeRadius] at *
  omega

/-- Exercise `upper-third-strict-half`. Source stage: train. Verified candidate SHA-256 `438fd950977edb6f6890d42463de19f0c76549ce650c7b5dafd9898f3b82bdef`. -/
theorem upper_third_strict_half (mark scale : Nat) (positive : 0 < scale) (high : 2 * scale ≤ 3 * mark) : GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf mark scale := by
  simp only [GRWTSK.QuantumComputation.ThresholdEvidence.AboveHalf] at *
  omega

/-- Exercise `zero-error-recovers-count`. Source stage: train. Verified candidate SHA-256 `567810b8e9a43fba84d3f60d343f4de0c0a44ddc56bbb3f7bcb724f8acf2ea4b`. -/
theorem zero_error_recovers_count (truth reading : Nat) (calibrated : GRWTSK.QuantumComputation.ThresholdEvidence.WithinError truth reading 0) : truth = reading := by
  simp only [GRWTSK.QuantumComputation.ThresholdEvidence.WithinError] at *
  omega

end GRWTSK.QuantumTheory.QuantumComputation.ThresholdDecisionLemmas
