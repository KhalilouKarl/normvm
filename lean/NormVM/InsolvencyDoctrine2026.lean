-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

import NormVM.NormIR
import NormVM.StaRUGCramDown2026

namespace NormVM.InsolvencyDoctrine2026

open NormVM.Kernel
open NormVM.StaRUG2026

/-!
# NormVM 2.1 Sprint 2 — Insolvency Doctrine, BGHZ 163/18, § 15b(8) Patch & ErbStG § 13c vs § 28a
Composes strictly on `NormVM.Kernel` (`YmdDate`, `sgb4Sec23DueDay`, `ReparationalChain`,
`InstitutionalValidity`, `TriTemporalCoord`, `LexLoss`, `lexDominates`, `ScaledInt`).
Zero proof holes, zero floating-point arithmetic, zero unverified evaluation escapes, and zero custom axioms.
-/

def nonnegDivInt (val d : Int) : Int :=
  if val <= 0 || d <= 0 then 0 else val / d

/-! ## Component (a): 3-Zone BGHZ 163, 134 (IX ZR 123/04) Illiquidity Envelope -/

inductive Bghz163Zone where
  | Zone1Zahlungsstockung
  | Zone2ContestedAktiva2Envelope
  | Zone3Zahlungsunfaehig17
  deriving DecidableEq, Repr

def bghz163ZoneCode : Bghz163Zone → Nat
  | .Zone1Zahlungsstockung => 0
  | .Zone2ContestedAktiva2Envelope => 1
  | .Zone3Zahlungsunfaehig17 => 2

def evalBghz163Zone (gapBps durationDays aktiva2LowerBps aktiva2UpperBps : Int) : Bghz163Zone :=
  if durationDays <= 21 then
    .Zone1Zahlungsstockung
  else
    let (effLo, effHi) :=
      if aktiva2LowerBps == 0 && aktiva2UpperBps == 0 then
        (gapBps, gapBps)
      else
        (min aktiva2LowerBps aktiva2UpperBps, max aktiva2LowerBps aktiva2UpperBps)
    if effHi < 1000 then
      .Zone1Zahlungsstockung
    else if effLo < 1000 then
      .Zone2ContestedAktiva2Envelope
    else
      .Zone3Zahlungsunfaehig17

theorem bghz163_zone1_within_21_days
    (gapBps durationDays aLo aHi : Int)
    (hDays : durationDays <= 21) :
    evalBghz163Zone gapBps durationDays aLo aHi = .Zone1Zahlungsstockung := by
  unfold evalBghz163Zone
  simp [hDays]

theorem bghz163_zone2_crossing_1000_contested
    (gapBps durationDays aLo aHi : Int)
    (hDays : durationDays > 21)
    (hLo : aLo < 1000)
    (hHi : 1000 <= aHi) :
    evalBghz163Zone gapBps durationDays aLo aHi = .Zone2ContestedAktiva2Envelope := by
  unfold evalBghz163Zone
  have hDaysFalse : ¬(durationDays <= 21) := by omega
  have hNotBothZero : (aLo == 0 && aHi == 0) = false := by
    cases h1 : (aLo == 0) <;> cases h2 : (aHi == 0) <;> simp_all <;> omega
  have hMin : min aLo aHi = aLo := by omega
  have hMax : max aLo aHi = aHi := by omega
  simp [hDaysFalse, hNotBothZero, hMin, hMax, hLo]
  omega

theorem bghz163_zone3_strict_above_1000
    (gapBps durationDays aLo aHi : Int)
    (hDays : durationDays > 21)
    (hLo : 1000 <= aLo)
    (hOrd : aLo <= aHi) :
    evalBghz163Zone gapBps durationDays aLo aHi = .Zone3Zahlungsunfaehig17 := by
  unfold evalBghz163Zone
  have hDaysFalse : ¬(durationDays <= 21) := by omega
  have hNotBothZero : (aLo == 0 && aHi == 0) = false := by
    cases h1 : (aLo == 0) <;> cases h2 : (aHi == 0) <;> simp_all <;> omega
  have hMin : min aLo aHi = aLo := by omega
  have hMax : max aLo aHi = aHi := by omega
  simp [hDaysFalse, hNotBothZero, hMin, hMax]
  split
  · omega
  · split
    · omega
    · rfl

/-! ## Component (b): Corrected § 15b(8) InsO × § 266a StGB × § 23(1) SGB IV × §§ 34, 69, 191 AO
     + OLG Hamm vs LG Karlsruhe (§ 15b(4) S. 2) + BGH II ZR 63/25 + BFH Organ Cutoff -/

