import GRWTSK.ComputerScience.CompilerVerification.GradeSchool

theorem candidate : GRWTSK.GradeSchool.certified (((20 : Int) * (2 : Int)) - ((Int.tdiv (20 : Int) (10 : Int)) * (10 : Int))) (20) "define i32 @answer() {\nb0:\n  %r1 = add i32 0, 20\n  %r2 = add i32 0, 2\n  %r3 = mul i32 %r1, %r2\n  %r4 = add i32 0, 20\n  %r5 = add i32 0, 10\n  %r6 = sdiv i32 %r4, %r5\n  %r7 = add i32 0, 10\n  %r8 = mul i32 %r6, %r7\n  %r9 = sub i32 %r3, %r8\n  ret i32 %r9\n}\n" "OPENQASM 2.0;\ninclude \"qelib1.inc\";\nqreg q[32];\ncreg c[32];\nx q[2];\nx q[4];\nmeasure q -> c;\n" = true := by
  set_option maxRecDepth 8192 in decide +kernel
