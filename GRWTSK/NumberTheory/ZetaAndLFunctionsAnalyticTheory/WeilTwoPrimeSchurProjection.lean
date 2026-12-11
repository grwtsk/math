import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.WeilTwoPrimeSchurAlignment
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.Group.Integral
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.Tactic.FunProp

open MeasureTheory Set Filter
open scoped ENNReal
noncomputable section
set_option autoImplicit false
namespace GRWTSK.NumberTheory.TwoPrimeSchurAlignment

abbrev Physical := Lp ℂ 2 (volume : Measure ℝ)

private def clipValue (A : ℝ) (f : Physical) : Physical :=
  ((Lp.memLp f).indicator measurableSet_Ico).toLp ((Ico 0 A).indicator f)

private theorem clipValue_ae (A : ℝ) (f : Physical) :
    (clipValue A f : ℝ → ℂ) =ᵐ[volume] (Ico 0 A).indicator f := by
  unfold clipValue
  apply MemLp.coeFn_toLp

/-- Restriction and zero extension, as a contraction on the full-line L² space. -/
def clip (A : ℝ) : Physical →L[ℂ] Physical :=
  let S := Ico 0 A
  let hS : MeasurableSet S := measurableSet_Ico
  let F := clipValue A
  let Fae (f : Physical) : (F f : ℝ → ℂ) =ᵐ[volume] S.indicator f := clipValue_ae A f
  let L : Physical →ₗ[ℂ] Physical := {
    toFun := F
    map_add' := by
      intro f g
      apply Lp.ext
      filter_upwards [Fae (f+g), Lp.coeFn_add f g, Lp.coeFn_add (F f) (F g),
        Fae f, Fae g] with x h hfg hadd hf hg
      by_cases hx : x ∈ S <;> simp_all [Set.indicator]
    map_smul' := by
      intro c f
      apply Lp.ext
      filter_upwards [Fae (c • f), Lp.coeFn_smul c f, Lp.coeFn_smul c (F f),
        Fae f] with x h hcf hadd hf
      by_cases hx : x ∈ S <;> simp_all [Set.indicator]
  }
  L.mkContinuous 1 (by
    intro f
    change ‖F f‖ ≤ 1 * ‖f‖
    rw [one_mul, Lp.norm_def, Lp.norm_def]
    rw [eLpNorm_congr_ae (Fae f)]
    exact ENNReal.toReal_mono (Lp.eLpNorm_lt_top f).ne (eLpNorm_indicator_le _ hS))

private theorem clip_ae (A : ℝ) (f : Physical) :
    (clip A f : ℝ → ℂ) =ᵐ[volume] (Ico 0 A).indicator f := by
  change (clipValue A f : ℝ → ℂ) =ᵐ[volume] _
  exact clipValue_ae A f

private theorem clip_pair (A : ℝ) (f g : Physical) :
    inner ℂ (clip A f) g = inner ℂ f (clip A g) := by
  rw [L2.inner_def, L2.inner_def]
  apply integral_congr_ae
  filter_upwards [clip_ae A f, clip_ae A g] with x hx hy
  by_cases h : x ∈ Ico 0 A <;> simp [hx, hy, Set.indicator, h]

private def shiftIso (d : ℝ) : Physical →ₗᵢ[ℂ] Physical :=
  Lp.compMeasurePreservingₗᵢ ℂ (fun x : ℝ => x + -d) (measurePreserving_add_right volume (-d))

private theorem shiftIso_ae (d : ℝ) (f : Physical) :
    (shiftIso d f : ℝ → ℂ) =ᵐ[volume] fun x => f (x + -d) :=
  Lp.coeFn_compMeasurePreserving _ _

private theorem shift_representative (d : ℝ) (f : Physical) {g : ℝ → ℂ}
    (hg : (f : ℝ → ℂ) =ᵐ[volume] g) :
    (shiftIso d f : ℝ → ℂ) =ᵐ[volume] fun x => g (x + -d) :=
  (shiftIso_ae d f).trans (hg.comp_tendsto (measurePreserving_add_right volume (-d)).quasiMeasurePreserving.tendsto_ae)

