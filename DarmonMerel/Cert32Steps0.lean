import DarmonMerel.ManinSymbolsDefs
import DarmonMerel.P6aShadow
import DarmonMerel.P6aSymbols
import DarmonMerel.Cert32Common
import DarmonMerel.Cert32States0
import DarmonMerel.Cert32States1
import DarmonMerel.Cert32States2
import DarmonMerel.Cert32States3
import DarmonMerel.Cert32States4

namespace DarmonMerel.Cert32
open P6aShadow

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_0 : maninStepL 32 48 syms32 (0, List.replicate 48 none) (0, 1) = (1, st32_1) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_1 : maninStepL 32 48 syms32 (1, st32_1) (1, 0) = (2, st32_2) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_2 : maninStepL 32 48 syms32 (2, st32_2) (1, 1) = (3, st32_3) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_3 : maninStepL 32 48 syms32 (3, st32_3) (1, 2) = (4, st32_4) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_4 : maninStepL 32 48 syms32 (4, st32_4) (1, 3) = (5, st32_5) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_5 : maninStepL 32 48 syms32 (5, st32_5) (1, 4) = (6, st32_6) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_6 : maninStepL 32 48 syms32 (6, st32_6) (1, 5) = (7, st32_7) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_7 : maninStepL 32 48 syms32 (7, st32_7) (1, 6) = (8, st32_8) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_8 : maninStepL 32 48 syms32 (8, st32_8) (1, 7) = (9, st32_9) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_9 : maninStepL 32 48 syms32 (9, st32_9) (1, 8) = (10, st32_10) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_10 : maninStepL 32 48 syms32 (10, st32_10) (1, 9) = (11, st32_11) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_11 : maninStepL 32 48 syms32 (11, st32_11) (1, 10) = (12, st32_12) := rfl

end DarmonMerel.Cert32
