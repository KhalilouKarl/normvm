import NormVM.DeonticCore

-- PStG § 48 Abs. 1 (Berichtigung auf Anordnung des Gerichts): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.PstgS48

open NormVM.DeonticCore

/-- The three elements of PStG § 48 Abs. 1 as Boolean facts about one case. -/
structure Pstg48Facts where
  /-- Ein abgeschlossener Registereintrag soll berichtigt werden. -/
  abgeschlossenerRegistereintrag : Bool
  /-- Der Fall ist ein Fall des § 47 (Ausnahme). -/
  fallDes47 : Bool
  /-- Die Berichtigung erfolgt auf Anordnung des Gerichts. -/
  gerichtsanordnung : Bool
  deriving DecidableEq, Repr

/-- Silent unless a closed register entry is to be corrected outside the § 47 cases;
    Holds only when the correction is ordered by the court; otherwise Negated. -/
def pstg48Verdict (f : Pstg48Facts) : StatutoryVerdict :=
  if f.abgeschlossenerRegistereintrag && !f.fallDes47 then
    (if f.gerichtsanordnung then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Closed entry, but not ordered by the court (outside § 47). -/
def factsNoOrder : Pstg48Facts :=
  { abgeschlossenerRegistereintrag := true, fallDes47 := false, gerichtsanordnung := false }

/-- No closed entry: the rule is not engaged. -/
def factsSilent : Pstg48Facts :=
  { abgeschlossenerRegistereintrag := false, fallDes47 := false, gerichtsanordnung := false }

/-- Closed entry within a § 47 case: the court-order requirement is carved out, rule not engaged. -/
def factsCarveOut : Pstg48Facts :=
  { abgeschlossenerRegistereintrag := true, fallDes47 := true, gerichtsanordnung := false }

/-- Closed entry, outside § 47, ordered by the court: all conditions met. -/
def factsHolds : Pstg48Facts :=
  { abgeschlossenerRegistereintrag := true, fallDes47 := false, gerichtsanordnung := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : pstg48Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: no court order. -/
theorem negated_witness : pstg48Verdict factsNoOrder = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: closed entry, outside § 47, court order. -/
theorem holds_witness : pstg48Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the court-order element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    pstg48Verdict factsHolds = StatutoryVerdict.holds ∧
    pstg48Verdict { factsHolds with gerichtsanordnung := false } = StatutoryVerdict.negated := by
  decide

/-- Carve-out boundary: changing only the § 47 element from false to true flips Holds to Silent. -/
theorem carve_out_boundary_witness :
    pstg48Verdict { factsHolds with fallDes47 := true } = StatutoryVerdict.silent := by
  decide

/-- Holds forces every condition: closed entry, outside § 47, and court order. -/
theorem holds_requires_all_elements (f : Pstg48Facts)
    (h : pstg48Verdict f = StatutoryVerdict.holds) :
    f.abgeschlossenerRegistereintrag = true ∧ f.fallDes47 = false ∧
    f.gerichtsanordnung = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.PstgS48
