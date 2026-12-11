/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Exact odd-row indices for the original cofactor ports in #1884.
The mathematical proof and verification scope are in ShiftTwoOddRowIndex.md.
-/
import GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoArithmeticCore

set_option autoImplicit false
noncomputable section

namespace GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoOddRowIndex
open ShiftTwoArithmeticCore ShiftTwoCofactorPorts ShiftTwoCofactorCollisions
open ShiftTwoRadialSource
open scoped BigOperators

/-- Multiply a modular inverse by -2, using only natural operations.
The auxiliary CRT witness is 0 modulo n and 1 modulo d. -/
def shiftResidue {n d : ℕ} (unit : n.Coprime d) : ℕ :=
  (2 * (d - 1)) * ((Nat.chineseRemainder unit 0 1).val / n)

theorem shiftResidue_solves {n d : ℕ} (unit : n.Coprime d) (hd : 0 < d) :
    d ∣ shiftResidue unit * n + 2 := by
  let t := Nat.chineseRemainder unit 0 1
  have hdiv : n ∣ t.val := Nat.modEq_zero_iff_dvd.mp t.property.1
  have htn : t.val / n * n = t.val := Nat.div_mul_cancel hdiv
  apply Nat.modEq_zero_iff_dvd.mp
  change (2 * (d - 1)) * (t.val / n) * n + 2 ≡ 0 [MOD d]
  rw [Nat.mul_assoc, htn]
  have h := (t.property.2.mul_left (2 * (d - 1))).add_right 2
  have hid : (2 * (d - 1)) * 1 + 2 = d * 2 := by omega
  rw [hid] at h
  exact h.trans (Nat.modEq_zero_iff_dvd.mpr (dvd_mul_right d 2))

