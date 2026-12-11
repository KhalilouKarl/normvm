import NormVM.DeonticCore

-- StBerG § 40 Abs. 2 Satz 2 (Versagung der Bestellung wegen fehlender persönlicher Eignung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS40

open NormVM.DeonticCore

/-- Conditions of StBerG § 40 Abs. 2 Satz 2 Nr. 1 to 4 as Boolean facts about one applicant. -/
structure Section40Facts where
  /-- Trigger: nach bestandener Prüfung oder nach der Befreiung von der Prüfung ist die Bestellung auf Antrag zu prüfen. -/
  applicationAfterExam : Bool
  /-- Abs. 2 Satz 2 Nr. 1: der Bewerber lebt nicht in geordneten wirtschaftlichen Verhältnissen. -/
  notOrderlyFinances : Bool
  /-- Abs. 2 Satz 2 Nr. 2: infolge strafgerichtlicher Verurteilung besitzt der Bewerber die Fähigkeit zur Bekleidung öffentlicher Ämter nicht. -/
  lacksPublicOfficeCapacity : Bool
  /-- Abs. 2 Satz 2 Nr. 3: aus gesundheitlichen Gründen ist der Bewerber nicht nur vorübergehend unfähig, den Beruf ordnungsgemäß auszuüben. -/
  healthIncapacityNotTemporary : Bool
  /-- Abs. 2 Satz 2 Nr. 4: der Bewerber hat sich so verhalten, dass die Besorgnis begründet ist, er werde den Berufspflichten nicht genügen. -/
  justifiedConcernDuties : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no application after the exam is pending;
    Holds when at least one of the four alternatives of Abs. 2 Satz 2 holds;
    otherwise Negated. -/
def section40Verdict (f : Section40Facts) : StatutoryVerdict :=
  if f.applicationAfterExam then
    (if f.notOrderlyFinances || f.lacksPublicOfficeCapacity
        || f.healthIncapacityNotTemporary || f.justifiedConcernDuties
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application after the exam: § 40 Abs. 2 is not engaged. -/
def factsSilent : Section40Facts :=
  { applicationAfterExam := false, notOrderlyFinances := false, lacksPublicOfficeCapacity := false,
    healthIncapacityNotTemporary := false, justifiedConcernDuties := false }

/-- Application pending and exactly one ground (Nr. 1) present. -/
def factsHolds : Section40Facts :=
  { applicationAfterExam := true, notOrderlyFinances := true, lacksPublicOfficeCapacity := false,
    healthIncapacityNotTemporary := false, justifiedConcernDuties := false }

/-- Same applicant as factsHolds, but Nr. 1 is absent: no ground applies. -/
def factsNegated : Section40Facts :=
  { applicationAfterExam := true, notOrderlyFinances := false, lacksPublicOfficeCapacity := false,
    healthIncapacityNotTemporary := false, justifiedConcernDuties := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section40Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section40Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section40Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only Nr. 1 from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section40Verdict factsHolds = StatutoryVerdict.holds ∧
    section40Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the four grounds of Abs. 2 Satz 2. -/
theorem holds_requires_trigger_and_ground (f : Section40Facts)
    (h : section40Verdict f = StatutoryVerdict.holds) :
    f.applicationAfterExam = true ∧
    (f.notOrderlyFinances = true ∨ f.lacksPublicOfficeCapacity = true ∨
     f.healthIncapacityNotTemporary = true ∨ f.justifiedConcernDuties = true) := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when no application after the exam is pending. -/
theorem silent_requires_no_application (f : Section40Facts)
    (h : section40Verdict f = StatutoryVerdict.silent) :
    f.applicationAfterExam = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.StbergS40
