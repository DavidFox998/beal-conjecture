import Init
import DarmonMerel.WindingQuotient

/-!
# Darmon–Merel P6a — winding nonvanishing at levels 32 and 64 (main-pin port)

Hand port of the computation theorems of branch file
`DarmonMerel/7_WindingQuotientAxiom4413.lean` (branch
`mathlib/remove-ribet-axiom` @ 9b0bbb77) to the Beal main pin
(Lean/Mathlib v4.12.0). Statements byte-identical to the branch;
`native_decide` is replaced by kernel `decide` (no `Lean.ofReduceBool`).

The branch file's packaging theorem `winding_elimination_4413` is NOT
ported here: its statement quantifies over the P1/P2/P3 vocabulary
(`FreyCurve4413`, `Newform`, `Modular`, `LevelLowered`, `loweredLevel`),
which is not part of P6a and does not exist at the main pin. It is
carried to the P7 assembly, where those types exist. The P6a data
content of the branch file — the two nonvanishing theorems below — is
ported in full.
-/


theorem t5_32_on_newform : matVec T5_32 eig32 = vecScale (-2) eig32 := by
  rw [T5_32_value]
  decide

theorem t5_64_on_newform : matVec T5_64 eig64 = vecScale 2 eig64 := by
  rw [T5_64_value]
  decide


/-- Merel's test at level `32`: `(T_5 - 6) e ≢ 0 (mod 13)`. -/
theorem t5_e32_not_zero_mod13 : nonzeroMod 13 (t5Minus6 T5_32 e32) = true := by
  rw [T5_32_value, e32_value]
  decide

theorem t5_e64_not_zero_mod13 : nonzeroMod 13 (t5Minus6 T5_64 e64) = true := by
  rw [T5_64_value, e64_value]
  decide

