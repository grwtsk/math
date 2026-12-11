/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors
-/
import Mathlib.Analysis.Normed.Group.Continuity
import Mathlib.Order.ConditionallyCompleteLattice.Basic
import Mathlib.Topology.Order.OrderClosed
import Mathlib.Tactic.ByContra
import Mathlib.Tactic.Choose
import Mathlib.Tactic.Linarith

/-!
# Spectral-floor convergence from compactness of bounded-energy sequences

The exact functional is the supremum of the finite heads on the domain where
those heads are bounded above. It is not an assumed spectral limit. The input
`UnitEnergyCompact` is the substantive compactness requirement: normalized
vectors of uniformly bounded energy at increasing stages have a strongly
convergent subsequence. Monotone form convergence without this requirement can
lose its lowest spectral value to escaping vectors.

The mathematical consumer is the interval Weil convergence argument for
`grwtsk/math#1864`. For an interval realization, the Fourier-tail compactness
argument supplies `UnitEnergyCompact`; it is not proved by this abstract module.
The functional hypotheses preserve that boundary explicitly.
-/

noncomputable section

open Filter Set
open scoped Topology

namespace GRWTSK.FunctionalAnalysis.MonotoneFormFloor

variable {E : Type*} [NormedAddCommGroup E]

/-- The variational characterization of a real bottom on normalized vectors.
The domain is explicit, so the exact unbounded form need not be defined on all
of the ambient normed space. -/
structure IsUnitBottom (q : E → ℝ) (domain : Set E) (bottom : ℝ) : Prop where
  lower : ∀ f ∈ domain, ‖f‖ = 1 → bottom ≤ q f
  near : ∀ ε : ℝ, 0 < ε → ∃ f ∈ domain, ‖f‖ = 1 ∧ q f < bottom + ε

/-- The canonical variational bottom is the infimum of the actual values on
normalized vectors in the stated domain. Its variational characterization
requires nonemptiness and a lower bound, as proved next. -/
def unitBottom (q : E → ℝ) (domain : Set E) : ℝ :=
  sInf (q '' {f | f ∈ domain ∧ ‖f‖ = 1})

/-- Nonemptiness and ordinary semiboundedness give the lower-bound and
near-minimizer properties of the canonical infimum. -/
theorem IsUnitBottom.of_sInf (q : E → ℝ) (domain : Set E)
    (hne : ∃ f ∈ domain, ‖f‖ = 1)
    (hbounded : BddBelow (q '' {f | f ∈ domain ∧ ‖f‖ = 1})) :
    IsUnitBottom q domain (unitBottom q domain) := by
  have hvalues : (q '' {f | f ∈ domain ∧ ‖f‖ = 1}).Nonempty := by
    obtain ⟨f, hf, hnorm⟩ := hne
    exact ⟨q f, ⟨f, ⟨hf, hnorm⟩, rfl⟩⟩
  constructor
  · intro f hf hnorm
    exact csInf_le hbounded ⟨f, ⟨hf, hnorm⟩, rfl⟩
  · intro ε hε
    have hlt : sInf (q '' {f | f ∈ domain ∧ ‖f‖ = 1}) < unitBottom q domain + ε := by
      change unitBottom q domain < unitBottom q domain + ε
      linarith
    obtain ⟨a, ⟨f, hf, rfl⟩, hnear⟩ := exists_lt_of_csInf_lt hvalues hlt
    exact ⟨f, hf.1, hf.2, hnear⟩

/-- A scalar lower estimate on normalized vectors is enough to construct the
canonical bottom; no separate approximation hypothesis is required. -/
theorem IsUnitBottom.of_lower_bound (q : E → ℝ) (domain : Set E)
    (hne : ∃ f ∈ domain, ‖f‖ = 1) (m : ℝ)
    (hlower : ∀ f ∈ domain, ‖f‖ = 1 → m ≤ q f) :
    IsUnitBottom q domain (unitBottom q domain) := by
  apply IsUnitBottom.of_sInf q domain hne
  refine ⟨m, ?_⟩
  rintro _ ⟨f, hf, rfl⟩
  exact hlower f hf.1 hf.2

