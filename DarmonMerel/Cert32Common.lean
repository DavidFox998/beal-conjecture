import DarmonMerel.ManinSymbolsDefs
import DarmonMerel.P6aShadow
import DarmonMerel.P6aSymbols

namespace DarmonMerel.Cert32
open P6aShadow

def syms32 : List (Nat × Nat) := [(0, 1), (1, 0), (1, 1), (1, 2), (1, 3), (1, 4), (1, 5), (1, 6), (1, 7), (1, 8), (1, 9), (1, 10), (1, 11), (1, 12), (1, 13), (1, 14), (1, 15), (1, 16), (1, 17), (1, 18), (1, 19), (1, 20), (1, 21), (1, 22), (1, 23), (1, 24), (1, 25), (1, 26), (1, 27), (1, 28), (1, 29), (1, 30), (1, 31), (2, 1), (2, 3), (2, 5), (2, 7), (2, 9), (2, 11), (2, 13), (2, 15), (4, 1), (4, 3), (4, 5), (4, 7), (8, 1), (8, 3), (16, 1)]

theorem syms32_eq : p1Symbols 32 = syms32 := P6aValues.p1Symbols_32

end DarmonMerel.Cert32
