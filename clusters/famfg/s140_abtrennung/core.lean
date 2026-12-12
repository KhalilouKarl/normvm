import NormVM.DeonticCore

-- FamFG § 140 Abs. 2 Nr. 4 (Abtrennung einer Folgesache vom Verbund): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS140

open NormVM.DeonticCore

/-- Conditions of FamFG § 140 Abs. 2 Nr. 4 as Boolean facts about one Folgesache. -/
structure Section140Facts where
  /-- Trigger: die Folgesache ist eine Versorgungsausgleichsfolgesache. -/
  vaFolgesache : Bool
  /-- Nr. 4: seit der Rechtshängigkeit des Scheidungsantrags ist ein Zeitraum von drei Monaten verstrichen. -/
  threeMonthsElapsed : Bool
  /-- Nr. 4: beide Ehegatten haben die erforderlichen Mitwirkungshandlungen vorgenommen. -/
  bothSpousesCooperated : Bool
  /-- Nr. 4: beide Ehegatten beantragen übereinstimmend die Abtrennung. -/
  bothRequestSeparation : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the Folgesache is not a Versorgungsausgleichsfolgesache;
    Holds only when all Nr. 4 conditions hold; otherwise Negated. -/
def section140Verdict (f : Section140Facts) : StatutoryVerdict :=
  if f.vaFolgesache then
    (if f.threeMonthsElapsed && f.bothSpousesCooperated && f.bothRequestSeparation
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a Versorgungsausgleichsfolgesache: Nr. 4 is not engaged. -/
def factsSilent : Section140Facts :=
  { vaFolgesache := false, threeMonthsElapsed := false, bothSpousesCooperated := false,
    bothRequestSeparation := false }

/-- Versorgungsausgleichsfolgesache where all Nr. 4 conditions hold. -/
def factsHolds : Section140Facts :=
  { vaFolgesache := true, threeMonthsElapsed := true, bothSpousesCooperated := true,
    bothRequestSeparation := true }

/-- Same as factsHolds, but the three-month period has not elapsed. -/
def factsNoThreeMonths : Section140Facts :=
  { vaFolgesache := true, threeMonthsElapsed := false, bothSpousesCooperated := true,
    bothRequestSeparation := true }

/-- Versorgungsausgleichsfolgesache with several Nr. 4 conditions failing. -/
def factsMultiFail : Section140Facts :=
  { vaFolgesache := true, threeMonthsElapsed := false, bothSpousesCooperated := false,
    bothRequestSeparation := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section140Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section140Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section140Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the three-month condition from elapsed to not elapsed
    turns Holds into Negated. -/
theorem boundary_witness :
    section140Verdict factsHolds = StatutoryVerdict.holds ∧
    section140Verdict factsNoThreeMonths = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and every Nr. 4 condition. -/
theorem holds_requires_all_elements (f : Section140Facts)
    (h : section140Verdict f = StatutoryVerdict.holds) :
    f.vaFolgesache = true ∧ f.threeMonthsElapsed = true ∧
    f.bothSpousesCooperated = true ∧ f.bothRequestSeparation = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the Folgesache is not a Versorgungsausgleichsfolgesache. -/
theorem silent_requires_no_va_folgesache (f : Section140Facts)
    (h : section140Verdict f = StatutoryVerdict.silent) :
    f.vaFolgesache = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.FamfgS140
