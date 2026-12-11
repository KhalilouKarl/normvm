import NormVM.DeonticCore

-- VwGO § 114 Satz 1: court review of administrative discretion.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS114

open NormVM.DeonticCore

/-- The four condition facts of VwGO § 114 Satz 1 as Boolean values for one review. -/
structure Section114Facts where
  /-- E1: die Verwaltungsbehörde ist ermächtigt, nach ihrem Ermessen zu handeln. -/
  discretionGranted : Bool
  /-- E2: Gegenstand ist der Verwaltungsakt oder die Ablehnung oder Unterlassung des Verwaltungsakts. -/
  measureReviewed : Bool
  /-- E3: die gesetzlichen Grenzen des Ermessens sind überschritten. -/
  limitsExceeded : Bool
  /-- E4: Gebrauch vom Ermessen in einer dem Zweck der Ermächtigung nicht entsprechenden Weise. -/
  purposeMissed : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no discretion is granted; Holds when E1, E2 and
    at least one of E3 or E4 hold; otherwise Negated. -/
def section114Verdict (f : Section114Facts) : StatutoryVerdict :=
  if f.discretionGranted then
    (if f.measureReviewed && (f.limitsExceeded || f.purposeMissed)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No discretion granted: § 114 is not engaged. -/
def factsSilent : Section114Facts :=
  { discretionGranted := false, measureReviewed := true,
    limitsExceeded := true, purposeMissed := true }

/-- Discretion is exercised, review covers the measure, but no defect is present. -/
def factsNoDefect : Section114Facts :=
  { discretionGranted := true, measureReviewed := true,
    limitsExceeded := false, purposeMissed := false }

/-- Discretion exercised beyond its legal limits (E3 holds). -/
def factsLimits : Section114Facts :=
  { discretionGranted := true, measureReviewed := true,
    limitsExceeded := true, purposeMissed := false }

/-- Silent witness. -/
theorem silent_witness : section114Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Negated witness: discretion is granted and reviewed, but neither defect is present. -/
theorem negated_witness : section114Verdict factsNoDefect = StatutoryVerdict.negated := by
  decide

/-- Holds witness: discretion exceeds its legal limits. -/
theorem holds_witness : section114Verdict factsLimits = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only E3 (limitsExceeded) from false to true changes Negated to Holds. -/
theorem boundary_witness :
    section114Verdict factsNoDefect = StatutoryVerdict.negated ∧
    section114Verdict factsLimits = StatutoryVerdict.holds ∧
    factsNoDefect.limitsExceeded = false ∧ factsLimits.limitsExceeded = true := by
  decide

/-- Holds forces E1, E2, and at least one of E3 or E4. -/
theorem holds_requires_elements (f : Section114Facts)
    (h : section114Verdict f = StatutoryVerdict.holds) :
    f.discretionGranted = true ∧ f.measureReviewed = true ∧
    (f.limitsExceeded = true ∨ f.purposeMissed = true) := by
  cases f with
  | mk d m l p => cases d <;> cases m <;> cases l <;> cases p <;> revert h <;> decide

/-- Silent is reached only when no discretion is granted. -/
theorem silent_requires_no_discretion (f : Section114Facts)
    (h : section114Verdict f = StatutoryVerdict.silent) :
    f.discretionGranted = false := by
  cases f with
  | mk d m l p => cases d <;> cases m <;> cases l <;> cases p <;> revert h <;> decide

end NormVM.Clusters.VwgoS114