/-- A form comparison on the smaller domain compares variational bottoms. -/
theorem IsUnitBottom.le_of_comparison {q r : E → ℝ} {D F : Set E} {a b : ℝ}
    (ha : IsUnitBottom q D a) (hb : IsUnitBottom r F b)
    (hdom : F ⊆ D) (hle : ∀ f ∈ F, q f ≤ r f) : a ≤ b := by
  by_contra! hab
  obtain ⟨f, hf, hnorm, hnear⟩ := hb.near ((a - b) / 2) (by linarith)
  have hlow := ha.lower f (hdom hf) hnorm
  have hcmp := hle f hf
  linarith

/-- The finite-energy domain of the supremum of the heads. -/
def limitDomain (q : ℕ → E → ℝ) : Set E :=
  {f | BddAbove (Set.range (fun n => q n f))}

/-- The exact value of the supremum form, used only on `limitDomain q`.
Outside that domain the real supremum is not an extended-real form value. -/
def limitValue (q : ℕ → E → ℝ) (f : E) : ℝ :=
  sSup (Set.range (fun n => q n f))

omit [NormedAddCommGroup E] in
/-- Each head is below the exact value on its proper finite-energy domain. -/
theorem head_le_limit {q : ℕ → E → ℝ} {f : E}
    (hf : f ∈ limitDomain q) (n : ℕ) : q n f ≤ limitValue q f := by
  exact le_csSup hf (Set.mem_range_self n)

omit [NormedAddCommGroup E] in
/-- A common bound on all heads proves membership in the exact domain. -/
theorem mem_limitDomain_of_bound {q : ℕ → E → ℝ} {f : E} {C : ℝ}
    (h : ∀ n, q n f ≤ C) : f ∈ limitDomain q := by
  refine ⟨C, ?_⟩
  rintro _ ⟨n, rfl⟩
  exact h n

omit [NormedAddCommGroup E] in
/-- A common bound on all heads bounds their exact supremum. -/
theorem limitValue_le_of_bound {q : ℕ → E → ℝ} {f : E} {C : ℝ}
    (h : ∀ n, q n f ≤ C) : limitValue q f ≤ C := by
  apply csSup_le (Set.range_nonempty (fun n => q n f))
  rintro _ ⟨n, rfl⟩
  exact h n

/-- Compactness at increasing stages, stated for the normalized sequences
needed by the variational argument. This is stronger than compactness of the
exact form domain and is not implied by strong-resolvent convergence alone. -/
def UnitEnergyCompact (q : ℕ → E → ℝ) : Prop :=
  ∀ (u : ℕ → E) (C : ℝ),
    (∀ n, ‖u n‖ = 1) → (∀ n, q n (u n) ≤ C) →
    ∃ φ : ℕ → ℕ, StrictMono φ ∧
      ∃ f : E, Tendsto (fun n => u (φ n)) atTop (𝓝 f)

/-- Monotone heads have monotone variational bottoms. -/
theorem stageBottom_monotone {q : ℕ → E → ℝ} {bottom : ℕ → ℝ}
    (hmono : ∀ f, Monotone (fun n => q n f))
    (hbottom : ∀ n, IsUnitBottom (q n) Set.univ (bottom n)) : Monotone bottom := by
  intro m n hmn
  exact (hbottom m).le_of_comparison (hbottom n) (fun _ _ => Set.mem_univ _)
    (fun f _ => hmono f hmn)

/-- Every finite-stage bottom lies below the bottom of the exact supremum form. -/
theorem stageBottom_le_limit {q : ℕ → E → ℝ} {bottom : ℕ → ℝ} {exactBottom : ℝ}
    (hbottom : ∀ n, IsUnitBottom (q n) Set.univ (bottom n))
    (hexact : IsUnitBottom (limitValue q) (limitDomain q) exactBottom) (n : ℕ) :
    bottom n ≤ exactBottom := by
  exact (hbottom n).le_of_comparison hexact (fun _ _ => Set.mem_univ _)
    (fun _ hf => head_le_limit hf n)

