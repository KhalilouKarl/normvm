import NormVM.DeonticCore

-- BGB § 249 Abs. 2 Satz 1 (Geldbetrag statt Herstellung bei Verletzung einer Person
-- oder Beschädigung einer Sache). Scientific research artifact. Provides no legal or
-- tax advice. See literate.norm.md.

namespace NormVM.Clusters.BgbS249

open NormVM.DeonticCore

/-- The two elements of BGB § 249 Abs. 2 Satz 1 as Boolean facts about one claim. -/
structure Section249Facts where
  /-- E1: Schadensersatz ist zu leisten (Abs. 2 setzt dies voraus). -/
  damagesOwed : Bool
  /-- E2: der Schadensersatz beruht auf Verletzung einer Person oder Beschädigung einer Sache. -/
  injuryOrPropertyDamage : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 249 Abs. 2 Satz 1 verdict. Silent when no damages are owed;
    Holds only when damages are owed and rest on injury or property damage; otherwise Negated. -/
def section249Verdict (f : Section249Facts) : StatutoryVerdict :=
  if f.damagesOwed then
    (if f.injuryOrPropertyDamage then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No damages owed: § 249 Abs. 2 Satz 1 is not engaged. -/
def factsSilent : Section249Facts :=
  { damagesOwed := false, injuryOrPropertyDamage := false }

/-- Damages owed on a basis other than injury or property damage. -/
def factsNegated : Section249Facts :=
  { damagesOwed := true, injuryOrPropertyDamage := false }

/-- Damages owed because of injury to a person or damage to a thing. -/
def factsHolds : Section249Facts :=
  { damagesOwed := true, injuryOrPropertyDamage := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section249Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section249Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section249Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two inputs differ only in E2, and the verdict flips
    from Negated to Holds. -/
theorem boundary_witness :
    factsNegated.damagesOwed = factsHolds.damagesOwed ∧
    factsNegated.injuryOrPropertyDamage = false ∧ factsHolds.injuryOrPropertyDamage = true ∧
    section249Verdict factsNegated = StatutoryVerdict.negated ∧
    section249Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Holds forces both elements. -/
theorem holds_requires_all_elements (f : Section249Facts)
    (h : section249Verdict f = StatutoryVerdict.holds) :
    f.damagesOwed = true ∧ f.injuryOrPropertyDamage = true := by
  cases f with
  | mk d i =>
    cases d <;> cases i <;> revert h <;> decide

end NormVM.Clusters.BgbS249
