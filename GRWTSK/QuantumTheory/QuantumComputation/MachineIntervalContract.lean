/- Copyright (c) 2026 grwtsk contributors. Released under MIT license.
Authors: grwtsk contributors. -/
import GRWTSK.QuantumTheory.QuantumComputation.ScalarInterval
import GRWTSK.NumberTheory.ZetaAndLFunctionsAnalyticTheory.CompleteWeilCircuitComparison
import Mathlib.Computability.TuringMachine.Computable

/-!
# An actual finite-machine scalar interval contract

The two machines are fixed before quantifying over literal input bit strings.
Every time bound witnesses a `TM2OutputsInTime` execution of that machine.
There are no freely assignable construction or verification cost fields.

The source serializer contains only syntax: qubit count, all actual input bits,
the complete ordered addressed gate list, and the selected output qubit and bit.
The producer writes the entire verifier envelope; the verifier reads exactly that
output and produces both acceptance and the rational threshold decision. Thus no
semantic parser, interval decoder, or readout oracle is called between the runs.

`Codec` is a fixed, unconstructed round-trip interface for the displayed concrete
serializations. `UniformWeilMachineClaim` remains an unproved proposition. This
file constructs neither the codecs nor the two universal machines and does not
define or equate complexity classes. Operational parsing, extraction and a
single-machine composition are recorded as remaining refinements beside it.

OpenAI ChatGPT assisted mathematical derivation, implementation, and audit.
-/

set_option autoImplicit false

namespace GRWTSK.QuantumComputation.MachineIntervalContract

open CircuitSource ScalarInterval
open GRWTSK.NumberTheory.CompleteWeilCircuitComparison

abbrev Bits := List Bool

/-- A self-delimiting binary field: unary bit length, a zero, then the data. -/
def frame (bits : Bits) : Bits :=
  List.replicate bits.length true ++ false :: bits

theorem frame_length (bits : Bits) : (frame bits).length = 2 * bits.length + 1 := by
  simp [frame]
  omega

/-- Natural values themselves are binary; only the length prefix is unary. -/
def natField (n : ℕ) : Bits := frame (Computability.encodeNat n)

def integerField (z : ℤ) : Bits := decide (z < 0) :: natField z.natAbs

/-- Canonical numerator and positive denominator of the exact rational. -/
def rationalFields (q : ℚ) : Bits := integerField q.num ++ natField q.den

def intervalFields (I : RationalInterval) : Bits :=
  rationalFields I.lower ++ rationalFields I.upper

def oneGateCode : OneGate → ℕ
  | .h => 0 | .x => 1 | .y => 2 | .z => 3
  | .s => 4 | .sdg => 5 | .t => 6 | .tdg => 7

def twoGateCode : TwoGate → ℕ
  | .cnot => 8 | .cz => 9 | .swap => 10

/-- Gate tags determine arity; every addressed operand is serialized. -/
def gateFields {n : ℕ} : Gate n → Bits
  | .one g q => natField (oneGateCode g) ++ natField q.val
  | .two g q r _ => natField (twoGateCode g) ++ natField q.val ++ natField r.val

/-- Version-one binary source syntax. No amplitude, probability, phase count,
or certificate is a source field. Alias decoding precedes this typed syntax. -/
def sourceBits (C : Circuit) : Bits :=
  natField 1 ++ natField C.qubits ++ frame (List.ofFn C.input) ++
    natField C.gates.length ++ C.gates.flatMap gateFields ++
    natField C.output.val ++ [C.bit]

/-- The producer writes this complete string. Its source copy binds verification
to the original input, and its certificate is a literal bit string. -/
def envelope (source : Bits) (I : RationalInterval) (certificate : Bits) : Bits :=
  frame source ++ frame (intervalFields I) ++ frame certificate

theorem envelope_length (source : Bits) (I : RationalInterval) (certificate : Bits) :
    (envelope source I certificate).length =
      2 * source.length + 2 * (intervalFields I).length + 2 * certificate.length + 3 := by
  simp only [envelope, List.length_append, frame_length]
  omega

theorem certificate_length_le_envelope
    (source : Bits) (I : RationalInterval) (certificate : Bits) :
    certificate.length ≤ (envelope source I certificate).length := by
  rw [envelope_length]
  omega

