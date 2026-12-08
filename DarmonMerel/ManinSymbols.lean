import DarmonMerel.ManinSymbolsDefs
import DarmonMerel.P6aShadow
import DarmonMerel.P6aConsumerShadow
import DarmonMerel.P6aCardP1Eval
import DarmonMerel.P6aValues
import DarmonMerel.P6aHecke32
import DarmonMerel.P6aCert64

/-!
# Manin symbols, weight 2 plus space — value theorems

The computation theorems of the P6a cone (branch file
Mathlib/Modular/ManinSymbols.lean), reassembled. Definitions live in
DarmonMerel.ManinSymbolsDefs; every native_decide is replaced by a
kernel proof through the transport layer (DarmonMerel.P6aShadow and
DarmonMerel.P6aConsumerShadow), the chunked evaluation module
(DarmonMerel.P6aCardP1Eval), and the value lemmas
(DarmonMerel.P6aValues). Statements byte-identical to the branch.
No native_decide, no Lean.ofReduceBool.
-/

theorem p1_normalize_90_7_77 : p1Normalize 90 7 77 = some (1, 11) := by
  decide

theorem p1_normalize_90_7_78 : p1Normalize 90 7 78 = some (1, 24) := by
  decide

theorem heilbronn_5 :
    heilbronn 5 =
      [(1, 0, 0, 5), (5, 2, 0, 1), (2, 1, 1, 3), (1, 0, 3, 5), (5, 1, 0, 1),
        (1, 0, 1, 5), (5, 0, 0, 1), (5, -1, 0, 1), (-1, 0, 1, -5), (5, -2, 0, 1),
        (-2, 1, 1, -3), (1, 0, -3, 5)] := by
  decide

/-- `|ℙ¹(ℤ/32ℤ)| = 48`. -/
theorem card_P1_32 : cardP1 32 = 48 := by
  exact P6aEval.cardP1_32_eval

/-- `|ℙ¹(ℤ/64ℤ)| = 96`. -/
theorem card_P1_64 : cardP1 64 = 96 := by
  exact P6aEval.cardP1_64_eval

/-- The plus relation matrix at level 32 has rank `42`, so the quotient has dimension `6`. -/
theorem plusDim_32 : cardP1 32 - relationRank 32 = 6 := by
  rw [P6aEval.cardP1_32_eval, P6aShadow.relationRank_data, P6aValues.relationRankL_32]

/-- The plus relation matrix at level 64 has rank `86`, so the quotient has dimension `10`. -/

theorem plusDim_64 : cardP1 64 - relationRank 64 = 10 := by
  rw [P6aEval.cardP1_64_eval, P6aShadow.relationRank_data, P6aValues.relationRankL_64]

theorem e32_value : e32 = [-1, 0, 0, 0, 0, 0] := by
  exact P6aValues.windingElement_32

theorem e64_value : e64 = [-1, 0, 0, 0, 0, 0, 0, 0, 0, 0] := by
  exact P6aValues.windingElement_64


theorem basis32_value :
    basis32 = [(1, 0), (2, 15), (4, 5), (4, 7), (8, 3), (16, 1)] := by
  exact P6aValues.maninBasis_32

theorem basis64_value :
    basis64 =
      [(1, 0), (2, 31), (4, 9), (4, 11), (4, 13), (4, 15), (8, 5), (8, 7),
        (16, 3), (32, 1)] := by
  exact P6aValues.maninBasis_64


theorem T5_32_value :
    T5_32 = [
      [6, 0, 0, 0, 0, 0],
      [0, 6, 0, 0, 0, 0],
      [-4, 8, 2, 4, 0, -4],
      [4, -8, 4, 2, 0, 4],
      [0, 0, 0, 0, 6, 0],
      [0, 0, 0, 0, 0, 6]
    ] := by
  exact P6aValues.heckeMatrix_32_5

theorem T5_64_value :
    T5_64 = [
      [6, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      [0, 6, 0, 0, 0, 0, 0, 0, 0, 0],
      [0, -4, 0, 2, 2, 2, 1, -1, 2, -4],
      [-2, 0, 0, 2, 0, 4, -1, 1, -2, 2],
      [-2, 8, 4, 0, 2, 0, 1, -1, -2, 2],
      [4, -4, 2, 2, 2, 0, -1, 1, 2, 0],
      [0, 0, 0, 0, 0, 0, 0, 6, 0, 0],
      [0, 0, 0, 0, 0, 0, 6, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 0, 6, 0],
      [0, 0, 0, 0, 0, 0, 0, 0, 0, 6]
    ] := by
  exact P6aValues.heckeMatrix_64_5


