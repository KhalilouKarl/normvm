import NormVM.DeonticCore

-- SGG § 172 Abs. 3 Nr. 4 (Ausschluss der Beschwerde): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS172

open NormVM.DeonticCore

/-- The condition elements of SGG § 172 Abs. 3 Nr. 4 as facts about one case.
    The amount is in euro cents (200 Euro = 20000). -/
structure Sgg172Facts where
  /-- Trigger: Entscheidung nach § 192 Abs. 4. -/
  entscheidungNach192Abs4 : Bool
  /-- In der Hauptsache ist kein Rechtsmittel gegeben. -/
  keinRechtsmittelInHauptsache : Bool
  /-- Wert des Beschwerdegegenstandes in Euro-Cent. -/
  beschwerdegegenstandCents : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when the decision is
    engaged, no appeal remedy exists in the main proceedings and the value does not exceed 20000 cents;
    otherwise Negated. -/
def sgg172Verdict (f : Sgg172Facts) : StatutoryVerdict :=
  if f.entscheidungNach192Abs4 then
    (if f.keinRechtsmittelInHauptsache && decide (f.beschwerdegegenstandCents ≤ 20000)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No decision under § 192 Abs. 4: the rule is not engaged. -/
def factsSilent : Sgg172Facts :=
  { entscheidungNach192Abs4 := false, keinRechtsmittelInHauptsache := false,
    beschwerdegegenstandCents := 30000 }

/-- Decision engaged, but an appeal remedy exists in the main proceedings. -/
def factsNegatedRemedy : Sgg172Facts :=
  { entscheidungNach192Abs4 := true, keinRechtsmittelInHauptsache := false,
    beschwerdegegenstandCents := 0 }

/-- Decision engaged, no remedy in the main proceedings, value exactly at the 200 Euro limit. -/
def factsHolds : Sgg172Facts :=
  { entscheidungNach192Abs4 := true, keinRechtsmittelInHauptsache := true,
    beschwerdegegenstandCents := 20000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg172Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: an appeal remedy exists in the main proceedings. -/
theorem negated_witness : sgg172Verdict factsNegatedRemedy = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : sgg172Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition on the integer threshold: 20000 cents Holds, 20001 cents Negated. -/
theorem boundary_witness :
    sgg172Verdict factsHolds = StatutoryVerdict.holds ∧
    sgg172Verdict { factsHolds with beschwerdegegenstandCents := 20001 } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element, including the value limit. -/
theorem holds_requires_all_elements (f : Sgg172Facts)
    (h : sgg172Verdict f = StatutoryVerdict.holds) :
    f.entscheidungNach192Abs4 = true ∧ f.keinRechtsmittelInHauptsache = true ∧
    f.beschwerdegegenstandCents ≤ 20000 := by
  cases f with
  | mk e k w =>
    unfold sgg172Verdict at h
    split at h
    · rename_i he
      split at h
      · rename_i hc
        rw [Bool.and_eq_true, decide_eq_true_eq] at hc
        exact ⟨he, hc.1, hc.2⟩
      · cases h
    · cases h

end NormVM.Clusters.SggS172