/-- Fixed parsing semantics for the concrete syntactic serializations above.
The canonicality fields rule out extra advice or unaccounted trailing data.
These are unconstructed codec obligations, not a choice of source encoding that
may contain an unknown answer. No machine obtains their values as an oracle. -/
structure Codec where
  decodeSource : Bits → Option Circuit
  source_roundtrip : ∀ C, decodeSource (sourceBits C) = some C
  source_canonical : ∀ source C, decodeSource source = some C → sourceBits C = source
  decodeEnvelope : Bits → Option (Bits × RationalInterval × Bits)
  envelope_roundtrip : ∀ source I certificate,
    decodeEnvelope (envelope source I certificate) = some (source, I, certificate)
  envelope_canonical : ∀ bits source I certificate,
    decodeEnvelope bits = some (source, I, certificate) →
      envelope source I certificate = bits

theorem sourceBits_injective (codec : Codec) : Function.Injective sourceBits := by
  intro C D h
  have hh := congrArg codec.decodeSource h
  simpa only [codec.source_roundtrip, Option.some.injEq] using hh

theorem envelope_injective (codec : Codec)
    (source source' : Bits) (I I' : RationalInterval) (certificate certificate' : Bits)
    (h : envelope source I certificate = envelope source' I' certificate') :
    source = source' ∧ I = I' ∧ certificate = certificate' := by
  have hh := congrArg codec.decodeEnvelope h
  simpa only [codec.envelope_roundtrip, Option.some.injEq, Prod.mk.injEq] using hh

/-- Finite-stack deterministic TM2 machine with literal binary I/O. The extra
field makes every internal stack alphabet finite, not only the input alphabet. -/
structure BitMachine extends Turing.TM2ComputableAux Bool Bool where
  stackFinite : ∀ k, Finite (tm.Γ k)

/-- An actual bounded execution, retaining Mathlib's witnessed step count. -/
abbrev Execution (machine : BitMachine) (input output : Bits) (time : ℕ) :=
  Turing.TM2OutputsInTime machine.tm
    (input.map machine.inputAlphabet.symm)
    (some (output.map machine.outputAlphabet.symm)) time

/-- The propositional existence of an actual bounded execution. -/
def RunsInTime (machine : BitMachine) (input output : Bits) (time : ℕ) : Prop :=
  Nonempty (Execution machine input output time)

/-- The initial label is `some main` and the final label is `none`, so a
successful output cannot be witnessed by zero transition steps. -/
theorem execution_steps_pos (machine : BitMachine) (input output : Bits) (time : ℕ)
    (run : Execution machine input output time) : 0 < run.steps := by
  by_contra h
  have hz : run.steps = 0 := by omega
  have he := run.evals_in_steps
  simp only [hz, Function.iterate_zero_apply, Option.map_some] at he
  have hl : (some machine.tm.main : Option machine.tm.Λ) = none :=
    congrArg (fun c : machine.tm.Cfg => c.l) (Option.some.inj he)
  cases hl

theorem run_time_pos (machine : BitMachine) (input output : Bits) (time : ℕ)
    (run : RunsInTime machine input output time) : 0 < time := by
  obtain ⟨execution⟩ := run
  have hp := execution_steps_pos machine input output time execution
  exact lt_of_lt_of_le hp execution.steps_le_m

/-- The threshold computation is rational and uses the original gate count. -/
def intervalDecision (C : Circuit) (I : RationalInterval) : Bool :=
  decideInterval (normalize (hadamards C.gates) I)

/-- Universal soundness for every accepting actual run, including any input
string or purported certificate. Acceptance also certifies the emitted decision
bit. Malformed or noncanonical envelopes cannot be accepted. -/
def MachineVerifierSoundness (codec : Codec) (verifier : BitMachine) : Prop :=
  ∀ bits decision time, RunsInTime verifier bits [true, decision] time →
    ∃ source C I certificate,
      codec.decodeEnvelope bits = some (source, I, certificate) ∧
      codec.decodeSource source = some C ∧
      Contains I (sourceScalar C) ∧
      WidthAtMost I ((2 : ℝ) ^ hadamards C.gates / 16) ∧
      decision = intervalDecision C I

/-- The verifier terminates on every bit string in polynomially many actual
steps. On rejection the second bit has no prescribed meaning. -/
def MachineVerifierTotal (verifier : BitMachine) : Prop :=
  ∃ a K : ℕ, ∀ bits : Bits, ∃ accepted decision time,
    RunsInTime verifier bits [accepted, decision] time ∧
      time ≤ a * (bits.length + 2) ^ K

/-- Joint bound for the two actual runs. The complete envelope length is a
linear transfer allowance; realizing the transfer in a composed machine up to a
fixed constant remains a refinement obligation. Certificate length is charged
separately. N is exactly the supplied input length. -/
def ProductionBound (codec : Codec) (producer verifier : BitMachine) (a K : ℕ) : Prop :=
  ∀ source C, codec.decodeSource source = some C →
    ∃ I certificate producerTime verifierTime decision,
      RunsInTime producer source (envelope source I certificate) producerTime ∧
      RunsInTime verifier (envelope source I certificate) [true, decision] verifierTime ∧
      producerTime + verifierTime + (envelope source I certificate).length +
        certificate.length ≤ a * (source.length + 2) ^ K

/-- Fixed machines, universal soundness, total verification, and a single
source-uniform polynomial for successful construction and replay. -/
structure IntervalContract (codec : Codec) (producer verifier : BitMachine) : Prop where
  sound : MachineVerifierSoundness codec verifier
  verifier_total : MachineVerifierTotal verifier
  production : ∃ a K : ℕ, ProductionBound codec producer verifier a K

/-- Universal verifier soundness also rules out actual acceptance of malformed
envelopes; it is not restricted to producer-generated certificates. -/
theorem no_acceptance_of_malformed_envelope (codec : Codec) (verifier : BitMachine)
    (sound : MachineVerifierSoundness codec verifier) (bits : Bits)
    (hmalformed : codec.decodeEnvelope bits = none) (decision : Bool) (time : ℕ) :
    ¬ RunsInTime verifier bits [true, decision] time := by
  intro run
  obtain ⟨source, C, I, certificate, he, _⟩ := sound bits decision time run
  rw [hmalformed] at he
  cases he

/-- Soundness is attached to the original source and exactly the supplied
rational interval, using the codec's round-trip uniqueness. -/
theorem accepted_envelope_sound (codec : Codec) (verifier : BitMachine)
    (sound : MachineVerifierSoundness codec verifier)
    (source : Bits) (C : Circuit) (I : RationalInterval) (certificate : Bits)
    (decision : Bool) (time : ℕ)
    (hsource : codec.decodeSource source = some C)
    (run : RunsInTime verifier (envelope source I certificate) [true, decision] time) :
    Contains I (sourceScalar C) ∧
      WidthAtMost I ((2 : ℝ) ^ hadamards C.gates / 16) ∧
      decision = intervalDecision C I := by
  obtain ⟨source', C', I', certificate', he, hs, hc, hw, hd⟩ :=
    sound _ _ _ run
  have hp := (codec.envelope_roundtrip source I certificate).symm.trans he
  have heq := Option.some.inj hp
  rcases Prod.mk.inj heq with ⟨hs', hrest⟩
  rcases Prod.mk.inj hrest with ⟨hI, hcert⟩
  subst source'
  subst I'
  subst certificate'
  have hC := Option.some.inj (hsource.symm.trans hs)
  subst C'
  exact ⟨hc, hw, hd⟩

theorem accepted_probability_interval (codec : Codec) (verifier : BitMachine)
    (sound : MachineVerifierSoundness codec verifier)
    (source : Bits) (C : Circuit) (I : RationalInterval) (certificate : Bits)
    (decision : Bool) (time : ℕ)
    (hsource : codec.decodeSource source = some C)
    (run : RunsInTime verifier (envelope source I certificate) [true, decision] time) :
    Contains (normalize (hadamards C.gates) I) (sourceProbability C) ∧
      WidthAtMost (normalize (hadamards C.gates) I) (1 / 16) := by
  obtain ⟨hc, hw, _⟩ := accepted_envelope_sound codec verifier sound
    source C I certificate decision time hsource run
  exact source_normalize C I hc hw

/-- A genuine accepting verifier execution decides any promised yes/no case. -/
theorem accepted_promised_decision (codec : Codec) (verifier : BitMachine)
    (sound : MachineVerifierSoundness codec verifier)
    (source : Bits) (C : Circuit) (I : RationalInterval) (certificate : Bits)
    (decision : Bool) (time : ℕ) (membership : Prop)
    (hsource : codec.decodeSource source = some C)
    (run : RunsInTime verifier (envelope source I certificate) [true, decision] time)
    (hyes : membership → 2 / 3 ≤ sourceProbability C)
    (hno : ¬ membership → sourceProbability C ≤ 1 / 3) :
    decision = true ↔ membership := by
  obtain ⟨hc, hw, hd⟩ := accepted_envelope_sound codec verifier sound
    source C I certificate decision time hsource run
  obtain ⟨hpc, hpw⟩ := source_normalize C I hc hw
  constructor
  · intro htrue
    by_contra hn
    have hfalse := decideInterval_no _ _ hpc hpw (hno hn)
    rw [hd] at htrue
    simp only [intervalDecision, hfalse, Bool.false_eq_true] at htrue
  · intro hmem
    rw [hd]
    exact decideInterval_yes _ _ hpc hpw (hyes hmem)

/-- The bound indices dominate the actual witnessed step counts, not a free
cost declaration. This is the complete joint inequality for those executions. -/
theorem actual_steps_joint_bound (producer verifier : BitMachine)
    (source : Bits) (I : RationalInterval) (certificate : Bits) (decision : Bool)
    (producerTime verifierTime bound : ℕ)
    (prun : Execution producer source (envelope source I certificate) producerTime)
    (vrun : Execution verifier (envelope source I certificate) [true, decision] verifierTime)
    (hbound : producerTime + verifierTime + (envelope source I certificate).length +
      certificate.length ≤ bound) :
    prun.steps + vrun.steps + (envelope source I certificate).length +
      certificate.length ≤ bound := by
  have hp := prun.steps_le_m
  have hv := vrun.steps_le_m
  omega

/-- In particular, assigning a zero polynomial budget cannot satisfy this
machine contract: both finite machines must actually make a transition. -/
theorem production_budget_at_least_two (codec : Codec) (producer verifier : BitMachine)
    (a K : ℕ) (bound : ProductionBound codec producer verifier a K)
    (source : Bits) (C : Circuit) (hsource : codec.decodeSource source = some C) :
    2 ≤ a * (source.length + 2) ^ K := by
  obtain ⟨I, certificate, tp, tv, decision, hp, hv, hb⟩ := bound source C hsource
  have htp := run_time_pos producer source (envelope source I certificate) tp hp
  have htv := run_time_pos verifier (envelope source I certificate) [true, decision] tv hv
  omega

/-- The fixed machines and the same polynomial produce deciding executions
on every source in a promised family. Uniform generation is not supplied here. -/
theorem promised_family_machine_runs {Input : Type*} (codec : Codec)
    (producer verifier : BitMachine) (contract : IntervalContract codec producer verifier)
    (source : Input → Bits) (circuit : Input → Circuit) (language : Input → Prop)
    (hsource : ∀ x, codec.decodeSource (source x) = some (circuit x))
    (hyes : ∀ x, language x → 2 / 3 ≤ sourceProbability (circuit x))
    (hno : ∀ x, ¬ language x → sourceProbability (circuit x) ≤ 1 / 3) :
    ∃ a K : ℕ, ∀ x, ∃ I certificate producerTime verifierTime decision,
      RunsInTime producer (source x) (envelope (source x) I certificate) producerTime ∧
      RunsInTime verifier (envelope (source x) I certificate) [true, decision] verifierTime ∧
      producerTime + verifierTime + (envelope (source x) I certificate).length +
        certificate.length ≤ a * ((source x).length + 2) ^ K ∧
      (decision = true ↔ language x) := by
  obtain ⟨a, K, hb⟩ := contract.production
  refine ⟨a, K, ?_⟩
  intro x
  obtain ⟨I, certificate, tp, tv, decision, hp, hv, hbound⟩ :=
    hb (source x) (circuit x) (hsource x)
  refine ⟨I, certificate, tp, tv, decision, hp, hv, hbound, ?_⟩
  exact accepted_promised_decision codec verifier contract.sound (source x) (circuit x)
    I certificate decision tv (language x) (hsource x) hv (hyes x) (hno x)

/-- UNPROVED machine-level research claim for a fixed faithful codec. It asks
for two fixed finite machines and real bounded executions under full positivity;
no existence theorem or custom axiom for this proposition is supplied. -/
def UniformWeilMachineClaim (A : WeilAnalyticInput) (codec : Codec) : Prop :=
  HWeil A → ∃ producer verifier : BitMachine, IntervalContract codec producer verifier

/-- Conditional extraction retains the missing machine conversion explicitly.
Positivity is used only to instantiate that unproved implication. -/
theorem machine_contract_of_weil_conversion (A : WeilAnalyticInput) (codec : Codec)
    (hWeil : HWeil A) (conversion : UniformWeilMachineClaim A codec) :
    ∃ producer verifier : BitMachine, IntervalContract codec producer verifier :=
  conversion hWeil

end GRWTSK.QuantumComputation.MachineIntervalContract
