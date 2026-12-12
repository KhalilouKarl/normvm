import NormVM.DeonticCore

-- ZPO § 571 Abs. 3 Satz 2 (Präklusion verspäteter Angriffs- und Verteidigungsmittel in der Beschwerde).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS571

open NormVM.DeonticCore

/-- Conditions of ZPO § 571 Abs. 3 Satz 2 as Boolean facts about one Beschwerde. -/
structure Section571Facts where
  /-- Trigger: Angriffs- und Verteidigungsmittel sind nicht innerhalb der Frist vorgebracht worden. -/
  notRaisedWithinDeadline : Bool
  /-- Alternative 1: Zulassung würde die Erledigung des Verfahrens nicht verzögern. -/
  admissionWouldNotDelay : Bool
  /-- Alternative 2: Die Partei hat die Verspätung genügend entschuldigt. -/
  delaySufficientlyExcused : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the means were raised in time; Holds when at least one
    admission alternative is met; otherwise Negated. -/
def section571Verdict (f : Section571Facts) : StatutoryVerdict :=
  if f.notRaisedWithinDeadline then
    (if f.admissionWouldNotDelay || f.delaySufficientlyExcused
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Means raised within the deadline: Abs. 3 Satz 2 is not engaged. -/
def factsSilent : Section571Facts :=
  { notRaisedWithinDeadline := false, admissionWouldNotDelay := false,
    delaySufficientlyExcused := false }

/-- Late means, admission would not delay the proceedings, no excuse. -/
def factsHolds : Section571Facts :=
  { notRaisedWithinDeadline := true, admissionWouldNotDelay := true,
    delaySufficientlyExcused := false }

/-- Late means, neither admission alternative holds. -/
def factsNegated : Section571Facts :=
  { notRaisedWithinDeadline := true, admissionWouldNotDelay := false,
    delaySufficientlyExcused := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section571Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section571Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section571Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the admission-without-delay alternative from present to absent
    turns Holds into Negated (no excuse in either case). -/
theorem boundary_witness :
    section571Verdict factsHolds = StatutoryVerdict.holds ∧
    section571Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one admission alternative. -/
theorem holds_requires_trigger_and_alternative (f : Section571Facts)
    (h : section571Verdict f = StatutoryVerdict.holds) :
    f.notRaisedWithinDeadline = true ∧
    (f.admissionWouldNotDelay = true ∨ f.delaySufficientlyExcused = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the means were raised within the deadline. -/
theorem silent_requires_timely (f : Section571Facts)
    (h : section571Verdict f = StatutoryVerdict.silent) :
    f.notRaisedWithinDeadline = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS571
