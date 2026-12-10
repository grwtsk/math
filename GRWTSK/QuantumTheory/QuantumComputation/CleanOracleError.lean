import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.ProdL2
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
# Coherent error of a computed XOR bit

Each work basis label controls an actual target-bit swap on two orthogonal
copies of an arbitrary complex reference space. On a label where the controls
match, the actual and ideal copies agree exactly. On every other label their
difference has norm at most twice the norm of that block. Orthogonal summation
converts this into twice the square root of the erroneous Born mass, and a
unitary inverse preparation preserves the distance.

The final mass estimate allows each input its own target/reference vector.
It assumes that the preparation leaves the input label intact and acts on its
clean workspace with the supplied amplitudes. The results concern the vector
norm on that input subspace. Circuit synthesis and running time are separate.
-/

namespace GRWTSK.QuantumComputation.CleanOracleError

/-- The two target-bit amplitudes may themselves be arbitrary reference vectors. -/
abbrev Target (R : Type*) := WithLp 2 (R × R)

/-- Orthogonal work labels, each carrying both target-bit amplitudes. -/
abbrev State (ι R : Type*) := PiLp 2 (fun _ : ι => Target R)

variable {ι R : Type*} [Fintype ι] [NormedAddCommGroup R] [InnerProductSpace ℂ R]

/-- Controlled XOR on the target, acting as the identity on its reference. -/
noncomputable def targetXor (b : Bool) : Target R ≃ₗᵢ[ℂ] Target R :=
  if b then LinearIsometryEquiv.withLpProdComm 2 ℂ R R
  else LinearIsometryEquiv.refl ℂ _

/-- The coherent copy is a unitary on the entire finite orthogonal direct sum. -/
noncomputable def copy (bit : ι → Bool) : State ι R ≃ₗᵢ[ℂ] State ι R :=
  LinearIsometryEquiv.piLpCongrRight 2 (fun i => targetXor (R := R) (bit i))

/-- Squared mass on all work labels whose computed bit differs from the ideal bit. -/
noncomputable def badMass (actual ideal : ι → Bool) (ψ : State ι R) : ℝ :=
  ∑ i, if actual i = ideal i then 0 else ‖ψ i‖ ^ 2

/-- Orthogonality of the work labels bounds the squared error before uncomputation. -/
theorem copy_dist_sq_le (actual ideal : ι → Bool) (ψ : State ι R) :
    dist (copy actual ψ) (copy ideal ψ) ^ 2 ≤ 4 * badMass actual ideal ψ := by
  rw [PiLp.dist_sq_eq_of_L2, badMass, Finset.mul_sum]
  apply Finset.sum_le_sum
  intro i _
  change dist (targetXor (actual i) (ψ i)) (targetXor (ideal i) (ψ i)) ^ 2 ≤ _
  by_cases h : actual i = ideal i
  · simp [h]
  · simp only [h, ite_false]
    have hd : dist (targetXor (actual i) (ψ i)) (targetXor (ideal i) (ψ i)) ≤ 2 * ‖ψ i‖ := by
      simpa [dist_eq_norm, two_mul] using
        norm_sub_le (targetXor (actual i) (ψ i)) (targetXor (ideal i) (ψ i))
    calc
      _ ≤ (2 * ‖ψ i‖) ^ 2 := pow_le_pow_left₀ dist_nonneg hd 2
      _ = _ := by ring

/-- The prepared actual and ideal copies remain close after uncomputation.
Commutation on the input identifies the uncomputed ideal copy with ideal XOR. -/
theorem clean_oracle_dist_le (prepare : State ι R ≃ₗᵢ[ℂ] State ι R)
    (actual ideal : ι → Bool) (ψ : State ι R) {ε : ℝ}
    (hmass : badMass actual ideal (prepare ψ) ≤ ε)
    (hcomm : prepare (copy ideal ψ) = copy ideal (prepare ψ)) :
    dist (prepare.symm (copy actual (prepare ψ))) (copy ideal ψ) ≤ 2 * Real.sqrt ε := by
  rw [← prepare.isometry.dist_eq, prepare.apply_symm_apply, hcomm]
  have herr := copy_dist_sq_le actual ideal (prepare ψ)
  have hε : 0 ≤ ε := by
    apply le_trans _ hmass
    unfold badMass
    exact Finset.sum_nonneg fun i _ => by split <;> positivity
  nlinarith [Real.sq_sqrt hε, Real.sqrt_nonneg ε,
    dist_nonneg (x := copy actual (prepare ψ)) (y := copy ideal (prepare ψ))]

