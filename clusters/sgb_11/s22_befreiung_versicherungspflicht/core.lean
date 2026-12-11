import NormVM.DeonticCore

-- SGB XI § 22 Abs. 1 (Befreiung von der Versicherungspflicht): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.Sgb11S22

open NormVM.DeonticCore

/-- The three condition elements of SGB XI § 22 Abs. 1 as Boolean facts about one case. -/
structure Sgb22Facts where
  /-- Trigger: Personen, die nach § 20 Abs. 3 in der sozialen Pflegeversicherung versicherungspflichtig sind. -/
  pflegeversicherungspflichtig : Bool
  /-- Die Befreiung wird auf Antrag begehrt. -/
  antragGestellt : Bool
  /-- Nachweis einer privaten Versicherung gegen Pflegebedürftigkeit mit Leistungen,
      die nach Art und Umfang den Leistungen des Vierten Kapitels gleichwertig sind. -/
  gleichwertigerPrivatschutz : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all conditions hold;
    otherwise Negated. -/
def sgb22Verdict (f : Sgb22Facts) : StatutoryVerdict :=
  if f.pflegeversicherungspflichtig then
    (if f.antragGestellt && f.gleichwertigerPrivatschutz
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- The norm is not engaged: no compulsory long-term care insurance under § 20 Abs. 3. -/
def factsSilent : Sgb22Facts :=
  { pflegeversicherungspflichtig := false, antragGestellt := false,
    gleichwertigerPrivatschutz := false }

/-- Engaged, but no application and no proof of equivalent private cover. -/
def factsNoAntrag : Sgb22Facts :=
  { pflegeversicherungspflichtig := true, antragGestellt := false,
    gleichwertigerPrivatschutz := true }

/-- Engaged, application made, equivalent private cover proven: all conditions met. -/
def factsHolds : Sgb22Facts :=
  { pflegeversicherungspflichtig := true, antragGestellt := true,
    gleichwertigerPrivatschutz := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgb22Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: no application. -/
theorem negated_witness : sgb22Verdict factsNoAntrag = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions met. -/
theorem holds_witness : sgb22Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the application element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    sgb22Verdict factsHolds = StatutoryVerdict.holds ∧
    sgb22Verdict { factsHolds with antragGestellt := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element. -/
theorem holds_requires_all_elements (f : Sgb22Facts)
    (h : sgb22Verdict f = StatutoryVerdict.holds) :
    f.pflegeversicherungspflichtig = true ∧ f.antragGestellt = true ∧
    f.gleichwertigerPrivatschutz = true := by
  cases f with
  | mk p a g =>
    cases p <;> cases a <;> cases g <;> revert h <;> decide

end NormVM.Clusters.Sgb11S22
