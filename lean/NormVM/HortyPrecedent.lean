-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

namespace NormVM.HortyPrecedent

def normNonNeg (x : Int) : Nat :=
  Int.toNat (max 0 x)

inductive PrecedentVerdict where
  | safe   -- 0
  | liable -- 1
  deriving DecidableEq, Repr, Inhabited

def PrecedentVerdict.ofInt : Int → PrecedentVerdict
  | 0 => .safe
  | _ => .liable

def PrecedentVerdict.toInt : PrecedentVerdict → Int
  | .safe => 0
  | .liable => 1

structure PrecedentCase where
  caseId : Nat
  proMask : Nat
  conMask : Nat
  verdict : PrecedentVerdict
  deriving DecidableEq, Repr, Inhabited

inductive HortyClassification where
  | aFortioriSafe     -- 0
  | aFortioriLiable   -- 1
  | precedentConflict -- 2
  | contestedPenumbra -- 3
  deriving DecidableEq, Repr, Inhabited

def HortyClassification.toInt : HortyClassification → Int
  | .aFortioriSafe => 0
  | .aFortioriLiable => 1
  | .precedentConflict => 2
  | .contestedPenumbra => 3

structure HortyQueryOutput where
  classification : HortyClassification
  supportingSafeCount : Nat
  supportingLiableCount : Nat
  deltaReachable : Bool
  deltaBestCaseId : Nat
  deltaAddProMask : Nat
  deltaRemConMask : Nat
  deltaCost : Nat
  deriving DecidableEq, Repr, Inhabited

def isSubset (a b : Nat) : Bool :=
  (a &&& b) == a

def supportsSafe (c : PrecedentCase) (pro con : Nat) : Bool :=
  (c.verdict == .safe) && isSubset c.proMask pro && isSubset con c.conMask

def supportsLiable (c : PrecedentCase) (pro con : Nat) : Bool :=
  (c.verdict == .liable) && isSubset pro c.proMask && isSubset c.conMask con

def popcountAux (x : Nat) : Nat → Nat → Nat
  | 0, acc => acc
  | n + 1, acc => popcountAux (x >>> 1) n (acc + (x &&& 1))

def popcountNat (x : Nat) : Nat :=
  popcountAux x 64 0

private structure DeltaCandidate where
  cost : Nat
  caseId : Nat
  addProMask : Nat
  remConMask : Nat
  deriving DecidableEq, Repr

private def betterCandidate (a b : DeltaCandidate) : Bool :=
  a.cost < b.cost || (a.cost == b.cost && a.caseId < b.caseId)

private def minCaseId (cases : List PrecedentCase) : Nat :=
  match cases with
  | [] => 0
  | c :: rest => rest.foldl (fun best x => if x.caseId < best then x.caseId else best) c.caseId

private def findBestDelta (cases : List PrecedentCase) (pro con : Nat) : Option DeltaCandidate :=
  cases.foldl (fun best? c =>
    if c.verdict == .safe then
      let addPro := c.proMask - (c.proMask &&& pro)
      let remCon := con - (con &&& c.conMask)
      let newPro := pro ||| addPro
      let newCon := con - remCon
      let conflict := cases.any fun lc => supportsLiable lc newPro newCon
      if !conflict then
        let cand : DeltaCandidate :=
          { cost := popcountNat addPro + popcountNat remCon
            caseId := c.caseId
            addProMask := addPro
            remConMask := remCon }
        match best? with
        | none => some cand
        | some cur => if betterCandidate cand cur then some cand else some cur
      else
        best?
    else
      best?
  ) none

def classifyHorty (safeCnt liableCnt : Nat) : HortyClassification :=
  if safeCnt > 0 && liableCnt == 0 then .aFortioriSafe
  else if safeCnt == 0 && liableCnt > 0 then .aFortioriLiable
  else if safeCnt > 0 && liableCnt > 0 then .precedentConflict
  else .contestedPenumbra

