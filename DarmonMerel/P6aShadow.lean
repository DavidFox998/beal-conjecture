import DarmonMerel.ManinSymbolsDefs
import DarmonMerel.WindingQuotientDefs

/-!
# P6a-R Stage 1 — List-based RREF shadow + simulation (Option A)

Shadow implementations of the P6a cone's Array/WF-based operations
(`rowCombine`, `qAdd`, `insertRow`, and their consumers) over `List`,
with simulation theorems: the landed Array definitions are preserved,
and each shadow is proved equal (on `.data`) to its Array counterpart.
All proofs are by structural induction / `getElem` extensionality —
no computation over large values, no `native_decide`, trio-only.
-/

namespace P6aShadow

/-! ## Bridges between `Array` operations and `List` operations on `.data` -/

/-- Array `getElem` is list `getElem` on the data. -/
theorem getElem_data {α : Type} (a : Array α) (i : Nat) (h : i < a.size) :
    a[i]'h = a.data[i]'(by simpa using h) := by
  cases a with
  | mk data => rfl

/-- `a[i]!` is the in-bounds `getElem` when in bounds. -/
theorem getBang_eq {α : Type} [Inhabited α] (a : Array α) (i : Nat) (h : i < a.size) :
    a[i]! = a[i]'h := by
  simp only [getElem!_def, Array.getElem?_eq_getElem a i h, Option.getD_some]

/-- `a[i]?` is `none` out of bounds. -/
theorem getElem?_none_of_ge {α : Type} (a : Array α) (i : Nat) (h : ¬ i < a.size) :
    a[i]? = none := by
  rw [getElem?_def]
  simp [h]

/-- `a[i]!` is `default` out of bounds. -/
theorem getBang_of_ge {α : Type} [Inhabited α] (a : Array α) (i : Nat) (h : ¬ i < a.size) :
    a[i]! = default := by
  simp only [getElem!_def, getElem?_none_of_ge a i h, Option.getD_none]

/-- `List.getD` on the data is the array `get!`. -/
theorem getD_data {α : Type} [Inhabited α] (a : Array α) (i : Nat) :
    a.data.getD i default = a[i]! := by
  by_cases h : i < a.size
  · rw [getBang_eq a i h, getElem_data a i h]
    simp [List.getD, List.getElem?_eq_getElem (show i < a.data.length from h)]
  · rw [getBang_of_ge a i h]
    have h2 : a.data.length ≤ i := by
      have hsz : a.size = a.data.length := rfl
      omega
    simp [List.getD, List.getElem?_eq_none_iff.mpr h2]

/-- `set!` on arrays is `List.set` on the data. -/
theorem setBang_data {α : Type} (a : Array α) (i : Nat) (v : α) :
    (a.set! i v).data = a.data.set i v := by
  rw [Array.set!]
  by_cases h : i < a.size
  · rw [Array.setD, dif_pos h, Array.data_set]
  · rw [Array.setD, dif_neg h]
    exact (List.set_eq_of_length_le (by simpa using h)).symm ▸ rfl

