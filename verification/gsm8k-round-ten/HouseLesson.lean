import GRWTSK.ComputerScience.CompilerVerification.GradeSchool

set_option autoImplicit false

theorem candidate : GRWTSK.GradeSchool.certified (((Int.tdiv ((320000 : Int) * (3 : Int)) (2 : Int)) - (320000 : Int)) - (100000 : Int)) (60000) "define i32 @answer() {\nb0:\n  %r1 = add i32 0, 320000\n  %r2 = add i32 0, 3\n  %r3 = mul i32 %r1, %r2\n  %r4 = add i32 0, 2\n  %r5 = sdiv i32 %r3, %r4\n  %r6 = add i32 0, 320000\n  %r7 = sub i32 %r5, %r6\n  %r8 = add i32 0, 100000\n  %r9 = sub i32 %r7, %r8\n  ret i32 %r9\n}\n" "OPENQASM 2.0;\ninclude \"qelib1.inc\";\nqreg q[32];\ncreg c[32];\nx q[5];\nx q[6];\nx q[9];\nx q[11];\nx q[13];\nx q[14];\nx q[15];\nmeasure q -> c;\n" = true := by
  set_option maxRecDepth 8192 in decide +kernel

