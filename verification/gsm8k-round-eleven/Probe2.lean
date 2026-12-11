import GRWTSK.ComputerScience.CompilerVerification.GradeSchool

theorem candidate : GRWTSK.GradeSchool.certified (Int.tdiv (400 : Int) ((30 : Int) - ((20 : Int) + (2 : Int)))) (50) "define i32 @answer() {\nb0:\n  %r1 = add i32 0, 400\n  %r2 = add i32 0, 30\n  %r3 = add i32 0, 20\n  %r4 = add i32 0, 2\n  %r5 = add i32 %r3, %r4\n  %r6 = sub i32 %r2, %r5\n  %r7 = sdiv i32 %r1, %r6\n  ret i32 %r7\n}\n" "OPENQASM 2.0;\ninclude \"qelib1.inc\";\nqreg q[32];\ncreg c[32];\nx q[1];\nx q[4];\nx q[5];\nmeasure q -> c;\n" = true := by
  set_option maxRecDepth 8192 in decide +kernel