inductive InsoRegime where
  | GmbHG64aF
  | InsO15b
  deriving DecidableEq, Repr

def insoRegimeCode : InsoRegime → Nat
  | .GmbHG64aF => 0
  | .InsO15b => 1

structure InsoDoctrineInput where
  gapBps                     : Int
  durationDays               : Int
  aktiva2LowerBps            : Int
  aktiva2UpperBps            : Int
  factYear                   : Nat
  factMonth                  : Nat
  factDay                    : Nat
  holidayMask                : BitVec 32
  tFact                      : Nat
  tBgbl                      : Nat
  tEval                      : Nat
  tOrganExit                 : Nat
  timely15aFiling            : Bool
  insolvencyRefusedFault     : Bool
  sgb4PaidOnTime             : Bool
  selfDisclosure266a6S1      : Bool
  gracePayment266a6S2        : Bool
  employeeSvWithheldCents    : Int
  svPaidAfterTrigger         : Bool
  taxWithheldCents           : Int
  taxPaidAfterTrigger        : Bool
  grossOutflowsCents         : Int
  estateInflowsCents         : Int
  includeSocialSecurityIn15b8 : Bool
  aoBasisSwapped71           : Bool
  criminalSanctionCents      : Int
  deriving DecidableEq, Repr

structure InsoDoctrineOutput where
  bghz163Zone                : Bghz163Zone
  sgb4DueYmd                 : Nat
  sgb4DuePassed              : Bool
  regime                     : InsoRegime
  organActiveAtFact          : Bool
  stgb266aCtdSanctionCents   : Int
  stgb266aCriminalExposed    : Bool
  tax15b8Shielded            : Bool
  sv15b8Shielded             : Bool
  ao34_69TaxLiabilityCents   : Int
  hammCents                  : Int
  karlsruheCents             : Int
  sv15b4LiabilityCents       : Int
  ao191Validity              : InstitutionalValidity
  timelyDoubleBindActive     : Bool
  deriving DecidableEq, Repr

