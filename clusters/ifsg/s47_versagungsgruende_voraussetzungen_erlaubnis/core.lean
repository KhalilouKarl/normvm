import NormVM.DeonticCore

-- IfSG § 47 Abs. 1 (Versagung der Erlaubnis): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.IfsgS47

open NormVM.DeonticCore

/-- Conditions of IfSG § 47 Abs. 1 as Boolean facts about one application. -/
structure Section47Facts where
  /-- Trigger: die Erlaubnis wird vom Antragsteller beantragt. -/
  erlaubnisBeantragt : Bool
  /-- Nr. 1: die erforderliche Sachkenntnis nicht besitzen. -/
  sachkenntnisFehlt : Bool
  /-- Nr. 2: sich als unzuverlässig in Bezug auf die Tätigkeiten erwiesen haben. -/
  unzuverlaessig : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no permission is applied for;
    Holds when at least one of the two alternatives of Abs. 1 is present;
    otherwise Negated. -/
def section47Verdict (f : Section47Facts) : StatutoryVerdict :=
  if f.erlaubnisBeantragt then
    (if f.sachkenntnisFehlt || f.unzuverlaessig
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No permission applied for: § 47 Abs. 1 is not engaged. -/
def factsSilent : Section47Facts :=
  { erlaubnisBeantragt := false, sachkenntnisFehlt := false, unzuverlaessig := false }

/-- Application with the Nr. 1 alternative only (Sachkenntnis fehlt). -/
def factsHoldsSachkenntnis : Section47Facts :=
  { erlaubnisBeantragt := true, sachkenntnisFehlt := true, unzuverlaessig := false }

/-- Application with the Nr. 2 alternative only (unzuverlässig). -/
def factsHoldsUnzuverlaessig : Section47Facts :=
  { erlaubnisBeantragt := true, sachkenntnisFehlt := false, unzuverlaessig := true }

/-- Application with both alternatives present. -/
def factsHoldsBoth : Section47Facts :=
  { erlaubnisBeantragt := true, sachkenntnisFehlt := true, unzuverlaessig := true }

/-- Application with neither alternative present. -/
def factsNegated : Section47Facts :=
  { erlaubnisBeantragt := true, sachkenntnisFehlt := false, unzuverlaessig := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section47Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section47Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section47Verdict factsHoldsSachkenntnis = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only Nr. 1 (Sachkenntnis fehlt) from present to absent turns
    Holds into Negated; the other facts are unchanged. -/
theorem boundary_witness :
    section47Verdict factsHoldsSachkenntnis = StatutoryVerdict.holds ∧
    section47Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the two alternatives of Abs. 1. -/
theorem holds_requires_trigger_and_alternative (f : Section47Facts)
    (h : section47Verdict f = StatutoryVerdict.holds) :
    f.erlaubnisBeantragt = true ∧
    (f.sachkenntnisFehlt = true ∨ f.unzuverlaessig = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no permission is applied for. -/
theorem silent_requires_no_application (f : Section47Facts)
    (h : section47Verdict f = StatutoryVerdict.silent) :
    f.erlaubnisBeantragt = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.IfsgS47
