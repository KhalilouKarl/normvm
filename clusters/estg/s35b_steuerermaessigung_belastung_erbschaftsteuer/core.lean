import NormVM.DeonticCore

-- EStG § 35b Abs. 1 Satz 1 (Steuerermäßigung bei Belastung mit Erbschaftsteuer): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS35b

open NormVM.DeonticCore

/-- Conditions of EStG § 35b Abs. 1 Satz 1 as Boolean facts about one taxpayer's income items. -/
structure Section35bFacts where
  /-- Trigger: Einkünfte sind bei der Ermittlung des Einkommens berücksichtigt worden. -/
  einkuenfteBeruecksichtigt : Bool
  /-- Die Einkünfte haben im VZ oder in den vier vorangegangenen VZ als Erwerb von Todes wegen der Erbschaftsteuer unterlegen. -/
  erwerbVonTodesWegenUnterlegen : Bool
  /-- Auf Antrag. -/
  antragGestellt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no income items were taken into account;
    Holds only when the window condition and the Antrag both hold;
    otherwise Negated. -/
def section35bVerdict (f : Section35bFacts) : StatutoryVerdict :=
  if f.einkuenfteBeruecksichtigt then
    (if f.erwerbVonTodesWegenUnterlegen && f.antragGestellt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No income items taken into account: § 35b Abs. 1 is not engaged. -/
def factsSilent : Section35bFacts :=
  { einkuenfteBeruecksichtigt := false, erwerbVonTodesWegenUnterlegen := false,
    antragGestellt := false }

/-- All conditions met: income items considered, subject to inheritance tax within the window,
    and applied for. -/
def factsHolds : Section35bFacts :=
  { einkuenfteBeruecksichtigt := true, erwerbVonTodesWegenUnterlegen := true,
    antragGestellt := true }

/-- Same as factsHolds, but no Antrag has been filed. -/
def factsNoAntrag : Section35bFacts :=
  { einkuenfteBeruecksichtigt := true, erwerbVonTodesWegenUnterlegen := true,
    antragGestellt := false }

/-- Income items considered, but neither the window condition nor the Antrag holds. -/
def factsMultiFail : Section35bFacts :=
  { einkuenfteBeruecksichtigt := true, erwerbVonTodesWegenUnterlegen := false,
    antragGestellt := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section35bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section35bVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section35bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Antrag from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section35bVerdict factsHolds = StatutoryVerdict.holds ∧
    section35bVerdict factsNoAntrag = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section35bFacts)
    (h : section35bVerdict f = StatutoryVerdict.holds) :
    f.einkuenfteBeruecksichtigt = true ∧ f.erwerbVonTodesWegenUnterlegen = true ∧
    f.antragGestellt = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section35bFacts)
    (h : section35bVerdict f = StatutoryVerdict.silent) :
    f.einkuenfteBeruecksichtigt = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS35b