private theorem shift_cancel (d : ℝ) (f : Physical) : shiftIso d (shiftIso (-d) f) = f := by
  apply Lp.ext
  filter_upwards [shift_representative d _ (shiftIso_ae (-d) f)] with x hx
  simpa using hx

/-- The actual truncated translation. Both argument and output are clipped to the window. -/
def compressed (A d : ℝ) : Physical →L[ℂ] Physical :=
  (clip A).comp ((shiftIso d).toContinuousLinearMap.comp (clip A))

theorem compressed_pair (A d : ℝ) (f g : Physical) :
    inner ℂ (compressed A d f) g = inner ℂ f (compressed A (-d) g) := by
  change inner ℂ (clip A (shiftIso d (clip A f))) g = inner ℂ f (clip A (shiftIso (-d) (clip A g)))
  rw [clip_pair, ← clip_pair A f]
  calc
    _ = inner ℂ (shiftIso d (clip A f)) (shiftIso d (shiftIso (-d) (clip A g))) :=
      congrArg _ (shift_cancel d (clip A g)).symm
    _ = _ := (shiftIso d).inner_map_map _ _


/-- The real-line pairing recovers the signed-shift correlation used by the
arithmetic source, for every vector fixed by window clipping. -/
theorem compressed_correlation (A d : ℝ) (f : Physical) (hf : clip A f = f) :
    inner ℂ f (compressed A (-d) f) = ∫ x : ℝ, star (f x) * f (x+d) := by
  change inner ℂ f (clip A (shiftIso (-d) (clip A f))) = _
  rw [← clip_pair, hf, L2.inner_def]
  apply integral_congr_ae
  filter_upwards [shiftIso_ae (-d) f] with x h
  simp [h, mul_comm]

/-- Reversing the displacement gives the Hilbert-space adjoint. -/
theorem compressed_adjoint (A d : ℝ) :
    (compressed A d).adjoint = compressed A (-d) := by
  symm
  apply (ContinuousLinearMap.eq_adjoint_iff _ _).2
  simpa only [neg_neg] using compressed_pair A (-d)

private def feature (b : ℝ × ℝ) (linear : Bool) (x : ℝ) : ℂ :=
  if linear then ((x-b.1 : ℝ) : ℂ) else 1

private def genFun (b : ℝ × ℝ) (k : Bool) := (Ico b.1 b.2).indicator (feature b k)

private theorem gen_mem (b : ℝ × ℝ) (k : Bool) : MemLp (genFun b k) 2 volume := by
  apply (memLp_indicator_iff_restrict measurableSet_Ico).2
  have hc : Continuous (feature b k) := by cases k <;> unfold feature <;> simp <;> fun_prop
  apply MemLp.of_bound hc.aestronglyMeasurable (1+|b.2-b.1|)
  filter_upwards [ae_restrict_mem (μ := (volume : Measure ℝ)) measurableSet_Ico] with x hx
  change b.1 ≤ x ∧ x < b.2 at hx
  cases k with
  | false =>
    change ‖(1:ℂ)‖ ≤ _
    rw [norm_one]
    linarith [abs_nonneg (b.2-b.1)]
  | true =>
    change ‖((x-b.1 : ℝ):ℂ)‖ ≤ _
    rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (sub_nonneg.mpr hx.1)]
    linarith [hx.2, le_abs_self (b.2-b.1)]

private def gen (b : ℝ × ℝ) (k : Bool) : Physical := (gen_mem b k).toLp _
private theorem gen_ae (b : ℝ × ℝ) (k : Bool) : (gen b k : ℝ → ℂ) =ᵐ[volume] genFun b k :=
  MemLp.coeFn_toLp _

