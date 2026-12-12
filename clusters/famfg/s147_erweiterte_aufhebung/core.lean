import NormVM.DeonticCore

-- FamFG § 147 Satz 1 (erweiterte Aufhebung durch das Rechtsbeschwerdegericht): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS147

open NormVM.DeonticCore

/-- Conditions of FamFG § 147 Satz 1 as Boolean facts about one decision. -/
structure Section147Facts where
  /-- Trigger: die Entscheidung auf Rechtsbeschwerde wird teilweise aufgehoben. -/
  rechtsbeschwerdeTeilweiseAufgehoben : Bool
  /-- Auf Antrag eines Beteiligten. -/
  antragEinesBeteiligten : Bool
  /-- Als dies wegen des Zusammenhangs mit der aufgehobenen Entscheidung geboten erscheint. -/
  zusammenhangGeboten : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the partial set-aside on the Rechtsbeschwerde did not occur;
    Holds only when the application and the connection condition both hold;
    otherwise Negated. -/
def section147Verdict (f : Section147Facts) : StatutoryVerdict :=
  if f.rechtsbeschwerdeTeilweiseAufgehoben then
    (if f.antragEinesBeteiligten && f.zusammenhangGeboten
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No partial set-aside on the Rechtsbeschwerde: Satz 1 is not engaged. -/
def factsSilent : Section147Facts :=
  { rechtsbeschwerdeTeilweiseAufgehoben := false, antragEinesBeteiligten := false,
    zusammenhangGeboten := false }

/-- Partial set-aside on application, with the connection condition met (all conditions hold). -/
def factsHolds : Section147Facts :=
  { rechtsbeschwerdeTeilweiseAufgehoben := true, antragEinesBeteiligten := true,
    zusammenhangGeboten := true }

/-- Same as factsHolds, but the connection condition is not met. -/
def factsNoConnection : Section147Facts :=
  { rechtsbeschwerdeTeilweiseAufgehoben := true, antragEinesBeteiligten := true,
    zusammenhangGeboten := false }

/-- Partial set-aside, but neither application nor connection condition is met. -/
def factsMultiFail : Section147Facts :=
  { rechtsbeschwerdeTeilweiseAufgehoben := true, antragEinesBeteiligten := false,
    zusammenhangGeboten := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section147Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section147Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section147Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the connection condition from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section147Verdict factsHolds = StatutoryVerdict.holds ∧
    section147Verdict factsNoConnection = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the application and the connection condition. -/
theorem holds_requires_all_elements (f : Section147Facts)
    (h : section147Verdict f = StatutoryVerdict.holds) :
    f.rechtsbeschwerdeTeilweiseAufgehoben = true ∧ f.antragEinesBeteiligten = true ∧
    f.zusammenhangGeboten = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_trigger (f : Section147Facts)
    (h : section147Verdict f = StatutoryVerdict.silent) :
    f.rechtsbeschwerdeTeilweiseAufgehoben = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS147
