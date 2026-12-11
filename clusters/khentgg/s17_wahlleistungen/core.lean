import NormVM.DeonticCore

-- KHEntgG § 17 Abs. 1 Satz 1 (Wahlleistungen): formal condition test for separately billable services.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.KhentggS17

open NormVM.DeonticCore

/-- The three elements of KHEntgG § 17 Abs. 1 Satz 1 as Boolean facts about one case. -/
structure Khentgg17Facts where
  /-- Trigger: Leistung ist andere als die allgemeinen Krankenhausleistungen. -/
  andereAlsAllgemeineLeistung : Bool
  /-- Die allgemeinen Krankenhausleistungen werden durch die Wahlleistungen nicht beeinträchtigt. -/
  allgemeineLeistungenUnbeeintraechtigt : Bool
  /-- Die gesonderte Berechnung ist mit dem Krankenhaus vereinbart. -/
  gesonderteBerechnungVereinbart : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three elements hold;
    otherwise Negated. -/
def khentgg17Verdict (f : Khentgg17Facts) : StatutoryVerdict :=
  if f.andereAlsAllgemeineLeistung then
    (if f.allgemeineLeistungenUnbeeintraechtigt && f.gesonderteBerechnungVereinbart
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No other-than-general service: the rule is not engaged. -/
def factsSilent : Khentgg17Facts :=
  { andereAlsAllgemeineLeistung := false, allgemeineLeistungenUnbeeintraechtigt := false,
    gesonderteBerechnungVereinbart := false }

/-- Other-than-general service, but separate billing is not agreed. -/
def factsNotAgreed : Khentgg17Facts :=
  { andereAlsAllgemeineLeistung := true, allgemeineLeistungenUnbeeintraechtigt := true,
    gesonderteBerechnungVereinbart := false }

/-- Other-than-general service, general services not impaired, separate billing agreed: all elements met. -/
def factsHolds : Khentgg17Facts :=
  { andereAlsAllgemeineLeistung := true, allgemeineLeistungenUnbeeintraechtigt := true,
    gesonderteBerechnungVereinbart := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : khentgg17Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: separate billing not agreed. -/
theorem negated_witness : khentgg17Verdict factsNotAgreed = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three elements met. -/
theorem holds_witness : khentgg17Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the agreement element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    khentgg17Verdict factsHolds = StatutoryVerdict.holds ∧
    khentgg17Verdict { factsHolds with gesonderteBerechnungVereinbart := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element, including the agreement element. -/
theorem holds_requires_all_elements (f : Khentgg17Facts)
    (h : khentgg17Verdict f = StatutoryVerdict.holds) :
    f.andereAlsAllgemeineLeistung = true ∧ f.allgemeineLeistungenUnbeeintraechtigt = true ∧
    f.gesonderteBerechnungVereinbart = true := by
  cases f with
  | mk a u g =>
    cases a <;> cases u <;> cases g <;> revert h <;> decide

end NormVM.Clusters.KhentggS17