/-- Fixed-head continuity and monotonicity pass a varying-stage bound to the
exact supremum form along a strongly convergent subsequence. -/
theorem limit_bound_of_subsequence {q : ℕ → E → ℝ} {u : ℕ → E}
    {φ : ℕ → ℕ} {f : E} {C : ℝ}
    (hmono : ∀ x, Monotone (fun n => q n x))
    (hcont : ∀ n, Continuous (q n)) (hφ : StrictMono φ)
    (hlim : Tendsto (fun n => u (φ n)) atTop (𝓝 f))
    (hbound : ∀ n, q n (u n) ≤ C) :
    f ∈ limitDomain q ∧ limitValue q f ≤ C := by
  have hhead (K : ℕ) : q K f ≤ C := by
    have hvalue : Tendsto (fun n => q K (u (φ n))) atTop (𝓝 (q K f)) :=
      ((hcont K).tendsto f).comp hlim
    apply le_of_tendsto hvalue
    filter_upwards [eventually_ge_atTop K] with n hn
    exact (hmono (u (φ n)) (hn.trans (hφ.id_le n))).trans (hbound (φ n))
  exact ⟨mem_limitDomain_of_bound hhead, limitValue_le_of_bound hhead⟩

/-- The missing variational convergence step: bounded-energy compactness
prevents almost minimizers from escaping and forces the finite-stage bottoms
to converge to the bottom of the exact supremum form.

No convergence of spectral bottoms is an input. Exact and finite-stage bottoms
are specified only by their lower-bound and near-minimizer characterizations. -/
theorem tendsto_stageBottom {q : ℕ → E → ℝ} {bottom : ℕ → ℝ} {exactBottom : ℝ}
    (hmono : ∀ f, Monotone (fun n => q n f))
    (hcont : ∀ n, Continuous (q n)) (hcompact : UnitEnergyCompact q)
    (hbottom : ∀ n, IsUnitBottom (q n) Set.univ (bottom n))
    (hexact : IsUnitBottom (limitValue q) (limitDomain q) exactBottom) :
    Tendsto bottom atTop (𝓝 exactBottom) := by
  classical
  have hmonob := stageBottom_monotone hmono hbottom
  have hupper := stageBottom_le_limit hbottom hexact
  apply tendsto_order.2
  constructor
  · intro a ha
    have hex : ∃ n, a < bottom n := by
      by_contra! hbelow
      let C : ℝ := (a + exactBottom) / 2
      have heps : 0 < (exactBottom - a) / 2 := by linarith
      choose u hu hnorm hnear using
        (fun n => (hbottom n).near ((exactBottom - a) / 2) heps)
      have hbound (n : ℕ) : q n (u n) ≤ C := by
        have hn := hnear n
        have hb := hbelow n
        dsimp [C]
        linarith
      obtain ⟨φ, hφ, f, hlim⟩ := hcompact u C hnorm hbound
      have hnormf : ‖f‖ = 1 := by
        have hone : Tendsto (fun n => ‖u (φ n)‖) atTop (𝓝 (1 : ℝ)) := by
          simpa only [hnorm] using (tendsto_const_nhds (x := (1 : ℝ)))
        exact tendsto_nhds_unique hlim.norm hone
      obtain ⟨hdom, hvalue⟩ := limit_bound_of_subsequence hmono hcont hφ hlim hbound
      have hlow := hexact.lower f hdom hnormf
      dsimp [C] at hvalue
      linarith
    obtain ⟨N, hN⟩ := hex
    exact (eventually_ge_atTop N).mono fun n hn => hN.trans_le (hmonob hn)
  · intro a ha
    exact Eventually.of_forall fun n => (hupper n).trans_lt ha

/-- A positive exact bottom gives eventual positive finite-stage bottoms.
The arithmetic task of proving the sign of the exact bottom remains separate. -/
theorem eventually_positive_stageBottom {q : ℕ → E → ℝ} {bottom : ℕ → ℝ}
    {exactBottom : ℝ}
    (hmono : ∀ f, Monotone (fun n => q n f))
    (hcont : ∀ n, Continuous (q n)) (hcompact : UnitEnergyCompact q)
    (hbottom : ∀ n, IsUnitBottom (q n) Set.univ (bottom n))
    (hexact : IsUnitBottom (limitValue q) (limitDomain q) exactBottom)
    (hpos : 0 < exactBottom) : ∀ᶠ n in atTop, 0 < bottom n := by
  exact (tendsto_stageBottom hmono hcont hcompact hbottom hexact).eventually_const_lt hpos

