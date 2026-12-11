import NormVM.DeonticCore

-- SGB III § 119 Satz 2 (Übergangsgeld in Höhe des Arbeitslosengeldes): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.Sgb3S119

open NormVM.DeonticCore

/-- The three condition elements of SGB III § 119 Satz 2 as Boolean facts about one case. -/
structure Sgb119Facts where
  /-- Trigger: Teilnahme an einer Maßnahme, für die die allgemeinen Leistungen erbracht werden. -/
  teilnahmeAllgemeineLeistungen : Bool
  /-- Kein Anspruch auf Arbeitslosengeld bei beruflicher Weiterbildung besteht. -/
  keinAnspruchAlgWeiterbildung : Bool
  /-- Bei Teilnahme an einer Maßnahme mit besonderen Leistungen würde Übergangsgeld erhalten. -/
  uebergangsgeldBeiBesonderen : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three elements hold;
    otherwise Negated. -/
def sgb119Verdict (f : Sgb119Facts) : StatutoryVerdict :=
  if f.teilnahmeAllgemeineLeistungen then
    (if f.keinAnspruchAlgWeiterbildung && f.uebergangsgeldBeiBesonderen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No participation in a measure with general benefits: the rule is not engaged. -/
def factsSilent : Sgb119Facts :=
  { teilnahmeAllgemeineLeistungen := false, keinAnspruchAlgWeiterbildung := false,
    uebergangsgeldBeiBesonderen := false }

/-- Participation engaged, but an entitlement to Arbeitslosengeld exists. -/
def factsNegated : Sgb119Facts :=
  { teilnahmeAllgemeineLeistungen := true, keinAnspruchAlgWeiterbildung := false,
    uebergangsgeldBeiBesonderen := true }

/-- All three elements met. -/
def factsHolds : Sgb119Facts :=
  { teilnahmeAllgemeineLeistungen := true, keinAnspruchAlgWeiterbildung := true,
    uebergangsgeldBeiBesonderen := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgb119Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : sgb119Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : sgb119Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the entitlement element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    sgb119Verdict factsHolds = StatutoryVerdict.holds ∧
    sgb119Verdict { factsHolds with keinAnspruchAlgWeiterbildung := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element. -/
theorem holds_requires_all_elements (f : Sgb119Facts)
    (h : sgb119Verdict f = StatutoryVerdict.holds) :
    f.teilnahmeAllgemeineLeistungen = true ∧ f.keinAnspruchAlgWeiterbildung = true ∧
    f.uebergangsgeldBeiBesonderen = true := by
  cases f with
  | mk t k u =>
    cases t <;> cases k <;> cases u <;> revert h <;> decide

end NormVM.Clusters.Sgb3S119
