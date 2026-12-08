import DarmonMerel.ManinSymbolsDefs
import DarmonMerel.WindingQuotientDefs
import DarmonMerel.P6aShadow
import DarmonMerel.P6aConsumerShadow
import DarmonMerel.P6aCardP1Eval
import DarmonMerel.P6aSymbols

/-!
# P6a value layer

Relation ranks, winding elements and Manin bases. Every proof is a
shadow transport plus a kernel decide whose proposition demands the
Manin relation fold at most once: at level 64 the fold is split into
quarters by foldl_append rewrites first (the whole-fold decide hits
the kernel deep-recursion bound, and the level-64 Hecke matrices are
walled off entirely — see the Stage 2 receipt).
-/

namespace P6aValues

open P6aShadow

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem relationRankL_32 : relationRankL 32 = 42 := by
  unfold relationRankL maninRelationsL
  rw [p1Symbols_32]
  decide


set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem windingElement_32 : windingElement 32 = [-1, 0, 0, 0, 0, 0] := by
  rw [windingElement_data]
  unfold windingElementL maninRelationsL
  rw [p1Symbols_32]
  decide

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem maninBasis_32 :
    maninBasis 32 = [(1, 0), (2, 15), (4, 5), (4, 7), (8, 3), (16, 1)] := by
  rw [maninBasis_data]
  unfold maninBasisL maninRelationsL
  rw [p1Symbols_32]
  decide


end P6aValues
