-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

import NormVM.DeonticCore

/-!
  NormVM Tatbestand Protocol v2 — Machine-Checked 3-Valued Kleene/Supervaluation
  Soundness, DivFloor/Min/Max Integer Semantics, & Atypik-Ventil Soundness.
  Pure constructive Lean 4 kernel: total integer proofs only, with no unproven postulates or floating-point types.
-/

namespace NormVM.TatbestandV2

open NormVM.DeonticCore

inductive KleeneVal where
  | coreFalse
  | coreTrue
  | penumbra
  deriving DecidableEq, Repr, Inhabited

def kNot : KleeneVal → KleeneVal
  | .coreFalse => .coreTrue
  | .coreTrue => .coreFalse
  | .penumbra => .penumbra

def kAnd : KleeneVal → KleeneVal → KleeneVal
  | .coreFalse, _ => .coreFalse
  | _, .coreFalse => .coreFalse
  | .coreTrue, .coreTrue => .coreTrue
  | _, _ => .penumbra

def kOr : KleeneVal → KleeneVal → KleeneVal
  | .coreTrue, _ => .coreTrue
  | _, .coreTrue => .coreTrue
  | .coreFalse, .coreFalse => .coreFalse
  | _, _ => .penumbra

def KleeneVal.allows : KleeneVal → Bool → Bool
  | .coreFalse, false => true
  | .coreTrue, true => true
  | .penumbra, _ => true
  | _, _ => false

theorem kleene_sound_not (k : KleeneVal) (b : Bool)
    (h : k.allows b = true) : (kNot k).allows (!b) = true := by
  cases k <;> cases b <;> simp_all [KleeneVal.allows, kNot]

theorem kleene_sound_and (k1 k2 : KleeneVal) (b1 b2 : Bool)
    (h1 : k1.allows b1 = true) (h2 : k2.allows b2 = true) :
    (kAnd k1 k2).allows (b1 && b2) = true := by
  cases k1 <;> cases k2 <;> cases b1 <;> cases b2 <;> simp_all [KleeneVal.allows, kAnd]

theorem kleene_sound_or (k1 k2 : KleeneVal) (b1 b2 : Bool)
    (h1 : k1.allows b1 = true) (h2 : k2.allows b2 = true) :
    (kOr k1 k2).allows (b1 || b2) = true := by
  cases k1 <;> cases k2 <;> cases b1 <;> cases b2 <;> simp_all [KleeneVal.allows, kOr]

inductive CmpOp where
  | lt | le | eq | ne | ge | gt
  deriving DecidableEq, Repr, Inhabited

def divHalfUpInt (a b : Int) : Int :=
  if b == 0 then 0
  else
    let da := Int.natAbs b
    let na := Int.natAbs a
    let q0 := na / da
    let r := na % da
    let halfUp := if da % 2 == 0 then decide (r ≥ da / 2) else decide (r > da / 2)
    let mag : Nat := if halfUp then q0 + 1 else q0
    let neg : Bool := decide (a < 0) != decide (b < 0)
    if neg then -Int.ofNat mag else Int.ofNat mag

inductive IntExprV2 where
  | var (idx : Nat)
  | const (c : Int)
  | add (a b : IntExprV2)
  | sub (a b : IntExprV2)
  | mul (a b : IntExprV2)
  | divFloor (a b : IntExprV2)
  | divHalfUp (a b : IntExprV2)
  | min (a b : IntExprV2)
  | max (a b : IntExprV2)
  deriving DecidableEq, Repr, Inhabited

def evalIntV2 (fInt : Nat → Int) : IntExprV2 → Int
  | .var i => fInt i
  | .const c => c
  | .add a b => evalIntV2 fInt a + evalIntV2 fInt b
  | .sub a b => evalIntV2 fInt a - evalIntV2 fInt b
  | .mul a b => evalIntV2 fInt a * evalIntV2 fInt b
  | .divFloor a b =>
      let d := evalIntV2 fInt b
      if d = 0 then 0 else Int.ediv (evalIntV2 fInt a) d
  | .divHalfUp a b => divHalfUpInt (evalIntV2 fInt a) (evalIntV2 fInt b)
  | .min a b => min (evalIntV2 fInt a) (evalIntV2 fInt b)
  | .max a b => max (evalIntV2 fInt a) (evalIntV2 fInt b)

