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
theorem step32_24 : maninStepL 32 48 syms32 (24, st32_24) (1, 23) = (25, st32_25) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_25 : maninStepL 32 48 syms32 (25, st32_25) (1, 24) = (26, st32_26) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_26 : maninStepL 32 48 syms32 (26, st32_26) (1, 25) = (27, st32_27) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_27 : maninStepL 32 48 syms32 (27, st32_27) (1, 26) = (28, st32_28) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_28 : maninStepL 32 48 syms32 (28, st32_28) (1, 27) = (29, st32_29) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_29 : maninStepL 32 48 syms32 (29, st32_29) (1, 28) = (30, st32_30) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_30 : maninStepL 32 48 syms32 (30, st32_30) (1, 29) = (31, st32_31) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_31 : maninStepL 32 48 syms32 (31, st32_31) (1, 30) = (32, st32_32) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_32 : maninStepL 32 48 syms32 (32, st32_32) (1, 31) = (33, st32_33) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_33 : maninStepL 32 48 syms32 (33, st32_33) (2, 1) = (34, st32_34) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_34 : maninStepL 32 48 syms32 (34, st32_34) (2, 3) = (35, st32_35) := rfl

set_option maxHeartbeats 0 in
set_option maxRecDepth 100000 in
theorem step32_35 : maninStepL 32 48 syms32 (35, st32_35) (2, 5) = (36, st32_36) := rfl

end DarmonMerel.Cert32
