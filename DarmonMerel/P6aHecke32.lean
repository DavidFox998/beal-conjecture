import DarmonMerel.ManinSymbolsDefs
import DarmonMerel.WindingQuotientDefs
import DarmonMerel.P6aShadow
import DarmonMerel.P6aConsumerShadow
import DarmonMerel.P6aCardP1Eval
import DarmonMerel.P6aSymbols

/-!
# P6a Hecke matrices at level 32

The eight checked Hecke matrices at level 32, by shadow transport
(heckeMatrix_data) plus whole-fold decide, and the level-32
eigenline rank and T5 length.
-/

namespace P6aValues

open P6aShadow

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem heckeMatrix_32_2 : heckeMatrix 32 2 = [[2, 0, 0, 0, 0, -2], [1, -1, -1, -1, -1, -1], [0, 0, -1, -1, -2, 0], [0, 2, 1, 1, 2, 0], [0, 0, 2, 2, 0, 0], [0, 0, 0, 0, 2, 0]] := by
  rw [heckeMatrix_data]
  unfold heckeMatrixL maninRelationsL
  rw [p1Symbols_32]
  decide

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem heckeMatrix_32_3 : heckeMatrix 32 3 = [[4, 0, 0, 0, 0, 0], [0, 4, 0, 0, 0, 0], [-2, 4, 2, 2, 0, -2], [2, -4, 2, 2, 0, 2], [0, 0, 0, 0, 4, 0], [0, 0, 0, 0, 0, 4]] := by
  rw [heckeMatrix_data]
  unfold heckeMatrixL maninRelationsL
  rw [p1Symbols_32]
  decide

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem heckeMatrix_32_5 : heckeMatrix 32 5 = [[6, 0, 0, 0, 0, 0], [0, 6, 0, 0, 0, 0], [-4, 8, 2, 4, 0, -4], [4, -8, 4, 2, 0, 4], [0, 0, 0, 0, 6, 0], [0, 0, 0, 0, 0, 6]] := by
  rw [heckeMatrix_data]
  unfold heckeMatrixL maninRelationsL
  rw [p1Symbols_32]
  decide

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem heckeMatrix_32_7 : heckeMatrix 32 7 = [[8, 0, 0, 0, 0, 0], [0, 8, 0, 0, 0, 0], [-4, 8, 4, 4, 0, -4], [4, -8, 4, 4, 0, 4], [0, 0, 0, 0, 8, 0], [0, 0, 0, 0, 0, 8]] := by
  rw [heckeMatrix_data]
  unfold heckeMatrixL maninRelationsL
  rw [p1Symbols_32]
  decide

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem heckeMatrix_32_11 : heckeMatrix 32 11 = [[12, 0, 0, 0, 0, 0], [0, 12, 0, 0, 0, 0], [-6, 12, 6, 6, 0, -6], [6, -12, 6, 6, 0, 6], [0, 0, 0, 0, 12, 0], [0, 0, 0, 0, 0, 12]] := by
  rw [heckeMatrix_data]
  unfold heckeMatrixL maninRelationsL
  rw [p1Symbols_32]
  decide

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem heckeMatrix_32_13 : heckeMatrix 32 13 = [[14, 0, 0, 0, 0, 0], [0, 14, 0, 0, 0, 0], [-4, 8, 10, 4, 0, -4], [4, -8, 4, 10, 0, 4], [0, 0, 0, 0, 14, 0], [0, 0, 0, 0, 0, 14]] := by
  rw [heckeMatrix_data]
  unfold heckeMatrixL maninRelationsL
  rw [p1Symbols_32]
  decide

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem heckeMatrix_32_17 : heckeMatrix 32 17 = [[18, 0, 0, 0, 0, 0], [0, 18, 0, 0, 0, 0], [-8, 16, 10, 8, 0, -8], [8, -16, 8, 10, 0, 8], [0, 0, 0, 0, 18, 0], [0, 0, 0, 0, 0, 18]] := by
  rw [heckeMatrix_data]
  unfold heckeMatrixL maninRelationsL
  rw [p1Symbols_32]
  decide

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem heckeMatrix_32_19 : heckeMatrix 32 19 = [[20, 0, 0, 0, 0, 0], [0, 20, 0, 0, 0, 0], [-10, 20, 10, 10, 0, -10], [10, -20, 10, 10, 0, 10], [0, 0, 0, 0, 20, 0], [0, 0, 0, 0, 0, 20]] := by
  rw [heckeMatrix_data]
  unfold heckeMatrixL maninRelationsL
  rw [p1Symbols_32]
  decide

theorem listRank_subDiag_32 : listRank (subDiag (-2) T5_32) = 5 := by
  have hT : T5_32 = [[6, 0, 0, 0, 0, 0], [0, 6, 0, 0, 0, 0], [-4, 8, 2, 4, 0, -4], [4, -8, 4, 2, 0, 4], [0, 0, 0, 0, 6, 0], [0, 0, 0, 0, 0, 6]] := heckeMatrix_32_5
  rw [hT]
  have h1 : listRank (subDiag (-2) [[6, 0, 0, 0, 0, 0], [0, 6, 0, 0, 0, 0], [-4, 8, 2, 4, 0, -4], [4, -8, 4, 2, 0, 4], [0, 0, 0, 0, 6, 0], [0, 0, 0, 0, 0, 6]]) = listRankL (subDiag (-2) [[6, 0, 0, 0, 0, 0], [0, 6, 0, 0, 0, 0], [-4, 8, 2, 4, 0, -4], [4, -8, 4, 2, 0, 4], [0, 0, 0, 0, 6, 0], [0, 0, 0, 0, 0, 6]]) :=
    listRank_data _ _ (by decide)
  rw [h1]
  decide

theorem T5_32_length : T5_32.length = 6 := by
  have hT : T5_32 = [[6, 0, 0, 0, 0, 0], [0, 6, 0, 0, 0, 0], [-4, 8, 2, 4, 0, -4], [4, -8, 4, 2, 0, 4], [0, 0, 0, 0, 6, 0], [0, 0, 0, 0, 0, 6]] := heckeMatrix_32_5
  rw [hT]
  decide

end P6aValues
