import NormVM.DeonticCore

-- FamFG § 67 Abs. 1 (Unzulässigkeit der Beschwerde nach Verzicht): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS67

open NormVM.DeonticCore

/-- Conditions of FamFG § 67 Abs. 1 as Boolean facts about one appeal. -/
structure Section67Facts where
  /-- Trigger: der Beschwerdeführer hat auf die Beschwerde verzichtet. -/
  waiverDeclared : Bool
  /-- Der Verzicht ist nach Bekanntgabe des Beschlusses erklärt worden. -/
  declaredAfterAnnouncement : Bool
  /-- Der Verzicht ist durch Erklärung gegenüber dem Gericht erklärt worden. -/
  declaredToCourt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no waiver has been declared;
    Holds only when the waiver was declared after announcement and to the court;
    otherwise Negated. -/
def section67Verdict (f : Section67Facts) : StatutoryVerdict :=
  if f.waiverDeclared then
    (if f.declaredAfterAnnouncement && f.declaredToCourt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No waiver declared: § 67 Abs. 1 is not engaged. -/
def factsSilent : Section67Facts :=
  { waiverDeclared := false, declaredAfterAnnouncement := false, declaredToCourt := false }

/-- Waiver declared after announcement and by statement to the court (all conditions met). -/
def factsHolds : Section67Facts :=
  { waiverDeclared := true, declaredAfterAnnouncement := true, declaredToCourt := true }

/-- Same as factsHolds, but the waiver was not declared after announcement. -/
def factsNotAfterAnnouncement : Section67Facts :=
  { waiverDeclared := true, declaredAfterAnnouncement := false, declaredToCourt := true }

/-- Waiver declared, but neither after announcement nor to the court. -/
def factsMultiFail : Section67Facts :=
  { waiverDeclared := true, declaredAfterAnnouncement := false, declaredToCourt := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section67Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section67Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section67Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the timing condition from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section67Verdict factsHolds = StatutoryVerdict.holds ∧
    section67Verdict factsNotAfterAnnouncement = StatutoryVerdict.negated := by
  decide

/-- Holds forces the waiver and both form and timing conditions. -/
theorem holds_requires_all_elements (f : Section67Facts)
    (h : section67Verdict f = StatutoryVerdict.holds) :
    f.waiverDeclared = true ∧ f.declaredAfterAnnouncement = true ∧
    f.declaredToCourt = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no waiver has been declared. -/
theorem silent_requires_no_waiver (f : Section67Facts)
    (h : section67Verdict f = StatutoryVerdict.silent) :
    f.waiverDeclared = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS67
