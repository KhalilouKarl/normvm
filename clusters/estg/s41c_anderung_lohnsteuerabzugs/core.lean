import NormVM.DeonticCore

-- EStG § 41c Abs. 4 Satz 2 (Nachforderung durch das Finanzamt): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS41c

open NormVM.DeonticCore

/-- Conditions of EStG § 41c Abs. 4 Satz 2 as facts about one case. Amounts are in cents. -/
structure Section41cFacts where
  /-- Trigger: ein Fall des Abs. 4 Satz 1 liegt vor (Nummer 1 oder Nummer 2). -/
  faelleAbs4Satz1 : Bool
  /-- Satz 2: der nachzufordernde Betrag, in Cent. -/
  nachzufordernderBetragCents : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no case of Abs. 4 Satz 1 applies;
    Holds when the amount exceeds 10 Euro (1000 cents); otherwise Negated. -/
def section41cVerdict (f : Section41cFacts) : StatutoryVerdict :=
  if f.faelleAbs4Satz1 then
    (if 1000 < f.nachzufordernderBetragCents then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No case of Abs. 4 Satz 1: the rule is not engaged. -/
def factsSilent : Section41cFacts :=
  { faelleAbs4Satz1 := false, nachzufordernderBetragCents := 0 }

/-- A case of Abs. 4 Satz 1 and an amount above 10 Euro. -/
def factsHolds : Section41cFacts :=
  { faelleAbs4Satz1 := true, nachzufordernderBetragCents := 100000 }

/-- A case of Abs. 4 Satz 1 and an amount of zero. -/
def factsNegated : Section41cFacts :=
  { faelleAbs4Satz1 := true, nachzufordernderBetragCents := 0 }

/-- Boundary, upper side: 1001 cents (above 10 Euro). -/
def factsAbove : Section41cFacts :=
  { faelleAbs4Satz1 := true, nachzufordernderBetragCents := 1001 }

/-- Boundary, lower side: exactly 1000 cents (10 Euro is not exceeded). -/
def factsAt : Section41cFacts :=
  { faelleAbs4Satz1 := true, nachzufordernderBetragCents := 1000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section41cVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section41cVerdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section41cVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: 1001 cents gives Holds, 1000 cents (only the amount differs) gives Negated. -/
theorem boundary_witness :
    section41cVerdict factsAbove = StatutoryVerdict.holds ∧
    section41cVerdict factsAt = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and an amount strictly above 1000 cents. -/
theorem holds_requires_all_elements (f : Section41cFacts)
    (h : section41cVerdict f = StatutoryVerdict.holds) :
    f.faelleAbs4Satz1 = true ∧ 1000 < f.nachzufordernderBetragCents := by
  unfold section41cVerdict at h
  split at h
  · rename_i hf
    split at h
    · rename_i hb
      exact ⟨hf, hb⟩
    · cases h
  · cases h

end NormVM.Clusters.EstgS41c
