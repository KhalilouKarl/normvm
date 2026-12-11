import NormVM.DeonticCore

-- AktG § 142 Abs. 2 (gerichtliche Bestellung von Sonderprüfern nach Ablehnung durch die Hauptversammlung):
-- formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS142

open NormVM.DeonticCore

/-- Conditions of AktG § 142 Abs. 2 Satz 1 and Satz 2 as Boolean facts about one application. -/
structure Section142Facts where
  /-- Trigger: die Hauptversammlung lehnt einen Antrag auf Bestellung von Sonderprüfern ab. -/
  hvRejectedApplication : Bool
  /-- Antragsteller erreichen den hundertsten Teil des Grundkapitals oder den anteiligen Betrag von 100 000 Euro. -/
  thresholdMet : Bool
  /-- Tatsachen rechtfertigen den Verdacht von Unredlichkeiten oder groben Verletzungen. -/
  suspicionFacts : Bool
  /-- Vorgang bei der Gründung oder nicht über fünf Jahre zurückliegend (börsennotiert: nicht über zehn Jahre). -/
  periodInScope : Bool
  /-- Antragsteller weisen Inhaberschaft seit mindestens drei Monaten und Haltedauer bis zur Entscheidung nach. -/
  holdingPeriodProven : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the general meeting did not reject the application;
    Holds only when every condition of Abs. 2 holds; otherwise Negated. -/
def section142Verdict (f : Section142Facts) : StatutoryVerdict :=
  if f.hvRejectedApplication then
    (if f.thresholdMet && f.suspicionFacts && f.periodInScope && f.holdingPeriodProven
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No rejection by the general meeting: § 142 Abs. 2 is not engaged. -/
def factsSilent : Section142Facts :=
  { hvRejectedApplication := false, thresholdMet := false, suspicionFacts := false,
    periodInScope := false, holdingPeriodProven := false }

/-- Rejection with all conditions of Abs. 2 met. -/
def factsHolds : Section142Facts :=
  { hvRejectedApplication := true, thresholdMet := true, suspicionFacts := true,
    periodInScope := true, holdingPeriodProven := true }

/-- Same as factsHolds, but no facts justify the suspicion. -/
def factsNoSuspicion : Section142Facts :=
  { hvRejectedApplication := true, thresholdMet := true, suspicionFacts := false,
    periodInScope := true, holdingPeriodProven := true }

/-- Rejection with several conditions failing. -/
def factsMultiFail : Section142Facts :=
  { hvRejectedApplication := true, thresholdMet := false, suspicionFacts := false,
    periodInScope := true, holdingPeriodProven := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section142Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section142Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section142Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the suspicion facts from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section142Verdict factsHolds = StatutoryVerdict.holds ∧
    section142Verdict factsNoSuspicion = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 2 Satz 1 and Satz 2. -/
theorem holds_requires_all_elements (f : Section142Facts)
    (h : section142Verdict f = StatutoryVerdict.holds) :
    f.hvRejectedApplication = true ∧ f.thresholdMet = true ∧
    f.suspicionFacts = true ∧ f.periodInScope = true ∧
    f.holdingPeriodProven = true := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when the general meeting did not reject the application. -/
theorem silent_requires_no_rejection (f : Section142Facts)
    (h : section142Verdict f = StatutoryVerdict.silent) :
    f.hvRejectedApplication = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.AktgS142
