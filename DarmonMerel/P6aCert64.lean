import DarmonMerel.ManinSymbolsDefs
import DarmonMerel.WindingQuotientDefs
import DarmonMerel.P6aShadow
import DarmonMerel.P6aConsumerShadow
import DarmonMerel.P6aCardP1Eval
import DarmonMerel.P6aSymbols
import DarmonMerel.Cert64

/-!
# P6a level-64 values via the step certificate

The level-64 Manin fold is not evaluated: the step certificate
(DarmonMerel.Cert64) rewrites maninRelationsL 64 to the certified
literal state st64_96, and every value below is then a decide over
literal data (the level-32 route of P6aValues / P6aHecke32 with the
fold replaced by the certificate).
-/

namespace P6aValues

open P6aShadow DarmonMerel.Cert64

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem relationRankL_64 : relationRankL 64 = 86 := by
  show countSomeL (maninRelationsL 64) = 86
  rw [maninRelationsL_64_cert]
  decide

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem windingElement_64 : windingElement 64 = [-1, 0, 0, 0, 0, 0, 0, 0, 0, 0] := by
  rw [windingElement_data, windingElementL.eq_def, maninRelationsL_64_cert, syms64_eq]
  decide

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem maninBasis_64 :
    maninBasis 64 = [(1, 0), (2, 31), (4, 9), (4, 11), (4, 13), (4, 15), (8, 5), (8, 7),
      (16, 3), (32, 1)] := by
  rw [maninBasis_data, maninBasisL.eq_def, maninRelationsL_64_cert, syms64_eq]
  decide

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem heckeMatrix_64_5 : heckeMatrix 64 5 = [[6, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 6, 0, 0, 0, 0, 0, 0, 0, 0], [0, -4, 0, 2, 2, 2, 1, -1, 2, -4], [-2, 0, 0, 2, 0, 4, -1, 1, -2, 2], [-2, 8, 4, 0, 2, 0, 1, -1, -2, 2], [4, -4, 2, 2, 2, 0, -1, 1, 2, 0], [0, 0, 0, 0, 0, 0, 0, 6, 0, 0], [0, 0, 0, 0, 0, 0, 6, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 6, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 6]] := by
  rw [heckeMatrix_data, heckeMatrixL.eq_def, maninRelationsL_64_cert, syms64_eq]
  decide

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem listRank_subDiag_64 : listRank (subDiag 2 T5_64) = 9 := by
  have hT : T5_64 = [[6, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 6, 0, 0, 0, 0, 0, 0, 0, 0], [0, -4, 0, 2, 2, 2, 1, -1, 2, -4], [-2, 0, 0, 2, 0, 4, -1, 1, -2, 2], [-2, 8, 4, 0, 2, 0, 1, -1, -2, 2], [4, -4, 2, 2, 2, 0, -1, 1, 2, 0], [0, 0, 0, 0, 0, 0, 0, 6, 0, 0], [0, 0, 0, 0, 0, 0, 6, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 6, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 6]] := heckeMatrix_64_5
  rw [hT]
  have h1 : listRank (subDiag 2 [[6, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 6, 0, 0, 0, 0, 0, 0, 0, 0], [0, -4, 0, 2, 2, 2, 1, -1, 2, -4], [-2, 0, 0, 2, 0, 4, -1, 1, -2, 2], [-2, 8, 4, 0, 2, 0, 1, -1, -2, 2], [4, -4, 2, 2, 2, 0, -1, 1, 2, 0], [0, 0, 0, 0, 0, 0, 0, 6, 0, 0], [0, 0, 0, 0, 0, 0, 6, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 6, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 6]]) = listRankL (subDiag 2 [[6, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 6, 0, 0, 0, 0, 0, 0, 0, 0], [0, -4, 0, 2, 2, 2, 1, -1, 2, -4], [-2, 0, 0, 2, 0, 4, -1, 1, -2, 2], [-2, 8, 4, 0, 2, 0, 1, -1, -2, 2], [4, -4, 2, 2, 2, 0, -1, 1, 2, 0], [0, 0, 0, 0, 0, 0, 0, 6, 0, 0], [0, 0, 0, 0, 0, 0, 6, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 6, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 6]]) :=
    listRank_data _ _ (by decide)
  rw [h1]
  decide

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem T5_64_length : T5_64.length = 10 := by
  have hT : T5_64 = [[6, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 6, 0, 0, 0, 0, 0, 0, 0, 0], [0, -4, 0, 2, 2, 2, 1, -1, 2, -4], [-2, 0, 0, 2, 0, 4, -1, 1, -2, 2], [-2, 8, 4, 0, 2, 0, 1, -1, -2, 2], [4, -4, 2, 2, 2, 0, -1, 1, 2, 0], [0, 0, 0, 0, 0, 0, 0, 6, 0, 0], [0, 0, 0, 0, 0, 0, 6, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 6, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 6]] := heckeMatrix_64_5
  rw [hT]
  decide

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem heckeMatrix_64_2 : heckeMatrix 64 2 = [[2, 0, 0, 0, 0, 0, 0, 0, 0, -2], [1, -1, -1, -1, -1, -1, -1, -1, -1, -1], [0, 0, 0, 1, 1, 0, 1, 1, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0, 2, 0], [0, 0, -1, -2, -2, -1, -2, -2, -2, 0], [0, 2, 1, 0, 0, 1, 1, 1, 0, 0], [0, 0, 1, 1, 1, 1, 0, 0, 0, 0], [0, 0, 1, 1, 1, 1, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 2, 2, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 2, 0]] := by
  rw [heckeMatrix_data, heckeMatrixL.eq_def, maninRelationsL_64_cert, syms64_eq]
  decide

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem heckeMatrix_64_3 : heckeMatrix 64 3 = [[4, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 4, 0, 0, 0, 0, 0, 0, 0, 0], [0, -2, 1, 1, 1, 1, 1, -1, 1, -2], [0, -2, 1, 1, 1, 1, 0, 0, -1, 2], [-2, 6, 1, 1, 1, 1, 0, 0, -1, 0], [2, -2, 1, 1, 1, 1, -1, 1, 1, 0], [0, 0, 0, 0, 0, 0, 0, 4, 0, 0], [0, 0, 0, 0, 0, 0, 4, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 4, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 4]] := by
  rw [heckeMatrix_data, heckeMatrixL.eq_def, maninRelationsL_64_cert, syms64_eq]
  decide

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem heckeMatrix_64_7 : heckeMatrix 64 7 = [[8, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 8, 0, 0, 0, 0, 0, 0, 0, 0], [0, -4, 2, 2, 2, 2, -2, 2, 2, -4], [0, -4, 2, 2, 2, 2, 0, 0, -2, 4], [-4, 12, 2, 2, 2, 2, 0, 0, -2, 0], [4, -4, 2, 2, 2, 2, 2, -2, 2, 0], [0, 0, 0, 0, 0, 0, 8, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 8, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 8, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 8]] := by
  rw [heckeMatrix_data, heckeMatrixL.eq_def, maninRelationsL_64_cert, syms64_eq]
  decide

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem heckeMatrix_64_11 : heckeMatrix 64 11 = [[12, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 12, 0, 0, 0, 0, 0, 0, 0, 0], [0, -6, 3, 3, 3, 3, 3, -3, 3, -6], [0, -6, 3, 3, 3, 3, 0, 0, -3, 6], [-6, 18, 3, 3, 3, 3, 0, 0, -3, 0], [6, -6, 3, 3, 3, 3, -3, 3, 3, 0], [0, 0, 0, 0, 0, 0, 0, 12, 0, 0], [0, 0, 0, 0, 0, 0, 12, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 12, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 12]] := by
  rw [heckeMatrix_data, heckeMatrixL.eq_def, maninRelationsL_64_cert, syms64_eq]
  decide

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem heckeMatrix_64_13 : heckeMatrix 64 13 = [[14, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 14, 0, 0, 0, 0, 0, 0, 0, 0], [0, -4, 8, 2, 2, 2, 5, -5, 2, -4], [6, -16, 8, 2, 8, -4, 3, -3, -2, 10], [-10, 24, -4, 8, 2, 8, -3, 3, -2, -6], [4, -4, 2, 2, 2, 8, -5, 5, 2, 0], [0, 0, 0, 0, 0, 0, 0, 14, 0, 0], [0, 0, 0, 0, 0, 0, 14, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 14, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 14]] := by
  rw [heckeMatrix_data, heckeMatrixL.eq_def, maninRelationsL_64_cert, syms64_eq]
  decide

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem heckeMatrix_64_17 : heckeMatrix 64 17 = [[18, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 18, 0, 0, 0, 0, 0, 0, 0, 0], [0, -8, 6, 4, 4, 4, -4, 4, 4, -8], [0, -8, 4, 6, 4, 4, 0, 0, -4, 8], [-8, 24, 4, 4, 6, 4, 0, 0, -4, 0], [8, -8, 4, 4, 4, 6, 4, -4, 4, 0], [0, 0, 0, 0, 0, 0, 18, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 18, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 18, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 18]] := by
  rw [heckeMatrix_data, heckeMatrixL.eq_def, maninRelationsL_64_cert, syms64_eq]
  decide

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem heckeMatrix_64_19 : heckeMatrix 64 19 = [[20, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 20, 0, 0, 0, 0, 0, 0, 0, 0], [0, -10, 5, 5, 5, 5, 5, -5, 5, -10], [0, -10, 5, 5, 5, 5, 0, 0, -5, 10], [-10, 30, 5, 5, 5, 5, 0, 0, -5, 0], [10, -10, 5, 5, 5, 5, -5, 5, 5, 0], [0, 0, 0, 0, 0, 0, 0, 20, 0, 0], [0, 0, 0, 0, 0, 0, 20, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 20, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 20]] := by
  rw [heckeMatrix_data, heckeMatrixL.eq_def, maninRelationsL_64_cert, syms64_eq]
  decide

end P6aValues
