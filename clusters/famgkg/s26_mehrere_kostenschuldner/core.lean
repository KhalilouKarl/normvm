import NormVM.DeonticCore

-- FamGKG § 26 Abs. 4 (Vergleich nach § 24 Nummer 2): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamgkgS26

open NormVM.DeonticCore

/-- The four elements of FamGKG § 26 Abs. 4 as Boolean facts about one case. -/
structure Famgkg26Facts where
  /-- Trigger: Kostenschuldner haftet aufgrund des § 24 Nummer 2. -/
  haftungNach24Nr2 : Bool
  /-- Nr. 1: Kosten in einem vor Gericht abgeschlossenen, gegenüber dem Gericht angenommenen
      oder gerichtlich gebilligten Vergleich übernommen. -/
  kostenImVergleichUebernommen : Bool
  /-- Nr. 2: Vergleich (bei gerichtlich gebilligtem Vergleich allein die Kostenverteilung)
      von dem Gericht vorgeschlagen worden. -/
  vergleichVomGerichtVorgeschlagen : Bool
  /-- Nr. 3: Gericht hat im Vergleichsvorschlag ausdrücklich festgestellt, dass die Kostenregelung
      der sonst zu erwartenden Kostenentscheidung entspricht. -/
  kostenregelungEntsprichtKostenentscheidung : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three
    conditions hold; otherwise Negated. -/
def famgkg26Verdict (f : Famgkg26Facts) : StatutoryVerdict :=
  if f.haftungNach24Nr2 then
    (if f.kostenImVergleichUebernommen && f.vergleichVomGerichtVorgeschlagen
        && f.kostenregelungEntsprichtKostenentscheidung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No § 24 Nummer 2 liability: the rule is not engaged. -/
def factsSilent : Famgkg26Facts :=
  { haftungNach24Nr2 := false, kostenImVergleichUebernommen := false,
    vergleichVomGerichtVorgeschlagen := false, kostenregelungEntsprichtKostenentscheidung := false }

/-- Liability under § 24 Nummer 2, but no settlement cost takeover. -/
def factsNoSettlement : Famgkg26Facts :=
  { haftungNach24Nr2 := true, kostenImVergleichUebernommen := false,
    vergleichVomGerichtVorgeschlagen := false, kostenregelungEntsprichtKostenentscheidung := false }

/-- All four elements present. -/
def factsHolds : Famgkg26Facts :=
  { haftungNach24Nr2 := true, kostenImVergleichUebernommen := true,
    vergleichVomGerichtVorgeschlagen := true, kostenregelungEntsprichtKostenentscheidung := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : famgkg26Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : famgkg26Verdict factsNoSettlement = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four elements present. -/
theorem holds_witness : famgkg26Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the Nr. 3 element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    famgkg26Verdict factsHolds = StatutoryVerdict.holds ∧
    famgkg26Verdict { factsHolds with kostenregelungEntsprichtKostenentscheidung := false }
      = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element, including the trigger and all three Nr. 1 to 3 conditions. -/
theorem holds_requires_all_elements (f : Famgkg26Facts)
    (h : famgkg26Verdict f = StatutoryVerdict.holds) :
    f.haftungNach24Nr2 = true ∧ f.kostenImVergleichUebernommen = true ∧
    f.vergleichVomGerichtVorgeschlagen = true ∧
    f.kostenregelungEntsprichtKostenentscheidung = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.FamgkgS26
