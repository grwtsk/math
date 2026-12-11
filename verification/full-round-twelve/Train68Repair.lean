import GRWTSK.ComputerScience.CompilerVerification.GradeSchool

set_option autoImplicit false

theorem candidate : GRWTSK.GradeSchool.certified (Int.tdiv (Int.tdiv (((30 : Int) - ((2 : Int) + (10 : Int))) + ((30 : Int) - (12 : Int))) (3 : Int)) (2 : Int)) (6) "define i32 @answer() {\nb0:\n  %r1 = add i32 0, 30\n  %r2 = add i32 0, 2\n  %r3 = add i32 0, 10\n  %r4 = add i32 %r2, %r3\n  %r5 = sub i32 %r1, %r4\n  %r6 = add i32 0, 30\n  %r7 = add i32 0, 12\n  %r8 = sub i32 %r6, %r7\n  %r9 = add i32 %r5, %r8\n  %r10 = add i32 0, 3\n  %r11 = sdiv i32 %r9, %r10\n  %r12 = add i32 0, 2\n  %r13 = sdiv i32 %r11, %r12\n  ret i32 %r13\n}\n" "OPENQASM 2.0;\ninclude \"qelib1.inc\";\nqreg q[32];\ncreg c[32];\nx q[1];\nx q[2];\nmeasure q -> c;\n" = true := by
  set_option maxRecDepth 8192 in decide +kernel

