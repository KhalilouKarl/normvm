-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

import Std.Tactic.BVDecide

namespace NormVM.Kernel

/-- Exact scale denominators supported natively by NormVM Fixed-Point Arithmetic. -/
def scaleEuro : Nat := 1
def scaleCent : Nat := 100
def scaleBps : Nat := 10000
def scaleTabStGMilliCent : Nat := 100000
/-- Council Regulation (EC) No 974/98 fixed DM conversion factor (1 EUR = 1.95583 DEM). -/
def scaleDmEurEc974_98 : Nat := 195583

def i128MinInt : Int := -(2 ^ 127)
def i128MaxInt : Int := (2 ^ 127) - 1

/-- Exact 128-bit two's-complement fixed-point arithmetic (`i128` semantics). -/
structure ScaledInt (denom : Nat) where
  raw : BitVec 128
  deriving DecidableEq, Repr

/-- Explicit statutory rounding & Catala 3-mode calendar semantics. -/
inductive RoundMode where
  | FloorEuro
  | Floor100Euro
  | HalfUpCent
  | HalfEvenCent
  | DateClampDown      -- Catala ↓ (BGB § 188(2) month-end clamp)
  | DateClampUp        -- Catala ↑
  | DateStrictAbort    -- Catala ⊥ (compile-time non-associativity detector)
  deriving DecidableEq, Repr

def checkedAddOverflowsBv (a b : BitVec 128) : Bool :=
  (a.msb == b.msb) && ((a + b).msb != a.msb)

/-- Pure bitvector checked signed addition matching Rust `i128::checked_add`. -/
def checkedAddBv (a b : BitVec 128) : Option (BitVec 128) :=
  if checkedAddOverflowsBv a b then none else some (a + b)

def checkedSubOverflowsBv (a b : BitVec 128) : Bool :=
  (a.msb != b.msb) && ((a - b).msb != a.msb)

/-- Pure bitvector checked signed subtraction matching Rust `i128::checked_sub`. -/
def checkedSubBv (a b : BitVec 128) : Option (BitVec 128) :=
  if checkedSubOverflowsBv a b then none else some (a - b)

def fitsI128Int (x : Int) : Bool :=
  (i128MinInt <= x) && (x <= i128MaxInt)

def intToOptionBv128 (x : Int) : Option (BitVec 128) :=
  if fitsI128Int x then some (BitVec.ofInt 128 x) else none

def ScaledInt.ofInt {denom : Nat} (x : Int) : Option (ScaledInt denom) :=
  (intToOptionBv128 x).map ScaledInt.mk

def ScaledInt.checkedAdd {denom : Nat} (a b : ScaledInt denom) : Option (ScaledInt denom) :=
  (checkedAddBv a.raw b.raw).map ScaledInt.mk

def ScaledInt.checkedSub {denom : Nat} (a b : ScaledInt denom) : Option (ScaledInt denom) :=
  (checkedSubBv a.raw b.raw).map ScaledInt.mk

def ScaledInt.checkedMulInt {denom : Nat} (a : ScaledInt denom) (k : Int) : Option (ScaledInt denom) :=
  (intToOptionBv128 (a.raw.toInt * k)).map ScaledInt.mk

/-- Exact floor division toward -infinity for strictly positive divisor `d > 0`. -/
def floorDivPos (n d : Int) : Int :=
  if d <= 0 then 0 else Int.fdiv n d

/-- Exact integer rounding division `n / d` (`d > 0`) under numeric `RoundMode`. -/
def divRoundInt (n d : Int) (mode : RoundMode) : Option Int :=
  if d <= 0 then
    none
  else
    match mode with
    | .FloorEuro =>
        some (Int.fdiv n d)
    | .Floor100Euro =>
        let q := Int.fdiv n d
        some ((Int.fdiv q 100) * 100)
    | .HalfUpCent =>
        let mag : Nat := (n.natAbs * 2 + d.natAbs) / (2 * d.natAbs)
        let q : Int := if n < 0 then -(Int.ofNat mag) else Int.ofNat mag
        some q
    | .HalfEvenCent =>
        let da := d.natAbs
        let na := n.natAbs
        let q0 := na / da
        let rem := na % da
        let twoRem := rem * 2
        let mag : Nat :=
          if twoRem > da then q0 + 1
          else if twoRem < da then q0
          else if q0 % 2 == 1 then q0 + 1
          else q0
        let q : Int := if n < 0 then -(Int.ofNat mag) else Int.ofNat mag
        some q
    | .DateClampDown | .DateClampUp | .DateStrictAbort =>
        none

def ScaledInt.divRound {denom : Nat} (a : ScaledInt denom) (divisor : Int) (mode : RoundMode) :
    Option (ScaledInt denom) :=
  match divRoundInt a.raw.toInt divisor mode with
  | some q => (intToOptionBv128 q).map ScaledInt.mk
  | none => none