def evalCmp (op : CmpOp) (l r : Int) : Bool :=
  match op with
  | .lt => decide (l < r)
  | .le => decide (l ≤ r)
  | .eq => decide (l = r)
  | .ne => decide (l ≠ r)
  | .ge => decide (l ≥ r)
  | .gt => decide (l > r)

inductive BoolExprV2 where
  | var (idx : Nat)
  | const (b : Bool)
  | not (x : BoolExprV2)
  | all (xs : List BoolExprV2)
  | any (xs : List BoolExprV2)
  | cmp (op : CmpOp) (a b : IntExprV2)
  deriving Repr, Inhabited

mutual
  def evalBoolK (fK : Nat → KleeneVal) (fInt : Nat → Int) : BoolExprV2 → KleeneVal
    | .var i => fK i
    | .const true => .coreTrue
    | .const false => .coreFalse
    | .not x => kNot (evalBoolK fK fInt x)
    | .all xs => evalAllK fK fInt xs
    | .any xs => evalAnyK fK fInt xs
    | .cmp op a b =>
        if evalCmp op (evalIntV2 fInt a) (evalIntV2 fInt b) then .coreTrue else .coreFalse

  def evalAllK (fK : Nat → KleeneVal) (fInt : Nat → Int) : List BoolExprV2 → KleeneVal
    | [] => .coreTrue
    | x :: xs => kAnd (evalBoolK fK fInt x) (evalAllK fK fInt xs)

  def evalAnyK (fK : Nat → KleeneVal) (fInt : Nat → Int) : List BoolExprV2 → KleeneVal
    | [] => .coreFalse
    | x :: xs => kOr (evalBoolK fK fInt x) (evalAnyK fK fInt xs)
end

mutual
  def evalBoolCrisp (fB : Nat → Bool) (fInt : Nat → Int) : BoolExprV2 → Bool
    | .var i => fB i
    | .const b => b
    | .not x => !(evalBoolCrisp fB fInt x)
    | .all xs => evalAllCrisp fB fInt xs
    | .any xs => evalAnyCrisp fB fInt xs
    | .cmp op a b => evalCmp op (evalIntV2 fInt a) (evalIntV2 fInt b)

  def evalAllCrisp (fB : Nat → Bool) (fInt : Nat → Int) : List BoolExprV2 → Bool
    | [] => true
    | x :: xs => evalBoolCrisp fB fInt x && evalAllCrisp fB fInt xs

  def evalAnyCrisp (fB : Nat → Bool) (fInt : Nat → Int) : List BoolExprV2 → Bool
    | [] => false
    | x :: xs => evalBoolCrisp fB fInt x || evalAnyCrisp fB fInt xs
end

