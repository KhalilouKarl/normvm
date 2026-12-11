import NormVM.DeonticCore

-- AktG § 83 Abs. 1 (Vorbereitung von Maßnahmen und Verträgen auf Verlangen der Hauptversammlung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS83

open NormVM.DeonticCore

/-- Conditions of AktG § 83 Abs. 1 Satz 1 and Satz 2 as Boolean facts about one request. -/
structure Section83Facts where
  /-- Trigger: die Hauptversammlung verlangt die Vorbereitung. -/
  onHvDemand : Bool
  /-- Satz 1: Maßnahme fällt in die Zuständigkeit der Hauptversammlung. -/
  measureInHvCompetence : Bool
  /-- Satz 2: Vertrag wird nur mit Zustimmung der Hauptversammlung wirksam. -/
  contractRequiresHvConsent : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the Hauptversammlung has made no demand;
    Holds when the demand is made and the measure or the contract falls within the cases of Abs. 1;
    otherwise Negated. -/
def section83Verdict (f : Section83Facts) : StatutoryVerdict :=
  if f.onHvDemand then
    (if f.measureInHvCompetence || f.contractRequiresHvConsent
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No demand of the Hauptversammlung: Abs. 1 is not engaged. -/
def factsSilent : Section83Facts :=
  { onHvDemand := false, measureInHvCompetence := false, contractRequiresHvConsent := false }

/-- Demand made and a measure within the competence of the Hauptversammlung (base vector). -/
def factsHolds : Section83Facts :=
  { onHvDemand := true, measureInHvCompetence := true, contractRequiresHvConsent := false }

/-- Demand made, neither a measure within the competence nor a contract requiring consent. -/
def factsNegated : Section83Facts :=
  { onHvDemand := true, measureInHvCompetence := false, contractRequiresHvConsent := false }

/-- Same as factsHolds, with the measure removed from the competence of the Hauptversammlung. -/
def factsMeasureRemoved : Section83Facts :=
  { onHvDemand := true, measureInHvCompetence := false, contractRequiresHvConsent := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section83Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section83Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section83Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the measure element from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section83Verdict factsHolds = StatutoryVerdict.holds ∧
    section83Verdict factsMeasureRemoved = StatutoryVerdict.negated := by
  decide

/-- Holds forces the Hauptversammlung demand and at least one of the two alternatives of Abs. 1. -/
theorem holds_requires_demand_and_alternative (f : Section83Facts)
    (h : section83Verdict f = StatutoryVerdict.holds) :
    f.onHvDemand = true ∧
    (f.measureInHvCompetence = true ∨ f.contractRequiresHvConsent = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the Hauptversammlung has made no demand. -/
theorem silent_requires_no_demand (f : Section83Facts)
    (h : section83Verdict f = StatutoryVerdict.silent) :
    f.onHvDemand = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS83
