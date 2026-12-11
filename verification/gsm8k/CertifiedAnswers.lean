import GRWTSK.ComputerScience.CompilerVerification.GradeSchool

set_option autoImplicit false

theorem nataliaClips : GRWTSK.GradeSchool.certified ((Int.tdiv (48 : Int) (2 : Int)) + (48 : Int)) (72) "define i32 @answer() {\nb0:\n  %r1 = add i32 0, 48\n  %r2 = add i32 0, 2\n  %r3 = sdiv i32 %r1, %r2\n  %r4 = add i32 0, 48\n  %r5 = add i32 %r3, %r4\n  ret i32 %r5\n}\n" "OPENQASM 2.0;\ninclude \"qelib1.inc\";\nqreg q[32];\ncreg c[32];\nx q[3];\nx q[6];\nmeasure q -> c;\n" = true := by
  set_option maxRecDepth 8192 in decide +kernel

theorem rejectWrongOpcode : GRWTSK.GradeSchool.certified ((Int.tdiv (48 : Int) (2 : Int)) + (48 : Int)) (72) "define i32 @answer() {\nb0:\n  %r1 = add i32 0, 48\n  %r2 = add i32 0, 2\n  %r3 = mul i32 %r1, %r2\n  %r4 = add i32 0, 48\n  %r5 = add i32 %r3, %r4\n  ret i32 %r5\n}\n" "OPENQASM 2.0;\ninclude \"qelib1.inc\";\nqreg q[32];\ncreg c[32];\nx q[3];\nx q[6];\nmeasure q -> c;\n" = false := by
  set_option maxRecDepth 8192 in decide +kernel

theorem rejectMissingGate : GRWTSK.GradeSchool.certified ((Int.tdiv (48 : Int) (2 : Int)) + (48 : Int)) (72) "define i32 @answer() {\nb0:\n  %r1 = add i32 0, 48\n  %r2 = add i32 0, 2\n  %r3 = sdiv i32 %r1, %r2\n  %r4 = add i32 0, 48\n  %r5 = add i32 %r3, %r4\n  ret i32 %r5\n}\n" "OPENQASM 2.0;\ninclude \"qelib1.inc\";\nqreg q[32];\ncreg c[32];\nx q[6];\nmeasure q -> c;\n" = false := by
  set_option maxRecDepth 8192 in decide +kernel

theorem rejectWrongKey : GRWTSK.GradeSchool.certified ((Int.tdiv (48 : Int) (2 : Int)) + (48 : Int)) (71) "define i32 @answer() {\nb0:\n  %r1 = add i32 0, 48\n  %r2 = add i32 0, 2\n  %r3 = sdiv i32 %r1, %r2\n  %r4 = add i32 0, 48\n  %r5 = add i32 %r3, %r4\n  ret i32 %r5\n}\n" "OPENQASM 2.0;\ninclude \"qelib1.inc\";\nqreg q[32];\ncreg c[32];\nx q[3];\nx q[6];\nmeasure q -> c;\n" = false := by
  set_option maxRecDepth 8192 in decide +kernel
