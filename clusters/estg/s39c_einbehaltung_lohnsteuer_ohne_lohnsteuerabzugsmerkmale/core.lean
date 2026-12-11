import NormVM.DeonticCore

-- EStG § 39c Abs. 3 Satz 1 (Pauschale 20 Prozent für einen sonstigen Bezug durch einen Dritten):
-- formal conditions. Scientific research artifact. Provides no legal or tax advice.
-- See literate.norm.md.

namespace NormVM.Clusters.EstgS39c

open NormVM.DeonticCore

/-- Conditions of EStG § 39c Abs. 3 Satz 1 as facts about one sonstiger Bezug. -/
structure Section39cFacts where
  /-- Trigger: ein Fall des § 38 Absatz 3a Satz 1 liegt vor. -/
  fall38Abs3aSatz1 : Bool
  /-- Maßgebender Jahresarbeitslohn nach § 39b Absatz 3 zuzüglich des sonstigen Bezugs, in Cent. -/
  jahresarbeitslohnPlusBezugCents : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the § 38 Abs. 3a Satz 1 case is absent;
    Holds when the case applies and the amount does not exceed 10 000 Euro (1000000 cents);
    otherwise Negated. -/
def section39cVerdict (f : Section39cFacts) : StatutoryVerdict :=
  if f.fall38Abs3aSatz1 then
    (if f.jahresarbeitslohnPlusBezugCents ≤ 1000000 then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No § 38 Abs. 3a Satz 1 case: § 39c Abs. 3 is not engaged. -/
def factsSilent : Section39cFacts :=
  { fall38Abs3aSatz1 := false, jahresarbeitslohnPlusBezugCents := 500000 }

/-- Case applies and the amount is 5 000 Euro: Holds. -/
def factsHolds : Section39cFacts :=
  { fall38Abs3aSatz1 := true, jahresarbeitslohnPlusBezugCents := 500000 }

/-- Case applies and the amount is 10 000 Euro exactly: still Holds (threshold inclusive). -/
def factsHoldsAtThreshold : Section39cFacts :=
  { fall38Abs3aSatz1 := true, jahresarbeitslohnPlusBezugCents := 1000000 }

/-- Same as factsHolds, but the amount is one cent above 10 000 Euro. -/
def factsOneCentOver : Section39cFacts :=
  { fall38Abs3aSatz1 := true, jahresarbeitslohnPlusBezugCents := 1000001 }

/-- Case applies and the amount is well above the threshold: Negated. -/
def factsFarOver : Section39cFacts :=
  { fall38Abs3aSatz1 := true, jahresarbeitslohnPlusBezugCents := 2500000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section39cVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section39cVerdict factsFarOver = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section39cVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: raising the amount by one cent above 10 000 Euro turns Holds into Negated.
    Only jahresarbeitslohnPlusBezugCents differs between the two facts. -/
theorem boundary_witness :
    section39cVerdict factsHoldsAtThreshold = StatutoryVerdict.holds ∧
    section39cVerdict factsOneCentOver = StatutoryVerdict.negated := by
  decide

/-- Holds forces the § 38 Abs. 3a Satz 1 case and an amount not above 10 000 Euro. -/
theorem holds_requires_all_elements (f : Section39cFacts)
    (h : section39cVerdict f = StatutoryVerdict.holds) :
    f.fall38Abs3aSatz1 = true ∧ f.jahresarbeitslohnPlusBezugCents ≤ 1000000 := by
  unfold section39cVerdict at h
  split at h
  · rename_i hcase
    split at h
    · rename_i hle
      exact ⟨hcase, hle⟩
    · cases h
  · cases h

/-- Silent is reached only when the § 38 Abs. 3a Satz 1 case is absent. -/
theorem silent_requires_no_case (f : Section39cFacts)
    (h : section39cVerdict f = StatutoryVerdict.silent) :
    f.fall38Abs3aSatz1 = false := by
  unfold section39cVerdict at h
  split at h
  · split at h <;> cases h
  · rename_i hcase
    exact Bool.eq_false_iff.mpr hcase

end NormVM.Clusters.EstgS39c