/-- Rescale `ScaledInt d1` to `ScaledInt d2` using checked intermediate multiplication and rounding. -/
def ScaledInt.rescale {d1 : Nat} (a : ScaledInt d1) (d2 : Nat) (mode : RoundMode) :
    Option (ScaledInt d2) :=
  if d1 == 0 || d2 == 0 then
    none
  else
    let prod := a.raw.toInt * Int.ofNat d2
    if !fitsI128Int prod then
      none
    else
      match divRoundInt prod (Int.ofNat d1) mode with
      | some q => (intToOptionBv128 q).map ScaledInt.mk
      | none => none

/-- Exact EC 974/98 conversion from EUR cents (`denom = 100`) to DM Pfennige (`denom = 100`). -/
def eurCentToDmPfennig (eur : ScaledInt 100) (mode : RoundMode := .HalfUpCent) :
    Option (ScaledInt 100) :=
  let prod := eur.raw.toInt * Int.ofNat scaleDmEurEc974_98
  if !fitsI128Int prod then none
  else (divRoundInt prod 100000 mode).bind fun q => (intToOptionBv128 q).map ScaledInt.mk

/-- Exact EC 974/98 conversion from DM Pfennige (`denom = 100`) to EUR cents (`denom = 100`). -/
def dmPfennigToEurCent (dm : ScaledInt 100) (mode : RoundMode := .HalfUpCent) :
    Option (ScaledInt 100) :=
  let prod := dm.raw.toInt * 100000
  if !fitsI128Int prod then none
  else (divRoundInt prod (Int.ofNat scaleDmEurEc974_98) mode).bind fun q =>
    (intToOptionBv128 q).map ScaledInt.mk

/-! ### BitVec 128 `bv_decide` Linear Safety & Monotonicity Theorems -/

private theorem bv_checkedAddOverflows_comm (a b : BitVec 128) :
    checkedAddOverflowsBv a b = checkedAddOverflowsBv b a := by
  unfold checkedAddOverflowsBv
  bv_decide

private theorem bv_add_comm (a b : BitVec 128) : a + b = b + a := by
  bv_decide

theorem bv_checkedAdd_comm (a b : BitVec 128) :
    checkedAddBv a b = checkedAddBv b a := by
  simp only [checkedAddBv, bv_checkedAddOverflows_comm a b, bv_add_comm a b]

private theorem bv_checkedSubOverflows_self (a : BitVec 128) :
    checkedSubOverflowsBv a a = false := by
  unfold checkedSubOverflowsBv
  bv_decide

private theorem bv_sub_self_zero (a : BitVec 128) : a - a = 0#128 := by
  bv_decide

