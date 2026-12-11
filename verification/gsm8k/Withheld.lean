import GRWTSK.ComputerScience.CompilerVerification.GradeSchool

set_option autoImplicit false

theorem eggRevenue : GRWTSK.GradeSchool.certified (((16 : Int) - ((3 : Int) + (4 : Int))) * (2 : Int)) (18) "define i32 @answer() {\nb0:\n  %r1 = add i32 0, 16\n  %r2 = add i32 0, 3\n  %r3 = add i32 0, 4\n  %r4 = add i32 %r2, %r3\n  %r5 = sub i32 %r1, %r4\n  %r6 = add i32 0, 2\n  %r7 = mul i32 %r5, %r6\n  ret i32 %r7\n}\n" "OPENQASM 2.0;\ninclude \"qelib1.inc\";\nqreg q[32];\ncreg c[32];\nx q[1];\nx q[4];\nmeasure q -> c;\n" = true := by
  set_option maxRecDepth 8192 in decide +kernel

theorem fabricTotal : GRWTSK.GradeSchool.certified ((2 : Int) + (1 : Int)) (3) "define i32 @answer() {\nb0:\n  %r1 = add i32 0, 2\n  %r2 = add i32 0, 1\n  %r3 = add i32 %r1, %r2\n  ret i32 %r3\n}\n" "OPENQASM 2.0;\ninclude \"qelib1.inc\";\nqreg q[32];\ncreg c[32];\nx q[0];\nx q[1];\nmeasure q -> c;\n" = true := by
  set_option maxRecDepth 8192 in decide +kernel
