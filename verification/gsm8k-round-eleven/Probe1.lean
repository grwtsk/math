import GRWTSK.ComputerScience.CompilerVerification.GradeSchool

theorem candidate : GRWTSK.GradeSchool.certified ((Int.tdiv (25 : Int) ((Int.tdiv (20 : Int) (2 : Int)) - ((3 : Int) + (2 : Int)))) * (3 : Int)) (15) "define i32 @answer() {\nb0:\n  %r1 = add i32 0, 25\n  %r2 = add i32 0, 20\n  %r3 = add i32 0, 2\n  %r4 = sdiv i32 %r2, %r3\n  %r5 = add i32 0, 3\n  %r6 = add i32 0, 2\n  %r7 = add i32 %r5, %r6\n  %r8 = sub i32 %r4, %r7\n  %r9 = sdiv i32 %r1, %r8\n  %r10 = add i32 0, 3\n  %r11 = mul i32 %r9, %r10\n  ret i32 %r11\n}\n" "OPENQASM 2.0;\ninclude \"qelib1.inc\";\nqreg q[32];\ncreg c[32];\nx q[0];\nx q[1];\nx q[2];\nx q[3];\nmeasure q -> c;\n" = true := by
  set_option maxRecDepth 8192 in decide +kernel
