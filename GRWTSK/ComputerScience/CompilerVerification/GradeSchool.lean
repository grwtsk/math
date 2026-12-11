import Std

namespace GRWTSK.GradeSchool

/-- The straight-line i32 fragment emitted for closed arithmetic answers.
Reject overflow and undefined division, rather than interpreting wraparound as school arithmetic. -/
def checked (v : Int) : Option Int :=
  if -2147483648 ≤ v && v ≤ 2147483647 then some v else none

private def operand (regs : List (String × Int)) (word : String) : Option Int :=
  if word.startsWith "%" then regs.lookup word else word.toInt? >>= checked

private def block (regs : List (String × Int)) : List String → Option Int
  | [] => none
  | line :: tail => do
    match line.trimAscii.toString.splitOn " ", tail with
    | ["ret", "i32", v], ["}", ""] => operand regs v
    | [dest, "=", op, "i32", first, second], _ =>
      guard (dest == "%r" ++ toString (regs.length + 1) && first.endsWith ",")
      let a ← operand regs (first.dropEnd 1).toString
      let b ← operand regs second
      let value ← match op with
        | "add" => checked (a + b)
        | "sub" => checked (a - b)
        | "mul" => checked (a * b)
        | "sdiv" => if b == 0 then none else checked (a.tdiv b)
        | _ => none
      block ((dest, value) :: regs) tail
    | _, _ => none

def evalIR (text : String) : Option Int :=
  match text.splitOn "\n" with
  | "define i32 @answer() {" :: "b0:" :: rest => block [] rest
  | _ => none

private def gates (bits : Nat) : List String → Option Nat
  | ["measure q -> c;", ""] => some bits
  | line :: rest => do
    let n ← ((line.drop 4).dropEnd 2).toString.toNat?
    guard (n < 32 && line == "x q[" ++ toString n ++ "];")
    gates (bits ^^^ (2 ^ n)) rest
  | [] => none

/-- Exact basis-state semantics for the answer emitter's 32-wire X/readout profile. -/
def readout (text : String) : Option Nat :=
  match text.splitOn "\n" with
  | "OPENQASM 2.0;" :: "include \"qelib1.inc\";" :: "qreg q[32];" :: "creg c[32];" :: rest => gates 0 rest
  | _ => none

def certified (source reference : Int) (ir qasm : String) : Bool :=
  source == reference && evalIR ir == some source &&
    readout qasm == some (source % 4294967296).toNat

end GRWTSK.GradeSchool