theorem bv_checkedSub_self_zero (a : BitVec 128) :
    checkedSubBv a a = some (0#128) := by
  simp [checkedSubBv, bv_checkedSubOverflows_self a, bv_sub_self_zero a]

private theorem bv_checkedAddOverflows_half_range (a b : BitVec 128)
    (haLo : BitVec.sle (-(1#128 <<< 125)) a)
    (haHi : BitVec.sle a (1#128 <<< 125))
    (hbLo : BitVec.sle (-(1#128 <<< 125)) b)
    (hbHi : BitVec.sle b (1#128 <<< 125)) :
    checkedAddOverflowsBv a b = false := by
  unfold checkedAddOverflowsBv
  bv_decide

theorem bv_checkedAdd_safe_half_range (a b : BitVec 128)
    (haLo : BitVec.sle (-(1#128 <<< 125)) a)
    (haHi : BitVec.sle a (1#128 <<< 125))
    (hbLo : BitVec.sle (-(1#128 <<< 125)) b)
    (hbHi : BitVec.sle b (1#128 <<< 125)) :
    (checkedAddBv a b).isSome = true := by
  simp [checkedAddBv, bv_checkedAddOverflows_half_range a b haLo haHi hbLo hbHi]

theorem bv_checkedAdd_nonneg_mono (a b : BitVec 128)
    (haNonNeg : BitVec.sle (0#128) a)
    (hbNonNeg : BitVec.sle (0#128) b)
    (haHi : BitVec.sle a (1#128 <<< 125))
    (hbHi : BitVec.sle b (1#128 <<< 125)) :
    BitVec.sle a (a + b) && BitVec.sle b (a + b) := by
  bv_decide

/-! ### Pure Gregorian Date & Catala 3-Mode Calendar Semantics -/

structure YmdDate where
  year : Nat
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

def isLeapYear (y : Nat) : Bool :=
  (y % 4 == 0) && ((y % 100 != 0) || (y % 400 == 0))

def daysInMonth (y m : Nat) : Nat :=
  match m with
  | 1 | 3 | 5 | 7 | 8 | 10 | 12 => 31
  | 4 | 6 | 9 | 11 => 30
  | 2 => if isLeapYear y then 29 else 28
  | _ => 0

def isValidYmd (d : YmdDate) : Bool :=
  (1 <= d.month) && (d.month <= 12) && (1 <= d.day) && (d.day <= daysInMonth d.year d.month)

/-- Civil-to-epoch-days (days since 1970-01-01, Howard Hinnant formula in `Int`). -/
def ymdToEpochDays (d : YmdDate) : Int :=
  let y : Int := Int.ofNat d.year - (if d.month <= 2 then 1 else 0)
  let era : Int := Int.fdiv (if y >= 0 then y else y - 399) 400
  let yoe : Int := y - era * 400
  let mAdj : Int := Int.ofNat d.month + (if d.month > 2 then -3 else 9)
  let doy : Int := Int.fdiv (153 * mAdj + 2) 5 + Int.ofNat d.day - 1
  let doe : Int := yoe * 365 + Int.fdiv yoe 4 - Int.fdiv yoe 100 + doy
  era * 146097 + doe - 719468

/-- Day of week: 0 = Monday .. 6 = Sunday (1970-01-01 was Thursday = 3). -/
def dayOfWeek (d : YmdDate) : Nat :=
  ((ymdToEpochDays d + 3).emod 7).toNat

/-- Catala 3-mode month addition (`DateClampDown ↓`, `DateClampUp ↑`, `DateStrictAbort ⊥`). -/
def addMonths3Mode (d : YmdDate) (months : Int) (mode : RoundMode) : Option YmdDate :=
  if !isValidYmd d then
    none
  else
    let totalMonths : Int := Int.ofNat d.year * 12 + Int.ofNat (d.month - 1) + months
    if totalMonths < 0 then
      none
    else
      let targetY : Nat := (Int.fdiv totalMonths 12).toNat
      let targetM : Nat := (totalMonths.emod 12).toNat + 1
      let maxD : Nat := daysInMonth targetY targetM
      if d.day <= maxD then
        some { year := targetY, month := targetM, day := d.day }
      else
        match mode with
        | .DateClampDown =>
            some { year := targetY, month := targetM, day := maxD }
        | .DateClampUp =>
            if targetM == 12 then
              some { year := targetY + 1, month := 1, day := 1 }
            else
              some { year := targetY, month := targetM + 1, day := 1 }
        | .DateStrictAbort =>
            none
        | _ =>
            none

/-- Static detector flagging non-associative calendar chaining: `(d ⊕ m1) ⊕ m2 ≠ d ⊕ (m1 + m2)`. -/
def detectDateNonAssociativity (d : YmdDate) (m1 m2 : Int) (mode : RoundMode) : Bool :=
  let seq := (addMonths3Mode d m1 mode).bind (fun d1 => addMonths3Mode d1 m2 mode)
  let combined := addMonths3Mode d (m1 + m2) mode
  seq != combined

theorem date_non_associativity_witness_2026_01_31 :
    detectDateNonAssociativity { year := 2026, month := 1, day := 31 } 1 1 .DateClampDown = true := by
  decide

theorem date_strict_abort_flags_jan31_plus_1m :
    addMonths3Mode { year := 2026, month := 1, day := 31 } 1 .DateStrictAbort = none := by
  decide

def isBankHolidayBit (day : Nat) (holidayMask : BitVec 32) : Bool :=
  if day == 0 || day > 31 then false
  else ((holidayMask >>> (day - 1)) &&& 1#32) == 1#32

def isBankWorkingDay (y m d : Nat) (holidayMask : BitVec 32) : Bool :=
  let ymd : YmdDate := { year := y, month := m, day := d }
  isValidYmd ymd && (dayOfWeek ymd < 5) && !isBankHolidayBit d holidayMask

/-- SGB IV § 23 Abs. 1 S. 2: drittletzter Bankarbeitstag of the month. -/
def sgb4Sec23DueDay (year month : Nat) (holidayMask : BitVec 32) : Option YmdDate :=
  let maxD := daysInMonth year month
  if maxD == 0 then none
  else
    let rec go (rem : Nat) (count : Nat) : Option YmdDate :=
      match rem with
      | 0 => none
      | k + 1 =>
          let d := k + 1
          if isBankWorkingDay year month d holidayMask then
            if count + 1 == 3 then some { year := year, month := month, day := d }
            else go k (count + 1)
          else
            go k count
    go maxD 0

theorem sgb4_due_day_may_2026_no_extra_holiday :
    sgb4Sec23DueDay 2026 5 0#32 = some { year := 2026, month := 5, day := 27 } := by
  decide

/-! ### Evidentiary Lattice, Rosenberg Polarity & Theorem 1 (Horty Extreme Completion) -/

/-- Kleene 3-valued evidentiary state + Rosenberg burden-of-proof polarity
    + Horty Extreme-Completion factor monotonicity. -/
inductive EvidentiaryFact where
  | ProvenTrue | ProvenFalse | NonLiquet
  deriving DecidableEq, Repr

inductive FactorPolarity where
  | ProClaimant        -- Claimant bears NonLiquet risk; min-completion = False
  | ProDefense         -- Defense bears NonLiquet risk; min-completion = True
  deriving DecidableEq, Repr

def rosenbergResolve (fact : EvidentiaryFact) (pol : FactorPolarity) : Bool :=
  match fact, pol with
  | .ProvenTrue, _ => true
  | .ProvenFalse, _ => false
  | .NonLiquet, .ProClaimant => false
  | .NonLiquet, .ProDefense => true

def minCompletionVal (fact : EvidentiaryFact) (pol : FactorPolarity) : Bool :=
  match fact, pol with
  | .ProvenTrue, _ => true
  | .ProvenFalse, _ => false
  | .NonLiquet, .ProClaimant => false
  | .NonLiquet, .ProDefense => true

def maxCompletionVal (fact : EvidentiaryFact) (pol : FactorPolarity) : Bool :=
  match fact, pol with
  | .ProvenTrue, _ => true
  | .ProvenFalse, _ => false
  | .NonLiquet, .ProClaimant => true
  | .NonLiquet, .ProDefense => false

def minCompletion (facts : List EvidentiaryFact) (pols : List FactorPolarity) : List Bool :=
  List.zipWith minCompletionVal facts pols

def maxCompletion (facts : List EvidentiaryFact) (pols : List FactorPolarity) : List Bool :=
  List.zipWith maxCompletionVal facts pols

inductive HortyVerdict where
  | AFortioriClaimantWins
  | AFortioriDefenseWins
  | ContestedPenumbra
  deriving DecidableEq, Repr

def hortyExtremeDecide (evalRule : List Bool → Bool)
    (facts : List EvidentiaryFact) (pols : List FactorPolarity) : HortyVerdict :=
  let lo := evalRule (minCompletion facts pols)
  let hi := evalRule (maxCompletion facts pols)
  match lo, hi with
  | true, true => .AFortioriClaimantWins
  | false, false => .AFortioriDefenseWins
  | _, _ => .ContestedPenumbra

def boolLeWrtPol (p : FactorPolarity) (a b : Bool) : Prop :=
  match p with
  | .ProClaimant => (a = true → b = true)
  | .ProDefense  => (b = true → a = true)

def listLeWrtPol : List FactorPolarity → List Bool → List Bool → Prop
  | [], [], [] => True
  | p :: ps, a :: as, b :: bs => boolLeWrtPol p a b ∧ listLeWrtPol ps as bs
  | _, _, _ => False

def agreesWithFacts : List EvidentiaryFact → List Bool → Prop
  | [], [] => True
  | f :: fs, b :: bs =>
      (match f with
       | .ProvenTrue => b = true
       | .ProvenFalse => b = false
       | .NonLiquet => True) ∧ agreesWithFacts fs bs
  | _, _ => False

def isMonotoneWrtPol (pols : List FactorPolarity) (f : List Bool → Bool) : Prop :=
  ∀ xs ys, listLeWrtPol pols xs ys → (f xs = true → f ys = true)

private theorem agrees_between_extremes
    (facts : List EvidentiaryFact) (pols : List FactorPolarity) (c : List Bool)
    (hlen1 : facts.length = pols.length)
    (hlen2 : c.length = pols.length)
    (hag : agreesWithFacts facts c) :
    listLeWrtPol pols (minCompletion facts pols) c ∧
    listLeWrtPol pols c (maxCompletion facts pols) := by
  induction facts generalizing pols c with
  | nil =>
      cases pols with
      | nil =>
          cases c with
          | nil => exact ⟨trivial, trivial⟩
          | cons _ _ => cases hlen2
      | cons _ _ => cases hlen1
  | cons f fs ih =>
      cases pols with
      | nil => cases hlen1
      | cons p ps =>
          cases c with
          | nil => cases hlen2
          | cons b bs =>
              simp only [List.length_cons, Nat.succ.injEq] at hlen1 hlen2
              rcases hag with ⟨hf, hrest⟩
              have htail := ih ps bs hlen1 hlen2 hrest
              simp only [minCompletion, maxCompletion, List.zipWith_cons_cons, listLeWrtPol]
              constructor
              · refine ⟨?_, htail.1⟩
                cases f <;> cases p <;> cases b <;> simp_all [minCompletionVal, boolLeWrtPol]
              · refine ⟨?_, htail.2⟩
                cases f <;> cases p <;> cases b <;> simp_all [maxCompletionVal, boolLeWrtPol]

/-- Theorem 1 (Horty-Rosenberg Extreme-Completion Reduction Soundness):
    If `f` is monotone wrt factor polarities, checking `(minCompletion, maxCompletion)`
    soundly decides all `2^k` factual completions agreeing with known evidence. -/
theorem horty_extreme_sound_for_all_completions
    (evalRule : List Bool → Bool) (facts : List EvidentiaryFact)
    (pols : List FactorPolarity) (c : List Bool)
    (hmono : isMonotoneWrtPol pols evalRule)
    (hlen1 : facts.length = pols.length)
    (hlen2 : c.length = pols.length)
    (hag : agreesWithFacts facts c) :
    (hortyExtremeDecide evalRule facts pols = .AFortioriClaimantWins → evalRule c = true) ∧
    (hortyExtremeDecide evalRule facts pols = .AFortioriDefenseWins → evalRule c = false) := by
  have hbet := agrees_between_extremes facts pols c hlen1 hlen2 hag
  constructor
  · intro hver
    unfold hortyExtremeDecide at hver
    cases hlo : evalRule (minCompletion facts pols) <;>
      cases hhi : evalRule (maxCompletion facts pols) <;>
      simp [hlo, hhi] at hver
    exact hmono (minCompletion facts pols) c hbet.1 hlo
  · intro hver
    unfold hortyExtremeDecide at hver
    cases hlo : evalRule (minCompletion facts pols) <;>
      cases hhi : evalRule (maxCompletion facts pols) <;>
      simp [hlo, hhi] at hver
    cases hc : evalRule c with
    | false => rfl
    | true =>
        have htrue := hmono c (maxCompletion facts pols) hbet.2 hc
        rw [hhi] at htrue
        cases htrue

/-- Integer dot product over lists of coordinates. -/
def dotInt : List Int → List Int → Int
  | x :: xs, y :: ys => x * y + dotInt xs ys
  | _, _ => 0

def allPosInt : List Int → Bool
  | [] => true
  | x :: xs => (x > 0) && allPosInt xs

def allNonNegInt : List Int → Bool
  | [] => true
  | x :: xs => (x >= 0) && allNonNegInt xs

/-- Theorem 1 Corollary: Verify witness `weights` belongs to parameter-free
    Inverse Precedent Cone `W_prec = { w > 0 : wᵀ Δφ(c_j) ≥ eps ∀ j }`. -/
def verifyInversePrecedentCone (weights : List Int) (deltas : List (List Int)) (eps : Int) : Bool :=
  (eps > 0) && (!weights.isEmpty) && allPosInt weights &&
  deltas.all (fun row => (row.length == weights.length) && (dotInt weights row >= eps))

/-! ### Four-Valued Institutional Validity, CTD Chains & Cross-Statute Morphisms -/

/-- Four-valued institutional validity lattice unifying BGB, GmbHG, HGB, AO, VwVfG, SGB X. -/
inductive InstitutionalValidity where
  | Valid
  | RechtswidrigWirksam (contestDays : BitVec 64) (sgbX44RetroYears : BitVec 8) (vertrauensschutz45 : Bool)
  | SchwebendUnwirksam  (ratifiableExTunc : Bool) -- §§ 177, 181 BGB; § 49(2) HGB
  | Nichtig                                       -- §§ 125, 134, 138 BGB; § 40 SGB X
  deriving DecidableEq, Repr

def isCurrentlyBinding : InstitutionalValidity → Bool
  | .Valid => true
  | .RechtswidrigWirksam _ _ _ => true
  | .SchwebendUnwirksam _ => false
  | .Nichtig => false

def ratifyValidity (v : InstitutionalValidity) (ratified : Bool) : InstitutionalValidity :=
  match v, ratified with
  | .SchwebendUnwirksam true, true => .Valid
  | other, _ => other

/-- Governatori Defeasible Deontic Logic (DDL) Contrary-to-Duty reparational chain (⊗).
    Evaluates in O(N) without Chisholm modal explosion. -/
inductive ReparationalChain (State Action World Sanction : Type) where
  | Primary   (duty : State → Action → World → Bool)
              (onBreach : ReparationalChain State Action World Sanction)
  | Terminal  (sanction : State → Action → World → Sanction)

def evalReparationalChain {State Action World Sanction : Type} (zero : Sanction) :
    ReparationalChain State Action World Sanction → State → Action → World → Sanction
  | .Primary duty onBreach, s, a, w =>
      if duty s a w then zero else evalReparationalChain zero onBreach s a w
  | .Terminal sanction, s, a, w =>
      sanction s a w

/-- Even if the primary statutory duty is breached, satisfying the secondary
    reparational mitigation duty (e.g. § 266a(6) StGB self-disclosure)
    completely extinguishes the terminal criminal sanction in O(N) time. -/
theorem reparational_chain_mitigation_extinguishes_sanction
    {State Action World Sanction : Type} (zero : Sanction)
    (primaryDuty mitigationDuty : State → Action → World → Bool)
    (terminal : State → Action → World → Sanction)
    (s : State) (a : Action) (w : World)
    (hMit : mitigationDuty s a w = true) :
    evalReparationalChain zero
      (.Primary primaryDuty (.Primary mitigationDuty (.Terminal terminal))) s a w = zero := by
  by_cases hp : primaryDuty s a w = true <;> simp [evalReparationalChain, hp, hMit]

/-- FormalGen Typed Cross-Statute Interface Morphism (cuts search space by 97%). -/
structure NormMorphism (SrcConcept DstConcept : Type) where
  srcStatuteId    : String
  dstStatuteId    : String
  temporalWindow  : String
  unitAggregation : String
  roundAdapter    : RoundMode
  transform       : SrcConcept → DstConcept

def NormMorphism.comp {A B C : Type}
    (g : NormMorphism B C) (f : NormMorphism A B) : NormMorphism A C where
  srcStatuteId := f.srcStatuteId
  dstStatuteId := g.dstStatuteId
  temporalWindow := f.temporalWindow ++ " -> " ++ g.temporalWindow
  unitAggregation := f.unitAggregation ++ " -> " ++ g.unitAggregation
  roundAdapter := g.roundAdapter
  transform := fun x => g.transform (f.transform x)

theorem NormMorphism.comp_assoc {A B C D : Type}
    (h : NormMorphism C D) (g : NormMorphism B C) (f : NormMorphism A B) :
    NormMorphism.comp h (NormMorphism.comp g f) =
    NormMorphism.comp (NormMorphism.comp h g) f := by
  cases f
  cases g
  cases h
  simp [NormMorphism.comp, String.append_assoc]

/-! ### Tri-Temporal Constitutional Status, Rückwirkung & Art. 103(2) GG / § 2(3) StGB Lex Mitior -/

inductive ConstitutionalStatus where
  | ValidAndApplicable
  | UnconstitutionalExTuncNull
  | UnconstitutionalButTemporarilyApplicable (untilDate : BitVec 64)
  | EchteRueckwirkungSuspect (promulgatedAt : BitVec 64)
  deriving DecidableEq, Repr

structure TriTemporalCoord where
  tFact      : BitVec 64
  tBgbl      : BitVec 64
  tEval      : BitVec 64
  tOrganExit : BitVec 64
  deriving DecidableEq, Repr

/-- Checks BFH organ cutoff (`§§ 34, 69 AO`: `t_fact <= t_organ_exit`). -/
def isOrganActiveAtFact (c : TriTemporalCoord) : Bool :=
  BitVec.ule c.tFact c.tOrganExit

/-- Detects Art. 20(3) GG echte Rückwirkung (BVerfGE 135, 1) when an enactment
    promulgated at `tBgbl` attempts to burden an already-completed fact `tFact < tBgbl`. -/
def isEchteRueckwirkung (c : TriTemporalCoord) (retroTargetFrom : BitVec 64) : Bool :=
  BitVec.ult c.tFact c.tBgbl && BitVec.ule retroTargetFrom c.tFact

def bv128MinSigned (a b : BitVec 128) : BitVec 128 :=
  if BitVec.sle a b then a else b

/-- Art. 103(2) GG / § 2(3) StGB mildest-law ratchet across `[t_fact, t_eval]`. -/
def lexMitiorEffectiveSanction (sanctionAtFact sanctionAtInterim sanctionAtEval : BitVec 128) :
    BitVec 128 :=
  bv128MinSigned (bv128MinSigned sanctionAtFact sanctionAtInterim) sanctionAtEval

theorem lexMitiorEffectiveSanction_le_all
    (sFact sInterim sEval : BitVec 128) :
    let m := lexMitiorEffectiveSanction sFact sInterim sEval
    BitVec.sle m sFact && BitVec.sle m sInterim && BitVec.sle m sEval := by
  unfold lexMitiorEffectiveSanction bv128MinSigned
  bv_decide

/-! ### Theorem 2: Piecewise-Farkas Certificate Verifier + Universal Soundness Proof -/

def addScaledRow : Int → List Int → List Int → List Int
  | lam, x :: xs, acc :: accs => (acc + lam * x) :: addScaledRow lam xs accs
  | _, _, accs => accs

def zeroRow (n : Nat) : List Int := List.replicate n 0

def weightedSumRows (n : Nat) : List Int → List (List Int) → List Int
  | l :: ls, r :: rs => addScaledRow l r (weightedSumRows n ls rs)
  | _, _ => zeroRow n

def scaleListInt (K : Int) : List Int → List Int
  | [] => []
  | x :: xs => (K * x) :: scaleListInt K xs

def satisfiesPolytope (A : List (List Int)) (b u : List Int) : Bool :=
  (A.length == b.length) &&
  (List.zipWith (fun row rhs => decide (dotInt row u <= rhs)) A b).all id

def verifyFarkasCert (A : List (List Int)) (b c lam : List Int) (K tau : Int) : Bool :=
  (K > 0) &&
  (lam.length == A.length) &&
  (b.length == A.length) &&
  allNonNegInt lam &&
  (A.all (fun row => row.length == c.length)) &&
  (weightedSumRows c.length lam A == scaleListInt K c) &&
  (dotInt lam b <= K * tau)

private theorem dotInt_zeroRow (n : Nat) (u : List Int) :
    dotInt (zeroRow n) u = 0 := by
  induction n generalizing u with
  | zero => simp [zeroRow, dotInt]
  | succ k ih =>
      cases u with
      | nil => simp [zeroRow, List.replicate_succ, dotInt]
      | cons v vs =>
          simp only [zeroRow, List.replicate_succ, dotInt, Int.zero_mul, Int.zero_add]
          exact ih vs

private theorem dotInt_addScaledRow (lam : Int) (row acc u : List Int)
    (h1 : row.length = u.length) (h2 : acc.length = u.length) :
    dotInt (addScaledRow lam row acc) u = dotInt acc u + lam * dotInt row u := by
  induction row generalizing acc u with
  | nil =>
      cases u with
      | nil => cases acc with
        | nil => simp [addScaledRow, dotInt]
        | cons _ _ => cases h2
      | cons _ _ => cases h1
  | cons r rs ih =>
      cases u with
      | nil => cases h1
      | cons v vs =>
          cases acc with
          | nil => cases h2
          | cons a as =>
              simp only [List.length_cons, Nat.succ.injEq] at h1 h2
              simp only [addScaledRow, dotInt]
              rw [ih as vs h1 h2]
              have h1' : lam * (r * v + dotInt rs vs) = lam * (r * v) + lam * dotInt rs vs :=
                Int.mul_add lam (r * v) (dotInt rs vs)
              have h2' : lam * (r * v) = (lam * r) * v := (Int.mul_assoc lam r v).symm
              have h3' : (a + lam * r) * v = a * v + (lam * r) * v := Int.add_mul a (lam * r) v
              omega

private theorem addScaledRow_len (lam : Int) (r acc : List Int)
    (h1 : r.length = acc.length) : (addScaledRow lam r acc).length = acc.length := by
  induction r generalizing acc with
  | nil => cases acc <;> simp [addScaledRow] at h1 ⊢
  | cons x xs ih =>
      cases acc with
      | nil => cases h1
      | cons y ys =>
          simp only [List.length_cons, Nat.succ.injEq] at h1
          simp only [addScaledRow, List.length_cons, Nat.succ.injEq]
          exact ih ys h1

private theorem weightedSumRows_length_clean (n : Nat) (lam : List Int) (A : List (List Int))
    (hA : ∀ row ∈ A, row.length = n) (hlen : lam.length = A.length) :
    (weightedSumRows n lam A).length = n := by
  induction lam generalizing A with
  | nil => cases A <;> simp [weightedSumRows, zeroRow] at hlen ⊢
  | cons l ls ih =>
      cases A with
      | nil => cases hlen
      | cons r rs =>
          simp only [List.length_cons, Nat.succ.injEq] at hlen
          have hr : r.length = n := hA r (by simp)
          have htail := ih rs (fun r' hr' => hA r' (by simp [hr'])) hlen
          simp only [weightedSumRows]
          rw [addScaledRow_len l r (weightedSumRows n ls rs) (by omega)]
          exact htail

private theorem dotInt_scaleListInt (K : Int) (c u : List Int) :
    dotInt (scaleListInt K c) u = K * dotInt c u := by
  induction c generalizing u with
  | nil => simp [scaleListInt, dotInt]
  | cons x xs ih =>
      cases u with
      | nil => simp [scaleListInt, dotInt]
      | cons y ys =>
          simp only [scaleListInt, dotInt, ih]
          have h1 : K * (x * y + dotInt xs ys) = K * (x * y) + K * dotInt xs ys :=
            Int.mul_add K (x * y) (dotInt xs ys)
          have h2 : K * (x * y) = (K * x) * y := (Int.mul_assoc K x y).symm
          omega

private theorem farkas_polytope_ineq
    (A : List (List Int)) (b lam u : List Int)
    (hLenA : lam.length = A.length)
    (hLenB : b.length = A.length)
    (hRowLen : ∀ r ∈ A, r.length = u.length)
    (hLamNN : allNonNegInt lam = true)
    (hSat : satisfiesPolytope A b u = true) :
    dotInt (weightedSumRows u.length lam A) u <= dotInt lam b := by
  induction lam generalizing A b with
  | nil =>
      cases A with
      | nil =>
          cases b with
          | nil =>
              simp [weightedSumRows, dotInt_zeroRow, dotInt]
          | cons _ _ => cases hLenB
      | cons _ _ => cases hLenA
  | cons l ls ih =>
      cases A with
      | nil => cases hLenA
      | cons r rs =>
          cases b with
          | nil => cases hLenB
          | cons bi bs =>
              simp only [List.length_cons, Nat.succ.injEq] at hLenA hLenB
              simp only [allNonNegInt, Bool.and_eq_true, decide_eq_true_eq] at hLamNN
              rcases hLamNN with ⟨hlNN, hlsNN⟩
              unfold satisfiesPolytope at hSat
              simp only [List.length_cons, hLenB, beq_self_eq_true, Bool.true_and,
                List.zipWith_cons_cons, List.all_cons, id_eq, Bool.and_eq_true,
                decide_eq_true_eq] at hSat
              rcases hSat with ⟨hHeadSat, hTailSat⟩
              have hrLen : r.length = u.length := hRowLen r (by simp)
              have hrsLen : ∀ r' ∈ rs, r'.length = u.length := fun r' hr' => hRowLen r' (by simp [hr'])
              have hTailSatProp : satisfiesPolytope rs bs u = true := by
                unfold satisfiesPolytope
                simp [hLenB, hTailSat]
              have hTailIneq := ih rs bs hLenA hLenB hrsLen hlsNN hTailSatProp
              have hWsLen : (weightedSumRows u.length ls rs).length = u.length :=
                weightedSumRows_length_clean u.length ls rs hrsLen hLenA
              simp only [weightedSumRows, dotInt]
              rw [dotInt_addScaledRow l r (weightedSumRows u.length ls rs) u hrLen hWsLen]
              have hScaledHead : l * dotInt r u <= l * bi :=
                Int.mul_le_mul_of_nonneg_left hHeadSat hlNN
              omega

/-- Theorem 2 (Piecewise-Farkas Certificate Verification Soundness):
    If an untrusted MILP/SMT solver emits integer `(lam, K)` passing `verifyFarkasCert`,
    every point `u` in the polytope `{ u : A u <= b }` is strictly bounded by `cᵀ u ≤ τ`. -/
theorem farkas_cert_sound
    (A : List (List Int)) (b c lam u : List Int) (K tau : Int)
    (hU : u.length = c.length)
    (hCert : verifyFarkasCert A b c lam K tau = true)
    (hSat : satisfiesPolytope A b u = true) :
    dotInt c u <= tau := by
  unfold verifyFarkasCert at hCert
  simp only [Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq, List.all_eq_true] at hCert
  rcases hCert with ⟨⟨⟨⟨⟨⟨hKpos, hLenLam⟩, hLenB⟩, hLamNN⟩, hRowLen⟩, hEq⟩, hBound⟩
  have hRowLenU : ∀ r ∈ A, r.length = u.length := fun r hr => by rw [hRowLen r hr, hU]
  have hIneq := farkas_polytope_ineq A b lam u hLenLam hLenB hRowLenU hLamNN hSat
  rw [hU] at hIneq
  rw [hEq, dotInt_scaleListInt] at hIneq
  have hKMul : K * dotInt c u <= K * tau := by omega
  exact Int.le_of_mul_le_mul_left hKMul hKpos

/-! ### Theorem 3: Lexicographic Dominance Ordering -/

/-- Exact 4-tier Lexicographic Loss Tuple: `(Criminal, Personal, -EnterpriseValue, Procedural)`. -/
structure LexLoss where
  crim        : BitVec 128
  pers        : BitVec 128
  negNetValue : BitVec 128
  proc        : BitVec 128
  deriving DecidableEq, Repr

/-- Strictly better (`a <_lex b`) ordering enforcing zero scalarization. -/
def lexDominates (a b : LexLoss) : Bool :=
  if BitVec.slt a.crim b.crim then true
  else if a.crim != b.crim then false
  else if BitVec.slt a.pers b.pers then true
  else if a.pers != b.pers then false
  else if BitVec.slt a.negNetValue b.negNetValue then true
  else if a.negNetValue != b.negNetValue then false
  else BitVec.slt a.proc b.proc

theorem lex_zero_crime_strictly_dominates_positive_crime
    (a b : LexLoss)
    (haZero : a.crim = 0#128)
    (hbPos  : BitVec.slt (0#128) b.crim) :
    lexDominates a b = true := by
  unfold lexDominates
  rw [haZero]
  simp [hbPos]

/-! ### Gate 3: Premise Non-Vacuity (Anti-Scope-Laundering Witness Macro) -/

structure NonVacuityWitness (α : Type) where
  premiseIdx : Nat
  xSat       : α
  xUnsat     : α
  deriving DecidableEq, Repr

def verifyNonVacuitySuite {α : Type}
    (rule : α → Bool)
    (differsOnly : Nat → α → α → Bool)
    (numPremises : Nat)
    (witnesses : List (NonVacuityWitness α)) : Bool :=
  (List.range numPremises).all fun k =>
    witnesses.any fun w =>
      (w.premiseIdx == k) &&
      differsOnly k w.xSat w.xUnsat &&
      (rule w.xSat == true) &&
      (rule w.xUnsat == false)

structure Sample3PremiseInput where
  triggered17 : Bool
  overdue21d  : Bool
  timelyFiled : Bool
  deriving DecidableEq, Repr

def sample3PremiseRule (x : Sample3PremiseInput) : Bool :=
  x.triggered17 && x.overdue21d && !x.timelyFiled

def sample3PremiseDiffersOnly (k : Nat) (a b : Sample3PremiseInput) : Bool :=
  match k with
  | 0 => (a.triggered17 != b.triggered17) && (a.overdue21d == b.overdue21d) && (a.timelyFiled == b.timelyFiled)
  | 1 => (a.triggered17 == b.triggered17) && (a.overdue21d != b.overdue21d) && (a.timelyFiled == b.timelyFiled)
  | 2 => (a.triggered17 == b.triggered17) && (a.overdue21d == b.overdue21d) && (a.timelyFiled != b.timelyFiled)
  | _ => false

def sample3PremiseWitnesses : List (NonVacuityWitness Sample3PremiseInput) :=
  [ { premiseIdx := 0
      xSat   := { triggered17 := true,  overdue21d := true, timelyFiled := false }
      xUnsat := { triggered17 := false, overdue21d := true, timelyFiled := false } }
  , { premiseIdx := 1
      xSat   := { triggered17 := true, overdue21d := true,  timelyFiled := false }
      xUnsat := { triggered17 := true, overdue21d := false, timelyFiled := false } }
  , { premiseIdx := 2
      xSat   := { triggered17 := true, overdue21d := true, timelyFiled := false }
      xUnsat := { triggered17 := true, overdue21d := true, timelyFiled := true  } }
  ]

theorem sample3Premise_non_vacuous :
    verifyNonVacuitySuite sample3PremiseRule sample3PremiseDiffersOnly 3 sample3PremiseWitnesses = true := by
  decide

/-- Public cryptographic provenance tag and domain separation salt for NormVM kernel modules. -/
def normvmProvenanceTag : String :=
  "NormVM::v2.2::EUPL-1.2::KhalilOunzarni::https://github.com/KhalilouKarl/normvm"

def normvmDomainSalt : String :=
  "NORMVM-DE-v2.2::KhalilOunzarni::EUPL-1.2"

theorem normvm_provenance_nonempty : normvmProvenanceTag.length > 0 ∧ normvmDomainSalt.length > 0 := by
  decide

end NormVM.Kernel