theorem oneColumn {n d m : ℕ} (unit : n.Coprime d) (hd : 0 < d) :
    d ∣ m*n+2 ↔ m ≡ shiftResidue unit [MOD d] := by
  have ha := Nat.modEq_zero_iff_dvd.mpr (shiftResidue_solves unit hd)
  constructor
  · intro h
    have hmul := (Nat.modEq_zero_iff_dvd.mpr h).trans ha.symm
    exact Nat.ModEq.cancel_right_of_coprime unit.symm
      (Nat.ModEq.add_right_cancel' 2 hmul)
  · intro h
    exact Nat.modEq_zero_iff_dvd.mp (((h.mul_right n).add_right 2).trans ha)

theorem twoCoprimePeriod {d e : ℕ} (hd : Odd d) (he : Odd e) :
    Nat.Coprime 2 (Nat.lcm d e) := by
  obtain ⟨q, hq⟩ := Nat.lcm_dvd (dvd_mul_right d e) (dvd_mul_left e d)
  have hprod := hd.mul he
  rw [hq] at hprod
  exact (Nat.odd_mul.mp hprod).1.coprime_two_right.symm

/-- Least representative of the *odd* class, including modulus-one inputs. -/
def oddRoot {a b d e : ℕ} (h : a ≡ b [MOD Nat.gcd d e])
    (hc : Nat.Coprime 2 (Nat.lcm d e)) : ℕ :=
  (Nat.chineseRemainder hc 1 (Nat.chineseRemainder' h).val).val

theorem oddRoot_lt {a b d e : ℕ} (h : a ≡ b [MOD Nat.gcd d e])
    (hc : Nat.Coprime 2 (Nat.lcm d e)) (hd : d ≠ 0) (he : e ≠ 0) :
    oddRoot h hc < 2 * Nat.lcm d e :=
  Nat.chineseRemainder_lt_mul hc _ _ (by decide) (Nat.lcm_ne_zero hd he)

theorem odd_class {a b d e m : ℕ} (h : a ≡ b [MOD Nat.gcd d e])
    (hc : Nat.Coprime 2 (Nat.lcm d e)) :
    (Odd m ∧ m ≡ a [MOD d] ∧ m ≡ b [MOD e]) ↔
      m ≡ oddRoot h hc [MOD 2 * Nat.lcm d e] := by
  let c := Nat.chineseRemainder' h
  let r := Nat.chineseRemainder hc 1 c.val
  have hp : Odd m ↔ m ≡ 1 [MOD 2] := by simp [Nat.odd_iff, Nat.ModEq]
  change _ ↔ m ≡ r.val [MOD 2 * Nat.lcm d e]
  rw [← Nat.modEq_and_modEq_iff_modEq_mul hc]
  constructor
  · rintro ⟨ho, h₁, h₂⟩
    exact ⟨(hp.mp ho).trans r.property.1.symm,
      (Nat.mod_lcm (h₁.trans c.property.1.symm)
        (h₂.trans c.property.2.symm)).trans r.property.2.symm⟩
  · rintro ⟨ho, hm⟩
    have h' := hm.trans r.property.2
    exact ⟨hp.mpr (ho.trans r.property.1),
      (Nat.ModEq.of_dvd (Nat.dvd_lcm_left d e) h').trans c.property.1,
      (Nat.ModEq.of_dvd (Nat.dvd_lcm_right d e) h').trans c.property.2⟩

theorem compatible_iff {a b d e : ℕ} (hc : Nat.Coprime 2 (Nat.lcm d e)) :
    (∃ m, Odd m ∧ m ≡ a [MOD d] ∧ m ≡ b [MOD e]) ↔
      a ≡ b [MOD Nat.gcd d e] := by
  constructor
  · rintro ⟨m, _, h₁, h₂⟩
    exact (Nat.ModEq.of_dvd (Nat.gcd_dvd_left d e) h₁).symm.trans
      (Nat.ModEq.of_dvd (Nat.gcd_dvd_right d e) h₂)
  · intro h
    exact ⟨oddRoot h hc, (odd_class h hc).mpr (Nat.ModEq.refl _)⟩

theorem raw_class {n v d e m : ℕ} (h₁ : n.Coprime d) (h₂ : v.Coprime e)
    (hd : 0 < d) (he : 0 < e) (hc : Nat.Coprime 2 (Nat.lcm d e))
    (h : shiftResidue h₁ ≡ shiftResidue h₂ [MOD Nat.gcd d e]) :
    (Odd m ∧ d ∣ m*n+2 ∧ e ∣ m*v+2) ↔ m ≡ oddRoot h hc [MOD 2 * Nat.lcm d e] := by
  rw [oneColumn h₁ hd, oneColumn h₂ he]
  exact odd_class h hc

/-- The generalized CRT compatibility check can be performed on the columns. -/
theorem column_compatibility {n v d e : ℕ} (hn : n.Coprime d) (hv : v.Coprime e)
    (hd : 0 < d) (he : 0 < e) (ho : Odd d) :
    shiftResidue hn ≡ shiftResidue hv [MOD Nat.gcd d e] ↔ n ≡ v [MOD Nat.gcd d e] := by
  let g := Nat.gcd d e
  have hgd : g ∣ d := Nat.gcd_dvd_left d e
  have hge : g ∣ e := Nat.gcd_dvd_right d e
  have hgn : g.Coprime n := Nat.Coprime.of_dvd_left hgd hn.symm
  have hgv : g.Coprime v := Nat.Coprime.of_dvd_left hge hv.symm
  have hgo : Odd g := by
    obtain ⟨q,hq⟩ := hgd
    rw [hq] at ho
    exact (Nat.odd_mul.mp ho).1
  have h₁ := Nat.ModEq.of_dvd hgd (Nat.modEq_zero_iff_dvd.mpr (shiftResidue_solves hn hd))
  have h₂ := Nat.ModEq.of_dvd hge (Nat.modEq_zero_iff_dvd.mpr (shiftResidue_solves hv he))
  have h₁' : shiftResidue hn*(n*v)+2*v ≡ 0 [MOD g] := by
    simpa only [Nat.add_mul, Nat.mul_assoc, Nat.zero_mul] using h₁.mul_right v
  have h₂' : shiftResidue hv*(n*v)+2*n ≡ 0 [MOD g] := by
    simpa only [Nat.add_mul, Nat.mul_assoc, Nat.zero_mul, Nat.mul_comm v n] using h₂.mul_right n
  have hsum := h₁'.trans h₂'.symm
  constructor
  · intro hab
    have ht := Nat.ModEq.add_left_cancel (hab.mul_right (n*v)) hsum
    exact (Nat.ModEq.cancel_left_of_coprime hgo.coprime_two_right ht).symm
  · intro hnv
    have ht := Nat.ModEq.add_right_cancel (hnv.symm.mul_left 2) hsum
    have hprod : (shiftResidue hn*n)*v ≡ (shiftResidue hv*n)*v [MOD g] := by
      simpa only [Nat.mul_assoc] using ht
    exact Nat.ModEq.cancel_right_of_coprime hgn (Nat.ModEq.cancel_right_of_coprime hgv hprod)

/-- Number of nonnegative indices whose row is strictly below t. -/
def below (r P t : ℕ) := if t ≤ r then 0 else (t-1-r)/P+1

theorem lt_below {r P t k : ℕ} (hP : 0 < P) :
    k < below r P t ↔ r + P*k < t := by
  unfold below
  split_ifs with h
  · omega
  · have hd : k ≤ (t-1-r)/P ↔ k*P ≤ t-1-r := Nat.le_div_iff_mul_le hP
    rw [Nat.mul_comm k P] at hd
    omega

theorem indexBounds {r P A B k : ℕ} (hP : 0 < P) :
    k ∈ Finset.Ico (below r P A) (below r P B) ↔
      A ≤ r + P*k ∧ r + P*k < B := by
  rw [Finset.mem_Ico]
  have ha := lt_below (r := r) (t := A) (k := k) hP
  have hb := lt_below (r := r) (t := B) (k := k) hP
  omega

def portAt (m n d : ℕ) : PortLabel := (((m,n),d), cofactor ((m,n),d))
def pairAt (θ : CRTKey) (m : ℕ) : PairLabel :=
  (portAt m θ.1.1 θ.2.1, portAt m θ.1.2 θ.2.2)

def side (X : ℕ) (b : BlockLabel) (m n d : ℕ) : Prop :=
  (m,n) ∈ blockMask X b ∧ 1 ≤ d ∧ d ≤ divisorCutoff X ∧
  Squarefree d ∧ Nat.Coprime d (cofactor ((m,n),d))

def keep (X : ℕ) (b : BlockLabel) (θ : CRTKey) (m : ℕ) : Prop :=
  side X b m θ.1.1 θ.2.1 ∧ side X b m θ.1.2 θ.2.2 ∧
  θ.1.1 ≠ θ.1.2 ∧ (pairAt θ m).1.2 ≠ (pairAt θ m).2.2 ∧
  smallGcd X (pairAt θ m) ∧ largeDet X (pairAt θ m)

private theorem portAt_mem {X m n d : ℕ} {b : BlockLabel} :
    portAt m n d ∈ ports (blockMask X b) (divisorCutoff X) ↔
      d ∣ m*n+2 ∧ side X b m n d := by
  classical
  simp [portAt, port_mem_iff, admissibleLabels, divisorLabels, side, and_assoc,
    and_left_comm, and_comm]

theorem pairAt_mem {X m : ℕ} {b : BlockLabel} {θ : CRTKey} :
    pairAt θ m ∈ crtFiber X b θ ↔
      θ.2.1 ∣ m*θ.1.1+2 ∧ θ.2.2 ∣ m*θ.1.2+2 ∧ keep X b θ m := by
  classical
  rcases θ with ⟨⟨n,v⟩,d,e⟩
  simp only [crtFiber, corePairs, smallGcdPairs, pairSpace, genuinePairs,
    Finset.mem_filter, Finset.mem_product, keep, pairAt, portAt_mem]
  simp only [crtKey, nLabel, row, portAt, and_true, true_and]
  tauto

theorem reconstructed {X : ℕ} {b : BlockLabel} {θ : CRTKey} {p : PairLabel}
    (hp : p ∈ crtFiber X b θ) : p = pairAt θ (row p.1) := by
  obtain ⟨hmem, hrow, _, _⟩ := Finset.mem_filter.mp (crtFiber_mem_genuine hp)
  obtain ⟨hp₁,hp₂⟩ := Finset.mem_product.mp hmem
  have h₁ := (port_mem_iff.mp hp₁).2
  have h₂ := (port_mem_iff.mp hp₂).2
  rw [← crtFiber_key_eq hp]
  rcases p with ⟨⟨⟨⟨m,n⟩,d⟩,u⟩,⟨⟨⟨s,v⟩,e⟩,w⟩⟩
  change m = s at hrow
  subst s
  change u = cofactor ((m,n),d) at h₁
  change w = cofactor ((m,v),e) at h₂
  subst u
  subst w
  rfl

def indices (X : ℕ) (b : BlockLabel) (θ : CRTKey) (r P A B : ℕ) : Finset ℕ := by
  classical
  exact (Finset.Ico (below r P A) (below r P B)).filter
    (fun k => keep X b θ (r+P*k))

/-- A,B may be the exact intersection of the two radial clips, or any
enclosing half-open interval. The literal mask in keep makes both exact. -/
theorem fiber_eq_image (X : ℕ) (b : BlockLabel) (θ : CRTKey) (r P A B : ℕ)
    (hP : 0 < P) (hr : r < P)
    (hclass : ∀ m, (Odd m ∧ θ.2.1 ∣ m*θ.1.1+2 ∧ θ.2.2 ∣ m*θ.1.2+2) ↔ m ≡ r [MOD P])
    (hclip : ∀ p ∈ crtFiber X b θ, A ≤ row p.1 ∧ row p.1 < B) :
    crtFiber X b θ = (indices X b θ r P A B).image (fun k => pairAt θ (r+P*k)) := by
  classical
  ext p
  constructor
  · intro hp
    let m := row p.1
    have heq : p = pairAt θ m := reconstructed hp
    have hmem : pairAt θ m ∈ crtFiber X b θ := heq ▸ hp
    have hm := pairAt_mem.mp hmem
    have ho : Odd m := (block_mem_odd hm.2.2.1.1).1
    have hmod := (hclass m).mp ⟨ho, hm.1, hm.2.1⟩
    have hf : r + P*(m/P) = m := by
      have h := Nat.mod_add_div m P
      rw [Nat.mod_eq_of_modEq hmod hr] at h
      exact h
    apply Finset.mem_image.mpr
    refine ⟨m/P, Finset.mem_filter.mpr ⟨(indexBounds hP).mpr ?_, ?_⟩, ?_⟩
    · rw [hf]
      exact hclip p hp
    · rw [hf]
      exact hm.2.2
    · rw [hf]
      exact heq.symm
  · intro hp
    obtain ⟨k,hk,rfl⟩ := Finset.mem_image.mp hp
    have hk' := (Finset.mem_filter.mp hk).2
    have hmod : r+P*k ≡ r [MOD P] := by simp [Nat.ModEq]
    have hm := (hclass _).mpr hmod
    exact pairAt_mem.mpr ⟨hm.2.1, hm.2.2, hk'⟩

/-- Specialization using only key data, with no preselected witness row.
The row-dependent mask inside indices clips both radial windows. -/
theorem canonical_fiber_on (X : ℕ) (b : BlockLabel) (θ : CRTKey)
    (h₁ : Nat.Coprime θ.1.1 θ.2.1) (h₂ : Nat.Coprime θ.1.2 θ.2.2)
    (hd : 0 < θ.2.1) (he : 0 < θ.2.2) (ho : Odd θ.2.1) (ho' : Odd θ.2.2)
    (hcol : θ.1.1 ≡ θ.1.2 [MOD Nat.gcd θ.2.1 θ.2.2]) (A B : ℕ)
    (hclip : ∀ p ∈ crtFiber X b θ, A ≤ row p.1 ∧ row p.1 < B) :
    let h := (column_compatibility h₁ h₂ hd he ho).mpr hcol
    let hc := twoCoprimePeriod ho ho'
    let r := oddRoot h hc
    let P := 2 * crtPeriod θ
    crtFiber X b θ = (indices X b θ r P A B).image (fun k => pairAt θ (r+P*k)) := by
  dsimp only
  apply fiber_eq_image
  · have hl : 0 < crtPeriod θ := Nat.pos_of_ne_zero (Nat.lcm_ne_zero hd.ne' he.ne')
    omega
  · exact oddRoot_lt _ _ hd.ne' he.ne'
  · intro m
    exact raw_class h₁ h₂ hd he _ _
  · exact hclip

theorem canonical_fiber (X : ℕ) (b : BlockLabel) (θ : CRTKey)
    (h₁ : Nat.Coprime θ.1.1 θ.2.1) (h₂ : Nat.Coprime θ.1.2 θ.2.2)
    (hd : 0 < θ.2.1) (he : 0 < θ.2.2) (ho : Odd θ.2.1) (ho' : Odd θ.2.2)
    (hcol : θ.1.1 ≡ θ.1.2 [MOD Nat.gcd θ.2.1 θ.2.2]) :
    let h := (column_compatibility h₁ h₂ hd he ho).mpr hcol
    let hc := twoCoprimePeriod ho ho'
    let r := oddRoot h hc
    let P := 2 * crtPeriod θ
    crtFiber X b θ = (indices X b θ r P b.1 (2*b.1)).image (fun k => pairAt θ (r+P*k)) :=
  canonical_fiber_on X b θ h₁ h₂ hd he ho ho' hcol _ _ (fun _ hp => crtFiber_row_dyadic_bounds hp)

theorem index_injective (θ : CRTKey) (r P : ℕ) (hP : 0 < P) :
    Function.Injective (fun k => pairAt θ (r+P*k)) := by
  intro i j hij
  have h := congrArg (fun p : PairLabel => row p.1) hij
  change r+P*i = r+P*j at h
  exact Nat.eq_of_mul_eq_mul_left hP (Nat.add_left_cancel h)

/-- Euclidean quotient is a left inverse of the actual pair reconstruction. -/
theorem quotient_at_index (θ : CRTKey) {r P : ℕ} (hr : r < P) (k : ℕ) :
    row (pairAt θ (r+P*k)).1 / P = k := by
  change (r+P*k)/P = k
  have hm : r + P*k ≡ r [MOD P] := by simp [Nat.ModEq]
  have h := Nat.mod_add_div (r+P*k) P
  rw [Nat.mod_eq_of_modEq hm hr] at h
  exact Nat.eq_of_mul_eq_mul_left (by omega : 0 < P) (Nat.add_left_cancel h)

theorem exact_card_and_capacity (X : ℕ) (b : BlockLabel) (θ : CRTKey)
    (r P A B : ℕ) (hP : 0 < P)
    (heq : crtFiber X b θ = (indices X b θ r P A B).image (fun k => pairAt θ (r+P*k))) :
    (crtFiber X b θ).card = (indices X b θ r P A B).card ∧
    (crtFiber X b θ).card ≤ below r P B - below r P A := by
  classical
  have hcard : (crtFiber X b θ).card = (indices X b θ r P A B).card := by
    rw [heq]
    exact Finset.card_image_of_injective _ (index_injective θ r P hP)
  refine ⟨hcard, ?_⟩
  rw [hcard]
  have h := Finset.card_le_card (Finset.filter_subset
    (fun k => keep X b θ (r+P*k)) (Finset.Ico (below r P A) (below r P B)))
  simpa [indices] using h

theorem signed_index_sum (X : ℕ) (b : BlockLabel) (θ : CRTKey) (r P : ℕ)
    (J : Finset ℕ) (hP : 0 < P)
    (heq : crtFiber X b θ = J.image (fun k => pairAt θ (r+P*k))) :
    crtFiberValue X b θ = ∑ k ∈ J, pairWeight X (pairAt θ (r+P*k)) := by
  classical
  change (∑ p ∈ crtFiber X b θ, pairWeight X p) = _
  rw [heq, Finset.sum_image]
  exact fun _ _ _ _ h => index_injective θ r P hP h

/-- First natural row strictly above the lower radial endpoint.
Taking the signed floor before clamping also covers windows wider than X. -/
def lowerRow (X n : ℕ) : ℕ :=
  (⌊((X : ℝ) - windowWidth X) / (n : ℝ)⌋ + 1 : ℤ).toNat

def clipLo (X : ℕ) (b : BlockLabel) (θ : CRTKey) : ℕ :=
  max (max b.1 (vaughanCut X + 1)) (max (lowerRow X θ.1.1) (lowerRow X θ.1.2))

def clipHi (X : ℕ) (b : BlockLabel) (θ : CRTKey) : ℕ :=
  min (2*b.1) (min (X/θ.1.1+1) (X/θ.1.2+1))

private theorem lowerRow_le {X n m : ℕ} (hn : 0 < n) :
    lowerRow X n ≤ m ↔ (X : ℝ) - windowWidth X < (m : ℝ)*n := by
  unfold lowerRow
  rw [Int.toNat_le, ← Int.lt_iff_add_one_le, Int.floor_lt, Int.cast_natCast]
  exact div_lt_iff₀ (by exact_mod_cast hn)

/-- The concrete half-open interval is equivalent to all row-size tests on
both original columns together. -/
theorem clip_iff {X m : ℕ} {b : BlockLabel} {θ : CRTKey}
    (h₁ : 0 < θ.1.1) (h₂ : 0 < θ.1.2) :
    (clipLo X b θ ≤ m ∧ m < clipHi X b θ) ↔
      b.1 ≤ m ∧ m < 2*b.1 ∧ vaughanCut X < m ∧
      ((X : ℝ)-windowWidth X < (m : ℝ)*θ.1.1 ∧ m*θ.1.1 ≤ X) ∧
      ((X : ℝ)-windowWidth X < (m : ℝ)*θ.1.2 ∧ m*θ.1.2 ≤ X) := by
  simp only [clipLo, clipHi, max_le_iff, lt_min_iff, lowerRow_le h₁, lowerRow_le h₂,
    Nat.lt_succ_iff, Nat.succ_le_iff, Nat.le_div_iff_mul_le h₁, Nat.le_div_iff_mul_le h₂]
  tauto

theorem fiber_row_clip {X : ℕ} {b : BlockLabel} {θ : CRTKey} {p : PairLabel}
    (h₁ : 0 < θ.1.1) (h₂ : 0 < θ.1.2) (hp : p ∈ crtFiber X b θ) :
    clipLo X b θ ≤ row p.1 ∧ row p.1 < clipHi X b θ := by
  have hd := crtFiber_row_dyadic_bounds hp
  have hr := crtFiber_row_radial_bounds hp
  have hpair := Finset.mem_product.mp (Finset.mem_filter.mp (crtFiber_mem_genuine hp)).1
  have hv : vaughanCut X < row p.1 := (Finset.mem_filter.mp
    (mem_ports_properties hpair.1).1).2.1
  exact (clip_iff h₁ h₂).2 ⟨hd.1, hd.2, hv, ⟨hr.1.1, by exact_mod_cast hr.1.2⟩,
    ⟨hr.2.1, by exact_mod_cast hr.2.2⟩⟩

/-- Canonical reindexing using both exact radial endpoints. -/
theorem canonical_clipped_fiber (X : ℕ) (b : BlockLabel) (θ : CRTKey)
    (h₁ : Nat.Coprime θ.1.1 θ.2.1) (h₂ : Nat.Coprime θ.1.2 θ.2.2)
    (hd : 0 < θ.2.1) (he : 0 < θ.2.2) (ho : Odd θ.2.1) (ho' : Odd θ.2.2)
    (hn : 0 < θ.1.1) (hv : 0 < θ.1.2)
    (hcol : θ.1.1 ≡ θ.1.2 [MOD Nat.gcd θ.2.1 θ.2.2]) :
    let h := (column_compatibility h₁ h₂ hd he ho).mpr hcol
    let hc := twoCoprimePeriod ho ho'
    let r := oddRoot h hc
    let P := 2 * crtPeriod θ
    crtFiber X b θ = (indices X b θ r P (clipLo X b θ) (clipHi X b θ)).image (fun k => pairAt θ (r+P*k)) :=
  canonical_fiber_on X b θ h₁ h₂ hd he ho ho' hcol _ _ (fun _ hp => fiber_row_clip hn hv hp)

/-- Odd original rows in a fixed actual fiber agree modulo twice the lcm. -/
theorem actual_odd_period {X : ℕ} {b : BlockLabel} {θ : CRTKey} {p q : PairLabel}
    (hp : p ∈ crtFiber X b θ) (hq : q ∈ crtFiber X b θ) :
    row p.1 ≡ row q.1 [MOD 2 * crtPeriod θ] := by
  have portsP := Finset.mem_product.mp (Finset.mem_filter.mp (crtFiber_mem_genuine hp)).1
  have portsQ := Finset.mem_product.mp (Finset.mem_filter.mp (crtFiber_mem_genuine hq)).1
  have p₁ := mem_ports_odd (fun _ h => block_mem_odd h) portsP.1
  have p₂ := mem_ports_odd (fun _ h => block_mem_odd h) portsP.2
  have q₁ := mem_ports_odd (fun _ h => block_mem_odd h) portsQ.1
  have hc : Nat.Coprime 2 (crtPeriod θ) := by
    rw [← crtFiber_period_eq hp]
    exact twoCoprimePeriod p₁.2.2.1 p₂.2.2.1
  exact (Nat.modEq_and_modEq_iff_modEq_mul hc).mp
    ⟨(Nat.odd_iff.mp p₁.1).trans (Nat.odd_iff.mp q₁.1).symm, crtFiber_common_period hp hq⟩

/-- The strict left endpoint of the radial interval permits equality in the
width test. A singleton's signed weight remains the one from the source. -/
theorem singleton_of_odd_radial_width (X : ℕ) (b : BlockLabel) (θ : CRTKey)
    (hwidth : windowWidth X ≤ (2 * (crtPeriod θ : ℝ)) * max θ.1.1 θ.1.2) :
    (crtFiber X b θ).card ≤ 1 := by
  let n := max θ.1.1 θ.1.2
  have radial {p : PairLabel} (hp : p ∈ crtFiber X b θ) :
      (X : ℝ) - windowWidth X < (row p.1 : ℝ) * n ∧ (row p.1 : ℝ) * n ≤ X := by
    rcases le_total θ.1.1 θ.1.2 with h | h
    · simpa [n, max_eq_right h] using (crtFiber_row_radial_bounds hp).2
    · simpa [n, max_eq_left h] using (crtFiber_row_radial_bounds hp).1
  have no_lt {p q : PairLabel} (hp : p ∈ crtFiber X b θ) (hq : q ∈ crtFiber X b θ)
      (hlt : row p.1 < row q.1) : False := by
    have hg := (actual_odd_period hp hq).add_le_of_lt hlt
    have hg' : (row p.1 : ℝ) + 2*(crtPeriod θ : ℝ) ≤ row q.1 := by exact_mod_cast hg
    have hmul := mul_le_mul_of_nonneg_right hg' (Nat.cast_nonneg n : (0 : ℝ) ≤ n)
    change windowWidth X ≤ (2 * (crtPeriod θ : ℝ)) * n at hwidth
    nlinarith [(radial hp).1, (radial hq).2]
  apply Finset.card_le_one.mpr
  intro p hp q hq
  apply crtFiber_row_injective X b θ hp hq
  exact le_antisymm (le_of_not_gt (no_lt hq hp)) (le_of_not_gt (no_lt hp hq))

end GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoOddRowIndex
