/-
Copyright (c) 2026 grwtsk contributors. Released under the MIT license.
Authors: grwtsk contributors

Replay the theorem dependencies of the two finite shift-two result modules
into an empty Lean kernel environment. Include constructor types and the
other inductives in each mutual block. Reject unexpected axioms before replay.
-/
import Lean.Replay
import Lean.Util.FoldConsts
import Lean

open Lean

private partial def collect (env : Environment) (todo : List Name)
    (seen : Std.HashMap Name ConstantInfo := {}) : IO (Std.HashMap Name ConstantInfo) := do
  match todo with
  | [] => return seen
  | n :: tail =>
    if seen.contains n then return ← collect env tail seen
    let some ci := env.find? n | throw (IO.userError s!"unresolved declaration {n}")
    if ci.isUnsafe || ci.isPartial then throw (IO.userError s!"unsafe or partial declaration {n}")
    if let .axiomInfo _ := ci then
      unless [`propext, `Classical.choice, `Quot.sound].contains n do
        throw (IO.userError s!"unexpected axiom {n}")
    let extra := match ci with
      | .inductInfo i => i.all ++ i.ctors
      | .ctorInfo i => [i.induct]
      | .quotInfo _ => [`Eq]
      | _ => []
    return ← collect env (extra ++ ci.getUsedConstantsAsSet.toList ++ tail) (seen.insert n ci)

unsafe def main : IO Unit := do
  initSearchPath (← findSysroot)
  let odd := `GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoOddRowIndex
  let inventory := `GRWTSK.NumberTheory.MultiplicativeNumberTheory.ShiftTwoBlockInventory
  let mods := [odd, inventory]
  withImportModules (mods.toArray.map fun m => {module := m}) {} fun env => do
    let targets := env.constants.map₁.fold (init := []) fun a n ci =>
      if mods.any (fun m => m.isPrefixOf n) && ci matches .thmInfo _ then n :: a else a
    for n in [odd ++ `canonical_clipped_fiber, odd ++ `signed_index_sum,
        inventory ++ `blocks_card_le_three_log2, inventory ++ `gamma_uniform_three_log2] do
      unless targets.contains n do throw (IO.userError s!"missing target theorem {n}")
    let all ← collect env targets
    let ax := all.toList.filterMap fun (n,c) => if c matches .axiomInfo _ then some n else none
    IO.println s!"theorems = {targets.length}, transitive declarations = {all.size}, axioms = {ax}"
    let fresh ← mkEmptyEnvironment
    let rebuilt ← fresh.toKernelEnv.replay all
    for n in targets do
      unless (rebuilt.find? n).isSome do throw (IO.userError s!"missing after replay: {n}")
    IO.println "empty-environment theorem dependency replay passed"
