import NormVM.DeonticCore

-- TierSchG § 13 Abs. 1 (Verbot der Anwendung von Vorrichtungen oder Stoffen zum Fangen,
-- Fernhalten oder Verscheuchen von Wirbeltieren): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TierschgS13

open NormVM.DeonticCore

/-- Conditions of TierSchG § 13 Abs. 1 Satz 1 as Boolean facts about one application. -/
structure Section13Facts where
  /-- Trigger: Vorrichtungen oder Stoffe zum Fangen, Fernhalten oder Verscheuchen von Wirbeltieren anwenden. -/
  deviceOrSubstanceApplied : Bool
  /-- Satz 1: Gefahr vermeidbarer Schmerzen, Leiden oder Schäden für Wirbeltiere. -/
  avoidableHarmRisk : Bool
  /-- Satz 1 Ausnahme: auf Grund anderer Rechtsvorschriften zugelassen. -/
  authorizedByOtherLaw : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no device or substance is applied for the listed purposes;
    Holds only when the harm risk is present and the other-law authorization is absent;
    otherwise Negated. -/
def section13Verdict (f : Section13Facts) : StatutoryVerdict :=
  if f.deviceOrSubstanceApplied then
    (if f.avoidableHarmRisk && !f.authorizedByOtherLaw
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application for catching, keeping away or scaring away: § 13 Abs. 1 is not engaged. -/
def factsSilent : Section13Facts :=
  { deviceOrSubstanceApplied := false, avoidableHarmRisk := false, authorizedByOtherLaw := false }

/-- Application with the risk of avoidable harm and no other-law authorization (all conditions met). -/
def factsHolds : Section13Facts :=
  { deviceOrSubstanceApplied := true, avoidableHarmRisk := true, authorizedByOtherLaw := false }

/-- Same as factsHolds, but the other-law authorization applies. -/
def factsAuthorized : Section13Facts :=
  { deviceOrSubstanceApplied := true, avoidableHarmRisk := true, authorizedByOtherLaw := true }

/-- Application without the risk of avoidable harm, with other-law authorization present. -/
def factsNoRiskAuthorized : Section13Facts :=
  { deviceOrSubstanceApplied := true, avoidableHarmRisk := false, authorizedByOtherLaw := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section13Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section13Verdict factsNoRiskAuthorized = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section13Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the other-law authorization from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section13Verdict factsHolds = StatutoryVerdict.holds ∧
    section13Verdict factsAuthorized = StatutoryVerdict.negated := by
  decide

/-- Holds forces the application, the harm risk and the absence of the other-law authorization. -/
theorem holds_requires_all_elements (f : Section13Facts)
    (h : section13Verdict f = StatutoryVerdict.holds) :
    f.deviceOrSubstanceApplied = true ∧ f.avoidableHarmRisk = true ∧
    f.authorizedByOtherLaw = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no device or substance is applied for the listed purposes. -/
theorem silent_requires_no_application (f : Section13Facts)
    (h : section13Verdict f = StatutoryVerdict.silent) :
    f.deviceOrSubstanceApplied = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.TierschgS13