section Input

variable {X W : Type*} [Fintype X] [Fintype W]

/-- The work amplitudes can depend on the input label, while the corresponding
target/reference vector can be entangled with that input. -/
noncomputable def prepared (amp : X → W → ℂ) (v : State X R) : State (X × W) R :=
  WithLp.toLp 2 fun p => amp p.1 p.2 • v p.1

/-- A per-input probability bound controls the mass of every coherent input. -/
theorem prepared_badMass_le (amp : X → W → ℂ) (v : State X R)
    (out : X → W → Bool) (answer : X → Bool) {ε : ℝ}
    (h : ∀ x, (∑ w, if out x w = answer x then 0 else ‖amp x w‖ ^ 2) ≤ ε) :
    badMass (fun p => out p.1 p.2) (fun p => answer p.1) (prepared amp v) ≤ ε * ‖v‖ ^ 2 := by
  rw [badMass, Fintype.sum_prod_type, PiLp.norm_sq_eq_of_L2, Finset.mul_sum]
  apply Finset.sum_le_sum
  intro x _
  calc
    _ = (∑ w, if out x w = answer x then 0 else ‖amp x w‖ ^ 2) * ‖v x‖ ^ 2 := by
      rw [Finset.sum_mul]
      apply Finset.sum_congr rfl
      intro w _
      by_cases heq : out x w = answer x <;>
        simp [heq, prepared, norm_smul, mul_pow]
    _ ≤ _ := mul_le_mul_of_nonneg_right (h x) (sq_nonneg _)

/-- Ideal XOR depends only on the preserved input, so it commutes with creating
the input-dependent work amplitudes. This uses linearity on the reference. -/
theorem copy_prepared (answer : X → Bool) (amp : X → W → ℂ) (v : State X R) :
    copy (fun p : X × W => answer p.1) (prepared amp v) = prepared amp (copy answer v) := by
  ext p : 1
  change targetXor (answer p.1) (amp p.1 p.2 • v p.1) =
    amp p.1 p.2 • targetXor (answer p.1) (v p.1)
  exact map_smul _ _ _

/-- The same embedding is used for the ideal input and output with clean workspace. -/
noncomputable def clean [DecidableEq W] (w₀ : W) (v : State X R) : State (X × W) R :=
  prepared (fun _ w => if w = w₀ then 1 else 0) v

/-- Uniform per-input bounded error implies coherent clean XOR on every normalized
input, including an arbitrary reference. The preparation's single specified
action on clean inputs suffices; its action off that subspace is unrestricted. -/
theorem clean_xor_error_le [DecidableEq W] (w₀ : W)
    (prepare : State (X × W) R ≃ₗᵢ[ℂ] State (X × W) R)
    (amp : X → W → ℂ) (hprepare : ∀ v, prepare (clean w₀ v) = prepared amp v)
    (out : X → W → Bool) (answer : X → Bool) {ε : ℝ}
    (herr : ∀ x, (∑ w, if out x w = answer x then 0 else ‖amp x w‖ ^ 2) ≤ ε)
    (v : State X R) (hv : ‖v‖ = 1) :
    dist (prepare.symm (copy (fun p => out p.1 p.2) (prepare (clean w₀ v))))
      (clean w₀ (copy answer v)) ≤ 2 * Real.sqrt ε := by
  have hideal : copy (fun p : X × W => answer p.1) (clean w₀ v) = clean w₀ (copy answer v) :=
    copy_prepared _ _ _
  rw [← hideal]
  apply clean_oracle_dist_le
  · rw [hprepare]
    simpa [hv] using prepared_badMass_le amp v out answer herr
  · rw [hideal, hprepare, hprepare, copy_prepared]

end Input

end GRWTSK.QuantumComputation.CleanOracleError