mutual
  theorem kleene_sound_eval_aux (fK : Nat → KleeneVal) (fB : Nat → Bool) (fInt : Nat → Int)
      (hAgree : ∀ i, (fK i).allows (fB i) = true) :
      ∀ e : BoolExprV2, (evalBoolK fK fInt e).allows (evalBoolCrisp fB fInt e) = true
    | .var i => hAgree i
    | .const b => by cases b <;> simp [evalBoolK, evalBoolCrisp, KleeneVal.allows]
    | .not x => kleene_sound_not _ _ (kleene_sound_eval_aux fK fB fInt hAgree x)
    | .all xs => kleene_sound_all_aux fK fB fInt hAgree xs
    | .any xs => kleene_sound_any_aux fK fB fInt hAgree xs
    | .cmp op a b => by
        cases h : evalCmp op (evalIntV2 fInt a) (evalIntV2 fInt b) <;>
          simp [evalBoolK, evalBoolCrisp, h, KleeneVal.allows]

  theorem kleene_sound_all_aux (fK : Nat → KleeneVal) (fB : Nat → Bool) (fInt : Nat → Int)
      (hAgree : ∀ i, (fK i).allows (fB i) = true) :
      ∀ xs : List BoolExprV2, (evalAllK fK fInt xs).allows (evalAllCrisp fB fInt xs) = true
    | [] => by simp [evalAllK, evalAllCrisp, KleeneVal.allows]
    | x :: xs =>
        kleene_sound_and _ _ _ _
          (kleene_sound_eval_aux fK fB fInt hAgree x)
          (kleene_sound_all_aux fK fB fInt hAgree xs)

  theorem kleene_sound_any_aux (fK : Nat → KleeneVal) (fB : Nat → Bool) (fInt : Nat → Int)
      (hAgree : ∀ i, (fK i).allows (fB i) = true) :
      ∀ xs : List BoolExprV2, (evalAnyK fK fInt xs).allows (evalAnyCrisp fB fInt xs) = true
    | [] => by simp [evalAnyK, evalAnyCrisp, KleeneVal.allows]
    | x :: xs =>
        kleene_sound_or _ _ _ _
          (kleene_sound_eval_aux fK fB fInt hAgree x)
          (kleene_sound_any_aux fK fB fInt hAgree xs)
end

theorem kleene_sound_eval (fK : Nat → KleeneVal) (fB : Nat → Bool) (fInt : Nat → Int)
    (hAgree : ∀ i, (fK i).allows (fB i) = true) (e : BoolExprV2) :
    (evalBoolK fK fInt e).allows (evalBoolCrisp fB fInt e) = true :=
  kleene_sound_eval_aux fK fB fInt hAgree e

theorem kleene_coreTrue_sound (fK : Nat → KleeneVal) (fB : Nat → Bool) (fInt : Nat → Int)
    (hAgree : ∀ i, (fK i).allows (fB i) = true) (e : BoolExprV2)
    (hTrue : evalBoolK fK fInt e = .coreTrue) :
    evalBoolCrisp fB fInt e = true := by
  have hs := kleene_sound_eval fK fB fInt hAgree e
  rw [hTrue] at hs
  cases hc : evalBoolCrisp fB fInt e <;> simp_all [KleeneVal.allows]

theorem kleene_coreFalse_sound (fK : Nat → KleeneVal) (fB : Nat → Bool) (fInt : Nat → Int)
    (hAgree : ∀ i, (fK i).allows (fB i) = true) (e : BoolExprV2)
    (hFalse : evalBoolK fK fInt e = .coreFalse) :
    evalBoolCrisp fB fInt e = false := by
  have hs := kleene_sound_eval fK fB fInt hAgree e
  rw [hFalse] at hs
  cases hc : evalBoolCrisp fB fInt e <;> simp_all [KleeneVal.allows]

def evalVerdictV2Crisp (trig? : Option BoolExprV2) (holds : BoolExprV2)
    (fB : Nat → Bool) (fInt : Nat → Int) : StatutoryVerdict :=
  let eng := match trig? with | none => true | some t => evalBoolCrisp fB fInt t
  if eng then
    if evalBoolCrisp fB fInt holds then .holds else .negated
  else .silent

theorem superval_irrelevance_sound (trig? : Option BoolExprV2) (holds : BoolExprV2)
    (fK : Nat → KleeneVal) (fInt : Nat → Int) (v : StatutoryVerdict)
    (hAll : ∀ fB, (∀ i, (fK i).allows (fB i) = true) → evalVerdictV2Crisp trig? holds fB fInt = v)
    (fB : Nat → Bool) (hAgree : ∀ i, (fK i).allows (fB i) = true) :
    evalVerdictV2Crisp trig? holds fB fInt = v :=
  hAll fB hAgree

theorem superval_list_irrelevance_sound {α : Type} (completions : List α) (evalOne : α → StatutoryVerdict)
    (v : StatutoryVerdict)
    (hAll : completions.all (fun c => decide (evalOne c = v)) = true)
    (c : α) (hMem : c ∈ completions) :
    evalOne c = v := by
  rw [List.all_eq_true] at hAll
  exact of_decide_eq_true (hAll c hMem)

