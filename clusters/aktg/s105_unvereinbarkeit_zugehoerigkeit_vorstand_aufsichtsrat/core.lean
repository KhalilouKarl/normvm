import NormVM.DeonticCore

-- AktG § 105 Abs. 1 (Unvereinbarkeit der Aufsichtsratszugehörigkeit): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS105

open NormVM.DeonticCore

/-- Conditions of AktG § 105 Abs. 1 Satz 1 as Boolean facts about one person. -/
structure Section105Facts where
  /-- Trigger: die Person ist Aufsichtsratsmitglied. -/
  supervisoryBoardMember : Bool
  /-- Alternative: zugleich Vorstandsmitglied. -/
  alsoManagementBoardMember : Bool
  /-- Alternative: dauernd Stellvertreter von Vorstandsmitgliedern. -/
  permanentDeputyOfManagementBoard : Bool
  /-- Alternative: Prokurist. -/
  procurationHolder : Bool
  /-- Alternative: zum gesamten Geschäftsbetrieb ermächtigter Handlungsbevollmächtigter. -/
  generalCommercialAgent : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the person is not a supervisory board member;
    Holds when one of the four listed offices is held concurrently;
    otherwise Negated. -/
def section105Verdict (f : Section105Facts) : StatutoryVerdict :=
  if f.supervisoryBoardMember then
    (if f.alsoManagementBoardMember || f.permanentDeputyOfManagementBoard
        || f.procurationHolder || f.generalCommercialAgent
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a supervisory board member: § 105 Abs. 1 is not engaged. -/
def factsSilent : Section105Facts :=
  { supervisoryBoardMember := false, alsoManagementBoardMember := false,
    permanentDeputyOfManagementBoard := false, procurationHolder := false,
    generalCommercialAgent := false }

/-- Supervisory board member who holds none of the four listed offices. -/
def factsNegated : Section105Facts :=
  { supervisoryBoardMember := true, alsoManagementBoardMember := false,
    permanentDeputyOfManagementBoard := false, procurationHolder := false,
    generalCommercialAgent := false }

/-- Supervisory board member who is also a management board member. -/
def factsHolds : Section105Facts :=
  { supervisoryBoardMember := true, alsoManagementBoardMember := true,
    permanentDeputyOfManagementBoard := false, procurationHolder := false,
    generalCommercialAgent := false }

/-- Supervisory board member who is a Prokurist (only this alternative holds). -/
def factsProcuraHolds : Section105Facts :=
  { supervisoryBoardMember := true, alsoManagementBoardMember := false,
    permanentDeputyOfManagementBoard := false, procurationHolder := true,
    generalCommercialAgent := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section105Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section105Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section105Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Prokurist element from absent to present turns
    Negated into Holds. -/
theorem boundary_witness :
    section105Verdict factsNegated = StatutoryVerdict.negated ∧
    section105Verdict factsProcuraHolds = StatutoryVerdict.holds := by
  decide

/-- Holds forces the trigger and at least one of the four listed offices. -/
theorem holds_requires_trigger_and_office (f : Section105Facts)
    (h : section105Verdict f = StatutoryVerdict.holds) :
    f.supervisoryBoardMember = true ∧
    (f.alsoManagementBoardMember = true ∨ f.permanentDeputyOfManagementBoard = true ∨
     f.procurationHolder = true ∨ f.generalCommercialAgent = true) := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when the person is not a supervisory board member. -/
theorem silent_requires_no_trigger (f : Section105Facts)
    (h : section105Verdict f = StatutoryVerdict.silent) :
    f.supervisoryBoardMember = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.AktgS105
