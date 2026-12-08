import DarmonMerel.ManinSymbolsDefs
import DarmonMerel.P6aShadow
import DarmonMerel.P6aSymbols
import DarmonMerel.Cert64Common
import DarmonMerel.Cert64States0
import DarmonMerel.Cert64States1
import DarmonMerel.Cert64States2
import DarmonMerel.Cert64States3
import DarmonMerel.Cert64States4
import DarmonMerel.Cert64States5
import DarmonMerel.Cert64States6
import DarmonMerel.Cert64States7
import DarmonMerel.Cert64States8
import DarmonMerel.Cert64Steps0
import DarmonMerel.Cert64Steps1
import DarmonMerel.Cert64Steps2
import DarmonMerel.Cert64Steps3
import DarmonMerel.Cert64Steps4
import DarmonMerel.Cert64Steps5
import DarmonMerel.Cert64Steps6
import DarmonMerel.Cert64Steps7

namespace DarmonMerel.Cert64
open P6aShadow

theorem fold64_first : ((syms64.take 48).foldl (maninStepL 64 96 syms64)
    (0, List.replicate 96 none)) = (48, st64_48) := by
  show (([(0, 1), (1, 0), (1, 1), (1, 2), (1, 3), (1, 4), (1, 5), (1, 6), (1, 7), (1, 8), (1, 9), (1, 10), (1, 11), (1, 12), (1, 13), (1, 14), (1, 15), (1, 16), (1, 17), (1, 18), (1, 19), (1, 20), (1, 21), (1, 22), (1, 23), (1, 24), (1, 25), (1, 26), (1, 27), (1, 28), (1, 29), (1, 30), (1, 31), (1, 32), (1, 33), (1, 34), (1, 35), (1, 36), (1, 37), (1, 38), (1, 39), (1, 40), (1, 41), (1, 42), (1, 43), (1, 44), (1, 45), (1, 46)].foldl (maninStepL 64 96 syms64) (0, List.replicate 96 none)) = (48, st64_48))
  rw [List.foldl_cons, step64_0, List.foldl_cons, step64_1, List.foldl_cons, step64_2, List.foldl_cons, step64_3, List.foldl_cons, step64_4, List.foldl_cons, step64_5, List.foldl_cons, step64_6, List.foldl_cons, step64_7, List.foldl_cons, step64_8, List.foldl_cons, step64_9, List.foldl_cons, step64_10, List.foldl_cons, step64_11, List.foldl_cons, step64_12, List.foldl_cons, step64_13, List.foldl_cons, step64_14, List.foldl_cons, step64_15, List.foldl_cons, step64_16, List.foldl_cons, step64_17, List.foldl_cons, step64_18, List.foldl_cons, step64_19, List.foldl_cons, step64_20, List.foldl_cons, step64_21, List.foldl_cons, step64_22, List.foldl_cons, step64_23, List.foldl_cons, step64_24, List.foldl_cons, step64_25, List.foldl_cons, step64_26, List.foldl_cons, step64_27, List.foldl_cons, step64_28, List.foldl_cons, step64_29, List.foldl_cons, step64_30, List.foldl_cons, step64_31, List.foldl_cons, step64_32, List.foldl_cons, step64_33, List.foldl_cons, step64_34, List.foldl_cons, step64_35, List.foldl_cons, step64_36, List.foldl_cons, step64_37, List.foldl_cons, step64_38, List.foldl_cons, step64_39, List.foldl_cons, step64_40, List.foldl_cons, step64_41, List.foldl_cons, step64_42, List.foldl_cons, step64_43, List.foldl_cons, step64_44, List.foldl_cons, step64_45, List.foldl_cons, step64_46, List.foldl_cons, step64_47, List.foldl_nil]

theorem fold64_second : ((syms64.drop 48).foldl (maninStepL 64 96 syms64)
    (48, st64_48)) = (96, st64_96) := by
  show (([(1, 47), (1, 48), (1, 49), (1, 50), (1, 51), (1, 52), (1, 53), (1, 54), (1, 55), (1, 56), (1, 57), (1, 58), (1, 59), (1, 60), (1, 61), (1, 62), (1, 63), (2, 1), (2, 3), (2, 5), (2, 7), (2, 9), (2, 11), (2, 13), (2, 15), (2, 17), (2, 19), (2, 21), (2, 23), (2, 25), (2, 27), (2, 29), (2, 31), (4, 1), (4, 3), (4, 5), (4, 7), (4, 9), (4, 11), (4, 13), (4, 15), (8, 1), (8, 3), (8, 5), (8, 7), (16, 1), (16, 3), (32, 1)].foldl (maninStepL 64 96 syms64) (48, st64_48)) = (96, st64_96))
  rw [List.foldl_cons, step64_48, List.foldl_cons, step64_49, List.foldl_cons, step64_50, List.foldl_cons, step64_51, List.foldl_cons, step64_52, List.foldl_cons, step64_53, List.foldl_cons, step64_54, List.foldl_cons, step64_55, List.foldl_cons, step64_56, List.foldl_cons, step64_57, List.foldl_cons, step64_58, List.foldl_cons, step64_59, List.foldl_cons, step64_60, List.foldl_cons, step64_61, List.foldl_cons, step64_62, List.foldl_cons, step64_63, List.foldl_cons, step64_64, List.foldl_cons, step64_65, List.foldl_cons, step64_66, List.foldl_cons, step64_67, List.foldl_cons, step64_68, List.foldl_cons, step64_69, List.foldl_cons, step64_70, List.foldl_cons, step64_71, List.foldl_cons, step64_72, List.foldl_cons, step64_73, List.foldl_cons, step64_74, List.foldl_cons, step64_75, List.foldl_cons, step64_76, List.foldl_cons, step64_77, List.foldl_cons, step64_78, List.foldl_cons, step64_79, List.foldl_cons, step64_80, List.foldl_cons, step64_81, List.foldl_cons, step64_82, List.foldl_cons, step64_83, List.foldl_cons, step64_84, List.foldl_cons, step64_85, List.foldl_cons, step64_86, List.foldl_cons, step64_87, List.foldl_cons, step64_88, List.foldl_cons, step64_89, List.foldl_cons, step64_90, List.foldl_cons, step64_91, List.foldl_cons, step64_92, List.foldl_cons, step64_93, List.foldl_cons, step64_94, List.foldl_cons, step64_95, List.foldl_nil]

theorem fold64_split : ((syms64.take 48 ++ syms64.drop 48).foldl
    (maninStepL 64 96 syms64) (0, List.replicate 96 none)) = (96, st64_96) := by
  rw [List.foldl_append, fold64_first, fold64_second]


theorem maninRelationsL_64_cert : maninRelationsL 64 = st64_96 := by
  have hlen : syms64.length = 96 := rfl
  have h2 : (syms64.foldl (maninStepL 64 96 syms64) (0, List.replicate 96 none))
      = (96, st64_96) :=
    (List.take_append_drop 48 syms64) ▸ fold64_split
  rw [maninRelationsL.eq_def, syms64_eq, hlen, h2]

end DarmonMerel.Cert64
