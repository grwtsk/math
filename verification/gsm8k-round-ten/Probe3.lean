import GRWTSK.ComputerScience.CompilerVerification.GradeSchool

theorem candidate : GRWTSK.GradeSchool.certified (((3 : Int) * (3 : Int)) * (60 : Int)) (540) "define i32 @answer() {\nb0:\n  %r1 = add i32 0, 3\n  %r2 = add i32 0, 3\n  %r3 = mul i32 %r1, %r2\n  %r4 = add i32 0, 60\n  %r5 = mul i32 %r3, %r4\n  ret i32 %r5\n}\n" "OPENQASM 2.0;\ninclude \"qelib1.inc\";\nqreg q[32];\ncreg c[32];\nx q[2];\nx q[3];\nx q[4];\nx q[9];\nmeasure q -> c;\n" = true := by
  set_option maxRecDepth 8192 in decide +kernel
