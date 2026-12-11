import Std

namespace GRWTSK.GradeSchool

/-- The straight-line i32 fragment emitted for closed arithmetic answers.
Reject overflow and undefined division, rather than interpreting wraparound as school arithmetic. -/
def checked (v : Int) : Option Int :=
  if -2147483648 ≤ v && v ≤ 2147483647 then some v else none

private def fields (separator : Char) (s : String) : List String :=
  ((s.toList.splitOn separator).map String.ofList)

private def number (s : String) : Option Nat := do
  guard (!s.isEmpty)
  s.toList.foldlM (fun n c => do
    guard ('0' ≤ c && c ≤ '9')
    pure (10 * n + (c.toNat - '0'.toNat))) 0

private def operand (regs : List (String × Int)) (word : String) : Option Int :=
  match word.toList with
  | '%' :: _ => regs.lookup word
  | '-' :: ds => do checked (-(Int.ofNat (← number (.ofList ds))))
  | _ => do checked (Int.ofNat (← number word))

private def block (regs : List (String × Int)) : List String → Option Int
  | [] => none
  | line :: tail => do
    match (fields ' ' line).dropWhile (· == ""), tail with
    | ["ret", "i32", v], ["}", ""] => operand regs v
    | [dest, "=", op, "i32", first, second], _ =>
      guard (dest == "%r" ++ toString (regs.length + 1) && first.toList.getLast? == some ',')
      let a ← operand regs (String.ofList first.toList.dropLast)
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
  match fields '\n' text with
  | "define i32 @answer() {" :: "b0:" :: rest => block [] rest
  | _ => none

private def gates (bits : Nat) : List String → Option Nat
  | ["measure q -> c;", ""] => some bits
  | line :: rest => do
    let n ← number (.ofList ((line.toList.drop 4).dropLast.dropLast))
    guard (n < 32 && line == "x q[" ++ toString n ++ "];")
    gates (bits ^^^ (2 ^ n)) rest
  | [] => none

/-- Exact basis-state semantics for the answer emitter's 32-wire X/readout profile. -/
def readout (text : String) : Option Nat :=
  match fields '\n' text with
  | "OPENQASM 2.0;" :: "include \"qelib1.inc\";" :: "qreg q[32];" :: "creg c[32];" :: rest => gates 0 rest
  | _ => none

def certified (source reference : Int) (ir qasm : String) : Bool :=
  source == reference && evalIR ir == some source &&
    readout qasm == some (source % 4294967296).toNat

end GRWTSK.GradeSchool
