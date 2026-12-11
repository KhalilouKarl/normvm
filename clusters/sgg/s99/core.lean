import NormVM.DeonticCore

-- SGG § 99 Abs. 1 (Klageänderung): formal condition test for the admissibility rule.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS99

open NormVM.DeonticCore

/-- The three elements of SGG § 99 Abs. 1 as Boolean facts about one case. -/
structure Sgg99Facts where
  /-- Trigger: eine Änderung der Klage liegt vor. -/
  klageaenderungVorliegt : Bool
  /-- Die übrigen Beteiligten willigen in die Änderung ein. -/
  einwilligungDerBeteiligten : Bool
  /-- Das Gericht hält die Änderung für sachdienlich. -/
  sachdienlichkeitBejaht : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds when the change is
    consented to or held expedient; otherwise Negated. -/
def sgg99Verdict (f : Sgg99Facts) : StatutoryVerdict :=
  if f.klageaenderungVorliegt then
    (if f.einwilligungDerBeteiligten || f.sachdienlichkeitBejaht
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No change of the action: the rule is not engaged. -/
def factsSilent : Sgg99Facts :=
  { klageaenderungVorliegt := false, einwilligungDerBeteiligten := false,
    sachdienlichkeitBejaht := false }

/-- Change present, but neither consent nor expedience. -/
def factsNoConsentNoExpedience : Sgg99Facts :=
  { klageaenderungVorliegt := true, einwilligungDerBeteiligten := false,
    sachdienlichkeitBejaht := false }

/-- Change present, consent given, court does not hold it expedient. -/
def factsConsentOnly : Sgg99Facts :=
  { klageaenderungVorliegt := true, einwilligungDerBeteiligten := true,
    sachdienlichkeitBejaht := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg99Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: change present, neither alternative met. -/
theorem negated_witness : sgg99Verdict factsNoConsentNoExpedience = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: change present and consent given. -/
theorem holds_witness : sgg99Verdict factsConsentOnly = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the consent element from true to false flips Holds to Negated
    (the court does not hold the change expedient). -/
theorem boundary_witness :
    sgg99Verdict factsConsentOnly = StatutoryVerdict.holds ∧
    sgg99Verdict { factsConsentOnly with einwilligungDerBeteiligten := false }
      = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the two alternatives. -/
theorem holds_requires_trigger_and_alternative (f : Sgg99Facts)
    (h : sgg99Verdict f = StatutoryVerdict.holds) :
    f.klageaenderungVorliegt = true ∧
    (f.einwilligungDerBeteiligten = true ∨ f.sachdienlichkeitBejaht = true) := by
  cases f with
  | mk k e s =>
    cases k <;> cases e <;> cases s <;> revert h <;> decide

end NormVM.Clusters.SggS99