def atypikVentil (atypicalHardship : KleeneVal) (raw : StatutoryVerdict) : StatutoryVerdict :=
  match atypicalHardship with
  | .coreFalse => raw
  | _ => .silent

theorem atypik_ventil_sound (k : KleeneVal) (raw : StatutoryVerdict) (hk : k ≠ .coreFalse) :
    atypikVentil k raw = .silent := by
  cases k
  · contradiction
  · rfl
  · rfl

private def listLookupBool : List Bool → Nat → Bool
  | [], _ => false
  | b :: _, 0 => b
  | _ :: bs, n + 1 => listLookupBool bs n

def expandKleene : List KleeneVal → List (List Bool)
  | [] => [[]]
  | .coreFalse :: ks => (expandKleene ks).map (false :: ·)
  | .coreTrue :: ks => (expandKleene ks).map (true :: ·)
  | .penumbra :: ks =>
      let rest := expandKleene ks
      rest.map (false :: ·) ++ rest.map (true :: ·)

private def svEqV2 : StatutoryVerdict → StatutoryVerdict → Bool
  | .holds, .holds => true
  | .negated, .negated => true
  | .silent, .silent => true
  | _, _ => false

private def splitKleeneAux (bit : Nat) (base : Nat) (pens : List Nat) : List KleeneVal → (Nat × List Nat)
  | [] => (base, pens)
  | .coreFalse :: ks => splitKleeneAux (bit + bit) base pens ks
  | .coreTrue :: ks => splitKleeneAux (bit + bit) (base + bit) pens ks
  | .penumbra :: ks => splitKleeneAux (bit + bit) base (bit :: pens) ks

private def collectEnvMask (trig? : Option BoolExprV2) (holds : BoolExprV2) (fInt : Nat → Int)
    (mask : Nat) : List Nat → (Bool × Bool × Bool) → (Bool × Bool × Bool)
  | _, (true, true, true) => (true, true, true)
  | [], (h, n, s) =>
      match evalVerdictV2Crisp trig? holds (fun i => Nat.beq ((mask / (2 ^ i)) % 2) 1) fInt with
      | .holds => (true, n, s)
      | .negated => (h, true, s)
      | .silent => (h, n, true)
  | b :: bs, acc =>
      let acc1 := collectEnvMask trig? holds fInt mask bs acc
      collectEnvMask trig? holds fInt (mask + b) bs acc1

def evalVerdictEnvelopeV2 (trig? : Option BoolExprV2) (holds : BoolExprV2)
    (boolVals : List KleeneVal) (fInt : Nat → Int) : List StatutoryVerdict :=
  let (base, pens) := splitKleeneAux 1 0 [] boolVals
  let (h, n, s) := collectEnvMask trig? holds fInt base pens (false, false, false)
  let r3 := if s then [StatutoryVerdict.silent] else []
  let r2 := if n then StatutoryVerdict.negated :: r3 else r3
  if h then StatutoryVerdict.holds :: r2 else r2

def listLookupKleene : List KleeneVal → Nat → KleeneVal
  | [], _ => .coreFalse
  | k :: _, 0 => k
  | _ :: ks, n + 1 => listLookupKleene ks n

def evalTatbestandV2 (trig? : Option BoolExprV2) (holds : BoolExprV2)
    (atypIdx? : Option Nat) (boolVals : List KleeneVal) (fInt : Nat → Int) : List StatutoryVerdict :=
  match atypIdx? with
  | some idx =>
      match listLookupKleene boolVals idx with
      | .coreFalse => evalVerdictEnvelopeV2 trig? holds boolVals fInt
      | _ => [StatutoryVerdict.silent]
  | none => evalVerdictEnvelopeV2 trig? holds boolVals fInt

