import DarmonMerel.ManinSymbols
import DarmonMerel.WindingQuotientDefs
import DarmonMerel.P6aShadow
import DarmonMerel.P6aValues
import DarmonMerel.P6aHecke32
import DarmonMerel.P6aCert64

/-!
# Winding element and the eigenlines at levels 32 and 64 — theorems

The computation theorems of the P6a cone (branch file
Mathlib/Modular/WindingQuotient.lean), reassembled. Definitions live
in DarmonMerel.WindingQuotientDefs; every native_decide is replaced
by a kernel proof. Statements byte-identical to the branch.
-/

/-- `(T_5 - 6){0, ∞}` at level `32` is `(0, 0, 4, -4, 0, 0)`. -/
theorem t5_minus6_e32 : t5Minus6 T5_32 e32 = [0, 0, 4, -4, 0, 0] := by
  rw [T5_32_value, e32_value]
  decide
theorem winding_nonzero_mod13_32 : nonzeroMod 13 (t5Minus6 T5_32 e32) = true := by
  rw [t5_minus6_e32]
  decide
theorem t5_minus6_e64 : t5Minus6 T5_64 e64 = [0, 0, 0, 2, 2, -4, 0, 0, 0, 0] := by
  rw [T5_64_value, e64_value]
  decide
theorem winding_nonzero_mod13_64 : nonzeroMod 13 (t5Minus6 T5_64 e64) = true := by
  rw [t5_minus6_e64]
  decide
theorem hecke32_eigenvalues : hecke32_ok = true := by
  unfold hecke32_ok heckeEigen
  rw [P6aValues.heckeMatrix_32_2, P6aValues.heckeMatrix_32_3, P6aValues.heckeMatrix_32_5,
    P6aValues.heckeMatrix_32_7, P6aValues.heckeMatrix_32_11, P6aValues.heckeMatrix_32_13,
    P6aValues.heckeMatrix_32_17, P6aValues.heckeMatrix_32_19]
  decide
theorem hecke64_eigenvalues : hecke64_ok = true := by
  unfold hecke64_ok heckeEigen
  rw [P6aValues.heckeMatrix_64_2, P6aValues.heckeMatrix_64_3, P6aValues.heckeMatrix_64_5,
    P6aValues.heckeMatrix_64_7, P6aValues.heckeMatrix_64_11, P6aValues.heckeMatrix_64_13,
    P6aValues.heckeMatrix_64_17, P6aValues.heckeMatrix_64_19]
  decide
/-- `T_5 + 2` has rank `5` on a `6`-dimensional space, so `a₅ = -2` is a line. -/
theorem eigenline_32_dim : T5_32.length - listRank (subDiag (-2) T5_32) = 1 := by
  rw [P6aValues.listRank_subDiag_32, P6aValues.T5_32_length]
theorem eigenline_64_dim : T5_64.length - listRank (subDiag 2 T5_64) = 1 := by
  rw [P6aValues.listRank_subDiag_64, P6aValues.T5_64_length]
