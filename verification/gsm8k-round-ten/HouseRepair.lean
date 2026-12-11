import GRWTSK.ComputerScience.CompilerVerification.GradeSchool

set_option autoImplicit false

theorem candidate : GRWTSK.GradeSchool.certified ((Int.tdiv ((80000 : Int) * (3 : Int)) (2 : Int)) - (50000 : Int)) (70000) "define i32 @answer() {\nb0:\n  %r1 = add i32 0, 80000\n  %r2 = add i32 0, 3\n  %r3 = mul i32 %r1, %r2\n  %r4 = add i32 0, 2\n  %r5 = sdiv i32 %r3, %r4\n  %r6 = add i32 0, 50000\n  %r7 = sub i32 %r5, %r6\n  ret i32 %r7\n}\n" "OPENQASM 2.0;\ninclude \"qelib1.inc\";\nqreg q[32];\ncreg c[32];\nx q[4];\nx q[5];\nx q[6];\nx q[8];\nx q[12];\nx q[16];\nmeasure q -> c;\n" = true := by
  set_option maxRecDepth 8192 in decide +kernel