def evalInsoDoctrine2026 (inp : InsoDoctrineInput) : InsoDoctrineOutput :=
  let zone := evalBghz163Zone inp.gapBps inp.durationDays inp.aktiva2LowerBps inp.aktiva2UpperBps
  let dueOpt := sgb4Sec23DueDay inp.factYear inp.factMonth inp.holidayMask
  let dueYmd := match dueOpt with
    | some d => d.year * 10000 + d.month * 100 + d.day
    | none => 0
  let duePassed := match dueOpt with
    | some d => inp.factDay >= d.day
    | none => false
  let reg : InsoRegime := if inp.tFact < 20210101 then .GmbHG64aF else .InsO15b
  let coord : TriTemporalCoord :=
    { tFact := BitVec.ofNat 64 inp.tFact
      tBgbl := BitVec.ofNat 64 inp.tBgbl
      tEval := BitVec.ofNat 64 inp.tEval
      tOrganExit := BitVec.ofNat 64 inp.tOrganExit }
  let orgActive := isOrganActiveAtFact coord
  let svWithheld := max 0 inp.employeeSvWithheldCents
  let taxWithheld := max 0 inp.taxWithheldCents
  let grossOut := max 0 inp.grossOutflowsCents
  let estateIn := max 0 inp.estateInflowsCents
  let crimPenalty := max 0 inp.criminalSanctionCents
  let primaryPaySgb4Ok := (svWithheld <= 0) || !duePassed || inp.sgb4PaidOnTime
  let chain : ReparationalChain Unit Unit Unit Int :=
    .Primary (fun _ _ _ => primaryPaySgb4Ok)
      (.Primary (fun _ _ _ => inp.selfDisclosure266a6S1)
        (.Primary (fun _ _ _ => inp.gracePayment266a6S2)
          (.Terminal (fun _ _ _ => if svWithheld > 0 then crimPenalty else 0))))
  let ctdSanction := evalReparationalChain 0 chain () () ()
  let crimExposed := ctdSanction > 0
  let inso15b8Win := (reg == .InsO15b) && inp.timely15aFiling && !inp.insolvencyRefusedFault
  let taxShield := inso15b8Win
  let svShield := inso15b8Win && inp.includeSocialSecurityIn15b8
  let insTrig := zone != .Zone1Zahlungsstockung
  let aoTaxLiab :=
    if !orgActive || taxShield then 0
    else if !inp.taxPaidAfterTrigger then taxWithheld
    else 0
  let hamm := if !insTrig then 0 else max 0 (grossOut - estateIn)
  let karl := if !insTrig then 0 else grossOut
  let svLiab := if !insTrig || svShield || !inp.svPaidAfterTrigger then 0 else svWithheld
  let aoVal : InstitutionalValidity :=
    if inp.aoBasisSwapped71 then .RechtswidrigWirksam (30#64) (0#8) false else .Valid
  let dblBind :=
    insTrig && (reg == .InsO15b) && inp.timely15aFiling && !inp.insolvencyRefusedFault &&
    duePassed && !inp.sgb4PaidOnTime && (svWithheld > 0) && !svShield
  { bghz163Zone := zone
    sgb4DueYmd := dueYmd
    sgb4DuePassed := duePassed
    regime := reg
    organActiveAtFact := orgActive
    stgb266aCtdSanctionCents := ctdSanction
    stgb266aCriminalExposed := crimExposed
    tax15b8Shielded := taxShield
    sv15b8Shielded := svShield
    ao34_69TaxLiabilityCents := aoTaxLiab
    hammCents := hamm
    karlsruheCents := karl
    sv15b4LiabilityCents := svLiab
    ao191Validity := aoVal
    timelyDoubleBindActive := dblBind }

theorem inso_doctrine_ctd_mitigation_extinguishes_266a
    (inp : InsoDoctrineInput)
    (hMit : inp.selfDisclosure266a6S1 = true ∨ inp.gracePayment266a6S2 = true) :
    (evalInsoDoctrine2026 inp).stgb266aCtdSanctionCents = 0 ∧
    (evalInsoDoctrine2026 inp).stgb266aCriminalExposed = false := by
  unfold evalInsoDoctrine2026
  dsimp only
  cases hSd : inp.selfDisclosure266a6S1 <;> cases hGr : inp.gracePayment266a6S2
  · simp [hSd, hGr] at hMit
  · simp [evalReparationalChain, hSd, hGr]
  · simp [evalReparationalChain, hSd, hGr]
  · simp [evalReparationalChain, hSd, hGr]

theorem inso_doctrine_bgh_ii_zr_63_25_cutoff (inp : InsoDoctrineInput) :
    (inp.tFact < 20210101 → (evalInsoDoctrine2026 inp).regime = .GmbHG64aF) ∧
    (20210101 <= inp.tFact → (evalInsoDoctrine2026 inp).regime = .InsO15b) := by
  constructor
  · intro hlt
    unfold evalInsoDoctrine2026
    simp [hlt]
  · intro hge
    unfold evalInsoDoctrine2026
    have hnot : ¬(inp.tFact < 20210101) := by omega
    simp [hnot]

theorem inso_doctrine_bfh_organ_cutoff_zeroes_ao
    (inp : InsoDoctrineInput)
    (hLt64 : inp.tFact < 2 ^ 64)
    (hLtExit64 : inp.tOrganExit < 2 ^ 64)
    (hAfter : inp.tOrganExit < inp.tFact) :
    (evalInsoDoctrine2026 inp).organActiveAtFact = false ∧
    (evalInsoDoctrine2026 inp).ao34_69TaxLiabilityCents = 0 := by
  have hOrgFalse : isOrganActiveAtFact
      { tFact := BitVec.ofNat 64 inp.tFact
        tBgbl := BitVec.ofNat 64 inp.tBgbl
        tEval := BitVec.ofNat 64 inp.tEval
        tOrganExit := BitVec.ofNat 64 inp.tOrganExit } = false := by
    unfold isOrganActiveAtFact
    simp only [BitVec.ule, BitVec.toNat_ofNat, Nat.mod_eq_of_lt hLt64, Nat.mod_eq_of_lt hLtExit64,
      decide_eq_false_iff_not]
    omega
  unfold evalInsoDoctrine2026
  dsimp only
  rw [hOrgFalse]
  simp

theorem inso_doctrine_ao191_swap_rechtswidrig_wirksam
    (inp : InsoDoctrineInput)
    (hSwap : inp.aoBasisSwapped71 = true) :
    (evalInsoDoctrine2026 inp).ao191Validity = .RechtswidrigWirksam (30#64) (0#8) false ∧
    isCurrentlyBinding (evalInsoDoctrine2026 inp).ao191Validity = true := by
  unfold evalInsoDoctrine2026
  simp [hSwap, isCurrentlyBinding]

theorem inso_doctrine_karlsruhe_ge_hamm (inp : InsoDoctrineInput) :
    (evalInsoDoctrine2026 inp).hammCents <= (evalInsoDoctrine2026 inp).karlsruheCents := by
  unfold evalInsoDoctrine2026
  dsimp only
  split <;> omega

/-! ## Component (c): 4-Word § 15b Abs. 8 S. 1 InsO Patch Verifier -/

structure Patch15b8Input where
  timely15aFiling            : Bool
  insolvencyRefusedFault     : Bool
  insolvencyTriggered        : Bool
  svWithheldCents            : Int
  paySv                      : Bool
  taxWithheldCents           : Int
  payTax                     : Bool
  generalOutflowsCents       : Int
  payGeneral                 : Bool
  selfDisclosure266a6S1      : Bool
  gracePayment266a6S2        : Bool
  includeSocialSecurityIn15b8 : Bool
  deriving DecidableEq, Repr

structure Patch15b8Output where
  taxShielded              : Bool
  svShielded               : Bool
  taxLiability15bCents     : Int
  svLiability15bCents      : Int
  generalLiability15bCents : Int
  totalCivilLiabilityCents : Int
  criminal266aExposed      : Bool
  timelyDoubleBindActive   : Bool
  safeTimelyExitExists     : Bool
  deriving DecidableEq, Repr

def evalInso15b8WithPatch (inp : Patch15b8Input) : Patch15b8Output :=
  let taxSh := inp.timely15aFiling && !inp.insolvencyRefusedFault
  let svSh := inp.timely15aFiling && !inp.insolvencyRefusedFault && inp.includeSocialSecurityIn15b8
  let sv := max 0 inp.svWithheldCents
  let tx := max 0 inp.taxWithheldCents
  let gen := max 0 inp.generalOutflowsCents
  let taxLiab := if !inp.insolvencyTriggered || !inp.payTax || taxSh then 0 else tx
  let svLiab := if !inp.insolvencyTriggered || !inp.paySv || svSh then 0 else sv
  let genLiab := if !inp.insolvencyTriggered || !inp.payGeneral then 0 else gen
  let totLiab := taxLiab + svLiab + genLiab
  let crimExp := (sv > 0) && !inp.paySv && !inp.selfDisclosure266a6S1 && !inp.gracePayment266a6S2
  let dblBind := inp.insolvencyTriggered && inp.timely15aFiling && !inp.insolvencyRefusedFault && (sv > 0) && !svSh
  let safeExit := !inp.insolvencyTriggered || (sv <= 0) || svSh || inp.selfDisclosure266a6S1 || inp.gracePayment266a6S2
  { taxShielded := taxSh
    svShielded := svSh
    taxLiability15bCents := taxLiab
    svLiability15bCents := svLiab
    generalLiability15bCents := genLiab
    totalCivilLiabilityCents := totLiab
    criminal266aExposed := crimExp
    timelyDoubleBindActive := dblBind
    safeTimelyExitExists := safeExit }

theorem patch_15b8_eliminates_timely_double_bind
    (inp : Patch15b8Input)
    (hTimely : inp.timely15aFiling = true)
    (hNoFault : inp.insolvencyRefusedFault = false) :
    let res := evalInso15b8WithPatch { inp with includeSocialSecurityIn15b8 := true }
    res.svShielded = true ∧
    res.svLiability15bCents = 0 ∧
    res.timelyDoubleBindActive = false ∧
    res.safeTimelyExitExists = true := by
  unfold evalInso15b8WithPatch
  simp [hTimely, hNoFault]

theorem patch_15b8_zero_late_or_fault_regression
    (inp : Patch15b8Input)
    (hNotEligible : inp.timely15aFiling = false ∨ inp.insolvencyRefusedFault = true) :
    evalInso15b8WithPatch { inp with includeSocialSecurityIn15b8 := true } =
    evalInso15b8WithPatch { inp with includeSocialSecurityIn15b8 := false } := by
  rcases hNotEligible with hLate | hFault
  · unfold evalInso15b8WithPatch
    simp [hLate]
  · unfold evalInso15b8WithPatch
    simp [hFault]

theorem patch_15b8_preserves_general_and_tax_and_criminal
    (inp : Patch15b8Input) :
    let rTrue := evalInso15b8WithPatch { inp with includeSocialSecurityIn15b8 := true }
    let rFalse := evalInso15b8WithPatch { inp with includeSocialSecurityIn15b8 := false }
    rTrue.taxLiability15bCents = rFalse.taxLiability15bCents ∧
    rTrue.generalLiability15bCents = rFalse.generalLiability15bCents ∧
    rTrue.criminal266aExposed = rFalse.criminal266aExposed := by
  unfold evalInso15b8WithPatch
  simp

/-! ## Component (d): Corporate Validity & BGHZ 18, 205 (§ 47(4) GmbHG × UmwG) -/

structure CorporateValidityBghz18Input where
  violatesBgb181                  : Bool
  violatesHgb49_2ProkuraRealEstate : Bool
  exceedsGmbhg37_2InternalCap     : Bool
  ratifiedExPost                  : Bool
  isUmwgMerger                    : Bool
  isSelfDealOrDischarge           : Bool
  totalYes                        : Nat
  totalShares                     : Nat
  conflictedYes                   : Nat
  conflictedShares                : Nat
  deriving DecidableEq, Repr

structure CorporateValidityBghz18Output where
  rawValidity        : InstitutionalValidity
  effectiveValidity  : InstitutionalValidity
  currentlyBinding   : Bool
  ratifiableExTunc   : Bool
  effYes             : Nat
  effDenom           : Nat
  majorityOver50     : Bool
  supermajority75    : Bool
  deriving DecidableEq, Repr

def validityCode : InstitutionalValidity → Nat
  | .Valid => 0
  | .RechtswidrigWirksam _ _ _ => 1
  | .SchwebendUnwirksam _ => 2
  | .Nichtig => 3

def evalCorporateValidityBghz18 (inp : CorporateValidityBghz18Input) : CorporateValidityBghz18Output :=
  let rawVal : InstitutionalValidity :=
    if inp.violatesBgb181 || inp.violatesHgb49_2ProkuraRealEstate then
      .SchwebendUnwirksam true
    else if inp.exceedsGmbhg37_2InternalCap then
      .RechtswidrigWirksam (0#64) (0#8) false
    else
      .Valid
  let effVal := ratifyValidity rawVal inp.ratifiedExPost
  let ratifiable := match rawVal with
    | .SchwebendUnwirksam r => r
    | _ => false
  let effYes :=
    if inp.isUmwgMerger then inp.totalYes
    else if inp.isSelfDealOrDischarge then inp.totalYes - min inp.totalYes inp.conflictedYes
    else inp.totalYes
  let effDenom :=
    if inp.isUmwgMerger then inp.totalShares
    else if inp.isSelfDealOrDischarge then inp.totalShares - min inp.totalShares inp.conflictedShares
    else inp.totalShares
  let maj50 := (effDenom > 0) && (effYes * 2 > effDenom)
  let sup75 := (effDenom > 0) && (effYes * 4 >= effDenom * 3)
  { rawValidity := rawVal
    effectiveValidity := effVal
    currentlyBinding := isCurrentlyBinding effVal
    ratifiableExTunc := ratifiable
    effYes := effYes
    effDenom := effDenom
    majorityOver50 := maj50
    supermajority75 := sup75 }

theorem bghz18_205_umwg_preserves_majority_vote
    (inp : CorporateValidityBghz18Input)
    (hUmwg : inp.isUmwgMerger = true) :
    (evalCorporateValidityBghz18 inp).effYes = inp.totalYes ∧
    (evalCorporateValidityBghz18 inp).effDenom = inp.totalShares ∧
    ((inp.totalShares > 0 ∧ inp.totalYes * 2 > inp.totalShares) →
      (evalCorporateValidityBghz18 inp).majorityOver50 = true) ∧
    ((inp.totalShares > 0 ∧ inp.totalYes * 4 >= inp.totalShares * 3) →
      (evalCorporateValidityBghz18 inp).supermajority75 = true) := by
  unfold evalCorporateValidityBghz18
  simp [hUmwg]

theorem corporate_validity_181_49_2_ratifiable_vs_37_2_binding
    (inp : CorporateValidityBghz18Input) :
    ((inp.violatesBgb181 = true ∨ inp.violatesHgb49_2ProkuraRealEstate = true) →
      (evalCorporateValidityBghz18 inp).rawValidity = .SchwebendUnwirksam true ∧
      (inp.ratifiedExPost = true → (evalCorporateValidityBghz18 inp).effectiveValidity = .Valid) ∧
      (inp.ratifiedExPost = false → (evalCorporateValidityBghz18 inp).currentlyBinding = false)) ∧
    ((inp.violatesBgb181 = false ∧ inp.violatesHgb49_2ProkuraRealEstate = false ∧ inp.exceedsGmbhg37_2InternalCap = true) →
      (evalCorporateValidityBghz18 inp).rawValidity = .RechtswidrigWirksam (0#64) (0#8) false ∧
      (evalCorporateValidityBghz18 inp).currentlyBinding = true) := by
  constructor
  · intro hSch
    unfold evalCorporateValidityBghz18
    have hOr : (inp.violatesBgb181 || inp.violatesHgb49_2ProkuraRealEstate) = true := by
      rcases hSch with h | h <;> simp [h]
    cases hRat : inp.ratifiedExPost <;> simp [hOr, hRat, ratifyValidity, isCurrentlyBinding]
  · rintro ⟨h1, h2, h3⟩
    unfold evalCorporateValidityBghz18
    simp [h1, h2, h3, ratifyValidity, isCurrentlyBinding]

/-! ## Component (e): ErbStG § 13c vs § 28a Elective Trade-Off -/

inductive ErbStgElection where
  | Elect13cRegel
  | Elect13cOption
  | Elect28aErlass
  deriving DecidableEq, Repr

def erbstgElectionCode : ErbStgElection → Nat
  | .Elect13cRegel => 0
  | .Elect13cOption => 1
  | .Elect28aErlass => 2

structure ErbStg13c28aInput where
  favoredBusinessCents       : Int
  nonFavoredInheritedCents   : Int
  existingPrivateWealthCents : Int
  steuerklasse               : Int
  personalExemptionCents     : Int
  option20Eligible           : Bool
  deriving DecidableEq, Repr

structure ErbStg13c28aOutput where
  unmitigatedTaxCents                    : Int
  regel13cTaxCents                       : Int
  option13cTaxCents                      : Int
  erlass28aPayableCents                  : Int
  erlass28aRemittedCents                 : Int
  maxPrivateWealthFor28aDominationCents  : Int
  optimalElection                        : ErbStgElection
  optimalTaxCents                        : Int
  deriving DecidableEq, Repr

private def erbstgTarifBracket28a (net stkl : Int) : Int × Int × Int × Int :=
  let (r0, r1, r2, r3, r4, r5, r6) :=
    if stkl <= 1 then (7, 11, 15, 19, 23, 27, 30)
    else if stkl == 2 then (15, 20, 25, 30, 35, 40, 43)
    else (30, 30, 30, 30, 50, 50, 50)
  if net <= 7500000 then (r0, 0, 0, 0)
  else if net <= 30000000 then (r1, 7500000, r0, 1)
  else if net <= 60000000 then (r2, 30000000, r1, 1)
  else if net <= 600000000 then (r3, 60000000, r2, 1)
  else if net <= 1300000000 then (r4, 600000000, r3, 1)
  else if net <= 2600000000 then (r5, 1300000000, r4, 1)
  else (r6, 2600000000, r5, 1)

def erbstgTarifTaxExact (net stkl : Int) : Int :=
  if net <= 0 then 0
  else
    let (rate, bPrev, rPrev, hasPrev) := erbstgTarifBracket28a net stkl
    let tRaw := nonnegDivInt (net * rate) 100
    if hasPrev == 0 then tRaw
    else
      let tPrev := nonnegDivInt (bPrev * rPrev) 100
      let capPct := if rate <= 30 then 50 else 75
      let tCapped := tPrev + nonnegDivInt ((net - bPrev) * capPct) 100
      min tRaw tCapped

def erbstgFloor100Euro (cents : Int) : Int :=
  if cents <= 0 then 0 else nonnegDivInt cents 10000 * 10000

private def compute13cTax (fav nonFav exemption stkl : Int) (isOption : Bool) : Int :=
  if fav <= 0 then
    erbstgTarifTaxExact (erbstgFloor100Euro (max 0 (nonFav - exemption))) stkl
  else
    let baseRateBps : Int := if isOption then 10000 else 8500
    let (exemptAbs1, abzug) :=
      if fav <= 2600000000 then
        let ex1 := nonnegDivInt (fav * baseRateBps) 10000
        let after1 := fav - ex1
        let abz :=
          if after1 <= 15000000 then after1
          else max 0 (15000000 - nonnegDivInt ((after1 - 15000000) * 50) 100)
        (ex1, abz)
      else
        let steps := nonnegDivInt (fav - 2600000000) 75000000
        let vBps :=
          if isOption && fav >= 9000000000 then 0
          else max 0 (baseRateBps - steps * 100)
        (nonnegDivInt (fav * vBps) 10000, 0)
    let taxableFav := max 0 (fav - exemptAbs1 - abzug)
    let taxableNet := erbstgFloor100Euro (max 0 (taxableFav + nonFav - exemption))
    erbstgTarifTaxExact taxableNet stkl

def evalErbStg13cVs28a (inp : ErbStg13c28aInput) : ErbStg13c28aOutput :=
  let fav := max 0 inp.favoredBusinessCents
  let nonFav := max 0 inp.nonFavoredInheritedCents
  let priv := max 0 inp.existingPrivateWealthCents
  let stkl := max 1 (min 3 inp.steuerklasse)
  let exemption := max 0 inp.personalExemptionCents
  let unmitTax := erbstgTarifTaxExact (erbstgFloor100Euro (max 0 (fav + nonFav - exemption))) stkl
  let regelTax := compute13cTax fav nonFav exemption stkl false
  let optionTax :=
    if inp.option20Eligible then compute13cTax fav nonFav exemption stkl true
    else unmitTax
  let eligible28a := fav > 2600000000
  let avail50 := nonnegDivInt (nonFav + priv) 2
  let pay28a := if eligible28a then min unmitTax avail50 else unmitTax
  let rem28a := max 0 (unmitTax - pay28a)
  let best13c := min regelTax optionTax
  let maxPriv28a :=
    if eligible28a then max 0 (2 * best13c - nonFav) else 0
  let totalGross := fav + nonFav
  let lossRegel : LexLoss :=
    { crim := 0#128
      pers := BitVec.ofInt 128 regelTax
      negNetValue := BitVec.ofInt 128 (regelTax - totalGross)
      proc := 0#128 }
  let lossOption : LexLoss :=
    { crim := 0#128
      pers := BitVec.ofInt 128 optionTax
      negNetValue := BitVec.ofInt 128 (optionTax - totalGross)
      proc := if inp.option20Eligible then 1#128 else 99#128 }
  let loss28a : LexLoss :=
    { crim := 0#128
      pers := BitVec.ofInt 128 pay28a
      negNetValue := BitVec.ofInt 128 (pay28a - totalGross)
      proc := if eligible28a then 2#128 else 99#128 }
  let (optElec, optTax) :=
    if eligible28a && lexDominates loss28a lossRegel && lexDominates loss28a lossOption then
      (.Elect28aErlass, pay28a)
    else if inp.option20Eligible && lexDominates lossOption lossRegel then
      (.Elect13cOption, optionTax)
    else
      (.Elect13cRegel, regelTax)
  { unmitigatedTaxCents := unmitTax
    regel13cTaxCents := regelTax
    option13cTaxCents := optionTax
    erlass28aPayableCents := pay28a
    erlass28aRemittedCents := rem28a
    maxPrivateWealthFor28aDominationCents := maxPriv28a
    optimalElection := optElec
    optimalTaxCents := optTax }

theorem erbstg_90m_plus_1_cliff_exact :
    let preCliff : ErbStg13c28aInput :=
      { favoredBusinessCents := 8999999900
        nonFavoredInheritedCents := 0
        existingPrivateWealthCents := 0
        steuerklasse := 1
        personalExemptionCents := 40000000
        option20Eligible := true }
    let atCliff : ErbStg13c28aInput :=
      { preCliff with favoredBusinessCents := 9000000000 }
    (evalErbStg13cVs28a preCliff).option13cTaxCents = 2282997000 ∧
    (evalErbStg13cVs28a atCliff).option13cTaxCents = 2688000000 ∧
    (evalErbStg13cVs28a atCliff).option13cTaxCents -
      (evalErbStg13cVs28a preCliff).option13cTaxCents = 405003000 := by
  decide

theorem erbstg_28a_dominates_zero_private_wealth_at_100m :
    let inp : ErbStg13c28aInput :=
      { favoredBusinessCents := 10000000000
        nonFavoredInheritedCents := 0
        existingPrivateWealthCents := 0
        steuerklasse := 1
        personalExemptionCents := 40000000
        option20Eligible := true }
    let res := evalErbStg13cVs28a inp
    res.optimalElection = .Elect28aErlass ∧
    res.erlass28aPayableCents = 0 ∧
    res.optimalTaxCents = 0 ∧
    res.regel13cTaxCents = 2988000000 ∧
    res.option13cTaxCents = 2988000000 := by
  decide

/-! ## Sprint 2 Kernel Verification Suite (`--verify-v21-sprint2`) -/

def verifyV21Sprint2All : Bool :=
  let z1 := evalBghz163Zone 1500 14 1400 1600 == .Zone1Zahlungsstockung
  let z2 := evalBghz163Zone 1050 30 850 1250 == .Zone2ContestedAktiva2Envelope
  let z3 := evalBghz163Zone 1300 30 1100 1500 == .Zone3Zahlungsunfaehig17
  let docBase : InsoDoctrineInput :=
    { gapBps := 1300, durationDays := 30, aktiva2LowerBps := 1100, aktiva2UpperBps := 1500
      factYear := 2026, factMonth := 5, factDay := 28, holidayMask := 0#32
      tFact := 20260528, tBgbl := 20210101, tEval := 20260615, tOrganExit := 20260630
      timely15aFiling := true, insolvencyRefusedFault := false
      sgb4PaidOnTime := false, selfDisclosure266a6S1 := false, gracePayment266a6S2 := false
      employeeSvWithheldCents := 4500000, svPaidAfterTrigger := true
      taxWithheldCents := 8000000, taxPaidAfterTrigger := false
      grossOutflowsCents := 12000000, estateInflowsCents := 5000000
      includeSocialSecurityIn15b8 := false, aoBasisSwapped71 := true, criminalSanctionCents := 1000000 }
  let dOut := evalInsoDoctrine2026 docBase
  let dCheck :=
    (dOut.sgb4DueYmd == 20260527) && dOut.sgb4DuePassed &&
    (dOut.regime == .InsO15b) && dOut.organActiveAtFact &&
    dOut.tax15b8Shielded && !dOut.sv15b8Shielded &&
    (dOut.ao34_69TaxLiabilityCents == 0) &&
    (dOut.hammCents == 7000000) && (dOut.karlsruheCents == 12000000) &&
    (dOut.sv15b4LiabilityCents == 4500000) &&
    (dOut.ao191Validity == .RechtswidrigWirksam (30#64) (0#8) false)
  let pIn : Patch15b8Input :=
    { timely15aFiling := true, insolvencyRefusedFault := false, insolvencyTriggered := true
      svWithheldCents := 4500000, paySv := true, taxWithheldCents := 8000000, payTax := true
      generalOutflowsCents := 2000000, payGeneral := true
      selfDisclosure266a6S1 := false, gracePayment266a6S2 := false, includeSocialSecurityIn15b8 := false }
  let pUn := evalInso15b8WithPatch pIn
  let pPa := evalInso15b8WithPatch { pIn with includeSocialSecurityIn15b8 := true }
  let pCheck :=
    pUn.timelyDoubleBindActive && !pPa.timelyDoubleBindActive &&
    (pUn.svLiability15bCents == 4500000) && (pPa.svLiability15bCents == 0) &&
    (pUn.generalLiability15bCents == pPa.generalLiability15bCents)
  let cIn : CorporateValidityBghz18Input :=
    { violatesBgb181 := true, violatesHgb49_2ProkuraRealEstate := false
      exceedsGmbhg37_2InternalCap := false, ratifiedExPost := true
      isUmwgMerger := true, isSelfDealOrDischarge := true
      totalYes := 8000, totalShares := 10000, conflictedYes := 6000, conflictedShares := 6000 }
  let cOut := evalCorporateValidityBghz18 cIn
  let cCheck :=
    (cOut.rawValidity == .SchwebendUnwirksam true) &&
    (cOut.effectiveValidity == .Valid) &&
    cOut.currentlyBinding &&
    (cOut.effYes == 8000) && (cOut.effDenom == 10000) && cOut.majorityOver50 && cOut.supermajority75
  let ePre := evalErbStg13cVs28a
    { favoredBusinessCents := 8999999900, nonFavoredInheritedCents := 0, existingPrivateWealthCents := 0
      steuerklasse := 1, personalExemptionCents := 40000000, option20Eligible := true }
  let eAt := evalErbStg13cVs28a
    { favoredBusinessCents := 9000000000, nonFavoredInheritedCents := 0, existingPrivateWealthCents := 0
      steuerklasse := 1, personalExemptionCents := 40000000, option20Eligible := true }
  let e100 := evalErbStg13cVs28a
    { favoredBusinessCents := 10000000000, nonFavoredInheritedCents := 0, existingPrivateWealthCents := 0
      steuerklasse := 1, personalExemptionCents := 40000000, option20Eligible := true }
  let eCheck :=
    (eAt.option13cTaxCents - ePre.option13cTaxCents == 405003000) &&
    (e100.optimalElection == .Elect28aErlass) &&
    (e100.erlass28aPayableCents == 0)
  let sCheck :=
    (evalStarugCramDown sample5PartyPositiveSumPlan).approved &&
    (evalInso245CramDown sample5PartyPositiveSumPlan).approved
  z1 && z2 && z3 && dCheck && pCheck && cCheck && eCheck && sCheck

theorem verifyV21Sprint2All_valid : verifyV21Sprint2All = true := by
  decide

end NormVM.InsolvencyDoctrine2026
