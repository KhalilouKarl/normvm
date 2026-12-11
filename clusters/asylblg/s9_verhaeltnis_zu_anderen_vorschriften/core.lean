import NormVM.DeonticCore

-- AsylbLG § 9 Abs. 3 Satz 2 (Duldung der Fingerabdruckabnahme): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AsylblgS9

open NormVM.DeonticCore

/-- The three condition elements of AsylbLG § 9 Abs. 3 Satz 2 as Boolean facts about one case. -/
structure AsylblgS9Facts where
  /-- Trigger: auf Verlangen der zuständigen Leistungsbehörde. -/
  verlangenLeistungsbehoerde : Bool
  /-- Person beantragt oder bezieht Leistungen als Leistungsberechtigte nach § 1 Abs. 1 Nr. 1, 2, 4, 5 oder 7. -/
  leistungsberechtigterKategorie : Bool
  /-- Abnahme ist nach § 11 Abs. 3a zur Prüfung der Identität erforderlich. -/
  identitaetspruefungErforderlich : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the demand is absent; Holds only when all three conditions hold;
    otherwise Negated. -/
def asylblgS9Verdict (f : AsylblgS9Facts) : StatutoryVerdict :=
  if f.verlangenLeistungsbehoerde then
    (if f.leistungsberechtigterKategorie && f.identitaetspruefungErforderlich
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No demand by the authority: the rule is not engaged. -/
def factsSilent : AsylblgS9Facts :=
  { verlangenLeistungsbehoerde := false, leistungsberechtigterKategorie := false,
    identitaetspruefungErforderlich := false }

/-- Demand made, but the person is not in one of the listed categories. -/
def factsNoCategory : AsylblgS9Facts :=
  { verlangenLeistungsbehoerde := true, leistungsberechtigterKategorie := false,
    identitaetspruefungErforderlich := true }

/-- Demand made, listed category, identity check required: all conditions met. -/
def factsHolds : AsylblgS9Facts :=
  { verlangenLeistungsbehoerde := true, leistungsberechtigterKategorie := true,
    identitaetspruefungErforderlich := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : asylblgS9Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: category missing. -/
theorem negated_witness : asylblgS9Verdict factsNoCategory = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions met. -/
theorem holds_witness : asylblgS9Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the identity-check element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    asylblgS9Verdict factsHolds = StatutoryVerdict.holds ∧
    asylblgS9Verdict { factsHolds with identitaetspruefungErforderlich := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element. -/
theorem holds_requires_all_elements (f : AsylblgS9Facts)
    (h : asylblgS9Verdict f = StatutoryVerdict.holds) :
    f.verlangenLeistungsbehoerde = true ∧ f.leistungsberechtigterKategorie = true ∧
    f.identitaetspruefungErforderlich = true := by
  cases f with
  | mk v k i =>
    cases v <;> cases k <;> cases i <;> revert h <;> decide

end NormVM.Clusters.AsylblgS9
