import GRWTSK.ComputerScience.CompilerVerification.GradeSchool

set_option autoImplicit false

theorem candidate : GRWTSK.GradeSchool.certified (Int.tdiv ((1000 : Int) * (30 : Int)) (100 : Int)) (300) "define i32 @answer() {\nb0:\n  %r1 = add i32 0, 1000\n  %r2 = add i32 0, 30\n  %r3 = mul i32 %r1, %r2\n  %r4 = add i32 0, 100\n  %r5 = sdiv i32 %r3, %r4\n  ret i32 %r5\n}\n" "OPENQASM 2.0;\ninclude \"qelib1.inc\";\nqreg q[32];\ncreg c[32];\nx q[2];\nx q[3];\nx q[5];\nx q[8];\nmeasure q -> c;\n" = true := by
  set_option maxRecDepth 8192 in decide +kernel