/-- `Array.map` on the data is `List.map`. -/
theorem data_map (a : Array Q) (f : Q → Q) : (a.map f).data = a.data.map f := by
  apply List.ext_getElem
  · have h1 : (a.map f).data.length = (a.map f).size := rfl
    rw [h1, Array.size_map, List.length_map]
  · intro i h1 h2
    have hi : i < a.size := by
      rw [List.length_map] at h2
      exact h2
    calc (a.map f).data[i]'h1 = (a.map f)[i]'(by rw [Array.size_map]; exact hi) :=
          (getElem_data _ _ _).symm
      _ = f (a[i]'hi) := Array.getElem_map f a i _
      _ = f (a.data[i]'(by exact hi)) := by rw [getElem_data]
      _ = (a.data.map f)[i]'h2 := by rw [List.getElem_map]

/-! ## Range `forIn` loop lemmas (the loops inside `insertRow` / `freeCols`) -/

/-- One-step unfolding of `Std.Range.forIn.loop` when the loop stops. -/
theorem loop_stop {β : Type} (f : Nat → β → Id (ForInStep β)) (fuel i stop step : Nat) (b : β)
    (h : stop ≤ i) :
    (Std.Range.forIn.loop f fuel i stop step b).run = b := by
  cases fuel with
  | zero =>
    rw [Std.Range.forIn.loop, if_pos h]
    exact Eq.refl _
  | succ fuel =>
    rw [Std.Range.forIn.loop, if_pos h]
    exact Eq.refl _

/-- One-step unfolding of `Std.Range.forIn.loop` when the loop continues. -/
theorem loop_step {β : Type} (f : Nat → β → Id (ForInStep β)) (fuel i stop step : Nat) (b : β)
    (h : i < stop) :
    (Std.Range.forIn.loop f (fuel + 1) i stop step b).run =
      match (f i b).run with
      | ForInStep.done x => x
      | ForInStep.yield x => (Std.Range.forIn.loop f fuel (i + step) stop step x).run := by
  rw [Std.Range.forIn.loop, if_neg (by omega : ¬ i ≥ stop)]
  exact Eq.refl _

/-- A range loop whose step always yields is a `List.foldl` over `List.range'`. -/
theorem loop_yield_foldl {β : Type} (F : Nat → β → β) (stop : Nat) :
    ∀ (fuel i : Nat) (b : β), stop ≤ i + fuel →
      (Std.Range.forIn.loop (fun c acc => (pure (ForInStep.yield (F c acc)) : Id (ForInStep β)))
          fuel i stop 1 b).run
        = (List.range' i (stop - i) 1).foldl (fun acc c => F c acc) b := by
  intro fuel
  induction fuel with
  | zero =>
    intro i b h
    rw [loop_stop _ _ _ _ _ _ (by omega)]
    have hz : stop - i = 0 := by omega
    rw [hz]
    exact Eq.refl _
  | succ fuel ih =>
    intro i b h
    by_cases hi : i < stop
    · rw [loop_step _ _ _ _ _ _ hi]
      show (Std.Range.forIn.loop (fun c acc => (pure (ForInStep.yield (F c acc)) : Id (ForInStep β)))
          fuel (i + 1) stop 1 (F i b)).run = _
      rw [ih (i + 1) (F i b) (by omega)]
      have hsplit : stop - i = (stop - (i + 1)) + 1 := by omega
      rw [hsplit, List.range'_succ]
      exact Eq.refl _
    · rw [loop_stop _ _ _ _ _ _ (by omega)]
      have hz : stop - i = 0 := by omega
      rw [hz]
      exact Eq.refl _

/-! ## Shadow definitions (List-based, structural recursion only) -/

/-- Shadow of `rowCombine`: elementwise `row - coef * p` over lists. -/
def rowCombineL (row p : List Q) (coef : Q) : List Q :=
  List.zipWith (fun a b => a.sub (coef.mul b)) row p

/-- Shadow of `qAdd`: elementwise addition over lists. -/
def qAddL (a b : List Q) : List Q :=
  List.zipWith Q.add a b

/-- Shadow of `countSome`: count `some` entries of a list. -/
def countSomeL (a : List (Option α)) : Nat :=
  a.foldl (fun s o => if o.isSome then s + 1 else s) 0

/-! ## Simulation theorems: `rowCombine`, `qAdd`, `countSome` -/

theorem rowCombine_data (row p : Array Q) (coef : Q) (h : row.size = p.size) :
    (rowCombine row p coef).data = rowCombineL row.data p.data coef := by
  apply List.ext_getElem
  · show (rowCombine row p coef).size = (rowCombineL row.data p.data coef).length
    have h' : row.data.length = p.data.length := h
    calc (rowCombine row p coef).size = row.size := by
          rw [show rowCombine row p coef = Array.ofFn (fun j : Fin row.size =>
            (row[j]!).sub (coef.mul (p[j]!))) from rfl, Array.size_ofFn]
      _ = row.data.length := rfl
      _ = min row.data.length p.data.length := by omega
      _ = (rowCombineL row.data p.data coef).length := by
          rw [rowCombineL, List.length_zipWith]
  · intro i h1 h2
    rw [← getElem_data]
    show (Array.ofFn (fun j : Fin row.size => (row[j]!).sub (coef.mul (p[j]!))))[i]'(by
      exact h1) = _
    rw [Array.getElem_ofFn]
    show (row[i]!).sub (coef.mul (p[i]!)) = _
    unfold rowCombineL
    rw [List.getElem_zipWith]
    have hi_row : i < row.size := by
      have h2' := h2
      unfold rowCombineL at h2'
      rw [List.length_zipWith] at h2'
      have hsz : row.data.length = row.size := rfl
      omega
    have hi_p : i < p.size := by
      have h2' := h2
      unfold rowCombineL at h2'
      rw [List.length_zipWith] at h2'
      have hsz : p.data.length = p.size := rfl
      omega
    rw [getBang_eq _ _ hi_row, getBang_eq _ _ hi_p, getElem_data _ _ hi_row,
      getElem_data _ _ hi_p]

theorem qAdd_data (a b : Array Q) (h : a.size = b.size) :
    (qAdd a b).data = qAddL a.data b.data := by
  apply List.ext_getElem
  · show (qAdd a b).size = (qAddL a.data b.data).length
    have h' : a.data.length = b.data.length := h
    calc (qAdd a b).size = a.size := by
          rw [show qAdd a b = Array.ofFn (fun j : Fin a.size =>
            (a[j]!).add (b[j]!)) from rfl, Array.size_ofFn]
      _ = a.data.length := rfl
      _ = min a.data.length b.data.length := by omega
      _ = (qAddL a.data b.data).length := by
          rw [qAddL, List.length_zipWith]
  · intro i h1 h2
    rw [← getElem_data]
    show (Array.ofFn (fun j : Fin a.size => (a[j]!).add (b[j]!)))[i]'(by
      exact h1) = _
    rw [Array.getElem_ofFn]
    show (a[i]!).add (b[i]!) = _
    unfold qAddL
    rw [List.getElem_zipWith]
    have hi_a : i < a.size := by
      have h2' := h2
      unfold qAddL at h2'
      rw [List.length_zipWith] at h2'
      have hsz : a.data.length = a.size := rfl
      omega
    have hi_b : i < b.size := by
      have h2' := h2
      unfold qAddL at h2'
      rw [List.length_zipWith] at h2'
      have hsz : b.data.length = b.size := rfl
      omega
    rw [getBang_eq _ _ hi_a, getBang_eq _ _ hi_b, getElem_data _ _ hi_a,
      getElem_data _ _ hi_b]

theorem countSome_data (a : Array (Option α)) :
    countSome a = countSomeL a.data := by
  rw [countSome, countSomeL, Array.foldl_eq_foldl_data]

/-! ## List `forIn` (used by `sparseRow` and `maninRelations`) -/

/-- A list `forIn` whose step always yields is a `List.foldl`. -/
theorem list_forIn_yield {α β : Type} (l : List α) (f : α → β → β) (init : β) :
    Id.run (forIn l init (fun x acc => (pure (ForInStep.yield (f x acc)) : Id (ForInStep β))))
      = l.foldl (fun acc x => f x acc) init := by
  induction l generalizing init with
  | nil => rfl
  | cons a as ih =>
    show Id.run (List.forIn.loop (fun x acc => (pure (ForInStep.yield (f x acc)) : Id (ForInStep β)))
      (a :: as) init) = _
    rw [List.forIn.loop]
    exact ih (f a init)

/-- Congruence of `List.foldl` on arrays vs lists, via `.data`. -/
theorem foldl_data_congr {α : Type} (l : List α) (sA : Array Q → α → Array Q)
    (sL : List Q → α → List Q)
    (h : ∀ (r : Array Q) (x : α), (sA r x).data = sL r.data x)
    (initA : Array Q) (initL : List Q) (h0 : initA.data = initL) :
    (l.foldl sA initA).data = l.foldl sL initL := by
  induction l generalizing initA initL with
  | nil => exact h0
  | cons x xs ih =>
    exact ih (sA initA x) (sL initL x)
      ((h initA x).trans (congrArg (fun d => sL d x) h0))

/-! ## Shadow of `sparseRow` + simulation -/

/-- Shadow of `sparseRow`: build a sparse row over lists. -/
def sparseRowL (n : Nat) (pairs : List (Nat × Int)) : List Q :=
  pairs.foldl (fun row jc => row.set jc.1 ((row.getD jc.1 default).add (Q.ofInt jc.2)))
    (List.replicate n (Q.ofInt 0))

theorem sparseRow_data (n : Nat) (pairs : List (Nat × Int)) :
    (sparseRow n pairs).data = sparseRowL n pairs := by
  unfold sparseRowL
  show (Id.run (forIn pairs (Array.replicate n (Q.ofInt 0)) (fun x r =>
      pure (ForInStep.yield (r.set! x.1 (r[x.1]!.add (Q.ofInt x.2))))))).data = _
  rw [list_forIn_yield]
  exact foldl_data_congr pairs _ _
    (fun r x => by
      obtain ⟨j, c⟩ := x
      show (r.set! j (r[j]!.add (Q.ofInt c))).data =
        r.data.set j ((r.data.getD j default).add (Q.ofInt c))
      rw [setBang_data, getD_data])
    _ _ rfl

/-! ## Range `forIn` = `Std.Range.forIn.loop` with fuel `= stop` -/

theorem forIn_range_loop {β : Type} (f : Nat → β → Id (ForInStep β)) (init : β) (n : Nat) :
    (ForIn.forIn (⟨0, n, 1⟩ : Std.Range) init f).run
      = (Std.Range.forIn.loop f n 0 n 1 init).run :=
  Eq.refl _

/-! ## Phase 1 of `insertRow`: clearing the new row against existing pivots -/

/-- The phase-1 step function of `insertRow`, as a standalone definition
    (definitionally the lambda in `insertRow`'s body). -/
def clearStep (pivots : Array (Option (Array Q))) (c : Nat) (row : Array Q) :
    Id (ForInStep (Array Q)) :=
  match pivots[c]! with
  | some p =>
    if (row[c]!).num != 0 then pure (ForInStep.yield (rowCombine row p (row[c]!)))
    else pure (ForInStep.yield row)
  | none => pure (ForInStep.yield row)

/-- The phase-1 step always yields, with the cleared row as its value. -/
theorem clearStep_run (pivots : Array (Option (Array Q))) (c : Nat) (row : Array Q) :
    (clearStep pivots c row).run = ForInStep.yield
      (match pivots[c]! with
       | some p => if (row[c]!).num != 0 then rowCombine row p (row[c]!) else row
       | none => row) := by
  unfold clearStep
  cases hp : pivots[c]! with
  | none => exact Eq.refl _
  | some p =>
    by_cases hb : (row[c]!).num != 0
    · dsimp only
      rw [if_pos hb, if_pos hb]
      exact Eq.refl _
    · dsimp only
      rw [if_neg hb, if_neg hb]
      exact Eq.refl _

/-- Array-side recursion over the pivot list, mirroring phase 1. -/
def clearFromA : Nat → List (Option (Array Q)) → Array Q → Array Q
  | _, [], row => row
  | c, (some p) :: rest, row =>
    let coef := row[c]!
    clearFromA (c + 1) rest (if coef.num != 0 then rowCombine row p coef else row)
  | c, none :: rest, row => clearFromA (c + 1) rest row

/-- Shadow of phase 1: clearing over lists. -/
def clearFrom : Nat → List (Option (List Q)) → List Q → List Q
  | _, [], row => row
  | c, (some p) :: rest, row =>
    let coef := row.getD c default
    clearFrom (c + 1) rest (if coef.num != 0 then rowCombineL row p coef else row)
  | c, none :: rest, row => clearFrom (c + 1) rest row

/-- The phase-1 range loop is the suffix recursion `clearFromA`. -/
theorem loop1_eq (pivots : Array (Option (Array Q))) :
    ∀ (fuel c : Nat) (suf : List (Option (Array Q))) (row : Array Q),
      pivots.data.drop c = suf → pivots.size ≤ c + fuel →
      (Std.Range.forIn.loop (clearStep pivots) fuel c pivots.size 1 row).run
        = clearFromA c suf row := by
  intro fuel
  induction fuel with
  | zero =>
    intro c suf row hdrop hfuel
    rw [loop_stop _ _ _ _ _ _ (by omega)]
    have hnil : suf = [] := by
      rw [← hdrop]
      apply List.eq_nil_of_length_eq_zero
      rw [List.length_drop]
      have hsz : pivots.data.length = pivots.size := rfl
      omega
    rw [hnil]
    exact Eq.refl _
  | succ fuel ih =>
    intro c suf row hdrop hfuel
    by_cases hc : c < pivots.size
    · have hlt : c < pivots.data.length := by
        have hsz : pivots.data.length = pivots.size := rfl
        omega
      have hcons : pivots.data[c]'hlt :: pivots.data.drop (c + 1) = suf := by
        rw [← hdrop]
        exact List.getElem_cons_drop pivots.data c hlt
      have hbang : pivots[c]! = pivots.data[c]'hlt := by
        rw [getBang_eq]
        exact (getElem_data pivots c hc).symm
      rw [loop_step _ _ _ _ _ _ hc, clearStep_run, hbang, ← hcons]
      cases hpc : pivots.data[c]'hlt with
      | none =>
        show (Std.Range.forIn.loop (clearStep pivots) fuel (c + 1) pivots.size 1 row).run
          = clearFromA (c + 1) (pivots.data.drop (c + 1)) row
        exact ih (c + 1) (pivots.data.drop (c + 1)) row rfl (by omega)
      | some p =>
        show (Std.Range.forIn.loop (clearStep pivots) fuel (c + 1) pivots.size 1
            (if (row[c]!).num != 0 then rowCombine row p (row[c]!) else row)).run
          = clearFromA (c + 1) (pivots.data.drop (c + 1))
            (if (row[c]!).num != 0 then rowCombine row p (row[c]!) else row)
        exact ih (c + 1) (pivots.data.drop (c + 1)) _ rfl (by omega)
    · have hnil : suf = [] := by
        rw [← hdrop]
        apply List.eq_nil_of_length_eq_zero
        rw [List.length_drop]
        have hsz : pivots.data.length = pivots.size := rfl
        omega
      rw [loop_stop _ _ _ _ _ _ (by omega), hnil]
      exact Eq.refl _

/-- Simulation for phase 1: `clearFromA` on data is `clearFrom`. -/
theorem clearFromA_data :
    ∀ (c : Nat) (l : List (Option (Array Q))) (row : Array Q),
      (∀ q ∈ l, ∀ r, q = some r → r.size = row.size) →
      (clearFromA c l row).data
        = clearFrom c (l.map (Option.map Array.data)) row.data := by
  intro c l
  induction l generalizing c with
  | nil => intro row _; rfl
  | cons x xs ih =>
    intro row hinv
    have hinv' : ∀ q ∈ xs, ∀ r, q = some r → r.size = row.size :=
      fun q hq r hr => hinv q (List.mem_cons_of_mem x hq) r hr
    cases x with
    | none =>
      show (clearFromA (c + 1) xs row).data
          = clearFrom (c + 1) (xs.map (Option.map Array.data)) row.data
      exact ih (c + 1) row hinv'
    | some p =>
      have hp : p.size = row.size := hinv (some p) (List.mem_cons_self _ _) p rfl
      show (clearFromA (c + 1) xs
          (if (row[c]!).num != 0 then rowCombine row p (row[c]!) else row)).data
        = clearFrom (c + 1) (xs.map (Option.map Array.data))
          (if (row.data.getD c default).num != 0
            then rowCombineL row.data p.data (row.data.getD c default) else row.data)
      have hcoef : (row[c]!) = row.data.getD c default := (getD_data row c).symm
      have hstep : (if (row[c]!).num != 0 then rowCombine row p (row[c]!) else row).data
          = (if (row.data.getD c default).num != 0
              then rowCombineL row.data p.data (row.data.getD c default) else row.data) := by
        by_cases hnum : (row[c]!).num != 0
        · rw [if_pos hnum, if_pos (by rwa [hcoef] at hnum), ← hcoef]
          exact rowCombine_data row p (row[c]!) hp.symm
        · rw [if_neg hnum, if_neg (by rwa [hcoef] at hnum)]
      rw [← hstep]
      exact ih (c + 1) _ (fun q hq r hr => by
        have hqr : r.size = row.size := hinv' q hq r hr
        by_cases hnum : (row[c]!).num != 0
        · rw [if_pos hnum]
          show r.size = (rowCombine row p (row[c]!)).size
          rw [show rowCombine row p (row[c]!) = Array.ofFn (fun j : Fin row.size =>
            (row[j]!).sub ((row[c]!).mul (p[j]!))) from rfl, Array.size_ofFn]
          exact hqr
        · rw [if_neg hnum]
          exact hqr)

/-! ## Phase 2 of `insertRow`: updating pivots against the scaled new row -/

/-- Two arrays with equal data are equal. -/
theorem array_eq_of_data_eq {α : Type} {a b : Array α} (h : a.data = b.data) : a = b := by
  cases a with
  | mk da =>
    cases b with
    | mk db =>
      cases h
      rfl

/-- The phase-2 inner step of `insertRow`, standalone: update pivot `k`
    against the scaled new row `row'`. -/
def updateStep (c : Nat) (row' : Array Q) (k : Nat) (piv : Array (Option (Array Q))) :
    Id (ForInStep (Array (Option (Array Q)))) :=
  match piv[k]! with
  | some q =>
    if (q[c]!).num != 0 then pure (ForInStep.yield (piv.set! k (some (rowCombine q row' (q[c]!)))))
    else pure (ForInStep.yield piv)
  | none => pure (ForInStep.yield piv)

/-- The phase-2 inner step always yields. -/
theorem updateStep_run (c : Nat) (row' : Array Q) (k : Nat) (piv : Array (Option (Array Q))) :
    (updateStep c row' k piv).run = ForInStep.yield
      (match piv[k]! with
       | some q => if (q[c]!).num != 0 then piv.set! k (some (rowCombine q row' (q[c]!))) else piv
       | none => piv) := by
  unfold updateStep
  cases hp : piv[k]! with
  | none => exact Eq.refl _
  | some q =>
    by_cases hb : (q[c]!).num != 0
    · dsimp only
      rw [if_pos hb, if_pos hb]
      exact Eq.refl _
    · dsimp only
      rw [if_neg hb, if_neg hb]
      exact Eq.refl _

/-- Array-side recursion mirroring the phase-2 inner update loop. -/
def updateAllA (c : Nat) (row' : Array Q) : List (Option (Array Q)) → List (Option (Array Q))
  | [] => []
  | (some q) :: rest =>
    (some (if (q[c]!).num != 0 then rowCombine q row' (q[c]!) else q)) :: updateAllA c row' rest
  | none :: rest => none :: updateAllA c row' rest

/-- Shadow of the phase-2 inner update loop. -/
def updateAll (c : Nat) (row' : List Q) : List (Option (List Q)) → List (Option (List Q))
  | [] => []
  | (some q) :: rest =>
    (some (if (q.getD c default).num != 0
      then rowCombineL q row' (q.getD c default) else q)) :: updateAll c row' rest
  | none :: rest => none :: updateAll c row' rest

/-- Setting at the boundary of an append. -/
theorem set_append_length (pre suf : List α) (k : Nat) (hk : pre.length = k) (v : α) :
    (pre ++ suf).set k v = pre ++ suf.set 0 v := by
  subst hk
  induction pre with
  | nil => rfl
  | cons x xs ih =>
    show x :: (xs ++ suf).set xs.length v = x :: (xs ++ suf.set 0 v)
    exact congrArg (x :: ·) ih

/-- Reading an append at the boundary index reads the suffix's head slot. -/
theorem getD_append_length (pre suf : List α) (d : α) :
    (pre ++ suf).getD pre.length d = suf.getD 0 d := by
  induction pre with
  | nil => rfl
  | cons x xs ih =>
    show (xs ++ suf).getD xs.length d = suf.getD 0 d
    exact ih

/-- The phase-2 inner range loop is the suffix recursion `updateAllA`,
    stated on `.data` with the already-updated prefix `pre` fixed. -/
theorem loop3_eq (pivots : Array (Option (Array Q))) (c : Nat) (row' : Array Q) :
    ∀ (fuel k : Nat) (pre : List (Option (Array Q))) (piv : Array (Option (Array Q))),
      piv.data = pre ++ pivots.data.drop k → pre.length = k → pivots.size ≤ k + fuel →
      (Std.Range.forIn.loop (updateStep c row') fuel k pivots.size 1 piv).run.data
        = pre ++ updateAllA c row' (pivots.data.drop k) := by
  intro fuel
  induction fuel with
  | zero =>
    intro k pre piv hdata hpre hfuel
    rw [loop_stop _ _ _ _ _ _ (by omega)]
    have hnil : pivots.data.drop k = [] := by
      apply List.eq_nil_of_length_eq_zero
      rw [List.length_drop]
      have hsz : pivots.data.length = pivots.size := rfl
      omega
    rw [hdata, hnil]
    exact Eq.refl _
  | succ fuel ih =>
    intro k pre piv hdata hpre hfuel
    by_cases hk : k < pivots.size
    · have hlt : k < pivots.data.length := by
        have hsz : pivots.data.length = pivots.size := rfl
        omega
      have hcons : pivots.data[k]'hlt :: pivots.data.drop (k + 1) = pivots.data.drop k :=
        List.getElem_cons_drop pivots.data k hlt
      have hhead : piv[k]! = pivots.data[k]'hlt := by
        have e2 : (pre ++ pivots.data.drop k).getD k default
            = (pivots.data.drop k).getD 0 default := by
          have hga := getD_append_length pre (pivots.data.drop k) default
          rwa [hpre] at hga
        have e3 : (pivots.data.drop k).getD 0 default = pivots.data[k]'hlt := by
          rw [← hcons]
          exact Eq.refl _
        exact (getD_data piv k).symm.trans
          ((congrArg (fun d => d.getD k default) hdata).trans (e2.trans e3))
      rw [loop_step _ _ _ _ _ _ hk, updateStep_run, hhead]
      cases hy : pivots.data[k]'hlt with
      | none =>
        have hstep : (piv.data) = (pre ++ [none]) ++ pivots.data.drop (k + 1) := by
          rw [hdata, ← hcons, hy, List.append_assoc, List.cons_append, List.nil_append]
        show (Std.Range.forIn.loop (updateStep c row') fuel (k + 1) pivots.size 1 piv).run.data = _
        rw [ih (k + 1) (pre ++ [none]) piv hstep (by rw [List.length_append, hpre]; rfl)
          (by omega), ← hcons, hy]
        simp only [updateAllA, List.cons_append, List.nil_append, List.append_assoc]
      | some q =>
        show (Std.Range.forIn.loop (updateStep c row') fuel (k + 1) pivots.size 1
            (if (q[c]!).num != 0
              then piv.set! k (some (rowCombine q row' (q[c]!))) else piv)).run.data = _
        by_cases hb : (q[c]!).num != 0
        · rw [if_pos hb]
          have hstep : (piv.set! k (some (rowCombine q row' (q[c]!)))).data
              = (pre ++ [some (rowCombine q row' (q[c]!))]) ++ pivots.data.drop (k + 1) := by
            rw [setBang_data, hdata, ← hcons, set_append_length _ _ _ hpre]
            show pre ++ ((some (rowCombine q row' (q[c]!))) :: pivots.data.drop (k + 1)) = _
            rw [List.append_assoc, List.cons_append, List.nil_append]
          show (Std.Range.forIn.loop (updateStep c row') fuel (k + 1) pivots.size 1
              (piv.set! k (some (rowCombine q row' (q[c]!))))).run.data = _
          rw [ih (k + 1) (pre ++ [some (rowCombine q row' (q[c]!))])
            (piv.set! k (some (rowCombine q row' (q[c]!)))) hstep
            (by rw [List.length_append, hpre]; rfl) (by omega), ← hcons, hy]
          simp only [updateAllA, List.cons_append, List.nil_append, List.append_assoc, hb, if_true]
        · rw [if_neg hb]
          have hstep : piv.data = (pre ++ [some q]) ++ pivots.data.drop (k + 1) := by
            rw [hdata, ← hcons, hy, List.append_assoc, List.cons_append, List.nil_append]
          show (Std.Range.forIn.loop (updateStep c row') fuel (k + 1) pivots.size 1 piv).run.data = _
          rw [ih (k + 1) (pre ++ [some q]) piv hstep (by rw [List.length_append, hpre]; rfl)
            (by omega), ← hcons, hy]
          simp only [updateAllA, List.cons_append, List.nil_append, List.append_assoc]
          rw [if_neg hb]
    · have hnil : pivots.data.drop k = [] := by
        apply List.eq_nil_of_length_eq_zero
        rw [List.length_drop]
        have hsz : pivots.data.length = pivots.size := rfl
        omega
      rw [loop_stop _ _ _ _ _ _ (by omega), hdata, hnil]
      exact Eq.refl _

/-- Simulation for the phase-2 update: `updateAllA` on data is `updateAll`. -/
theorem updateAllA_data :
    ∀ (l : List (Option (Array Q))) (c : Nat) (row' : Array Q),
      (∀ q ∈ l, ∀ r, q = some r → r.size = row'.size) →
      (updateAllA c row' l).map (Option.map Array.data)
        = updateAll c row'.data (l.map (Option.map Array.data)) := by
  intro l
  induction l with
  | nil => intro c row' _; rfl
  | cons x xs ih =>
    intro c row' hinv
    have hinv' : ∀ q ∈ xs, ∀ r, q = some r → r.size = row'.size :=
      fun q hq r hr => hinv q (List.mem_cons_of_mem x hq) r hr
    cases x with
    | none =>
      show none :: (updateAllA c row' xs).map (Option.map Array.data)
          = none :: updateAll c row'.data (xs.map (Option.map Array.data))
      rw [ih c row' hinv']
    | some q =>
      have hq : q.size = row'.size := hinv (some q) (List.mem_cons_self _ _) q rfl
      have hcoef : q[c]! = q.data.getD c default := (getD_data q c).symm
      have hstep : Option.map Array.data
            (some (if (q[c]!).num != 0 then rowCombine q row' (q[c]!) else q))
          = some (if (q.data.getD c default).num != 0
              then rowCombineL q.data row'.data (q.data.getD c default) else q.data) := by
        by_cases hnum : (q[c]!).num != 0
        · rw [if_pos hnum, if_pos (by rwa [hcoef] at hnum), ← hcoef]
          exact congrArg some (rowCombine_data q row' (q[c]!) hq)
        · rw [if_neg hnum, if_neg (by rwa [hcoef] at hnum)]
          rfl
      simp only [updateAllA, updateAll, List.map_cons]
      rw [hstep, ih c row' hinv']

/-! ## Phase 2 of `insertRow`: the pivot search and the insertion -/

/-- Shadow of the phase-2 pivot search: the first index `≥ c` in the
    suffix list whose numerator is nonzero. One definition serves both
    sides: the Array loop reads `row[c]! = row.data.getD c default`,
    the head of `row.data.drop c`. -/
def findFrom : List Q → Nat → Option Nat
  | [], _ => none
  | x :: xs, c => if x.num != 0 then some c else findFrom xs (c + 1)

/-- The phase-2 action at a found column, Array side: scale the row by
    the inverse pivot entry, update every pivot against the scaled row
    (the inner range loop of `insertRow`'s body), and store the scaled
    row at column `c`. -/
def phase2StepA (pivots : Array (Option (Array Q))) (row : Array Q) (c : Nat) :
    Array (Option (Array Q)) :=
  let coef := row[c]!
  let row' := row.map (Q.mul coef.inv)
  ((Std.Range.forIn.loop (updateStep c row') pivots.size 0 pivots.size 1 pivots).run).set!
    c (some row')

/-- The phase-2 step function of `insertRow`, as a standalone definition
    (definitionally the lambda in `insertRow`'s body). The loop state is
    `⟨result?, row⟩`: `none` while scanning, `some updatedPivots` once
    the pivot column is found (the step is then `done`). -/
def phase2StepFn (pivots : Array (Option (Array Q))) (c : Nat)
    (st : Option (Array (Option (Array Q))) × Array Q) :
    Id (ForInStep (Option (Array (Option (Array Q))) × Array Q)) :=
  let row := st.2
  if (row[c]!).num != 0 then
    pure (ForInStep.done ⟨some (phase2StepA pivots row c), row.map (Q.mul (row[c]!).inv)⟩)
  else
    pure (ForInStep.yield ⟨none, row⟩)

/-- The phase-2 step, unfolded: `done` with the updated pivots at a
    nonzero entry, `yield` (carrying `none`) at a zero entry. -/
theorem phase2StepFn_run (pivots : Array (Option (Array Q))) (c : Nat)
    (st : Option (Array (Option (Array Q))) × Array Q) :
    (phase2StepFn pivots c st).run
      = if (st.2[c]!).num != 0
        then ForInStep.done ⟨some (phase2StepA pivots st.2 c), st.2.map (Q.mul (st.2[c]!).inv)⟩
        else ForInStep.yield ⟨none, st.2⟩ := by
  unfold phase2StepFn
  by_cases hb : (st.2[c]!).num != 0
  · dsimp only
    rw [if_pos hb, if_pos hb]
    exact Eq.refl _
  · dsimp only
    rw [if_neg hb, if_neg hb]
    exact Eq.refl _

/-- Shadow of the phase-2 action at a found column: scale, update all
    pivots against the scaled row, store it at column `c`. -/
def phase2Step (pivots : List (Option (List Q))) (row : List Q) (c : Nat) :
    List (Option (List Q)) :=
  let coef := row.getD c default
  let row' := row.map (Q.mul coef.inv)
  (updateAll c row' pivots).set c (some row')

/-- Shadow of `insertRow`: clear the row against the pivots (phase 1),
    then search the cleared row for its pivot column (phase 2). -/
def insertRowL (pivots : List (Option (List Q))) (row0 : List Q) :
    List (Option (List Q)) :=
  let row := clearFrom 0 pivots row0
  match findFrom row 0 with
  | none => pivots
  | some c => phase2Step pivots row c

/-- Size preservation of the array phase-1 clearing loop. -/
theorem clearFromA_size :
    ∀ (c : Nat) (l : List (Option (Array Q))) (row : Array Q),
      (clearFromA c l row).size = row.size := by
  intro c l
  induction l generalizing c with
  | nil => intro row; rfl
  | cons x xs ih =>
    intro row
    cases x with
    | none => exact ih (c + 1) row
    | some p =>
      have h1 : (if (row[c]!).num != 0 then rowCombine row p (row[c]!) else row).size
          = row.size := by
        by_cases hb : (row[c]!).num != 0
        · rw [if_pos hb]
          show (rowCombine row p (row[c]!)).size = row.size
          rw [show rowCombine row p (row[c]!) = Array.ofFn (fun j : Fin row.size =>
            (row[j]!).sub ((row[c]!).mul (p[j]!))) from rfl, Array.size_ofFn]
        · rw [if_neg hb]
      calc (clearFromA (c + 1) xs (if (row[c]!).num != 0 then rowCombine row p (row[c]!) else row)).size
          = (if (row[c]!).num != 0 then rowCombine row p (row[c]!) else row).size := ih (c + 1) _
        _ = row.size := h1

/-- `Id.run` distributes over a bind. -/
theorem run_bind {α β : Type} (e : Id α) (k : α → Id β) :
    Id.run (e >>= k) = (k e.run).run := rfl

/-- Phase-2 step function over the `MProd` state the do-elaboration of
`insertRow` actually uses (return-slot × row). -/
def phase2StepFnM (pivots : Array (Option (Array Q))) :
    Nat → MProd (Option (Array (Option (Array Q)))) (Array Q)
      → Id (ForInStep (MProd (Option (Array (Option (Array Q)))) (Array Q))) :=
  fun c st =>
    let row := st.snd
    if (row[c]!).num != 0 then
      pure (ForInStep.done
        (MProd.mk (some (phase2StepA pivots row c)) (row.map (Q.mul (row[c]!).inv))))
    else
      pure (ForInStep.yield (MProd.mk none row))

/-- The hand-written phase-2 step lambda in `insertRow`'s elaborated shape
(do-noise included) is `phase2StepFnM`, by `rfl`. -/
theorem phase2StepFnM_lambda (pivots : Array (Option (Array Q))) :
    (fun (c : Nat) (r : MProd (Option (Array (Option (Array Q)))) (Array Q)) =>
      let row : Array Q := r.snd
      let coef : Q := row[c]!
      if coef.num != 0 then
        let row' : Array Q := row.map (Q.mul coef.inv)
        (ForIn.forIn (⟨0, pivots.size, 1⟩ : Std.Range) pivots
          (fun (k : Nat) (r_1 : Array (Option (Array Q))) =>
            match r_1[k]! with
            | some q =>
              let ck : Q := q[c]!
              if ck.num != 0 then
                (pure PUnit.unit >>= fun _ =>
                  pure (ForInStep.yield (r_1.set! k (some (rowCombine q row' ck)))))
              else
                (pure PUnit.unit >>= fun _ => pure (ForInStep.yield r_1))
            | none =>
              (pure PUnit.unit >>= fun _ => pure (ForInStep.yield r_1)))) >>= (fun (r_1 : Array (Option (Array Q))) =>
          pure (ForInStep.done (MProd.mk (some (r_1.set! c (some row'))) row')))
      else
        (pure PUnit.unit >>= fun _ =>
          pure (ForInStep.yield (MProd.mk none row))))
    = phase2StepFnM pivots := Eq.refl _

/-- Run-form of the `MProd` phase-2 step. -/
theorem phase2StepFnM_run (pivots : Array (Option (Array Q))) (c : Nat)
    (st : MProd (Option (Array (Option (Array Q)))) (Array Q)) :
    (phase2StepFnM pivots c st).run
      = if (st.snd[c]!).num != 0 then
          ForInStep.done (MProd.mk (some (phase2StepA pivots st.snd c))
            (st.snd.map (Q.mul (st.snd[c]!).inv)))
        else ForInStep.yield (MProd.mk none st.snd) := by
  unfold phase2StepFnM
  by_cases hb : (st.snd[c]!).num != 0
  · dsimp only
    rw [if_pos hb, if_pos hb]
    exact Eq.refl _
  · dsimp only
    rw [if_neg hb, if_neg hb]
    exact Eq.refl _

/-- Phase-2 loop simulation: the `MProd` loop over `phase2StepFnM` is the
`findFrom` scan followed by one `phase2StepA`. -/
theorem loop2_eqM (pivots : Array (Option (Array Q))) (row : Array Q)
    (hlen : row.size = pivots.size) :
    ∀ (fuel c : Nat) (pre : List Q),
      row.data = pre ++ row.data.drop c → pre.length = c → pivots.size ≤ c + fuel →
      (Std.Range.forIn.loop (phase2StepFnM pivots) fuel c pivots.size 1 (MProd.mk none row)).run
        = match findFrom (row.data.drop c) c with
          | none => MProd.mk none row
          | some c' => MProd.mk (some (phase2StepA pivots row c'))
              (row.map (Q.mul (row[c']!).inv)) := by
  intro fuel
  induction fuel with
  | zero =>
    intro c pre hdata hpre hfuel
    rw [loop_stop _ _ _ _ _ _ (by omega)]
    have hnil : row.data.drop c = [] := by
      apply List.eq_nil_of_length_eq_zero
      rw [List.length_drop]
      have hsz : row.data.length = row.size := rfl
      omega
    rw [hnil]
    rfl
  | succ fuel ih =>
    intro c pre hdata hpre hfuel
    by_cases hc : c < pivots.size
    · have hlt : c < row.data.length := by
        have hsz : row.data.length = row.size := rfl
        omega
      have hcons : row.data[c]'hlt :: row.data.drop (c + 1) = row.data.drop c :=
        List.getElem_cons_drop row.data c hlt
      have hbang : row[c]! = row.data[c]'hlt := by
        rw [getBang_eq]
        exact (getElem_data row c (by omega : c < row.size)).symm
      have hnum : (row.data[c]'hlt).num = (row[c]!).num := congrArg Q.num hbang.symm
      rw [loop_step _ _ _ _ _ _ hc, phase2StepFnM_run]
      by_cases hb : (row[c]!).num != 0
      · rw [if_pos hb]
        have hfind : findFrom (row.data.drop c) c = some c := by
          rw [← hcons]
          show (if (row.data[c]'hlt).num != 0 then some c
            else findFrom (row.data.drop (c + 1)) (c + 1)) = some c
          rw [if_pos (by rw [hnum]; exact hb)]
        rw [hfind]
      · rw [if_neg hb]
        have hfind : findFrom (row.data.drop c) c
            = findFrom (row.data.drop (c + 1)) (c + 1) := by
          rw [← hcons]
          show (if (row.data[c]'hlt).num != 0 then some c
            else findFrom (row.data.drop (c + 1)) (c + 1))
            = findFrom (row.data.drop (c + 1)) (c + 1)
          rw [if_neg (by rw [hnum]; exact hb)]
        rw [hfind]
        have hdata' : row.data = (pre ++ [row.data[c]'hlt]) ++ row.data.drop (c + 1) := by
          have e1 : pre ++ row.data.drop c
              = (pre ++ [row.data[c]'hlt]) ++ row.data.drop (c + 1) := by
            rw [← hcons, List.append_assoc, List.cons_append, List.nil_append]
          exact hdata.trans e1
        exact ih (c + 1) (pre ++ [row.data[c]'hlt]) hdata'
          (by rw [List.length_append, hpre]; rfl) (by omega)
    · rw [loop_stop _ _ _ _ _ _ (by omega)]
      have hnil : row.data.drop c = [] := by
        apply List.eq_nil_of_length_eq_zero
        rw [List.length_drop]
        have hsz : row.data.length = row.size := rfl
        omega
      rw [hnil]
      rfl

/-- The hand-written phase-1 step lambda in `insertRow`'s elaborated shape
is `clearStep`, by funext + case analysis. -/
theorem clearStep_lambda (pivots : Array (Option (Array Q))) :
    (fun c r => match pivots[c]! with
      | some p => if (r[c]!.num != 0) = true then do pure PUnit.unit; pure (ForInStep.yield (rowCombine r p r[c]!))
                  else do pure PUnit.unit; pure (ForInStep.yield r)
      | none => do pure (); pure (ForInStep.yield r))
      = clearStep pivots := by
  funext c r
  unfold clearStep
  cases hp : pivots[c]! with
  | none => exact Eq.refl _
  | some p =>
    dsimp only
    by_cases hb : (r[c]!).num != 0
    · rw [if_pos hb, if_pos hb]
      exact Eq.refl _
    · rw [if_neg hb, if_neg hb]
      exact Eq.refl _

/-- The do-skeleton of `insertRow` with abstract step functions: bind
distribution + the two loop simulations give the `findFrom` form. -/
theorem insertRow_step (pivots : Array (Option (Array Q))) (row0 : Array Q)
    (hlen : row0.size = pivots.size)
    (f1 : Nat → Array Q → Id (ForInStep (Array Q)))
    (f2 : Nat → MProd (Option (Array (Option (Array Q)))) (Array Q)
      → Id (ForInStep (MProd (Option (Array (Option (Array Q)))) (Array Q))))
    (hf1 : f1 = clearStep pivots) (hf2 : f2 = phase2StepFnM pivots) :
    Id.run (do
      let r ← forIn (⟨0, pivots.size, 1⟩ : Std.Range) row0 f1
      let r ← forIn (⟨0, pivots.size, 1⟩ : Std.Range) (MProd.mk none r) f2
      match r.fst with
      | none => pure pivots
      | some a => pure a)
      = match findFrom (clearFromA 0 pivots.data row0).data 0 with
        | none => pivots
        | some c => phase2StepA pivots (clearFromA 0 pivots.data row0) c := by
  subst hf1
  subst hf2
  simp only [run_bind]
  rw [forIn_range_loop, forIn_range_loop]
  rw [loop1_eq pivots pivots.size 0 pivots.data row0 rfl (by omega)]
  rw [loop2_eqM pivots (clearFromA 0 pivots.data row0)
    (by rw [clearFromA_size]; exact hlen) pivots.size 0 []
    (by simp) rfl (by omega)]
  rw [List.drop_zero]
  cases hfind : findFrom (clearFromA 0 pivots.data row0).data 0 with
  | none => rfl
  | some c => rfl

/-- `insertRow` unfolds to the `findFrom`/`phase2StepA` form: the bridge is
`exact` with the two lambda lemmas — defeq does the whole do-skeleton. -/
theorem insertRow_unfold (pivots : Array (Option (Array Q))) (row0 : Array Q)
    (hlen : row0.size = pivots.size) :
    insertRow pivots row0
      = match findFrom (clearFromA 0 pivots.data row0).data 0 with
        | none => pivots
        | some c => phase2StepA pivots (clearFromA 0 pivots.data row0) c := by
  exact insertRow_step pivots row0 hlen _ _ (clearStep_lambda pivots)
    (phase2StepFnM_lambda pivots)

/-- `List.map (Option.map Array.data)` commutes with `List.set`. -/
theorem map_option_data_set (l : List (Option (Array Q))) (k : Nat)
    (v : Option (Array Q)) :
    (l.set k v).map (Option.map Array.data)
      = (l.map (Option.map Array.data)).set k (Option.map Array.data v) := by
  induction l generalizing k with
  | nil => cases k <;> rfl
  | cons x xs ih =>
    cases k with
    | zero => rfl
    | succ k => exact congrArg (List.cons (Option.map Array.data x)) (ih k)

/-- `.data.map (Option.map Array.data)` commutes with `Array.set!`. -/
theorem setBang_data_map (arr : Array (Option (Array Q))) (i : Nat)
    (v : Option (Array Q)) :
    (arr.set! i v).data.map (Option.map Array.data)
      = (arr.data.map (Option.map Array.data)).set i (Option.map Array.data v) := by
  rw [setBang_data, map_option_data_set]

/-- Simulation for the phase-2 single step (array action vs list action). -/
theorem phase2StepA_data (pivots : Array (Option (Array Q))) (row : Array Q) (c : Nat)
    (hsize : ∀ q ∈ pivots.data, ∀ r : Array Q, q = some r → r.size = row.size) :
    (phase2StepA pivots row c).data.map (Option.map Array.data)
      = phase2Step (pivots.data.map (Option.map Array.data)) row.data c := by
  show ((Std.Range.forIn.loop (updateStep c (row.map (Q.mul (row[c]!).inv)))
      pivots.size 0 pivots.size 1 pivots).run.set! c
      (some (row.map (Q.mul (row[c]!).inv)))).data.map (Option.map Array.data)
    = (updateAll c (row.data.map (Q.mul (row.data.getD c default).inv))
        (pivots.data.map (Option.map Array.data))).set c
        (some (row.data.map (Q.mul (row.data.getD c default).inv)))
  rw [setBang_data_map]
  rw [loop3_eq pivots c (row.map (Q.mul (row[c]!).inv)) pivots.size 0 [] pivots
    (by simp) rfl (by omega)]
  rw [List.drop_zero, List.map_append, List.map_nil, List.nil_append]
  rw [updateAllA_data pivots.data c (row.map (Q.mul (row[c]!).inv))
    (fun q hq r hr => by
      rw [Array.size_map]
      exact hsize q hq r hr)]
  have hmap : Option.map Array.data (some (row.map (Q.mul (row[c]!).inv)))
      = some (row.data.map (Q.mul (row[c]!).inv)) := by
    show some ((row.map (Q.mul (row[c]!).inv)).data)
      = some (row.data.map (Q.mul (row[c]!).inv))
    rw [data_map]
  rw [hmap, data_map, getD_data]

/-- **Part 2c-ii centerpiece: the `insertRow` simulation.** -/
theorem insertRow_data (pivots : Array (Option (Array Q))) (row0 : Array Q)
    (hsize : ∀ q ∈ pivots.data, ∀ r : Array Q, q = some r → r.size = row0.size)
    (hlen : row0.size = pivots.size) :
    (insertRow pivots row0).data.map (Option.map Array.data)
      = insertRowL (pivots.data.map (Option.map Array.data)) row0.data := by
  rw [insertRow_unfold pivots row0 hlen]
  show (match findFrom (clearFromA 0 pivots.data row0).data 0 with
      | none => pivots
      | some c => phase2StepA pivots (clearFromA 0 pivots.data row0) c).data.map
        (Option.map Array.data)
    = match findFrom (clearFrom 0 (pivots.data.map (Option.map Array.data)) row0.data) 0 with
      | none => pivots.data.map (Option.map Array.data)
      | some c => phase2Step (pivots.data.map (Option.map Array.data))
          (clearFrom 0 (pivots.data.map (Option.map Array.data)) row0.data) c
  have hrow1 : (clearFromA 0 pivots.data row0).data
      = clearFrom 0 (pivots.data.map (Option.map Array.data)) row0.data :=
    clearFromA_data 0 pivots.data row0 hsize
  rw [hrow1]
  cases hfind : findFrom (clearFrom 0 (pivots.data.map (Option.map Array.data)) row0.data) 0 with
  | none => rfl
  | some c =>
    rw [phase2StepA_data pivots (clearFromA 0 pivots.data row0) c
      (fun q hq r hr => (hsize q hq r hr).trans (clearFromA_size 0 pivots.data row0).symm)]
    rw [hrow1]

/-! ## Part 3a: entry-size invariants + `listRank` consumer sim -/

/-- Membership in a `List.set`: the element is old or the new value. -/
theorem mem_set_cases {α : Type} (l : List α) (i : Nat) (v x : α) :
    x ∈ l.set i v → x ∈ l ∨ x = v := by
  induction l generalizing i with
  | nil =>
    cases i with
    | zero => intro h; cases h
    | succ i => intro h; cases h
  | cons a l ih =>
    cases i with
    | zero =>
      intro h
      cases h with
      | head => exact Or.inr rfl
      | tail _ h' => exact Or.inl (List.mem_cons_of_mem _ h')
    | succ i =>
      intro h
      cases h with
      | head => exact Or.inl (List.mem_cons_self _ _)
      | tail _ h' =>
        cases ih i h' with
        | inl h'' => exact Or.inl (List.mem_cons_of_mem _ h'')
        | inr h'' => exact Or.inr h''

/-- `updateAllA` preserves list length. -/
theorem updateAllA_length : ∀ (c : Nat) (row' : Array Q)
    (l : List (Option (Array Q))), (updateAllA c row' l).length = l.length := by
  intro c row' l
  induction l with
  | nil => rfl
  | cons x xs ih =>
    cases x with
    | none =>
      rw [show updateAllA c row' (none :: xs) = none :: updateAllA c row' xs from rfl]
      simp [ih]
    | some p =>
      rw [show updateAllA c row' ((some p) :: xs)
          = (some (if (p[c]!).num != 0 then rowCombine p row' (p[c]!) else p))
            :: updateAllA c row' xs from rfl]
      simp [ih]

/-- Entries of `updateAllA` keep the size of `row'`, given all entries of the
input list do. -/
theorem updateAllA_entries_size : ∀ (c : Nat) (row' : Array Q)
    (l : List (Option (Array Q))),
    (∀ q ∈ l, ∀ r, q = some r → r.size = row'.size) →
    ∀ (q : Option (Array Q)), q ∈ updateAllA c row' l →
      ∀ (r : Array Q), q = some r → r.size = row'.size := by
  intro c row' l
  induction l with
  | nil => intro _ q hq; cases hq
  | cons x xs ih =>
    intro hinv q hq r hr
    have hinv' : ∀ q ∈ xs, ∀ r, q = some r → r.size = row'.size :=
      fun q hq => hinv q (List.mem_cons_of_mem _ hq)
    cases x with
    | none =>
      rw [show updateAllA c row' (none :: xs) = none :: updateAllA c row' xs from rfl] at hq
      cases hq with
      | head => cases hr
      | tail _ hq' => exact ih hinv' q hq' r hr
    | some p =>
      have hp : p.size = row'.size := hinv (some p) (List.mem_cons_self _ _) p rfl
      rw [show updateAllA c row' ((some p) :: xs)
          = (some (if (p[c]!).num != 0 then rowCombine p row' (p[c]!) else p))
            :: updateAllA c row' xs from rfl] at hq
      cases hq with
      | head =>
        have hr' : (if (p[c]!).num != 0 then rowCombine p row' (p[c]!) else p) = r :=
          Option.some.inj hr
        subst hr'
        by_cases hb : (p[c]!).num != 0
        · rw [if_pos hb]
          show (rowCombine p row' (p[c]!)).size = row'.size
          rw [show rowCombine p row' (p[c]!) = Array.ofFn (fun j : Fin p.size =>
            (p[j]!).sub ((p[c]!).mul (row'[j]!))) from rfl, Array.size_ofFn]
          exact hp
        · rw [if_neg hb]; exact hp
      | tail _ hq' => exact ih hinv' q hq' r hr

/-- `Array.set!` preserves size (via `.data` and `List.length_set`). -/
theorem size_setBang (a : Array (Option (Array Q))) (i : Nat) (v : Option (Array Q)) :
    (a.set! i v).size = a.size := by
  show (a.set! i v).data.length = a.data.length
  rw [setBang_data, List.length_set]

/-- `insertRow` preserves the array size. -/
theorem insertRow_size (piv : Array (Option (Array Q))) (rs : Array Q)
    (hlen : rs.size = piv.size) :
    (insertRow piv rs).size = piv.size := by
  rw [insertRow_unfold piv rs hlen]
  cases hfind : findFrom (clearFromA 0 piv.data rs).data 0 with
  | none => rfl
  | some c =>
    show ((Std.Range.forIn.loop
      (updateStep c ((clearFromA 0 piv.data rs).map (Q.mul ((clearFromA 0 piv.data rs)[c]!).inv)))
      piv.size 0 piv.size 1 piv).run.set! c
      (some ((clearFromA 0 piv.data rs).map (Q.mul ((clearFromA 0 piv.data rs)[c]!).inv)))).size
      = piv.size
    rw [size_setBang]
    have h4 := loop3_eq piv c ((clearFromA 0 piv.data rs).map
      (Q.mul ((clearFromA 0 piv.data rs)[c]!).inv)) piv.size 0 [] piv (by simp) rfl (by omega)
    have h5 : (Std.Range.forIn.loop
        (updateStep c ((clearFromA 0 piv.data rs).map (Q.mul ((clearFromA 0 piv.data rs)[c]!).inv)))
        piv.size 0 piv.size 1 piv).run.size = piv.data.length := by
      show (Std.Range.forIn.loop
        (updateStep c ((clearFromA 0 piv.data rs).map (Q.mul ((clearFromA 0 piv.data rs)[c]!).inv)))
        piv.size 0 piv.size 1 piv).run.data.length = piv.data.length
      rw [h4, List.nil_append, List.drop_zero, updateAllA_length]
    exact h5

/-- Entries of `insertRow piv rs` keep the size of `rs`. -/
theorem insertRow_entries_size (piv : Array (Option (Array Q))) (rs : Array Q)
    (hlen : rs.size = piv.size)
    (hinv : ∀ q ∈ piv.data, ∀ r, q = some r → r.size = rs.size)
    (q : Option (Array Q)) (hq : q ∈ (insertRow piv rs).data)
    (r : Array Q) (hr : q = some r) :
    r.size = rs.size := by
  rw [insertRow_unfold piv rs hlen] at hq
  cases hfind : findFrom (clearFromA 0 piv.data rs).data 0 with
  | none =>
    rw [hfind] at hq
    exact hinv q hq r hr
  | some c =>
    rw [hfind] at hq
    have hsz1 : (clearFromA 0 piv.data rs).size = rs.size :=
      clearFromA_size 0 piv.data rs
    have hrow' : ((clearFromA 0 piv.data rs).map (Q.mul ((clearFromA 0 piv.data rs)[c]!).inv)).size
        = rs.size := by rw [Array.size_map]; exact hsz1
    have hmem : q ∈ ((Std.Range.forIn.loop
        (updateStep c ((clearFromA 0 piv.data rs).map (Q.mul ((clearFromA 0 piv.data rs)[c]!).inv)))
        piv.size 0 piv.size 1 piv).run.set! c
        (some ((clearFromA 0 piv.data rs).map (Q.mul ((clearFromA 0 piv.data rs)[c]!).inv)))).data := hq
    rw [setBang_data] at hmem
    have hloop : (Std.Range.forIn.loop
        (updateStep c ((clearFromA 0 piv.data rs).map (Q.mul ((clearFromA 0 piv.data rs)[c]!).inv)))
        piv.size 0 piv.size 1 piv).run.data
        = updateAllA c ((clearFromA 0 piv.data rs).map (Q.mul ((clearFromA 0 piv.data rs)[c]!).inv))
            piv.data := by
      have h := loop3_eq piv c ((clearFromA 0 piv.data rs).map
        (Q.mul ((clearFromA 0 piv.data rs)[c]!).inv)) piv.size 0 [] piv (by simp) rfl (by omega)
      rwa [List.nil_append, List.drop_zero] at h
    rw [hloop] at hmem
    cases mem_set_cases _ c _ q hmem with
    | inl h =>
      exact (updateAllA_entries_size c _ piv.data
        (fun q hq r hr => (hinv q hq r hr).trans hrow'.symm) q h r hr).trans hrow'
    | inr h =>
      rw [h] at hr
      have hr' : ((clearFromA 0 piv.data rs).map (Q.mul ((clearFromA 0 piv.data rs)[c]!).inv)) = r :=
        Option.some.inj hr
      subst hr'
      exact hrow'

/-- `countSomeL` is invariant under `List.map (Option.map Array.data)`. -/
theorem countSomeL_map (l : List (Option (Array Q))) :
    countSomeL (l.map (Option.map Array.data)) = countSomeL l := by
  have step : ∀ (init : Nat) (l : List (Option (Array Q))),
      (l.map (Option.map Array.data)).foldl (fun s o => if o.isSome then s + 1 else s) init
        = l.foldl (fun s o => if o.isSome then s + 1 else s) init := by
    intro init l
    induction l generalizing init with
    | nil => rfl
    | cons x xs ih =>
      rw [List.map_cons, List.foldl_cons, List.foldl_cons]
      show (xs.map (Option.map Array.data)).foldl (fun s o => if o.isSome then s + 1 else s)
            (if (Option.map Array.data x).isSome then init + 1 else init)
          = xs.foldl (fun s o => if o.isSome then s + 1 else s)
            (if x.isSome then init + 1 else init)
      have hcond : (Option.map Array.data x).isSome = x.isSome := by
        cases x with
        | none => rfl
        | some a => rfl
      rw [hcond]
      exact ih _
  unfold countSomeL
  exact step 0 l

/-- Fold congruence for the `listRank` pivot fold, with the size invariant. -/
theorem foldl_insertRow_data : ∀ (rows : List (List Int)) (n : Nat)
    (apiv : Array (Option (Array Q))),
    apiv.size = n →
    (∀ row ∈ rows, row.length = n) →
    (∀ q ∈ apiv.data, ∀ r, q = some r → r.size = n) →
    ((rows.foldl (fun piv row => insertRow piv (row.map Q.ofInt).toArray) apiv).data.map
        (Option.map Array.data)
      = rows.foldl (fun piv row => insertRowL piv (row.map Q.ofInt))
          (apiv.data.map (Option.map Array.data)))
    ∧ (∀ q ∈ (rows.foldl (fun piv row => insertRow piv (row.map Q.ofInt).toArray) apiv).data,
        ∀ r, q = some r → r.size = n)
    ∧ (rows.foldl (fun piv row => insertRow piv (row.map Q.ofInt).toArray) apiv).size = n := by
  intro rows
  induction rows with
  | nil => intro n apiv hsz _ hinv; exact ⟨rfl, hinv, hsz⟩
  | cons row rest ih =>
    intro n apiv hsz hrows hinv
    have hrow : row.length = n := hrows row (List.mem_cons_self _ _)
    have hrest : ∀ row ∈ rest, row.length = n :=
      fun row hrow => hrows row (List.mem_cons_of_mem _ hrow)
    have hszrow : ((row.map Q.ofInt).toArray).size = n := by
      simp [List.length_map, hrow]
    have hlen : ((row.map Q.ofInt).toArray).size = apiv.size := hszrow.trans hsz.symm
    have hstep : (insertRow apiv (row.map Q.ofInt).toArray).data.map (Option.map Array.data)
        = insertRowL (apiv.data.map (Option.map Array.data)) ((row.map Q.ofInt).toArray).data :=
      insertRow_data apiv (row.map Q.ofInt).toArray
        (fun q hq r hr => (hinv q hq r hr).trans hszrow.symm) hlen
    rw [Array.data_toArray] at hstep
    have hinv' : ∀ q ∈ (insertRow apiv (row.map Q.ofInt).toArray).data,
        ∀ r, q = some r → r.size = n :=
      fun q hq r hr => (insertRow_entries_size apiv (row.map Q.ofInt).toArray hlen
        (fun q hq r hr => (hinv q hq r hr).trans hszrow.symm) q hq r hr).trans hszrow
    have hsz' : (insertRow apiv (row.map Q.ofInt).toArray).size = n :=
      (insertRow_size apiv (row.map Q.ofInt).toArray hlen).trans hsz
    obtain ⟨h1, h2, h3⟩ := ih n (insertRow apiv (row.map Q.ofInt).toArray) hsz' hrest hinv'
    refine ⟨?_, h2, h3⟩
    show ((rest.foldl (fun piv row => insertRow piv (row.map Q.ofInt).toArray)
        (insertRow apiv (row.map Q.ofInt).toArray)).data.map (Option.map Array.data))
      = rest.foldl (fun piv row => insertRowL piv (row.map Q.ofInt))
          (insertRowL (apiv.data.map (Option.map Array.data)) (row.map Q.ofInt))
    rwa [hstep] at h1

/-- Shadow of `listRank`: the same fold over lists. -/
def listRankL (rows : List (List Int)) : Nat :=
  match rows with
  | [] => 0
  | row0 :: _ =>
    let n := row0.length
    countSomeL (rows.foldl (init := List.replicate n (none : Option (List Q)))
      fun piv row => insertRowL piv (row.map Q.ofInt))

/-- `listRank` sim, for row-uniform matrices (the consumer case). -/
theorem listRank_data (row0 : List Int) (rest : List (List Int))
    (h : ∀ row ∈ row0 :: rest, row.length = row0.length) :
    listRank (row0 :: rest) = listRankL (row0 :: rest) := by
  have key := (foldl_insertRow_data (row0 :: rest) row0.length
    (Array.replicate row0.length (none : Option (Array Q)))
    (by
      show (Array.replicate row0.length (none : Option (Array Q))).data.length = row0.length
      rw [show (Array.replicate row0.length (none : Option (Array Q))).data
          = List.replicate row0.length none from rfl, List.length_replicate])
    h
    (by
      intro q hq r hr
      have hne : q = none := by
        have h1 : (Array.replicate row0.length (none : Option (Array Q))).data
            = List.replicate row0.length none := rfl
        rw [h1] at hq
        exact (List.mem_replicate.mp hq).2
      cases hne
      cases hr)).1
  have hinit : (Array.replicate row0.length (none : Option (Array Q))).data.map
        (Option.map Array.data)
      = List.replicate row0.length (none : Option (List Q)) := by
    show (List.replicate row0.length (none : Option (Array Q))).map (Option.map Array.data)
      = List.replicate row0.length none
    rw [List.map_replicate]
    rfl
  rw [hinit] at key
  show countSome ((row0 :: rest).foldl (fun piv row => insertRow piv (row.map Q.ofInt).toArray)
      (Array.replicate row0.length (none : Option (Array Q))))
    = countSomeL ((row0 :: rest).foldl (fun piv row => insertRowL piv (row.map Q.ofInt))
        (List.replicate row0.length (none : Option (List Q))))
  rw [countSome_data, ← countSomeL_map, key]

/-! ## Part 3b: `maninRelations` consumer sim -/

/-- `sparseRowL` has length `n`. -/
theorem sparseRowL_length : ∀ (pairs : List (Nat × Int)) (row : List Q),
    row.length = n → (pairs.foldl (fun row jc => row.set jc.1
      ((row.getD jc.1 default).add (Q.ofInt jc.2))) row).length = n := by
  intro pairs
  induction pairs with
  | nil => intro row h; exact h
  | cons jc rest ih =>
    intro row h
    show (rest.foldl (fun row jc => row.set jc.1 ((row.getD jc.1 default).add (Q.ofInt jc.2)))
      (row.set jc.1 ((row.getD jc.1 default).add (Q.ofInt jc.2)))).length = n
    exact ih _ (by rw [List.length_set]; exact h)

/-- `sparseRow` has size `n`. -/
theorem sparseRow_size (n : Nat) (pairs : List (Nat × Int)) :
    (sparseRow n pairs).size = n := by
  show (sparseRow n pairs).data.length = n
  rw [sparseRow_data]
  exact sparseRowL_length pairs _ (by rw [List.length_replicate])

/-- One step of the `maninRelations` fold, array side. The do-elaboration's
state is `MProd Nat (Array …)`: counter first, pivots second. State argument
first, in `List.foldl` order. -/
def maninStepA (N n : Nat) (syms : List (Nat × Nat))
    (st : MProd Nat (Array (Option (Array Q)))) (uv : Nat × Nat) :
    MProd Nat (Array (Option (Array Q))) :=
  let i := st.fst
  let pivots := st.snd
  let js := indexOfSym syms (applyMat N uv sMat)
  let jt := indexOfSym syms (applyMat N uv tMat)
  let jt2 := indexOfSym syms (applyMat N uv t2Mat)
  let ji := indexOfSym syms (applyMat N uv iotaMat)
  MProd.mk (i + 1) (insertRow (insertRow (insertRow pivots (sparseRow n [(i, 1), (js, 1)]))
    (sparseRow n [(i, 1), (jt, 1), (jt2, 1)])) (sparseRow n [(i, 1), (ji, -1)]))

/-- One step of the `maninRelations` fold, list side. -/
def maninStepL (N n : Nat) (syms : List (Nat × Nat))
    (st : Nat × List (Option (List Q))) (uv : Nat × Nat) :
    Nat × List (Option (List Q)) :=
  let i := st.fst
  let pivots := st.snd
  let js := indexOfSym syms (applyMat N uv sMat)
  let jt := indexOfSym syms (applyMat N uv tMat)
  let jt2 := indexOfSym syms (applyMat N uv t2Mat)
  let ji := indexOfSym syms (applyMat N uv iotaMat)
  (i + 1, insertRowL (insertRowL (insertRowL pivots (sparseRowL n [(i, 1), (js, 1)]))
    (sparseRowL n [(i, 1), (jt, 1), (jt2, 1)])) (sparseRowL n [(i, 1), (ji, -1)]))

/-- Simulation for one `maninRelations` step (three `insertRow` insertions). -/
theorem maninStep_data (N n : Nat) (syms : List (Nat × Nat)) (uv : Nat × Nat)
    (apiv : Array (Option (Array Q))) (lpiv : List (Option (List Q))) (i : Nat)
    (hsz : apiv.size = n)
    (hinv : ∀ q ∈ apiv.data, ∀ r, q = some r → r.size = n)
    (hdata : apiv.data.map (Option.map Array.data) = lpiv) :
    (maninStepA N n syms (MProd.mk i apiv) uv).snd.data.map (Option.map Array.data)
      = (maninStepL N n syms (i, lpiv) uv).snd
    ∧ (maninStepA N n syms (MProd.mk i apiv) uv).snd.size = n
    ∧ (∀ q ∈ (maninStepA N n syms (MProd.mk i apiv) uv).snd.data,
        ∀ r, q = some r → r.size = n) := by
  have hs1 : (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv sMat), 1)]).size = n :=
    sparseRow_size _ _
  have hs2 : (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv tMat), 1),
      (indexOfSym syms (applyMat N uv t2Mat), 1)]).size = n := sparseRow_size _ _
  have hs3 : (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv iotaMat), -1)]).size = n :=
    sparseRow_size _ _
  have step1 := insertRow_data apiv (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv sMat), 1)])
    (fun q hq r hr => (hinv q hq r hr).trans hs1.symm) (hs1.trans hsz.symm)
  rw [sparseRow_data] at step1
  have hsz1 : (insertRow apiv (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv sMat), 1)])).size = n :=
    (insertRow_size apiv _ (hs1.trans hsz.symm)).trans hsz
  have hinv1 : ∀ q ∈ (insertRow apiv (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv sMat), 1)])).data,
      ∀ r, q = some r → r.size = n :=
    fun q hq r hr => (insertRow_entries_size apiv _ (hs1.trans hsz.symm)
      (fun q hq r hr => (hinv q hq r hr).trans hs1.symm) q hq r hr).trans hs1
  have step2 := insertRow_data (insertRow apiv (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv sMat), 1)]))
    (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv tMat), 1),
      (indexOfSym syms (applyMat N uv t2Mat), 1)])
    (fun q hq r hr => (hinv1 q hq r hr).trans hs2.symm) (hs2.trans hsz1.symm)
  rw [sparseRow_data] at step2
  have hsz2 : (insertRow (insertRow apiv (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv sMat), 1)]))
      (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv tMat), 1),
        (indexOfSym syms (applyMat N uv t2Mat), 1)])).size = n :=
    (insertRow_size _ _ (hs2.trans hsz1.symm)).trans hsz1
  have hinv2 : ∀ q ∈ (insertRow (insertRow apiv (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv sMat), 1)]))
        (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv tMat), 1),
          (indexOfSym syms (applyMat N uv t2Mat), 1)])).data,
      ∀ r, q = some r → r.size = n :=
    fun q hq r hr => (insertRow_entries_size _ _ (hs2.trans hsz1.symm)
      (fun q hq r hr => (hinv1 q hq r hr).trans hs2.symm) q hq r hr).trans hs2
  have step3 := insertRow_data (insertRow (insertRow apiv (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv sMat), 1)]))
      (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv tMat), 1),
        (indexOfSym syms (applyMat N uv t2Mat), 1)]))
    (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv iotaMat), -1)])
    (fun q hq r hr => (hinv2 q hq r hr).trans hs3.symm) (hs3.trans hsz2.symm)
  rw [sparseRow_data] at step3
  have hsz3 : (insertRow (insertRow (insertRow apiv (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv sMat), 1)]))
      (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv tMat), 1),
        (indexOfSym syms (applyMat N uv t2Mat), 1)]))
      (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv iotaMat), -1)])).size = n :=
    (insertRow_size _ _ (hs3.trans hsz2.symm)).trans hsz2
  have hinv3 : ∀ q ∈ (insertRow (insertRow (insertRow apiv (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv sMat), 1)]))
        (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv tMat), 1),
          (indexOfSym syms (applyMat N uv t2Mat), 1)]))
        (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv iotaMat), -1)])).data,
      ∀ r, q = some r → r.size = n :=
    fun q hq r hr => (insertRow_entries_size _ _ (hs3.trans hsz2.symm)
      (fun q hq r hr => (hinv2 q hq r hr).trans hs3.symm) q hq r hr).trans hs3
  refine ⟨?_, hsz3, hinv3⟩
  show (insertRow (insertRow (insertRow apiv (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv sMat), 1)]))
      (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv tMat), 1),
        (indexOfSym syms (applyMat N uv t2Mat), 1)]))
      (sparseRow n [(i, 1), (indexOfSym syms (applyMat N uv iotaMat), -1)])).data.map
        (Option.map Array.data)
    = insertRowL (insertRowL (insertRowL lpiv (sparseRowL n [(i, 1), (indexOfSym syms (applyMat N uv sMat), 1)]))
      (sparseRowL n [(i, 1), (indexOfSym syms (applyMat N uv tMat), 1),
        (indexOfSym syms (applyMat N uv t2Mat), 1)]))
      (sparseRowL n [(i, 1), (indexOfSym syms (applyMat N uv iotaMat), -1)])
  rw [step3, step2, step1, hdata]

/-- Fold congruence for the `maninRelations` fold. -/
theorem foldl_manin_congr : ∀ (l : List (Nat × Nat)) (N n : Nat) (syms : List (Nat × Nat))
    (apiv : Array (Option (Array Q))) (lpiv : List (Option (List Q))) (i : Nat),
    apiv.size = n →
    (∀ q ∈ apiv.data, ∀ r, q = some r → r.size = n) →
    apiv.data.map (Option.map Array.data) = lpiv →
    ((l.foldl (maninStepA N n syms) (MProd.mk i apiv)).snd.data.map (Option.map Array.data)
      = (l.foldl (maninStepL N n syms) (i, lpiv)).snd)
    ∧ (l.foldl (maninStepA N n syms) (MProd.mk i apiv)).snd.size = n
    ∧ (∀ q ∈ (l.foldl (maninStepA N n syms) (MProd.mk i apiv)).snd.data,
        ∀ r, q = some r → r.size = n) := by
  intro l
  induction l with
  | nil =>
    intro N n syms apiv lpiv i hsz hinv hdata
    exact ⟨hdata, hsz, hinv⟩
  | cons uv rest ih =>
    intro N n syms apiv lpiv i hsz hinv hdata
    obtain ⟨h1, h2, h3⟩ := maninStep_data N n syms uv apiv lpiv i hsz hinv hdata
    have hstate : maninStepA N n syms (MProd.mk i apiv) uv
        = MProd.mk (i + 1) (maninStepA N n syms (MProd.mk i apiv) uv).snd := rfl
    have hstateL : maninStepL N n syms (i, lpiv) uv
        = (i + 1, (maninStepL N n syms (i, lpiv) uv).snd) := rfl
    show ((rest.foldl (maninStepA N n syms)
        (maninStepA N n syms (MProd.mk i apiv) uv)).snd.data.map (Option.map Array.data)
        = (rest.foldl (maninStepL N n syms) (maninStepL N n syms (i, lpiv) uv)).snd)
      ∧ (rest.foldl (maninStepA N n syms) (maninStepA N n syms (MProd.mk i apiv) uv)).snd.size = n
      ∧ (∀ q ∈ (rest.foldl (maninStepA N n syms) (maninStepA N n syms (MProd.mk i apiv) uv)).snd.data,
          ∀ r, q = some r → r.size = n)
    rw [hstate, hstateL]
    exact ih N n syms _ _ (i + 1) h2 h3 h1

/-- Shadow of `maninRelations`: the relation fold over lists. -/
def maninRelationsL (N : Nat) : List (Option (List Q)) :=
  ((p1Symbols N).foldl (maninStepL N (p1Symbols N).length (p1Symbols N))
    (0, List.replicate (p1Symbols N).length none)).snd

/-- `maninRelations` sim: the array fold is the list fold on `.data`. -/
theorem maninRelations_data (N : Nat) :
    (maninRelations N).data.map (Option.map Array.data) = maninRelationsL N := by
  have hA : maninRelations N
      = (Id.run (forIn (p1Symbols N) (MProd.mk 0 (Array.replicate (p1Symbols N).length none))
          (fun uv st => pure (ForInStep.yield
            (maninStepA N (p1Symbols N).length (p1Symbols N) st uv))))).snd := rfl
  have hinit : (Array.replicate (p1Symbols N).length (none : Option (Array Q))).data.map
        (Option.map Array.data)
      = List.replicate (p1Symbols N).length (none : Option (List Q)) := by
    show (List.replicate (p1Symbols N).length (none : Option (Array Q))).map (Option.map Array.data)
      = List.replicate (p1Symbols N).length none
    rw [List.map_replicate]
    rfl
  have key := (foldl_manin_congr (p1Symbols N) N (p1Symbols N).length (p1Symbols N)
    (Array.replicate (p1Symbols N).length none)
    (List.replicate (p1Symbols N).length none) 0
    (by
      show (Array.replicate (p1Symbols N).length (none : Option (Array Q))).data.length
        = (p1Symbols N).length
      rw [show (Array.replicate (p1Symbols N).length (none : Option (Array Q))).data
          = List.replicate (p1Symbols N).length none from rfl, List.length_replicate])
    (by
      intro q hq r hr
      have hne : q = none := by
        have h1 : (Array.replicate (p1Symbols N).length (none : Option (Array Q))).data
            = List.replicate (p1Symbols N).length none := rfl
        rw [h1] at hq
        exact (List.mem_replicate.mp hq).2
      cases hne
      cases hr)
    hinit).1
  rw [hA, list_forIn_yield]
  exact key

/-- Shadow of . -/
def relationRankL (N : Nat) : Nat := countSomeL (maninRelationsL N)

/--  sim. -/
theorem relationRank_data (N : Nat) : relationRank N = relationRankL N := by
  unfold relationRank relationRankL
  rw [countSome_data, ← countSomeL_map, maninRelations_data]

end P6aShadow
