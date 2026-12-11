/-!
# Rational first-return charts for the arithmetic window [1,27/5]

Local mathematical attribution: grwtsk contributors. A chart stores a relative
factor and an inclusive interval of starting points. Closure is checked under
all six one-step moves. The two tables bound all possible first returns.
-/
set_option autoImplicit false
set_option maxHeartbeats 0
set_option maxRecDepth 100000

namespace GRWTSK.NumberTheory.WeilPrimeReturn

structure Chart where
  gain : Rat
  lo : Rat
  hi : Rat

def base : Rat := 27/25
def top : Rat := 27/5
def seed : Chart := ⟨1,1,base⟩
def moves : List Rat := [2,3,5,1/2,1/3,1/5]

def covers (rows : List Chart) (f l h : Rat) : Bool :=
  decide (h < l) || rows.any fun t => decide (t.gain = f ∧ t.lo ≤ l ∧ h ≤ t.hi)

def permits (cap : Option Rat) (f : Rat) : Bool := cap.elim true fun c => decide (f < c)

def stepOK (cap : Option Rat) (entries returns : List Chart) (t : Chart) (q : Rat) : Bool :=
  let f := t.gain*q
  let l := max t.lo (1/f)
  let h := min t.hi (top/f)
  !permits cap f ||
    (covers returns f l (min h (base/f)) && covers entries f (max l (base/f)) h)

def closed (cap : Option Rat) (entries returns : List Chart) : Bool :=
  (seed :: entries).all fun t => moves.all fun q => stepOK cap entries returns t q

def fullEntries : List Chart := [
  ⟨1,27/25,27/25⟩, ⟨81/80,16/15,16/15⟩, ⟨16/15,81/80,81/80⟩, ⟨10/9,1,27/25⟩,
  ⟨9/8,1,27/25⟩, ⟨729/640,16/15,16/15⟩, ⟨32/27,1,81/80⟩, ⟨6/5,81/80,81/80⟩,
  ⟨5/4,1,27/25⟩, ⟨81/64,1,16/15⟩, ⟨4/3,1,27/25⟩, ⟨27/20,16/15,16/15⟩,
  ⟨64/45,81/80,81/80⟩, ⟨40/27,1,27/25⟩, ⟨3/2,1,27/25⟩, ⟨243/160,16/15,16/15⟩,
  ⟨128/81,1,81/80⟩, ⟨8/5,81/80,81/80⟩, ⟨5/3,1,27/25⟩, ⟨27/16,1,27/25⟩,
  ⟨2187/1280,16/15,16/15⟩, ⟨16/9,1,81/80⟩, ⟨9/5,81/80,81/80⟩, ⟨15/8,1,27/25⟩,
  ⟨243/128,1,16/15⟩, ⟨2,1,27/25⟩, ⟨81/40,16/15,16/15⟩, ⟨32/15,81/80,81/80⟩,
  ⟨20/9,1,27/25⟩, ⟨9/4,1,27/25⟩, ⟨729/320,16/15,16/15⟩, ⟨64/27,1,81/80⟩,
  ⟨12/5,81/80,81/80⟩, ⟨5/2,1,27/25⟩, ⟨81/32,1,16/15⟩, ⟨8/3,1,27/25⟩,
  ⟨27/10,16/15,16/15⟩, ⟨128/45,81/80,81/80⟩, ⟨80/27,1,27/25⟩, ⟨3,1,27/25⟩,
  ⟨243/80,16/15,16/15⟩, ⟨256/81,1,81/80⟩, ⟨16/5,81/80,81/80⟩, ⟨10/3,1,27/25⟩,
  ⟨27/8,1,27/25⟩, ⟨2187/640,16/15,16/15⟩, ⟨32/9,1,81/80⟩, ⟨18/5,81/80,81/80⟩,
  ⟨15/4,1,27/25⟩, ⟨243/64,1,16/15⟩, ⟨4,1,27/25⟩, ⟨81/20,16/15,16/15⟩,
  ⟨64/15,81/80,81/80⟩, ⟨40/9,1,27/25⟩, ⟨9/2,1,27/25⟩, ⟨729/160,16/15,16/15⟩,
  ⟨128/27,1,81/80⟩, ⟨24/5,81/80,81/80⟩, ⟨5,1,27/25⟩, ⟨81/16,1,16/15⟩,
  ⟨16/3,1,81/80⟩]

def fullReturns : List Chart := [
  ⟨15/16,16/15,27/25⟩, ⟨243/256,256/243,16/15⟩, ⟨80/81,81/80,27/25⟩, ⟨1,1,27/25⟩,
  ⟨81/80,1,16/15⟩, ⟨256/243,1,81/80⟩, ⟨16/15,1,81/80⟩]

theorem full_closed : closed none fullEntries fullReturns = true := by
  decide +kernel

def cappedEntries : List Chart := [
  ⟨1,27/25,27/25⟩, ⟨81/80,16/15,16/15⟩, ⟨10/9,1,27/25⟩, ⟨9/8,1,27/25⟩,
  ⟨729/640,16/15,16/15⟩, ⟨5/4,1,27/25⟩, ⟨81/64,1,16/15⟩, ⟨4/3,1,27/25⟩,
  ⟨27/20,16/15,16/15⟩, ⟨40/27,1,27/25⟩, ⟨3/2,1,27/25⟩, ⟨243/160,16/15,16/15⟩,
  ⟨5/3,1,27/25⟩, ⟨27/16,1,27/25⟩, ⟨2187/1280,16/15,16/15⟩, ⟨15/8,1,27/25⟩,
  ⟨243/128,1,16/15⟩, ⟨2,1,27/25⟩, ⟨81/40,16/15,16/15⟩, ⟨20/9,1,27/25⟩,
  ⟨9/4,1,27/25⟩, ⟨729/320,16/15,16/15⟩, ⟨5/2,1,27/25⟩, ⟨81/32,1,16/15⟩,
  ⟨8/3,1,27/25⟩, ⟨27/10,16/15,16/15⟩, ⟨80/27,1,27/25⟩, ⟨3,1,27/25⟩,
  ⟨243/80,16/15,16/15⟩, ⟨10/3,1,27/25⟩, ⟨27/8,1,27/25⟩, ⟨2187/640,16/15,16/15⟩,
  ⟨15/4,1,27/25⟩, ⟨243/64,1,16/15⟩, ⟨4,1,27/25⟩, ⟨81/20,16/15,16/15⟩,
  ⟨40/9,1,27/25⟩, ⟨9/2,1,27/25⟩, ⟨729/160,16/15,16/15⟩, ⟨5,1,27/25⟩,
  ⟨81/16,1,16/15⟩]

def cappedReturns : List Chart := [
  ⟨15/16,16/15,27/25⟩, ⟨243/256,256/243,16/15⟩, ⟨80/81,81/80,27/25⟩, ⟨1,1,27/25⟩,
  ⟨81/80,1,16/15⟩]

theorem capped_closed : closed (some (16/3)) cappedEntries cappedReturns = true := by
  decide +kernel

end GRWTSK.NumberTheory.WeilPrimeReturn