/-- A unique variational minimizer on a stated form domain. This is the
characterization used for a shifted resolvent applied to a fixed right-hand
side; it asserts no convergence of the finite-stage minimizers. -/
structure IsUniqueMinimizer (q : E → ℝ) (domain : Set E) (u : E) : Prop where
  mem : u ∈ domain
  minimal : ∀ v ∈ domain, q u ≤ q v
  unique : ∀ v ∈ domain, q v ≤ q u → v = u

/-- A strong subsequential limit of the finite-stage minimizers is the unique
minimizer of the exact supremum form. The common continuous perturbation
includes the positive shift and the right-hand-side linear term for resolvents.
Only the minimizing comparison with the exact minimizer is needed. -/
theorem minimizerLimit_eq {q : ℕ → E → ℝ} {r : E → ℝ}
    {u : ℕ → E} {j : ℕ → ℕ} {v exact : E}
    (hmono : ∀ f, Monotone (fun n => q n f))
    (hcont : ∀ n, Continuous (q n)) (hr : Continuous r)
    (hj : Tendsto j atTop atTop)
    (hlim : Tendsto (fun n => u (j n)) atTop (𝓝 v))
    (hmin : ∀ n, q n (u n) + r (u n) ≤ q n exact + r exact)
    (hexact : IsUniqueMinimizer (fun f => limitValue q f + r f)
      (limitDomain q) exact) : v = exact := by
  have hhead (K : ℕ) : q K v + r v ≤ limitValue q exact + r exact := by
    have hvalue : Tendsto (fun n => q K (u (j n)) + r (u (j n))) atTop
        (𝓝 (q K v + r v)) :=
      (((hcont K).tendsto v).comp hlim).add ((hr.tendsto v).comp hlim)
    apply le_of_tendsto hvalue
    filter_upwards [tendsto_atTop.1 hj K] with n hn
    have hhead := hmono (u (j n)) hn
    have hstage := hmin (j n)
    have hex := head_le_limit hexact.mem (j n)
    linarith
  have hbound (K : ℕ) : q K v ≤ limitValue q exact + r exact - r v := by
    have h := hhead K
    linarith
  have hdom := mem_limitDomain_of_bound hbound
  have hvalue := limitValue_le_of_bound hbound
  apply hexact.unique v hdom
  linarith

/-- Compactness of the varying minimizer outputs and their variational
characterization prove strong convergence. Strong convergence is not assumed.
For resolvents, the compactness hypothesis follows from bounded-energy Fourier
tails; the exact minimizer is supplied by the closed shifted form. -/
theorem tendsto_minimizers {q : ℕ → E → ℝ} {r : E → ℝ}
    {u : ℕ → E} {exact : E}
    (hmono : ∀ f, Monotone (fun n => q n f))
    (hcont : ∀ n, Continuous (q n)) (hr : Continuous r)
    (hmin : ∀ n, q n (u n) + r (u n) ≤ q n exact + r exact)
    (hexact : IsUniqueMinimizer (fun f => limitValue q f + r f)
      (limitDomain q) exact)
    (hcompact : ∀ j : ℕ → ℕ, Tendsto j atTop atTop →
      ∃ φ : ℕ → ℕ, StrictMono φ ∧
        ∃ v : E, Tendsto (fun n => u (j (φ n))) atTop (𝓝 v)) :
    Tendsto u atTop (𝓝 exact) := by
  classical
  apply Metric.tendsto_atTop.2
  intro ε hε
  by_contra! hbad
  choose j hj hdist using hbad
  have hjlim : Tendsto j atTop atTop := tendsto_atTop_mono hj tendsto_id
  obtain ⟨φ, hφ, v, hv⟩ := hcompact j hjlim
  have hindex : Tendsto (fun n => j (φ n)) atTop atTop := hjlim.comp hφ.tendsto_atTop
  have heq : v = exact := minimizerLimit_eq hmono hcont hr hindex hv hmin hexact
  subst v
  have hdistlim : Tendsto (fun n => dist (u (j (φ n))) exact) atTop (𝓝 0) := by
    simpa using hv.dist (tendsto_const_nhds (x := exact))
  have hle : ε ≤ 0 := ge_of_tendsto' hdistlim (fun n => hdist (φ n))
  exact (not_le_of_gt hε) hle

end GRWTSK.FunctionalAnalysis.MonotoneFormFloor
