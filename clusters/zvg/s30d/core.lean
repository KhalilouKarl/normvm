import NormVM.DeonticCore

-- ZVG § 30d Abs. 1 Satz 1 und 2 (einstweilige Einstellung bei Insolvenz): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZvgS30d

open NormVM.DeonticCore

/-- Conditions of ZVG § 30d Abs. 1 as Boolean facts about one forced-auction matter. -/
structure Section30dFacts where
  /-- Trigger: über das Vermögen des Schuldners ist ein Insolvenzverfahren eröffnet. -/
  insolvencyOpened : Bool
  /-- Satz 1: die Einstellung wird auf Antrag des Insolvenzverwalters beantragt. -/
  applicationByAdministrator : Bool
  /-- Satz 1 Nr. 1 bis 4: einer der dort genannten Gründe liegt vor. -/
  stayGround : Bool
  /-- Satz 2: die einstweilige Einstellung ist dem Gläubiger nicht zuzumuten. -/
  stayUnreasonableForCreditor : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no insolvency proceedings have been opened;
    Holds only when the administrator applies, a ground applies and the stay is
    reasonable for the creditor; otherwise Negated. -/
def section30dVerdict (f : Section30dFacts) : StatutoryVerdict :=
  if f.insolvencyOpened then
    (if f.applicationByAdministrator && f.stayGround && !f.stayUnreasonableForCreditor
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No insolvency proceedings opened: Abs. 1 is not engaged. -/
def factsSilent : Section30dFacts :=
  { insolvencyOpened := false, applicationByAdministrator := false, stayGround := false,
    stayUnreasonableForCreditor := false }

/-- Insolvency opened, administrator applies, a ground applies, stay reasonable for the creditor. -/
def factsHolds : Section30dFacts :=
  { insolvencyOpened := true, applicationByAdministrator := true, stayGround := true,
    stayUnreasonableForCreditor := false }

/-- Same as factsHolds, but the stay is unreasonable for the creditor. -/
def factsUnreasonable : Section30dFacts :=
  { insolvencyOpened := true, applicationByAdministrator := true, stayGround := true,
    stayUnreasonableForCreditor := true }

/-- Insolvency opened, but no application by the administrator and no ground. -/
def factsMultiFail : Section30dFacts :=
  { insolvencyOpened := true, applicationByAdministrator := false, stayGround := false,
    stayUnreasonableForCreditor := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section30dVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section30dVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section30dVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 2 unreasonableness from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section30dVerdict factsHolds = StatutoryVerdict.holds ∧
    section30dVerdict factsUnreasonable = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the administrator's application, a ground, and the absence
    of the unreasonableness for the creditor. -/
theorem holds_requires_all_elements (f : Section30dFacts)
    (h : section30dVerdict f = StatutoryVerdict.holds) :
    f.insolvencyOpened = true ∧ f.applicationByAdministrator = true ∧
    f.stayGround = true ∧ f.stayUnreasonableForCreditor = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no insolvency proceedings have been opened. -/
theorem silent_requires_insolvency (f : Section30dFacts)
    (h : section30dVerdict f = StatutoryVerdict.silent) :
    f.insolvencyOpened = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.ZvgS30d
