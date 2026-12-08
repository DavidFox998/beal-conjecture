import DarmonMerel.ManinSymbolsDefs
import DarmonMerel.P6aShadow

/-!
# P6a consumer shadow — `freeCols`, `coordsOf`, `heckeOnSymbol`, `heckeMatrix`,
# `windingElement`, `maninBasis`

Stage 2 continuation of `DarmonMerel.P6aShadow`: List-based shadows and
`.data` simulation theorems for the remaining consumers of the RREF
transport layer. The landed Array definitions are preserved; every
proof is structural (induction / `getElem` extensionality), no
computation over large values, no `native_decide`, trio-only.
-/

namespace P6aShadow

/-! ## Helper lemmas -/

/-- `(a.push x).data = a.data ++ [x]`. -/
theorem data_push {α : Type} (a : Array α) (x : α) :
    (a.push x).data = a.data ++ [x] := by
  show a.data.concat x = a.data ++ [x]
  exact List.concat_eq_append a.data x

/-- `List.getD` commutes with `List.map`. -/
theorem getD_map {α β : Type} (l : List α) (f : α → β) (i : Nat) (d : α) :
    (l.map f).getD i (f d) = f (l.getD i d) := by
  induction l generalizing i with
  | nil => rfl
  | cons x xs ih =>
    cases i with
    | zero => rfl
    | succ j => exact ih j

/-- `List.getD` commutes with `List.map (Option.map Array.data)`. -/
theorem getD_map_option (l : List (Option (Array Q))) (i : Nat) :
    (l.map (Option.map Array.data)).getD i none = (l.getD i none).map Array.data := by
  induction l generalizing i with
  | nil => rfl
  | cons x xs ih =>
    cases i with
    | zero => cases x <;> rfl
    | succ j => exact ih j

/-- `List.getD` of a `List.set`, in range. -/
theorem getD_set (l : List Q) (i j : Nat) (v : Q) (hi : i < l.length) :
    (l.set i v).getD j default = if j = i then v else l.getD j default := by
  rw [List.getD_eq_getElem?_getD, List.getD_eq_getElem?_getD, List.getElem?_set]
  by_cases hji : j = i
  · subst hji
    rw [if_pos rfl, if_pos hi, if_pos rfl]
    rfl
  · rw [if_neg (fun h : i = j => hji h.symm), if_neg hji]

/-- Two lists with the same `getD` at every index are equal. -/
theorem ext_getD {α : Type} (d : α) {l₁ l₂ : List α} (hlen : l₁.length = l₂.length)
    (h : ∀ i, l₁.getD i d = l₂.getD i d) : l₁ = l₂ := by
  induction l₁ generalizing l₂ with
  | nil =>
    cases l₂ with
    | nil => rfl
    | cons y ys => simp at hlen
  | cons x xs ih =>
    cases l₂ with
    | nil => simp at hlen
    | cons y ys =>
      have h0 : x = y := h 0
      have hlen' : xs.length = ys.length := by simpa using hlen
      have h' : ∀ i, xs.getD i d = ys.getD i d := fun i => h (i + 1)
      rw [h0, ih hlen' h']

/-- `List.getD` of a `List.replicate`. -/
theorem getD_replicate (m : Nat) (c d : Q) (j : Nat) :
    (List.replicate m c).getD j d = if j < m then c else d := by
  rw [List.getD_eq_getElem?_getD]
  by_cases hj : j < m
  · rw [if_pos hj, List.getElem?_replicate, if_pos hj]
    rfl
  · rw [if_neg hj, List.getElem?_replicate, if_neg hj]
    rfl

/-- The `set!` fold over a range, on `.data`: the plain (unconditional) form.
    Length is preserved and every entry is characterized. -/
