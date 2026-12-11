import NormVM.DeonticCore

-- BetrVG § 99 Abs. 3 Satz 2 (Zustimmungsfiktion): formal condition set and verdict.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BetrvgS99

open NormVM.DeonticCore

/-- The two Boolean facts of § 99 Abs. 3 Satz 2 about one personelle Maßnahme. -/
structure Section99Facts where
  /-- E1: der Arbeitgeber hat den Betriebsrat unterrichtet (Fristbeginn). -/
  unterrichtungErfolgt : Bool
  /-- E2: der Betriebsrat hat die Verweigerung innerhalb der Frist schriftlich mitgeteilt. -/
  verweigerungSchriftlichInFrist : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 99 Abs. 3 verdict. Silent when there was no Unterrichtung;
    Holds (Zustimmung gilt als erteilt) when Unterrichtung occurred and no written
    refusal was sent within the period; otherwise Negated. -/
def section99Verdict (f : Section99Facts) : StatutoryVerdict :=
  if f.unterrichtungErfolgt then
    (if f.verweigerungSchriftlichInFrist then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

/-- No Unterrichtung: § 99 Abs. 3 is not engaged. -/
def factsSilent : Section99Facts :=
  { unterrichtungErfolgt := false, verweigerungSchriftlichInFrist := false }

/-- Unterrichtung occurred and the works council refused in writing within the period. -/
def factsNegated : Section99Facts :=
  { unterrichtungErfolgt := true, verweigerungSchriftlichInFrist := true }

/-- Unterrichtung occurred and no written refusal was sent within the period. -/
def factsHolds : Section99Facts :=
  { unterrichtungErfolgt := true, verweigerungSchriftlichInFrist := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section99Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a written refusal within the period blocks the deemed consent. -/
theorem negated_witness : section99Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: no written refusal within the period after Unterrichtung. -/
theorem holds_witness : section99Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two facts differ only in E2, and that single change
    flips Holds to Negated. -/
theorem boundary_witness :
    factsHolds.unterrichtungErfolgt = factsNegated.unterrichtungErfolgt ∧
    factsHolds.verweigerungSchriftlichInFrist ≠ factsNegated.verweigerungSchriftlichInFrist ∧
    section99Verdict factsHolds = StatutoryVerdict.holds ∧
    section99Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces Unterrichtung and the absence of a written refusal within the period. -/
theorem holds_requires_unterrichtung_and_no_refusal (f : Section99Facts)
    (h : section99Verdict f = StatutoryVerdict.holds) :
    f.unterrichtungErfolgt = true ∧ f.verweigerungSchriftlichInFrist = false := by
  cases f with
  | mk u v =>
    cases u <;> cases v <;> revert h <;> decide

/-- Silent is reached only when no Unterrichtung occurred. -/
theorem silent_requires_no_unterrichtung (f : Section99Facts)
    (h : section99Verdict f = StatutoryVerdict.silent) :
    f.unterrichtungErfolgt = false := by
  cases f with
  | mk u v =>
    cases u <;> cases v <;> revert h <;> decide

end NormVM.Clusters.BetrvgS99
