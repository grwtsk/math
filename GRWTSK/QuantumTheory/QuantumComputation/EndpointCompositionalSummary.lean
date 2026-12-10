/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import Mathlib.GroupTheory.SpecificGroups.Alternating.Simple

/-! A concatenation summary of sources with simple-group semantics. Separating
all words over two distinct endpoints forces the summary to determine every
semantic value, even when different words for one value have different summaries. -/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.EndpointCompositionalSummary

variable {W M G : Type*} [Monoid W] [Monoid M] [Group G]
variable (sem : W →* G) (key : W →* M) (onto : Function.Surjective sem)

/-- The semantic values that share a summary with some identity word. -/
def collisions : Subgroup G where
  carrier := {g | ∃ a b : W, sem a = 1 ∧ sem b = g ∧ key a = key b}
  one_mem' := ⟨1, 1, map_one sem, map_one sem, rfl⟩
  mul_mem' := by
    rintro g h ⟨a, b, ha, hb, hab⟩ ⟨u, v, hu, hv, huv⟩
    exact ⟨a*u, b*v, by simp [ha, hu], by simp [hb, hv], by simp [hab, huv]⟩
  inv_mem' := by
    rintro g ⟨a, b, ha, hb, hab⟩
    obtain ⟨w, hw⟩ := onto g⁻¹
    exact ⟨w*b, w*a, by simp [hw, hb], by simp [hw, ha], by simp [hab]⟩

instance collisions_normal : (collisions sem key onto).Normal where
  conj_mem := by
    rintro g ⟨a, b, ha, hb, hab⟩ h
    obtain ⟨s, hs⟩ := onto h
    obtain ⟨t, ht⟩ := onto h⁻¹
    exact ⟨s*a*t, s*b*t, by simp [hs, ha, ht], by simp [hs, hb, ht], by simp [hab]⟩

include onto in
/-- A collision away from the two tested endpoints still determines membership
in a normal subgroup. Simplicity propagates it to an endpoint collision. -/
theorem semantic_eq_of_summary_eq [IsSimpleGroup G] (p : G)
    (separates : ∀ a b : W, sem a = 1 → sem b = p → key a ≠ key b)
    {u v : W} (h : key u = key v) : sem u = sem v := by
  have hsmall : collisions sem key onto = ⊥ := by
    apply (collisions_normal sem key onto).eq_bot_or_eq_top.resolve_right
    intro htop
    have hp : p ∈ collisions sem key onto := by simp [htop]
    obtain ⟨a, b, ha, hb, hab⟩ := hp
    exact separates a b ha hb hab
  obtain ⟨w, hw⟩ := onto (sem u)⁻¹
  have hx : (sem u)⁻¹ * sem v ∈ collisions sem key onto :=
    ⟨w*u, w*v, by simp [hw], by simp [hw], by simp [h]⟩
  have heq : (sem u)⁻¹ * sem v = 1 := by simpa [hsmall] using hx
  calc sem u = sem u * ((sem u)⁻¹ * sem v) := by rw [heq, mul_one]
       _ = sem v := by simp

/-- Exact number of possible summary values required for alternating-group semantics. -/
theorem factorial_le_summary_card {α : Type*} [Fintype α] [DecidableEq α] [Nontrivial α]
    [Fintype M] (hα : 5 ≤ Nat.card α) (σ : W →* alternatingGroup α)
    (hs : Function.Surjective σ) (p : alternatingGroup α)
    (separates : ∀ a b : W, σ a = 1 → σ b = p → key a ≠ key b) :
    (Fintype.card α).factorial / 2 ≤ Fintype.card M := by
  let := alternatingGroup.isSimpleGroup hα
  obtain ⟨rep, hrep⟩ := hs.hasRightInverse
  have hinj : Function.Injective (fun g => key (rep g)) := by
    intro a b hab
    simpa only [hrep a, hrep b] using semantic_eq_of_summary_eq σ key hs p separates hab
  simpa only [card_alternatingGroup] using Fintype.card_le_of_injective _ hinj

end GRWTSK.QuantumComputation.EndpointCompositionalSummary