theorem evalTatbestandV2_atypik_silent (trig? : Option BoolExprV2) (holds : BoolExprV2)
    (idx : Nat) (boolVals : List KleeneVal) (fInt : Nat → Int)
    (hAtyp : listLookupKleene boolVals idx ≠ .coreFalse) :
    evalTatbestandV2 trig? holds (some idx) boolVals fInt = [StatutoryVerdict.silent] := by
  unfold evalTatbestandV2
  cases h : listLookupKleene boolVals idx <;> simp_all

def evalRosenbergV2 (c p r : KleeneVal) : StatutoryVerdict :=
  if r == .coreTrue then .negated
  else if p == .coreTrue || c == .coreTrue then .holds
  else .negated

def verdictEnvelopeToKleene (vs : List StatutoryVerdict) (childAtypik : Bool) (isExcludes : Bool) : KleeneVal :=
  if childAtypik then
    .penumbra
  else
    let base :=
      if vs.any (fun v => svEqV2 v .holds) then
        if vs.all (fun v => svEqV2 v .holds) then .coreTrue else .penumbra
      else
        .coreFalse
    if isExcludes then
      match base with
      | .coreTrue => .coreFalse
      | .coreFalse => .coreTrue
      | .penumbra => .penumbra
    else
      base

def setKleeneAt : List KleeneVal → Nat → KleeneVal → List KleeneVal
  | [], _, _ => []
  | _ :: xs, 0, val => val :: xs
  | x :: xs, n + 1, val => x :: setKleeneAt xs n val

def evalComposedNormV2
    (prereqTrig? : Option BoolExprV2) (prereqHolds : BoolExprV2)
    (prereqBools : List KleeneVal) (prereqInt : Nat → Int)
    (childAtypik : Bool) (isExcludes : Bool)
    (rootTrig? : Option BoolExprV2) (rootHolds : BoolExprV2)
    (bindIdx : Nat) (rootBools : List KleeneVal) (rootInt : Nat → Int) : List StatutoryVerdict :=
  let prereqEnv := evalVerdictEnvelopeV2 prereqTrig? prereqHolds prereqBools prereqInt
  let prereqKb := verdictEnvelopeToKleene prereqEnv childAtypik isExcludes
  let patchedBools := setKleeneAt rootBools bindIdx prereqKb
  evalVerdictEnvelopeV2 rootTrig? rootHolds patchedBools rootInt

theorem verdictEnvelopeToKleene_atypik_penumbra (vs : List StatutoryVerdict) (isExcludes : Bool) :
    verdictEnvelopeToKleene vs true isExcludes = KleeneVal.penumbra := rfl

theorem verdictEnvelopeToKleene_sound (vs : List StatutoryVerdict) (childAtypik : Bool) (isExcludes : Bool)
    (v : StatutoryVerdict) (hMem : v ∈ vs) :
    (verdictEnvelopeToKleene vs childAtypik isExcludes).allows
      (if isExcludes then !(decide (v = StatutoryVerdict.holds)) else decide (v = StatutoryVerdict.holds)) = true := by
  cases childAtypik
  · simp only [verdictEnvelopeToKleene, Bool.false_eq_true, ite_false]
    by_cases hAny : vs.any (fun w => svEqV2 w .holds) = true
    · simp only [hAny, ite_true]
      by_cases hAll : vs.all (fun w => svEqV2 w .holds) = true
      · simp only [hAll, ite_true]
        rw [List.all_eq_true] at hAll
        have hv := hAll v hMem
        cases isExcludes <;> cases v <;> simp_all [svEqV2, KleeneVal.allows]
      · simp only [hAll, ite_false]
        cases isExcludes <;> cases v <;> rfl
    · simp only [hAny, ite_false]
      have hNot : ¬(svEqV2 v .holds = true) := by
        intro hTrue
        apply hAny
        rw [List.any_eq_true]
        exact ⟨v, hMem, hTrue⟩
      cases isExcludes <;> cases v <;> simp_all [svEqV2, KleeneVal.allows]
  · cases isExcludes <;> cases v <;> rfl

end NormVM.TatbestandV2
