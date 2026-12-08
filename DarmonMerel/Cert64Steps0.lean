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
theorem step64_0 : maninStepL 64 96 syms64 (0, List.replicate 96 none) (0, 1) = (1, st64_1) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_1 : maninStepL 64 96 syms64 (1, st64_1) (1, 0) = (2, st64_2) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_2 : maninStepL 64 96 syms64 (2, st64_2) (1, 1) = (3, st64_3) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_3 : maninStepL 64 96 syms64 (3, st64_3) (1, 2) = (4, st64_4) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_4 : maninStepL 64 96 syms64 (4, st64_4) (1, 3) = (5, st64_5) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_5 : maninStepL 64 96 syms64 (5, st64_5) (1, 4) = (6, st64_6) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_6 : maninStepL 64 96 syms64 (6, st64_6) (1, 5) = (7, st64_7) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_7 : maninStepL 64 96 syms64 (7, st64_7) (1, 6) = (8, st64_8) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_8 : maninStepL 64 96 syms64 (8, st64_8) (1, 7) = (9, st64_9) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_9 : maninStepL 64 96 syms64 (9, st64_9) (1, 8) = (10, st64_10) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_10 : maninStepL 64 96 syms64 (10, st64_10) (1, 9) = (11, st64_11) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step64_11 : maninStepL 64 96 syms64 (11, st64_11) (1, 10) = (12, st64_12) := rfl

end DarmonMerel.Cert64
