import DarmonMerel.ManinSymbolsDefs
import DarmonMerel.P6aShadow
import DarmonMerel.P6aSymbols
import DarmonMerel.Cert32Common
import DarmonMerel.Cert32States0
import DarmonMerel.Cert32States1
import DarmonMerel.Cert32States2
import DarmonMerel.Cert32States3
import DarmonMerel.Cert32States4
import DarmonMerel.Cert32Steps0
import DarmonMerel.Cert32Steps1
import DarmonMerel.Cert32Steps2
import DarmonMerel.Cert32Steps3

namespace DarmonMerel.Cert32
open P6aShadow

set_option maxRecDepth 100000 in
theorem maninRelationsL_32_cert : maninRelationsL 32 = st32_48 := by
  unfold maninRelationsL
  rw [P6aValues.p1Symbols_32]
  show (([(0, 1), (1, 0), (1, 1), (1, 2), (1, 3), (1, 4), (1, 5), (1, 6), (1, 7), (1, 8), (1, 9), (1, 10), (1, 11), (1, 12), (1, 13), (1, 14), (1, 15), (1, 16), (1, 17), (1, 18), (1, 19), (1, 20), (1, 21), (1, 22), (1, 23), (1, 24), (1, 25), (1, 26), (1, 27), (1, 28), (1, 29), (1, 30), (1, 31), (2, 1), (2, 3), (2, 5), (2, 7), (2, 9), (2, 11), (2, 13), (2, 15), (4, 1), (4, 3), (4, 5), (4, 7), (8, 1), (8, 3), (16, 1)].foldl (maninStepL 32 48 syms32) (0, List.replicate 48 none)).snd = st32_48)
  rw [List.foldl_cons, step32_0, List.foldl_cons, step32_1, List.foldl_cons, step32_2, List.foldl_cons, step32_3, List.foldl_cons, step32_4, List.foldl_cons, step32_5, List.foldl_cons, step32_6, List.foldl_cons, step32_7, List.foldl_cons, step32_8, List.foldl_cons, step32_9, List.foldl_cons, step32_10, List.foldl_cons, step32_11, List.foldl_cons, step32_12, List.foldl_cons, step32_13, List.foldl_cons, step32_14, List.foldl_cons, step32_15, List.foldl_cons, step32_16, List.foldl_cons, step32_17, List.foldl_cons, step32_18, List.foldl_cons, step32_19, List.foldl_cons, step32_20, List.foldl_cons, step32_21, List.foldl_cons, step32_22, List.foldl_cons, step32_23, List.foldl_cons, step32_24, List.foldl_cons, step32_25, List.foldl_cons, step32_26, List.foldl_cons, step32_27, List.foldl_cons, step32_28, List.foldl_cons, step32_29, List.foldl_cons, step32_30, List.foldl_cons, step32_31, List.foldl_cons, step32_32, List.foldl_cons, step32_33, List.foldl_cons, step32_34, List.foldl_cons, step32_35, List.foldl_cons, step32_36, List.foldl_cons, step32_37, List.foldl_cons, step32_38, List.foldl_cons, step32_39, List.foldl_cons, step32_40, List.foldl_cons, step32_41, List.foldl_cons, step32_42, List.foldl_cons, step32_43, List.foldl_cons, step32_44, List.foldl_cons, step32_45, List.foldl_cons, step32_46, List.foldl_cons, step32_47, List.foldl_nil]

end DarmonMerel.Cert32
