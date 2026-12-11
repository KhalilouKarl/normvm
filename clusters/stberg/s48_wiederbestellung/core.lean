import NormVM.DeonticCore

-- StBerG § 48 Abs. 1 Nr. 3 (Wiederbestellung nach Widerruf): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS48

open NormVM.DeonticCore

/-- Conditions of StBerG § 48 Abs. 1 Nr. 3 as Boolean facts about one applicant. -/
structure Section48Facts where
  /-- Trigger: ehemalige Steuerberater oder Steuerbevollmächtigte (Abs. 1 Satz 1). -/
  formerStb : Bool
  /-- Nr. 3: die Bestellung nach § 46 ist widerrufen. -/
  widerrufNach46 : Bool
  /-- Nr. 3: die Gründe, die für den Widerruf maßgeblich gewesen sind, bestehen nicht mehr. -/
  gruendeEntfallen : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the applicant is no former Steuerberater or
    Steuerbevollmächtigter; Holds only when the revocation and the lapse of its grounds both hold;
    otherwise Negated. -/
def section48Verdict (f : Section48Facts) : StatutoryVerdict :=
  if f.formerStb then
    (if f.widerrufNach46 && f.gruendeEntfallen then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a former Steuerberater: § 48 is not engaged. -/
def factsSilent : Section48Facts :=
  { formerStb := false, widerrufNach46 := false, gruendeEntfallen := false }

/-- Former Steuerberater, revoked under § 46, grounds no longer exist (all conditions met). -/
def factsHolds : Section48Facts :=
  { formerStb := true, widerrufNach46 := true, gruendeEntfallen := true }

/-- Same as factsHolds, but the grounds for the revocation still exist. -/
def factsGroundsRemain : Section48Facts :=
  { formerStb := true, widerrufNach46 := true, gruendeEntfallen := false }

/-- Former Steuerberater, no revocation under § 46 on record. -/
def factsNoRevocation : Section48Facts :=
  { formerStb := true, widerrufNach46 := false, gruendeEntfallen := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section48Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section48Verdict factsNoRevocation = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section48Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the continued existence of the grounds turns Holds into Negated. -/
theorem boundary_witness :
    section48Verdict factsHolds = StatutoryVerdict.holds ∧
    section48Verdict factsGroundsRemain = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the revocation under § 46 and the lapse of its grounds. -/
theorem holds_requires_all_elements (f : Section48Facts)
    (h : section48Verdict f = StatutoryVerdict.holds) :
    f.formerStb = true ∧ f.widerrufNach46 = true ∧ f.gruendeEntfallen = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the applicant is no former Steuerberater or Steuerbevollmächtigter. -/
theorem silent_requires_no_trigger (f : Section48Facts)
    (h : section48Verdict f = StatutoryVerdict.silent) :
    f.formerStb = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.StbergS48