def evalHortyQuery (cases : List PrecedentCase) (queryProMask queryConMask : Nat) :
    HortyQueryOutput :=
  let supportingSafe := cases.filter fun c => supportsSafe c queryProMask queryConMask
  let supportingLiable := cases.filter fun c => supportsLiable c queryProMask queryConMask
  let safeCnt := supportingSafe.length
  let liableCnt := supportingLiable.length
  let cls := classifyHorty safeCnt liableCnt
  if cls == .aFortioriSafe then
    { classification := cls
      supportingSafeCount := safeCnt
      supportingLiableCount := liableCnt
      deltaReachable := true
      deltaBestCaseId := minCaseId supportingSafe
      deltaAddProMask := 0
      deltaRemConMask := 0
      deltaCost := 0 }
  else
    match findBestDelta cases queryProMask queryConMask with
    | some best =>
        { classification := cls
          supportingSafeCount := safeCnt
          supportingLiableCount := liableCnt
          deltaReachable := true
          deltaBestCaseId := best.caseId
          deltaAddProMask := best.addProMask
          deltaRemConMask := best.remConMask
          deltaCost := best.cost }
    | none =>
        { classification := cls
          supportingSafeCount := safeCnt
          supportingLiableCount := liableCnt
          deltaReachable := false
          deltaBestCaseId := 0
          deltaAddProMask := 0
          deltaRemConMask := 0
          deltaCost := 0 }

theorem evalHortyQuery_classification (cases : List PrecedentCase) (pro con : Nat) :
    (evalHortyQuery cases pro con).classification =
      classifyHorty
        (cases.filter fun c => supportsSafe c pro con).length
        (cases.filter fun c => supportsLiable c pro con).length := by
  unfold evalHortyQuery
  dsimp
  split
  · rfl
  · cases findBestDelta cases pro con <;> rfl

-- Universal Meta-Theorem 1: Bitmask subset relation is reflexive
theorem isSubset_refl (a : Nat) : isSubset a a = true := by
  unfold isSubset
  rw [beq_iff_eq]
  apply Nat.eq_of_testBit_eq
  intro i
  rw [Nat.testBit_and]
  exact Bool.and_self (a.testBit i)

-- Universal Meta-Theorem 2: Bitmask subset relation is transitive
theorem isSubset_trans (a b c : Nat)
    (hab : isSubset a b = true)
    (hbc : isSubset b c = true) :
    isSubset a c = true := by
  unfold isSubset at hab hbc ⊢
  rw [beq_iff_eq] at hab hbc ⊢
  apply Nat.eq_of_testBit_eq
  intro i
  have h1 : (a &&& b).testBit i = a.testBit i := congrArg (fun n => n.testBit i) hab
  have h2 : (b &&& c).testBit i = b.testBit i := congrArg (fun n => n.testBit i) hbc
  rw [Nat.testBit_and] at h1 h2 ⊢
  cases ha : a.testBit i
  · simp
  · rw [ha] at h1
    cases hb : b.testBit i
    · simp [hb] at h1
    · rw [hb] at h2
      cases hc : c.testBit i
      · simp [hc] at h2
      · simp

-- Universal Meta-Theorem 3: supportsSafe is monotone in pro and antitone in con
theorem supportsSafe_monotone (c : PrecedentCase) (pro1 pro2 con1 con2 : Nat)
    (hv : c.verdict = .safe)
    (h : supportsSafe c pro1 con1 = true)
    (hpro : isSubset pro1 pro2 = true)
    (hcon : isSubset con2 con1 = true) :
    supportsSafe c pro2 con2 = true := by
  unfold supportsSafe at h ⊢
  simp only [hv, beq_self_eq_true, Bool.true_and, Bool.and_eq_true] at h ⊢
  exact ⟨isSubset_trans c.proMask pro1 pro2 h.1 hpro,
         isSubset_trans con2 con1 c.conMask hcon h.2⟩

-- Universal Meta-Theorem 4: supportsLiable is antitone in pro and monotone in con
theorem supportsLiable_monotone (c : PrecedentCase) (pro1 pro2 con1 con2 : Nat)
    (hv : c.verdict = .liable)
    (h : supportsLiable c pro1 con1 = true)
    (hpro : isSubset pro2 pro1 = true)
    (hcon : isSubset con1 con2 = true) :
    supportsLiable c pro2 con2 = true := by
  unfold supportsLiable at h ⊢
  simp only [hv, beq_self_eq_true, Bool.true_and, Bool.and_eq_true] at h ⊢
  exact ⟨isSubset_trans pro2 pro1 c.proMask hpro h.1,
         isSubset_trans c.conMask con1 con2 h.2 hcon⟩

