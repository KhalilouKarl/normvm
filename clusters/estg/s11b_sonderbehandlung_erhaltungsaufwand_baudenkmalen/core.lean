import NormVM.DeonticCore

-- EStG § 11b Abs. 1 Satz 1 (Erhaltungsaufwand bei Baudenkmalen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS11b

open NormVM.DeonticCore

/-- Conditions of EStG § 11b Abs. 1 Satz 1 as Boolean facts about one building. -/
structure Section11bFacts where
  /-- Trigger: im Inland belegenes Gebäude oder Gebäudeteil, das nach landesrechtlichen Vorschriften ein Baudenkmal ist. -/
  baudenkmalImInland : Bool
  /-- Erhaltungsaufwand, der nicht durch Zuschüsse aus öffentlichen Kassen gedeckt ist. -/
  uncoveredByPublicSubsidies : Bool
  /-- Aufwendungen nach Art und Umfang zur Erhaltung als Baudenkmal oder zu sinnvoller Nutzung erforderlich. -/
  necessaryForPreservation : Bool
  /-- Maßnahmen in Abstimmung mit der in § 7i Absatz 2 bezeichneten Stelle vorgenommen. -/
  coordinatedWithAuthority : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the building is not a Baudenkmal in the sense of Satz 1;
    Holds only when every condition of Satz 1 holds; otherwise Negated. -/
def section11bVerdict (f : Section11bFacts) : StatutoryVerdict :=
  if f.baudenkmalImInland then
    (if f.uncoveredByPublicSubsidies && f.necessaryForPreservation && f.coordinatedWithAuthority
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Baudenkmal in the sense of Satz 1: § 11b Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section11bFacts :=
  { baudenkmalImInland := false, uncoveredByPublicSubsidies := false,
    necessaryForPreservation := false, coordinatedWithAuthority := false }

/-- Baudenkmal with all conditions of Satz 1 met. -/
def factsHolds : Section11bFacts :=
  { baudenkmalImInland := true, uncoveredByPublicSubsidies := true,
    necessaryForPreservation := true, coordinatedWithAuthority := true }

/-- Same as factsHolds, but the expenditure is covered by public subsidies. -/
def factsCovered : Section11bFacts :=
  { baudenkmalImInland := true, uncoveredByPublicSubsidies := false,
    necessaryForPreservation := true, coordinatedWithAuthority := true }

/-- Baudenkmal with several conditions failing (not necessary, not coordinated, covered). -/
def factsMultiFail : Section11bFacts :=
  { baudenkmalImInland := true, uncoveredByPublicSubsidies := false,
    necessaryForPreservation := false, coordinatedWithAuthority := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section11bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section11bVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section11bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the subsidy condition from uncovered to covered turns Holds into Negated. -/
theorem boundary_witness :
    section11bVerdict factsHolds = StatutoryVerdict.holds ∧
    section11bVerdict factsCovered = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1. -/
theorem holds_requires_all_elements (f : Section11bFacts)
    (h : section11bVerdict f = StatutoryVerdict.holds) :
    f.baudenkmalImInland = true ∧ f.uncoveredByPublicSubsidies = true ∧
    f.necessaryForPreservation = true ∧ f.coordinatedWithAuthority = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_trigger (f : Section11bFacts)
    (h : section11bVerdict f = StatutoryVerdict.silent) :
    f.baudenkmalImInland = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.EstgS11b
