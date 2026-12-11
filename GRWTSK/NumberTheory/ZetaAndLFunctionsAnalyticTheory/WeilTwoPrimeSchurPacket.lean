/-!
# Integer certificate for the two-prime cosine matrices

An entry is an inclusive pair of numerators on grid 2^150. A short factor row
has implicit trailing zeros. The lower triangle is read in both orientations.
-/
set_option autoImplicit false

namespace GRWTSK.NumberTheory.TwoPrimeSchurMatrix

abbrev Triangle := Array (Array (Int × Int))
abbrev Rows := Array (Array Int)

def box (a : Triangle) (i j : Nat) : Int × Int :=
  (a.getD (max i j) #[]).getD (min i j) (0,0)

def factor (l : Rows) (i k : Nat) : Int := (l.getD i #[]).getD k 0

def gramN (l : Rows) (i j : Nat) : Nat → Int
  | 0 => 0
  | k+1 => gramN l i j k + factor l i k * factor l j k

def scale : Int := 2^150
def pad : Int := 2^103
def tol : Int := 2^95

def checkEntry (a : Triangle) (l : Rows) (n i j : Nat) : Bool :=
  let m := gramN l i j n + if i=j then pad else 0
  let b := box a i j
  decide (m-tol ≤ b.1 ∧ b.1 ≤ b.2 ∧ b.2 ≤ m+tol)

def checked (a : Triangle) (l : Rows) (n : Nat) : Bool :=
  (List.range n).all fun i => (List.range n).all fun j => checkEntry a l n i j

end GRWTSK.NumberTheory.TwoPrimeSchurMatrix
