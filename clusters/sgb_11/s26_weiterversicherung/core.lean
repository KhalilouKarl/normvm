import NormVM.DeonticCore

-- SGB XI § 26 Abs. 2 (Weiterversicherung bei Auslandsverlegung): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.Sgb11S26

open NormVM.DeonticCore

/-- The three condition elements of SGB XI § 26 Abs. 2 as Boolean facts about one case. -/
structure Sgb26Facts where
  /-- Trigger: Ausscheiden aus der Versicherungspflicht wegen der Verlegung des Wohnsitzes oder
      gewöhnlichen Aufenthaltes ins Ausland. -/
  auslandsverlegungAusscheiden : Bool
  /-- Ein Antrag auf Weiterversicherung wurde gestellt. -/
  antragGestellt : Bool
  /-- Der Antrag wurde bis spätestens einen Monat nach dem Ausscheiden bei der Pflegekasse gestellt,
      bei der die Versicherung zuletzt bestand. -/
  antragFristEingehalten : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three conditions hold;
    otherwise Negated. -/
def sgb26Verdict (f : Sgb26Facts) : StatutoryVerdict :=
  if f.auslandsverlegungAusscheiden then
    (if f.antragGestellt && f.antragFristEingehalten
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Auslandsverlegung: the rule is not engaged. -/
def factsSilent : Sgb26Facts :=
  { auslandsverlegungAusscheiden := false, antragGestellt := false,
    antragFristEingehalten := false }

/-- Auslandsverlegung, but no application was filed. -/
def factsNoApplication : Sgb26Facts :=
  { auslandsverlegungAusscheiden := true, antragGestellt := false,
    antragFristEingehalten := false }

/-- Auslandsverlegung, application filed, all conditions met. -/
def factsHolds : Sgb26Facts :=
  { auslandsverlegungAusscheiden := true, antragGestellt := true,
    antragFristEingehalten := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgb26Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: no application filed. -/
theorem negated_witness : sgb26Verdict factsNoApplication = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions met. -/
theorem holds_witness : sgb26Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the deadline element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    sgb26Verdict factsHolds = StatutoryVerdict.holds ∧
    sgb26Verdict { factsHolds with antragFristEingehalten := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element, including the application and the deadline. -/
theorem holds_requires_all_elements (f : Sgb26Facts)
    (h : sgb26Verdict f = StatutoryVerdict.holds) :
    f.auslandsverlegungAusscheiden = true ∧ f.antragGestellt = true ∧
    f.antragFristEingehalten = true := by
  cases f with
  | mk a g fr =>
    cases a <;> cases g <;> cases fr <;> revert h <;> decide

end NormVM.Clusters.Sgb11S26