theorem foldl_setAll_getD (g : Nat → Q) :
    ∀ (k m : Nat) (v : List Q), k + m ≤ v.length →
      ((List.range' k m 1).foldl (fun v j => v.set j (g j)) v).length = v.length
      ∧ ∀ j, ((List.range' k m 1).foldl (fun v j => v.set j (g j)) v).getD j default
          = if k ≤ j ∧ j < k + m then g j else v.getD j default := by
  intro k m
  induction m generalizing k with
  | zero =>
    intro v _
    refine ⟨rfl, fun j => ?_⟩
    show v.getD j default = if k ≤ j ∧ j < k + 0 then g j else v.getD j default
    rw [if_neg (by omega : ¬ (k ≤ j ∧ j < k + 0))]
  | succ m ih =>
    intro v hv
    rw [List.range'_succ]
    show ((List.range' (k + 1) m 1).foldl (fun v j => v.set j (g j)) (v.set k (g k))).length
          = v.length
        ∧ ∀ j, ((List.range' (k + 1) m 1).foldl (fun v j => v.set j (g j))
            (v.set k (g k))).getD j default
          = if k ≤ j ∧ j < k + (m + 1) then g j else v.getD j default
    have hlen : (v.set k (g k)).length = v.length := List.length_set _ _ _
    obtain ⟨ihlen, ihget⟩ := ih (k + 1) (v.set k (g k)) (by rw [hlen]; omega)
    refine ⟨by rw [ihlen, hlen], fun j => ?_⟩
    rw [ihget j]
    by_cases hjk : j = k
    · rw [if_neg (by omega : ¬ (k + 1 ≤ j ∧ j < k + 1 + m)),
        if_pos (by omega : k ≤ j ∧ j < k + (m + 1)),
        getD_set v k j (g k) (by omega), if_pos hjk, hjk]
    · by_cases hcond : (k + 1 ≤ j ∧ j < k + 1 + m)
      · rw [if_pos hcond, if_pos (by omega : k ≤ j ∧ j < k + (m + 1))]
      · rw [if_neg hcond, if_neg (by omega : ¬ (k ≤ j ∧ j < k + (m + 1))),
          getD_set v k j (g k) (by omega), if_neg hjk]

/-- The `set!` fold over a range, on `.data`: the conditional form. -/
theorem foldl_setIf_getD {P : Nat → Prop} [DecidablePred P] (g : Nat → Q) :
    ∀ (k m : Nat) (v : List Q), k + m ≤ v.length →
      ((List.range' k m 1).foldl (fun v j => if P j then v.set j (g j) else v) v).length
          = v.length
      ∧ ∀ j, ((List.range' k m 1).foldl (fun v j => if P j then v.set j (g j) else v) v).getD
            j default
          = if k ≤ j ∧ j < k + m then (if P j then g j else v.getD j default)
            else v.getD j default := by
  intro k m
  induction m generalizing k with
  | zero =>
    intro v _
    refine ⟨rfl, fun j => ?_⟩
    show v.getD j default = if k ≤ j ∧ j < k + 0 then (if P j then g j else v.getD j default)
      else v.getD j default
    rw [if_neg (by omega : ¬ (k ≤ j ∧ j < k + 0))]
  | succ m ih =>
    intro v hv
    rw [List.range'_succ]
    show ((List.range' (k + 1) m 1).foldl (fun v j => if P j then v.set j (g j) else v)
          (if P k then v.set k (g k) else v)).length = v.length
        ∧ ∀ j, ((List.range' (k + 1) m 1).foldl (fun v j => if P j then v.set j (g j) else v)
          (if P k then v.set k (g k) else v)).getD j default
        = if k ≤ j ∧ j < k + (m + 1) then (if P j then g j else v.getD j default)
          else v.getD j default
    by_cases hPk : P k
    · rw [if_pos hPk]
      have hlen : (v.set k (g k)).length = v.length := List.length_set _ _ _
      obtain ⟨ihlen, ihget⟩ := ih (k + 1) (v.set k (g k)) (by rw [hlen]; omega)
      refine ⟨by rw [ihlen, hlen], fun j => ?_⟩
      rw [ihget j]
      by_cases hjk : j = k
      · have hPj : P j := hjk.symm ▸ hPk
        rw [if_neg (by omega : ¬ (k + 1 ≤ j ∧ j < k + 1 + m)),
          if_pos (by omega : k ≤ j ∧ j < k + (m + 1)),
          getD_set v k j (g k) (by omega), if_pos hjk, if_pos hPj, hjk]
      · by_cases hcond : (k + 1 ≤ j ∧ j < k + 1 + m)
        · rw [if_pos hcond, if_pos (by omega : k ≤ j ∧ j < k + (m + 1)),
            getD_set v k j (g k) (by omega), if_neg hjk]
        · rw [if_neg hcond, if_neg (by omega : ¬ (k ≤ j ∧ j < k + (m + 1))),
            getD_set v k j (g k) (by omega), if_neg hjk]
    · rw [if_neg hPk]
      obtain ⟨ihlen, ihget⟩ := ih (k + 1) v (by omega)
      refine ⟨ihlen, fun j => ?_⟩
      rw [ihget j]
      by_cases hjk : j = k
      · have hPnj : ¬ P j := fun h => hPk (hjk ▸ h)
        rw [if_neg (by omega : ¬ (k + 1 ≤ j ∧ j < k + 1 + m)),
          if_pos (by omega : k ≤ j ∧ j < k + (m + 1)), if_neg hPnj]
      · by_cases hcond : (k + 1 ≤ j ∧ j < k + 1 + m)
        · rw [if_pos hcond, if_pos (by omega : k ≤ j ∧ j < k + (m + 1))]
        · rw [if_neg hcond, if_neg (by omega : ¬ (k ≤ j ∧ j < k + (m + 1)))]

/-- Data congruence for the conditional `set!` fold. -/
theorem foldl_setIf_data {P : Nat → Prop} [DecidablePred P] (g : Nat → Q) :
    ∀ (js : List Nat) (v : Array Q),
      (js.foldl (fun v j => if P j then v.set! j (g j) else v) v).data
        = js.foldl (fun v j => if P j then v.set j (g j) else v) v.data :=
  fun js v => foldl_data_congr js _ _ (fun r x => by
    show (if P x then r.set! x (g x) else r).data
      = if P x then r.data.set x (g x) else r.data
    by_cases hP : P x
    · rw [if_pos hP, if_pos hP, setBang_data]
    · rw [if_neg hP, if_neg hP]) v v.data rfl

/-- Data congruence for the plain `set!` fold. -/
theorem foldl_setAll_data (g : Nat → Q) :
    ∀ (js : List Nat) (v : Array Q),
      (js.foldl (fun v j => v.set! j (g j)) v).data
        = js.foldl (fun v j => v.set j (g j)) v.data :=
  fun js v => foldl_data_congr js _ _ (fun r x => setBang_data r x (g x)) v v.data rfl

/-- A range loop with a conditional-yield step is a `List.foldl` over `List.range'`. -/
theorem loop_if_yield_foldl {β : Type} (P : Nat → Prop) [DecidablePred P]
    (F G : Nat → β → β) (stop : Nat) :
    ∀ (fuel i : Nat) (b : β), stop ≤ i + fuel →
      (Std.Range.forIn.loop (fun c acc => if P c then pure (ForInStep.yield (F c acc))
          else pure (ForInStep.yield (G c acc)) : Nat → β → Id (ForInStep β)) fuel i stop 1 b).run
        = (List.range' i (stop - i) 1).foldl (fun acc c => if P c then F c acc else G c acc) b := by
  intro fuel
  induction fuel with
  | zero =>
    intro i b h
    rw [loop_stop _ _ _ _ _ _ (by omega)]
    have hz : stop - i = 0 := by omega
    rw [hz]
    rfl
  | succ fuel ih =>
    intro i b h
    by_cases hi : i < stop
    · by_cases hP : P i
      · rw [loop_step _ _ _ _ _ _ hi, if_pos hP]
        show (Std.Range.forIn.loop (fun c acc => if P c then pure (ForInStep.yield (F c acc))
            else pure (ForInStep.yield (G c acc)) : Nat → β → Id (ForInStep β))
            fuel (i + 1) stop 1 (F i b)).run
          = (List.range' i (stop - i) 1).foldl (fun acc c => if P c then F c acc else G c acc) b
        rw [ih (i + 1) (F i b) (by omega)]
        have hsplit : stop - i = (stop - (i + 1)) + 1 := by omega
        rw [hsplit, List.range'_succ]
        show (List.range' (i + 1) (stop - (i + 1)) 1).foldl
            (fun acc c => if P c then F c acc else G c acc) (F i b)
          = (List.range' (i + 1) (stop - (i + 1)) 1).foldl
            (fun acc c => if P c then F c acc else G c acc) (if P i then F i b else G i b)
        rw [if_pos hP]
      · rw [loop_step _ _ _ _ _ _ hi, if_neg hP]
        show (Std.Range.forIn.loop (fun c acc => if P c then pure (ForInStep.yield (F c acc))
            else pure (ForInStep.yield (G c acc)) : Nat → β → Id (ForInStep β))
            fuel (i + 1) stop 1 (G i b)).run
          = (List.range' i (stop - i) 1).foldl (fun acc c => if P c then F c acc else G c acc) b
        rw [ih (i + 1) (G i b) (by omega)]
        have hsplit : stop - i = (stop - (i + 1)) + 1 := by omega
        rw [hsplit, List.range'_succ]
        show (List.range' (i + 1) (stop - (i + 1)) 1).foldl
            (fun acc c => if P c then F c acc else G c acc) (G i b)
          = (List.range' (i + 1) (stop - (i + 1)) 1).foldl
            (fun acc c => if P c then F c acc else G c acc) (if P i then F i b else G i b)
        rw [if_neg hP]
    · rw [loop_stop _ _ _ _ _ _ (by omega)]
      have hz : stop - i = 0 := by omega
      rw [hz]
      rfl

/-! ## `freeCols` consumer sim -/

/-- The step function of the `freeCols` loop, as a standalone definition
    (definitionally the lambda in `freeCols`'s body). -/
def freeStep (pivots : Array (Option (Array Q))) (c : Nat) (acc : Array Nat) :
    Id (ForInStep (Array Nat)) :=
  match pivots[c]! with
  | none => pure (ForInStep.yield (acc.push c))
  | some _ => pure (ForInStep.yield acc)

theorem freeStep_run (pivots : Array (Option (Array Q))) (c : Nat) (acc : Array Nat) :
    (freeStep pivots c acc).run = ForInStep.yield
      (match pivots[c]! with
       | none => acc.push c
       | some _ => acc) := by
  unfold freeStep
  cases pivots[c]! with
  | none => rfl
  | some p => rfl

/-- Counter recursion over a pivot list: the indices of the `none` entries.
    Polymorphic in the row type — the recursion never touches a row. -/
def freeColsFrom {α : Type} : Nat → List (Option α) → List Nat
  | _, [] => []
  | c, none :: rest => c :: freeColsFrom (c + 1) rest
  | c, some _ :: rest => freeColsFrom (c + 1) rest

/-- Shadow of `freeCols`. -/
def freeColsL (l : List (Option (List Q))) : List Nat := freeColsFrom 0 l

theorem freeColsFrom_map (c : Nat) (l : List (Option (Array Q))) :
    freeColsFrom c (l.map (Option.map Array.data)) = freeColsFrom c l := by
  induction l generalizing c with
  | nil => rfl
  | cons x xs ih =>
    cases x with
    | none =>
      show c :: freeColsFrom (c + 1) (xs.map (Option.map Array.data))
        = c :: freeColsFrom (c + 1) xs
      rw [ih]
    | some a =>
      show freeColsFrom (c + 1) (xs.map (Option.map Array.data))
        = freeColsFrom (c + 1) xs
      rw [ih]

/-- The `freeCols` range loop is the counter recursion `freeColsFrom`. -/
theorem freeCols_loop (pivots : Array (Option (Array Q))) :
    ∀ (fuel c : Nat) (acc : Array Nat), pivots.size ≤ c + fuel →
      (Std.Range.forIn.loop (freeStep pivots) fuel c pivots.size 1 acc).run.data
        = acc.data ++ freeColsFrom c (pivots.data.drop c) := by
  intro fuel
  induction fuel with
  | zero =>
    intro c acc hfuel
    rw [loop_stop _ _ _ _ _ _ (by omega)]
    have hnil : pivots.data.drop c = [] := by
      apply List.eq_nil_of_length_eq_zero
      rw [List.length_drop]
      have hsz : pivots.data.length = pivots.size := rfl
      omega
    rw [hnil]
    exact (List.append_nil _).symm
  | succ fuel ih =>
    intro c acc hfuel
    by_cases hc : c < pivots.size
    · have hlt : c < pivots.data.length := by
        have hsz : pivots.data.length = pivots.size := rfl
        omega
      have hcons : pivots.data[c]'hlt :: pivots.data.drop (c + 1) = pivots.data.drop c :=
        List.getElem_cons_drop pivots.data c hlt
      have hbang : pivots[c]! = pivots.data[c]'hlt := by
        rw [getBang_eq]
        exact (getElem_data pivots c hc).symm
      rw [loop_step _ _ _ _ _ _ hc, freeStep_run, hbang, ← hcons]
      cases hpc : pivots.data[c]'hlt with
      | none =>
        show (Std.Range.forIn.loop (freeStep pivots) fuel (c + 1) pivots.size 1
            (acc.push c)).run.data
          = acc.data ++ (c :: freeColsFrom (c + 1) (pivots.data.drop (c + 1)))
        rw [ih (c + 1) (acc.push c) (by omega), data_push, List.append_assoc,
          List.cons_append, List.nil_append]
      | some p =>
        show (Std.Range.forIn.loop (freeStep pivots) fuel (c + 1) pivots.size 1 acc).run.data
          = acc.data ++ freeColsFrom (c + 1) (pivots.data.drop (c + 1))
        exact ih (c + 1) acc (by omega)
    · rw [loop_stop _ _ _ _ _ _ (by omega)]
      have hnil : pivots.data.drop c = [] := by
        apply List.eq_nil_of_length_eq_zero
        rw [List.length_drop]
        have hsz : pivots.data.length = pivots.size := rfl
        omega
      rw [hnil]
      exact (List.append_nil _).symm

/-- `freeCols` sim. -/
theorem freeCols_data (pivots : Array (Option (Array Q))) :
    (freeCols pivots).data = freeColsL (pivots.data.map (Option.map Array.data)) := by
  have h1 : freeCols pivots = (ForIn.forIn (⟨0, pivots.size, 1⟩ : Std.Range)
      (#[] : Array Nat) (freeStep pivots)).run := rfl
  have h2 := forIn_range_loop (freeStep pivots) (#[] : Array Nat) pivots.size
  rw [h1, h2, freeCols_loop pivots pivots.size 0 #[] (by omega)]
  show ([] : List Nat) ++ freeColsFrom 0 (pivots.data.drop 0)
    = freeColsL (pivots.data.map (Option.map Array.data))
  rw [List.drop_zero]
  show freeColsFrom 0 pivots.data = freeColsL (pivots.data.map (Option.map Array.data))
  unfold freeColsL
  exact (freeColsFrom_map 0 pivots.data).symm

/-! ## `coordsOf` consumer sim -/

/-- `a.data.length = a.size` (definitional). -/
theorem data_length {α : Type} (a : Array α) : a.data.length = a.size := rfl

/-- Shadow of `coordsOf`. -/
def coordsOfL (lpiv : List (Option (List Q))) (lfree : List Nat) (i : Nat) : List Q :=
  match lpiv.getD i none with
  | none => lfree.map (fun fj => if fj = i then Q.ofInt 1 else Q.ofInt 0)
  | some row => lfree.map (fun fj => (row.getD fj default).neg)

/-- `coordsOf` sim, `none` branch: the result is the `i`-th unit vector
    along `free`. -/
theorem coordsOf_none (pivots : Array (Option (Array Q))) (free : Array Nat) (i : Nat)
    (hp : pivots[i]! = none) :
    (coordsOf pivots free i).data
      = free.data.map (fun fj => if fj = i then Q.ofInt 1 else Q.ofInt 0) := by
  have hval : coordsOf pivots free i
      = (ForIn.forIn (⟨0, free.size, 1⟩ : Std.Range) (Array.replicate free.size (Q.ofInt 0))
          (fun j v => if free[j]! = i then pure (ForInStep.yield (v.set! j (Q.ofInt 1)))
            else pure (ForInStep.yield v)
            : Nat → Array Q → Id (ForInStep (Array Q)))).run := by
    have hmatch : coordsOf pivots free i = match pivots[i]! with
      | none => (ForIn.forIn (⟨0, free.size, 1⟩ : Std.Range)
          (Array.replicate free.size (Q.ofInt 0))
          (fun j v => if free[j]! = i then pure (ForInStep.yield (v.set! j (Q.ofInt 1)))
            else pure (ForInStep.yield v)
            : Nat → Array Q → Id (ForInStep (Array Q)))).run
      | some row => (ForIn.forIn (⟨0, free.size, 1⟩ : Std.Range)
          (Array.replicate free.size (Q.ofInt 0))
          (fun j v => pure (ForInStep.yield (v.set! j ((row[free[j]!]!).neg)))
            : Nat → Array Q → Id (ForInStep (Array Q)))).run := rfl
    rw [hp] at hmatch
    exact hmatch
  have hloop : (Std.Range.forIn.loop
        (fun j v => if free[j]! = i then pure (ForInStep.yield (v.set! j (Q.ofInt 1)))
          else pure (ForInStep.yield v)
          : Nat → Array Q → Id (ForInStep (Array Q)))
        free.size 0 free.size 1 (Array.replicate free.size (Q.ofInt 0))).run
      = (List.range' 0 (free.size - 0) 1).foldl
          (fun acc c => if free[c]! = i then acc.set! c (Q.ofInt 1) else acc)
          (Array.replicate free.size (Q.ofInt 0)) :=
    loop_if_yield_foldl _ _ _ _ _ _ _ (by omega)
  have hdata : ((List.range' 0 (free.size - 0) 1).foldl
        (fun acc c => if free[c]! = i then acc.set! c (Q.ofInt 1) else acc)
        (Array.replicate free.size (Q.ofInt 0))).data
      = (List.range' 0 (free.size - 0) 1).foldl
          (fun acc c => if free[c]! = i then acc.set c (Q.ofInt 1) else acc)
          (List.replicate free.size (Q.ofInt 0)) :=
    foldl_setIf_data (fun _ => Q.ofInt 1) _ _
  rw [hval, forIn_range_loop, hloop, hdata]
  have hchar := foldl_setIf_getD (P := fun j => free[j]! = i) (fun _ => Q.ofInt 1) 0 free.size
    (List.replicate free.size (Q.ofInt 0)) (by simp)
  have e1 : ((List.range' 0 (free.size - 0) 1).foldl
        (fun acc c => if free[c]! = i then acc.set c (Q.ofInt 1) else acc)
        (List.replicate free.size (Q.ofInt 0))).length
      = (List.replicate free.size (Q.ofInt 0)).length := hchar.1
  have e2 : ∀ j, ((List.range' 0 (free.size - 0) 1).foldl
        (fun acc c => if free[c]! = i then acc.set c (Q.ofInt 1) else acc)
        (List.replicate free.size (Q.ofInt 0))).getD j default
      = if 0 ≤ j ∧ j < 0 + free.size then
          (if free[j]! = i then Q.ofInt 1
            else (List.replicate free.size (Q.ofInt 0)).getD j default)
        else (List.replicate free.size (Q.ofInt 0)).getD j default := hchar.2
  apply ext_getD default
  · rw [e1, List.length_replicate, List.length_map, data_length]
  · intro j
    rw [e2 j]
    by_cases hj : j < free.size
    · have hmap : (free.data.map (fun fj => if fj = i then Q.ofInt 1 else Q.ofInt 0)).getD
            j default
          = (if free.data.getD j default = i then Q.ofInt 1 else Q.ofInt 0) := by
        have hj' : j < free.data.length := by rw [data_length]; exact hj
        rw [List.getD_eq_getElem?_getD, List.getElem?_map,
          List.getElem?_eq_getElem hj']
        show (if free.data[j]'hj' = i then Q.ofInt 1 else Q.ofInt 0)
          = (if free.data.getD j default = i then Q.ofInt 1 else Q.ofInt 0)
        rw [List.getD_eq_getElem?_getD, List.getElem?_eq_getElem hj']
        rfl
      rw [if_pos (by omega : 0 ≤ j ∧ j < 0 + free.size), getD_replicate, if_pos hj,
        hmap, getD_data]
    · have hmap : (free.data.map (fun fj => if fj = i then Q.ofInt 1 else Q.ofInt 0)).getD
            j default = default := by
        rw [List.getD_eq_getElem?_getD, List.getElem?_map,
          List.getElem?_eq_none (by rw [data_length]; omega)]
        rfl
      rw [if_neg (by omega : ¬ (0 ≤ j ∧ j < 0 + free.size)), getD_replicate, if_neg hj, hmap]

/-- `coordsOf` sim, `some` branch: the result is the negated pivot row
    read along `free`. -/
theorem coordsOf_some (pivots : Array (Option (Array Q))) (free : Array Nat) (i : Nat)
    (row : Array Q) (hp : pivots[i]! = some row) :
    (coordsOf pivots free i).data
      = free.data.map (fun fj => (row.data.getD fj default).neg) := by
  have hval : coordsOf pivots free i
      = (ForIn.forIn (⟨0, free.size, 1⟩ : Std.Range) (Array.replicate free.size (Q.ofInt 0))
          (fun j v => pure (ForInStep.yield (v.set! j ((row[free[j]!]!).neg)))
            : Nat → Array Q → Id (ForInStep (Array Q)))).run := by
    have hmatch : coordsOf pivots free i = match pivots[i]! with
      | none => (ForIn.forIn (⟨0, free.size, 1⟩ : Std.Range)
          (Array.replicate free.size (Q.ofInt 0))
          (fun j v => if free[j]! = i then pure (ForInStep.yield (v.set! j (Q.ofInt 1)))
            else pure (ForInStep.yield v)
            : Nat → Array Q → Id (ForInStep (Array Q)))).run
      | some row => (ForIn.forIn (⟨0, free.size, 1⟩ : Std.Range)
          (Array.replicate free.size (Q.ofInt 0))
          (fun j v => pure (ForInStep.yield (v.set! j ((row[free[j]!]!).neg)))
            : Nat → Array Q → Id (ForInStep (Array Q)))).run := rfl
    rw [hp] at hmatch
    exact hmatch
  have hloop : (Std.Range.forIn.loop
        (fun j v => pure (ForInStep.yield (v.set! j ((row[free[j]!]!).neg)))
          : Nat → Array Q → Id (ForInStep (Array Q)))
        free.size 0 free.size 1 (Array.replicate free.size (Q.ofInt 0))).run
      = (List.range' 0 (free.size - 0) 1).foldl
          (fun acc c => acc.set! c ((row[free[c]!]!).neg))
          (Array.replicate free.size (Q.ofInt 0)) :=
    loop_yield_foldl _ _ _ _ _ (by omega)
  have hdata : ((List.range' 0 (free.size - 0) 1).foldl
        (fun acc c => acc.set! c ((row[free[c]!]!).neg))
        (Array.replicate free.size (Q.ofInt 0))).data
      = (List.range' 0 (free.size - 0) 1).foldl
          (fun acc c => acc.set c ((row.data.getD (free.data.getD c default) default).neg))
          (List.replicate free.size (Q.ofInt 0)) := by
    apply foldl_data_congr
    · intro r x
      show (r.set! x ((row[free[x]!]!).neg)).data
        = r.data.set x ((row.data.getD (free.data.getD x default) default).neg)
      rw [setBang_data, getD_data, getD_data]
    · rfl
  rw [hval, forIn_range_loop, hloop, hdata]
  have hchar := foldl_setAll_getD
    (fun j => (row.data.getD (free.data.getD j default) default).neg) 0 free.size
    (List.replicate free.size (Q.ofInt 0)) (by simp)
  have e1 : ((List.range' 0 (free.size - 0) 1).foldl
        (fun acc c => acc.set c ((row.data.getD (free.data.getD c default) default).neg))
        (List.replicate free.size (Q.ofInt 0))).length
      = (List.replicate free.size (Q.ofInt 0)).length := hchar.1
  have e2 : ∀ j, ((List.range' 0 (free.size - 0) 1).foldl
        (fun acc c => acc.set c ((row.data.getD (free.data.getD c default) default).neg))
        (List.replicate free.size (Q.ofInt 0))).getD j default
      = if 0 ≤ j ∧ j < 0 + free.size then
          (row.data.getD (free.data.getD j default) default).neg
        else (List.replicate free.size (Q.ofInt 0)).getD j default := hchar.2
  apply ext_getD default
  · rw [e1, List.length_replicate, List.length_map, data_length]
  · intro j
    rw [e2 j]
    by_cases hj : j < free.size
    · have hmap : (free.data.map (fun fj => (row.data.getD fj default).neg)).getD j default
          = (row.data.getD (free.data.getD j default) default).neg := by
        have hj' : j < free.data.length := by rw [data_length]; exact hj
        rw [List.getD_eq_getElem?_getD, List.getElem?_map,
          List.getElem?_eq_getElem hj']
        show (row.data.getD (free.data[j]'hj') default).neg
          = (row.data.getD (free.data.getD j default) default).neg
        have e : free.data.getD j default = free.data[j]'hj' := by
          rw [List.getD_eq_getElem?_getD, List.getElem?_eq_getElem hj']
          rfl
        rw [e]
      rw [if_pos (by omega : 0 ≤ j ∧ j < 0 + free.size), hmap]
    · have hmap : (free.data.map (fun fj => (row.data.getD fj default).neg)).getD j default
          = default := by
        rw [List.getD_eq_getElem?_getD, List.getElem?_map,
          List.getElem?_eq_none (by rw [data_length]; omega)]
        rfl
      rw [if_neg (by omega : ¬ (0 ≤ j ∧ j < 0 + free.size)), getD_replicate, if_neg hj, hmap]

/-- `coordsOf` sim. -/
theorem coordsOf_data (pivots : Array (Option (Array Q))) (free : Array Nat) (i : Nat) :
    (coordsOf pivots free i).data
      = coordsOfL (pivots.data.map (Option.map Array.data)) free.data i := by
  have hget : (pivots.data.map (Option.map Array.data)).getD i none
      = (pivots[i]!).map Array.data := by
    rw [getD_map_option, ← getD_data]
    rfl
  show (coordsOf pivots free i).data
    = (match (pivots.data.map (Option.map Array.data)).getD i none with
      | none => free.data.map (fun fj => if fj = i then Q.ofInt 1 else Q.ofInt 0)
      | some row => free.data.map (fun fj => (row.getD fj default).neg))
  rw [hget]
  cases hp : pivots[i]! with
  | none => exact coordsOf_none pivots free i hp
  | some row => exact coordsOf_some pivots free i row hp

/-- `coordsOf` preserves the free-list size. -/
theorem coordsOf_size (pivots : Array (Option (Array Q))) (free : Array Nat) (i : Nat) :
    (coordsOf pivots free i).size = free.size := by
  have h : (coordsOf pivots free i).size = (coordsOf pivots free i).data.length :=
    (data_length _).symm
  rw [h, coordsOf_data]
  show (match (pivots.data.map (Option.map Array.data)).getD i none with
    | none => free.data.map (fun fj => if fj = i then Q.ofInt 1 else Q.ofInt 0)
    | some row => free.data.map (fun fj => (row.getD fj default).neg)).length = free.size
  cases hgi : (pivots.data.map (Option.map Array.data)).getD i none with
  | none =>
    show (free.data.map (fun fj => if fj = i then Q.ofInt 1 else Q.ofInt 0)).length
      = free.size
    rw [List.length_map, data_length]
  | some row =>
    show (free.data.map (fun fj => (row.getD fj default).neg)).length = free.size
    rw [List.length_map, data_length]

/-! ## `heckeOnSymbol`, `heckeMatrix`, `windingElement`, `maninBasis` sims -/

/-- Generic `Array.map` data lemma (the shadow's `data_map`, generalized). -/
theorem data_map_gen {α β : Type} (a : Array α) (f : α → β) :
    (a.map f).data = a.data.map f := by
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

/-- Pointwise `List.map` congruence. -/
theorem map_congr {α β : Type} {f g : α → β} (l : List α) (h : ∀ x ∈ l, f x = g x) :
    l.map f = l.map g := by
  induction l with
  | nil => rfl
  | cons x xs ih =>
    rw [List.map_cons, List.map_cons, h x (List.mem_cons_self x xs),
      ih (fun y hy => h y (List.mem_cons_of_mem x hy))]

/-- `qAddL` preserves the first list's length. -/
theorem qAddL_length (l₁ l₂ : List Q) (h : l₁.length = l₂.length) :
    (qAddL l₁ l₂).length = l₁.length := by
  show (List.zipWith Q.add l₁ l₂).length = l₁.length
  rw [List.length_zipWith, h, Nat.min_self]

/-- `qAdd` preserves the first array's size. -/
theorem qAdd_size (a b : Array Q) (h : a.size = b.size) : (qAdd a b).size = a.size := by
  have h1 : (qAdd a b).size = (qAdd a b).data.length := (data_length _).symm
  rw [h1, qAdd_data _ _ h]
  exact qAddL_length a.data b.data ((data_length a).trans (h.trans (data_length b).symm))

/-- Shadow of `heckeOnSymbol`. -/
def heckeOnSymbolL (N p : Nat) (syms : List (Nat × Nat))
    (lpiv : List (Option (List Q))) (lfree : List Nat) (uv : Nat × Nat) : List Q :=
  (heilbronn p).foldl (init := List.replicate lfree.length (Q.ofInt 0)) fun acc m =>
    match applyMat? N uv m with
    | none => acc
    | some img => qAddL acc (coordsOfL lpiv lfree (indexOfSym syms img))

/-- `heckeOnSymbol` sim: fold induction carrying the size invariant. -/
theorem heckeOnSymbol_data (N p : Nat) (syms : List (Nat × Nat))
    (pivots : Array (Option (Array Q))) (free : Array Nat) (uv : Nat × Nat) :
    (heckeOnSymbol N p syms pivots free uv).data
      = heckeOnSymbolL N p syms (pivots.data.map (Option.map Array.data)) free.data uv := by
  have key : ∀ (ms : List (Int × Int × Int × Int)) (acc : Array Q) (accL : List Q),
      acc.size = free.size → acc.data = accL →
      (ms.foldl (fun acc m => match applyMat? N uv m with
        | none => acc
        | some img => qAdd acc (coordsOf pivots free (indexOfSym syms img))) acc).data
      = ms.foldl (fun acc m => match applyMat? N uv m with
        | none => acc
        | some img => qAddL acc (coordsOfL (pivots.data.map (Option.map Array.data))
            free.data (indexOfSym syms img))) accL := by
    intro ms
    induction ms with
    | nil => intro acc accL _ h; exact h
    | cons m ms ih =>
      intro acc accL hsz h
      rw [List.foldl_cons, List.foldl_cons]
      cases himg : applyMat? N uv m with
      | none => exact ih acc accL hsz h
      | some img =>
        apply ih
        · exact (qAdd_size _ _ (hsz.trans (coordsOf_size pivots free _).symm)).trans hsz
        · rw [qAdd_data _ _ (hsz.trans (coordsOf_size pivots free _).symm), h, coordsOf_data]
  exact key (heilbronn p) _ _
    (by have h1 : (Array.replicate free.size (Q.ofInt 0)).size
          = (Array.replicate free.size (Q.ofInt 0)).data.length := (data_length _).symm
        rw [h1]
        show (List.replicate free.size (Q.ofInt 0)).length = free.size
        exact List.length_replicate _ _)
    rfl

/-- `(l.getD j default).data` is the mapped list's `getD`. -/
theorem getD_data_array (l : List (Array Q)) (j : Nat) :
    (l.getD j default).data = (l.map Array.data).getD j [] :=
  (getD_map l Array.data j default).symm

/-- `freeCols` at the Manin relations of level `N`. -/
theorem freeCols_maninRelations (N : Nat) :
    (freeCols (maninRelations N)).data = freeColsL (maninRelationsL N) := by
  rw [freeCols_data, maninRelations_data]

/-- Shadow of `heckeMatrix`. -/
def heckeMatrixL (N p : Nat) : List (List Int) :=
  let syms := p1Symbols N
  let lpiv := maninRelationsL N
  let lfree := freeColsL lpiv
  let cols := lfree.map fun idx => heckeOnSymbolL N p syms lpiv lfree (syms.getD idx default)
  (List.range lfree.length).map fun i =>
    (List.range lfree.length).map fun j => Q.toInt ((cols.getD j []).getD i default)

/-- Double `List.map` over `List.range` congruence. -/
theorem map_range_congr (n : Nat) (F G : Nat → Nat → Int) (h : ∀ i j, F i j = G i j) :
    (List.range n).map (fun i => (List.range n).map (fun j => F i j))
      = (List.range n).map (fun i => (List.range n).map (fun j => G i j)) := by
  apply map_congr
  intro i _
  apply map_congr
  intro j _
  exact h i j

/-- `heckeMatrix` sim. -/
theorem heckeMatrix_data (N p : Nat) : heckeMatrix N p = heckeMatrixL N p := by
  have hfree : (freeCols (maninRelations N)).data = freeColsL (maninRelationsL N) :=
    freeCols_maninRelations N
  have hsize : (freeCols (maninRelations N)).size
      = (freeColsL (maninRelationsL N)).length := by
    rw [← data_length, hfree]
  have hsym : ∀ idx, (p1Symbols N).toArray[idx]! = (p1Symbols N).getD idx default := by
    intro idx
    rw [← getD_data, Array.data_toArray]
  have hcolsmap : (((freeCols (maninRelations N)).map
        (fun idx => heckeOnSymbol N p (p1Symbols N) (maninRelations N)
          (freeCols (maninRelations N)) ((p1Symbols N).toArray[idx]!))).data.map Array.data)
      = (freeColsL (maninRelationsL N)).map
          (fun idx => heckeOnSymbolL N p (p1Symbols N) (maninRelationsL N)
            (freeColsL (maninRelationsL N)) ((p1Symbols N).getD idx default)) := by
    rw [data_map_gen, List.map_map, hfree]
    apply map_congr
    intro idx _
    show (heckeOnSymbol N p (p1Symbols N) (maninRelations N) (freeCols (maninRelations N))
        ((p1Symbols N).toArray[idx]!)).data
      = heckeOnSymbolL N p (p1Symbols N) (maninRelationsL N) (freeColsL (maninRelationsL N))
        ((p1Symbols N).getD idx default)
    rw [heckeOnSymbol_data, maninRelations_data, hfree, hsym]
  show (List.range (freeCols (maninRelations N)).size).map
      (fun i => (List.range (freeCols (maninRelations N)).size).map
        (fun j => Q.toInt ((((freeCols (maninRelations N)).map
          (fun idx => heckeOnSymbol N p (p1Symbols N) (maninRelations N)
            (freeCols (maninRelations N)) ((p1Symbols N).toArray[idx]!)))[j]!)[i]!)))
    = (List.range (freeColsL (maninRelationsL N)).length).map
      (fun i => (List.range (freeColsL (maninRelationsL N)).length).map
        (fun j => Q.toInt ((((freeColsL (maninRelationsL N)).map
          (fun idx => heckeOnSymbolL N p (p1Symbols N) (maninRelationsL N)
            (freeColsL (maninRelationsL N)) ((p1Symbols N).getD idx default))).getD j [])
          |>.getD i default)))
  rw [hsize]
  apply map_range_congr
  intro i j
  congr 1
  have e2 : ∀ (a : Array Q), a[i]! = a.data.getD i default := fun a => (getD_data a i).symm
  rw [e2, (getD_data _ j).symm, getD_data_array, hcolsmap]

/-- Shadow of `windingElement`. -/
def windingElementL (N : Nat) : List Int :=
  (coordsOfL (maninRelationsL N) (freeColsL (maninRelationsL N))
    (indexOfSym (p1Symbols N) (0, 1))).map Q.toInt

/-- `windingElement` sim. -/
theorem windingElement_data (N : Nat) : windingElement N = windingElementL N := by
  show (coordsOf (maninRelations N) (freeCols (maninRelations N))
      (indexOfSym (p1Symbols N) (0, 1))).toList.map Q.toInt = windingElementL N
  rw [Array.toList_eq, coordsOf_data, maninRelations_data, freeCols_maninRelations]
  rfl

/-- Shadow of `maninBasis`. -/
def maninBasisL (N : Nat) : List (Nat × Nat) :=
  (freeColsL (maninRelationsL N)).map fun i => (p1Symbols N).getD i default

/-- `maninBasis` sim. -/
theorem maninBasis_data (N : Nat) : maninBasis N = maninBasisL N := by
  show (freeCols (maninRelations N)).toList.map
      (fun i => (p1Symbols N).toArray[i]!) = maninBasisL N
  rw [Array.toList_eq, freeCols_maninRelations]
  show (freeColsL (maninRelationsL N)).map (fun i => (p1Symbols N).toArray[i]!)
    = (freeColsL (maninRelationsL N)).map fun i => (p1Symbols N).getD i default
  apply map_congr
  intro idx _
  rw [← getD_data, Array.data_toArray]

end P6aShadow
