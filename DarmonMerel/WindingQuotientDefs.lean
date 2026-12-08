import DarmonMerel.ManinSymbolsDefs

/-!
# Winding element and the eigenlines at levels 32 and 64

`windingElement N` is `{0, ∞}`. Merel's test at an auxiliary prime `q` is
`(T_q - (q + 1)) {0, ∞}`. For `q = 5` and `p = 13` that vector is nonzero
modulo `13` at levels `32` and `64`.

The same file records the lines on which `T_5` acts by the LMFDB
eigenvalues `a₅(32.2.a.a) = -2` and `a₅(64.2.a.a) = 2`, and checks the
other prime eigenvalues through `19` by the Hecke matrices.
-/

def intDot (row v : List Int) : Int :=
  row.zip v |>.foldl (init := 0) fun s (x, y) => s + x * y

def matVec (rows : List (List Int)) (v : List Int) : List Int :=
  rows.map (intDot · v)

def vecScale (k : Int) (v : List Int) : List Int :=
  v.map (k * ·)

def vecSub (a b : List Int) : List Int :=
  a.zip b |>.map fun (x, y) => x - y

/-- `(T_q - (q + 1)) v`. -/
def tqMinus (q : Nat) (T : List (List Int)) (v : List Int) : List Int :=
  vecSub (matVec T v) (vecScale ((q : Int) + 1) v)

def t5Minus6 (T : List (List Int)) (v : List Int) : List Int :=
  tqMinus 5 T v

/-- True when some coordinate is nonzero modulo `m`. -/
def nonzeroMod (m : Int) (v : List Int) : Bool :=
  v.any fun x => x % m != 0

/-- Eigenvector for `a₅ = -2` in the level-`32` plus space. -/
def eig32 : List Int :=
  [0, 0, -1, 1, 0, 0]

/-- Eigenvector for `a₅ = 2` in the level-`64` plus space. -/
def eig64 : List Int :=
  [0, 0, 0, -1, 1, 0, 0, 0, 0, 0]

def heckeEigen (N p : Nat) (v : List Int) (lam : Int) : Bool :=
  matVec (heckeMatrix N p) v == vecScale lam v

/-- Prime eigenvalues of `32.2.a.a` on `eig32`, through `19`. -/
def hecke32_ok : Bool :=
  heckeEigen 32 2 eig32 0 && heckeEigen 32 3 eig32 0 && heckeEigen 32 5 eig32 (-2) &&
    heckeEigen 32 7 eig32 0 && heckeEigen 32 11 eig32 0 && heckeEigen 32 13 eig32 6 &&
    heckeEigen 32 17 eig32 2 && heckeEigen 32 19 eig32 0

/-- Prime eigenvalues of `64.2.a.a` on `eig64`, through `19`. -/
def hecke64_ok : Bool :=
  heckeEigen 64 2 eig64 0 && heckeEigen 64 3 eig64 0 && heckeEigen 64 5 eig64 2 &&
    heckeEigen 64 7 eig64 0 && heckeEigen 64 11 eig64 0 && heckeEigen 64 13 eig64 (-6) &&
    heckeEigen 64 17 eig64 2 && heckeEigen 64 19 eig64 0

def subDiag (lam : Int) (rows : List (List Int)) : List (List Int) :=
  let rec goRow (i : Nat) : List (List Int) → List (List Int)
    | [] => []
    | row :: rest =>
      let rec goCol (j : Nat) : List Int → List Int
        | [] => []
        | x :: xs => (if i = j then x - lam else x) :: goCol (j + 1) xs
      goCol 0 row :: goRow (i + 1) rest
  goRow 0 rows

/-- Rank of an integer matrix, viewed as the row space over `ℚ`. -/
def listRank (rows : List (List Int)) : Nat :=
  match rows with
  | [] => 0
  | row0 :: _ =>
    let n := row0.length
    let pivots := rows.foldl (init := Array.replicate n (none : Option (Array Q))) fun piv row =>
      insertRow piv (row.map Q.ofInt).toArray
    countSome pivots