/-- All independent cell constants and local linear coordinates in the physical L² space. -/
def retained (u v A : ℝ) : Submodule ℂ Physical :=
  Submodule.span ℂ (Set.range fun i : Fin 7 × Bool => gen (cell u v A i.1) i.2)

instance retainedFinite (u v A : ℝ) : FiniteDimensional ℂ (retained u v A) :=
  FiniteDimensional.span_of_finite ℂ (Set.finite_range _)

private theorem clip_gen (A : ℝ) (b : ℝ × ℝ) (k : Bool) (hl : 0 ≤ b.1) (hr : b.2 ≤ A) :
    clip A (gen b k) = gen b k := by
  apply Lp.ext
  filter_upwards [clip_ae A (gen b k), gen_ae b k] with x hc hg
  by_cases hx : x ∈ Ico 0 A
  · simpa [hx] using hc
  · have hn : x ∉ Ico b.1 b.2 := fun h => hx ⟨hl.trans h.1, h.2.trans_le hr⟩
    simp_all [Set.indicator, genFun]

private theorem on_generator {u v A : ℝ} (hu : 0 < u) (huv : u < v) (hv : v < A)
    (hA : A < 2*u) (hg : 3*u < 2*v) (q : Direction) (i : Fin 7) (k : Bool) :
    compressed A (q.distance u v) (gen (cell u v A i) k) =
      (target q i).elim 0 (fun j => gen (cell u v A j) k) := by
  let b := cell u v A i
  let d := q.distance u v
  have hi := cell_inside hu huv hv hA hg i
  have ht := cell_action hu huv hv hA hg q i
  change clip A (shiftIso d (clip A (gen b k))) = _
  rw [clip_gen A b k hi.1 hi.2.2]
  apply Lp.ext
  have outer := clip_ae A (shiftIso d (gen b k))
  have inner' := shift_representative d (gen b k) (gen_ae b k)
  cases h : target q i with
  | none =>
    rw [h] at ht
    change b.2+d ≤ 0 ∨ A ≤ b.1+d at ht
    filter_upwards [outer, inner', Lp.coeFn_zero ℂ 2 (volume : Measure ℝ)] with x ho hs hz
    change _ = (0 : Physical) x
    rw [hz, ho]
    by_cases hw : x ∈ Ico 0 A
    · have hn : x + -d ∉ Ico b.1 b.2 := by
        rintro ⟨hl,hr⟩
        obtain ⟨hx,hA'⟩ := hw
        rcases ht with ht|ht <;> linarith
      simp [Set.indicator, hw, hs, genFun, hn]
    · simp [Set.indicator, hw]
  | some j =>
    rw [h] at ht
    change (b.1+d,b.2+d) = cell u v A j at ht
    have hj := cell_inside hu huv hv hA hg j
    filter_upwards [outer, inner', gen_ae (cell u v A j) k] with x ho hs hj'
    change _ = gen (cell u v A j) k x
    rw [ho,hj']
    have mem : x + -d ∈ Ico b.1 b.2 ↔ x ∈ Ico (cell u v A j).1 (cell u v A j).2 := by
      rw [← ht]; change (_ ≤ _ ∧ _ < _) ↔ (_ ≤ _ ∧ _ < _)
      constructor <;> rintro ⟨h₁,h₂⟩ <;> constructor <;> dsimp at * <;> linarith
    by_cases hx : x ∈ Ico (cell u v A j).1 (cell u v A j).2
    · have hw : x ∈ Ico 0 A := ⟨hj.1.trans hx.1,hx.2.trans_le hj.2.2⟩
      simp only [Set.indicator_of_mem hw, hs, genFun, Set.indicator_of_mem (mem.mpr hx),
        Set.indicator_of_mem hx]
      have coord : x + -d - b.1 = x - (cell u v A j).1 := by rw [← ht]; dsimp; ring
      simp [feature, coord]
    · have hn := mt mem.mp hx
      by_cases hw : x ∈ Ico 0 A <;> simp [Set.indicator, hw, hs, genFun, hn, hx]

theorem compressed_invariant {u v A : ℝ} (hu : 0 < u) (huv : u < v) (hv : v < A)
    (hA : A < 2*u) (hg : 3*u < 2*v) (q : Direction) {f : Physical} (hf : f ∈ retained u v A) :
    compressed A (q.distance u v) f ∈ retained u v A := by
  apply (show retained u v A ≤ (retained u v A).comap (compressed A (q.distance u v)).toLinearMap from ?_) hf
  apply Submodule.span_le.mpr
  rintro _ ⟨⟨i,k⟩,rfl⟩
  change compressed A (q.distance u v) (gen (cell u v A i) k) ∈ retained u v A
  rw [on_generator hu huv hv hA hg]
  cases target q i with
  | none => exact (retained u v A).zero_mem
  | some j => exact Submodule.subset_span ⟨(j,k),rfl⟩

theorem physical_commutes {A : ℝ} (h3 : Real.log 3 < A) (h4 : A < Real.log 4)
    (q : Direction) :
    let U := retained (Real.log 2) (Real.log 3) A
    let T := compressed A (q.distance (Real.log 2) (Real.log 3))
    T * U.starProjection = U.starProjection * T := by
  obtain ⟨hu,huv,hv,hA,hg⟩ := log_band h3 h4
  let U := retained (Real.log 2) (Real.log 3) A
  let d := q.distance (Real.log 2) (Real.log 3)
  let T := compressed A d
  apply ContinuousLinearMap.ext
  intro f
  change T (U.starProjection f) = U.starProjection (T f)
  symm
  apply Submodule.eq_starProjection_of_mem_of_inner_eq_zero (K := U)
  · exact compressed_invariant hu huv hv hA hg q (U.starProjection_apply_mem f)
  · intro w hw
    rw [← map_sub, compressed_pair]
    apply Submodule.starProjection_inner_eq_zero
    simpa only [distance_reverse] using compressed_invariant hu huv hv hA hg q.reverse hw

/-- Both mixed operators vanish for each of the four actual truncated translations. -/
theorem physical_mixed_zero {A : ℝ} (h3 : Real.log 3 < A) (h4 : A < Real.log 4)
    (q : Direction) :
    let E := (retained (Real.log 2) (Real.log 3) A).starProjection
    let T := compressed A (q.distance (Real.log 2) (Real.log 3))
    (1-E)*T*E=0 ∧ E*T*(1-E)=0 :=
  both_mixed_zero _ _ (Submodule.isIdempotentElem_starProjection _) (physical_commutes h3 h4 q)

/-- The two orientations carry the von Mangoldt weight of a prime. -/
def primeOperator (A p : ℝ) : Physical →L[ℂ] Physical :=
  ((Real.log p / Real.sqrt p : ℝ) : ℂ) • (compressed A (Real.log p) + compressed A (-Real.log p))

/-- The two mixed blocks vanish separately for each weighted prime summand. -/
theorem prime_mixed_zero {A p : ℝ} (h3 : Real.log 3 < A) (h4 : A < Real.log 4)
    (hp : p = 2 ∨ p = 3) :
    let E := (retained (Real.log 2) (Real.log 3) A).starProjection
    (1-E)*primeOperator A p*E=0 ∧ E*primeOperator A p*(1-E)=0 := by
  dsimp only
  apply both_mixed_zero (retained (Real.log 2) (Real.log 3) A).starProjection (primeOperator A p)
    (Submodule.isIdempotentElem_starProjection _)
  unfold primeOperator
  rw [smul_mul_assoc, mul_smul_comm, add_mul, mul_add]
  rcases hp with rfl | rfl
  · have h₁ := physical_commutes h3 h4 .upTwo
    have h₂ := physical_commutes h3 h4 .downTwo
    simp only [Direction.distance] at h₁ h₂
    rw [h₁,h₂]
  · have h₁ := physical_commutes h3 h4 .upThree
    have h₂ := physical_commutes h3 h4 .downThree
    simp only [Direction.distance] at h₁ h₂
    rw [h₁,h₂]

/-- The sum of both prime operators has zero mixed blocks for the same projection. -/
theorem two_prime_mixed_zero {A : ℝ} (h3 : Real.log 3 < A) (h4 : A < Real.log 4) :
    let E := (retained (Real.log 2) (Real.log 3) A).starProjection
    let P := primeOperator A 2 + primeOperator A 3
    (1-E)*P*E=0 ∧ E*P*(1-E)=0 := by
  obtain ⟨h₂,k₂⟩ := prime_mixed_zero h3 h4 (p := 2) (Or.inl rfl)
  obtain ⟨h₃,k₃⟩ := prime_mixed_zero h3 h4 (p := 3) (Or.inr rfl)
  dsimp only
  simp only [mul_add, add_mul, h₂, h₃, k₂, k₃, add_zero, and_self]

/-- The real diagonal of the self-adjoint prime operator counts both orientations. -/
theorem prime_correlation (A p : ℝ) (f : Physical) (hf : clip A f = f) :
    (inner ℂ f (primeOperator A p f)).re = 2*(Real.log p/Real.sqrt p)*
      (∫ x : ℝ, star (f x) * f (x+Real.log p)).re := by
  let d := Real.log p
  have e : (inner ℂ f (compressed A d f)).re = (inner ℂ f (compressed A (-d) f)).re := by
    calc
      _ = (inner ℂ (compressed A d f) f).re := inner_re_symm (𝕜 := ℂ) _ _
      _ = _ := congrArg Complex.re (compressed_pair A d f f)
  change (inner ℂ f (((Real.log p / Real.sqrt p : ℝ):ℂ) •
    (compressed A d f + compressed A (-d) f))).re = _
  rw [inner_smul_right, inner_add_right]
  simp only [Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero,
    Complex.add_re, e, compressed_correlation A d f hf]
  dsimp [d]
  ring

/-- Translate a centered test to the physical interval [0,A) by half its full width. -/
def windowVector (A : ℝ) (f : ℝ → ℂ) (hf : MemLp f 2 volume) : Physical :=
  shiftIso (A/2) (hf.toLp f)

theorem windowVector_ae (A : ℝ) (f : ℝ → ℂ) (hf : MemLp f 2 volume) :
    (windowVector A f hf : ℝ → ℂ) =ᵐ[volume] fun x => f (x + -(A/2)) :=
  shift_representative _ _ hf.coeFn_toLp

theorem windowVector_norm (A : ℝ) (f : ℝ → ℂ) (hf : MemLp f 2 volume) :
    ‖windowVector A f hf‖ = ‖hf.toLp f‖ := (shiftIso (A/2)).norm_map _

theorem clip_windowVector {A : ℝ} (f : ℝ → ℂ) (hf : MemLp f 2 volume)
    (hs : tsupport f ⊆ Icc (-(A/2)) (A/2)) :
    clip A (windowVector A f hf) = windowVector A f hf := by
  apply Lp.ext
  filter_upwards [clip_ae A (windowVector A f hf), windowVector_ae A f hf,
    (volume : Measure ℝ).ae_ne A] with x hc hv hn
  by_cases h : x ∈ Ico 0 A
  · simpa [h] using hc
  · have hout : x + -(A/2) ∉ tsupport f := by
      intro hx
      obtain ⟨hl,hr⟩ := hs hx
      apply h
      exact ⟨by linarith, lt_of_le_of_ne (by linarith) hn⟩
    rw [hc,Set.indicator_of_notMem h, hv,image_eq_zero_of_notMem_tsupport hout]

end GRWTSK.NumberTheory.TwoPrimeSchurAlignment
