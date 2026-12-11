import NormVM.DeonticCore

-- SGB III § 95 Satz 1 (Anspruch auf Kurzarbeitergeld): formal condition test for the first sentence.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.Sgb3S95

open NormVM.DeonticCore

/-- The four condition elements of SGB III § 95 Satz 1 as Boolean facts about one case. -/
structure Sgb3S95Facts where
  /-- Trigger: ein erheblicher Arbeitsausfall mit Entgeltausfall liegt vor (Satz 1 Nr. 1). -/
  erheblicherArbeitsausfall : Bool
  /-- Die betrieblichen Voraussetzungen sind erfüllt (Satz 1 Nr. 2). -/
  betrieblicheVoraussetzungen : Bool
  /-- Die persönlichen Voraussetzungen sind erfüllt (Satz 1 Nr. 3). -/
  persoenlicheVoraussetzungen : Bool
  /-- Der Arbeitsausfall ist der Agentur für Arbeit angezeigt worden (Satz 1 Nr. 4). -/
  arbeitsausfallAngezeigt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all four conditions hold;
    otherwise Negated. -/
def sgb3S95Verdict (f : Sgb3S95Facts) : StatutoryVerdict :=
  if f.erheblicherArbeitsausfall then
    (if f.betrieblicheVoraussetzungen && f.persoenlicheVoraussetzungen && f.arbeitsausfallAngezeigt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No considerable work stoppage: the rule is not engaged. -/
def factsSilent : Sgb3S95Facts :=
  { erheblicherArbeitsausfall := false, betrieblicheVoraussetzungen := false,
    persoenlicheVoraussetzungen := false, arbeitsausfallAngezeigt := false }

/-- Work stoppage present, but the operational requirements are not met. -/
def factsNoOperational : Sgb3S95Facts :=
  { erheblicherArbeitsausfall := true, betrieblicheVoraussetzungen := false,
    persoenlicheVoraussetzungen := true, arbeitsausfallAngezeigt := true }

/-- All four conditions met. -/
def factsHolds : Sgb3S95Facts :=
  { erheblicherArbeitsausfall := true, betrieblicheVoraussetzungen := true,
    persoenlicheVoraussetzungen := true, arbeitsausfallAngezeigt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgb3S95Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: operational requirements missing. -/
theorem negated_witness : sgb3S95Verdict factsNoOperational = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four conditions met. -/
theorem holds_witness : sgb3S95Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the notification element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    sgb3S95Verdict factsHolds = StatutoryVerdict.holds ∧
    sgb3S95Verdict { factsHolds with arbeitsausfallAngezeigt := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element, including the notification condition. -/
theorem holds_requires_all_elements (f : Sgb3S95Facts)
    (h : sgb3S95Verdict f = StatutoryVerdict.holds) :
    f.erheblicherArbeitsausfall = true ∧ f.betrieblicheVoraussetzungen = true ∧
    f.persoenlicheVoraussetzungen = true ∧ f.arbeitsausfallAngezeigt = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.Sgb3S95