-- Universal Meta-Theorem 5a: Precedent self-dominance (safe)
theorem precedent_self_dominance_safe (c : PrecedentCase)
    (hv : c.verdict = .safe) :
    supportsSafe c c.proMask c.conMask = true := by
  unfold supportsSafe
  simp [hv, isSubset_refl]

-- Universal Meta-Theorem 5b: Precedent self-dominance (liable)
theorem precedent_self_dominance_liable (c : PrecedentCase)
    (hv : c.verdict = .liable) :
    supportsLiable c c.proMask c.conMask = true := by
  unfold supportsLiable
  simp [hv, isSubset_refl]

-- Universal Meta-Theorem 6: AFortioriSafe is preserved under factor improvement
theorem aFortioriSafe_preserved_under_improvement
    (cases : List PrecedentCase) (pro1 pro2 con1 con2 : Nat)
    (hSafe : (evalHortyQuery cases pro1 con1).classification = .aFortioriSafe)
    (hPro : isSubset pro1 pro2 = true)
    (hCon : isSubset con2 con1 = true) :
    (evalHortyQuery cases pro2 con2).classification = .aFortioriSafe := by
  rw [evalHortyQuery_classification] at hSafe ⊢
  unfold classifyHorty at hSafe ⊢
  have hSafeCond :
      (cases.filter fun c => supportsSafe c pro1 con1).length > 0 ∧
      (cases.filter fun c => supportsLiable c pro1 con1).length = 0 := by
    split at hSafe
    · next h =>
        simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at h
        exact h
    · split at hSafe
      · cases hSafe
      · split at hSafe
        · cases hSafe
        · cases hSafe
  rcases hSafeCond with ⟨hSafePos1, hLiableZero1⟩
  have hSafePos2 : (cases.filter fun c => supportsSafe c pro2 con2).length > 0 := by
    cases hFilt : cases.filter (fun c => supportsSafe c pro1 con1) with
    | nil =>
        rw [hFilt] at hSafePos1
        simp at hSafePos1
    | cons c rest =>
        have hc : c ∈ cases.filter (fun c => supportsSafe c pro1 con1) := by
          rw [hFilt]
          exact List.Mem.head rest
        rw [List.mem_filter] at hc
        rcases hc with ⟨hcMem, hcSup1⟩
        have hcVerdict : c.verdict = .safe := by
          unfold supportsSafe at hcSup1
          simp only [Bool.and_eq_true, beq_iff_eq] at hcSup1
          exact hcSup1.1.1
        have hcSup2 : supportsSafe c pro2 con2 = true :=
          supportsSafe_monotone c pro1 pro2 con1 con2 hcVerdict hcSup1 hPro hCon
        exact List.length_pos_of_mem (List.mem_filter.mpr ⟨hcMem, hcSup2⟩)
  have hLiableZero2 : (cases.filter fun c => supportsLiable c pro2 con2).length = 0 := by
    rw [List.length_eq_zero, List.filter_eq_nil_iff]
    intro c hcMem hSup2
    have hcVerdict : c.verdict = .liable := by
      unfold supportsLiable at hSup2
      simp only [Bool.and_eq_true, beq_iff_eq] at hSup2
      exact hSup2.1.1
    have hcSup1 : supportsLiable c pro1 con1 = true :=
      supportsLiable_monotone c pro2 pro1 con2 con1 hcVerdict hSup2 hPro hCon
    have hPos1 : (cases.filter fun c => supportsLiable c pro1 con1).length > 0 :=
      List.length_pos_of_mem (List.mem_filter.mpr ⟨hcMem, hcSup1⟩)
    omega
  simp only [hSafePos2, hLiableZero2, decide_eq_true_eq]
  simp

end NormVM.HortyPrecedent
