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

namespace DarmonMerel.Cert64
open P6aShadow

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_60 : maninStepL 64 96 syms64 (60, st64_60) (1, 59) = (61, st64_61) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_61 : maninStepL 64 96 syms64 (61, st64_61) (1, 60) = (62, st64_62) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_62 : maninStepL 64 96 syms64 (62, st64_62) (1, 61) = (63, st64_63) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_63 : maninStepL 64 96 syms64 (63, st64_63) (1, 62) = (64, st64_64) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_64 : maninStepL 64 96 syms64 (64, st64_64) (1, 63) = (65, st64_65) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_65 : maninStepL 64 96 syms64 (65, st64_65) (2, 1) = (66, st64_66) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_66 : maninStepL 64 96 syms64 (66, st64_66) (2, 3) = (67, st64_67) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_67 : maninStepL 64 96 syms64 (67, st64_67) (2, 5) = (68, st64_68) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_68 : maninStepL 64 96 syms64 (68, st64_68) (2, 7) = (69, st64_69) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_69 : maninStepL 64 96 syms64 (69, st64_69) (2, 9) = (70, st64_70) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_70 : maninStepL 64 96 syms64 (70, st64_70) (2, 11) = (71, st64_71) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_71 : maninStepL 64 96 syms64 (71, st64_71) (2, 13) = (72, st64_72) := rfl

end DarmonMerel.Cert64
