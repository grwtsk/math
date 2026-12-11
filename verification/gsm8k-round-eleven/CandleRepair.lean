import GRWTSK.ComputerScience.CompilerVerification.GradeSchool

set_option autoImplicit false

theorem candidate : GRWTSK.GradeSchool.certified (((20 : Int) * (2 : Int)) - ((2 : Int) * (10 : Int))) (20) "define i32 @answer() {\nb0:\n  %r1 = add i32 0, 20\n  %r2 = add i32 0, 2\n  %r3 = mul i32 %r1, %r2\n  %r4 = add i32 0, 2\n  %r5 = add i32 0, 10\n  %r6 = mul i32 %r4, %r5\n  %r7 = sub i32 %r3, %r6\n  ret i32 %r7\n}\n" "OPENQASM 2.0;\ninclude \"qelib1.inc\";\nqreg q[32];\ncreg c[32];\nx q[2];\nx q[4];\nmeasure q -> c;\n" = true := by
  set_option maxRecDepth 8192 in decide +kernel

