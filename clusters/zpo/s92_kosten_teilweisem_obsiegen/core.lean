import NormVM.DeonticCore

-- ZPO § 92 Abs. 1 Satz 1 (Kostenteilung bei teilweisem Obsiegen): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS92

open NormVM.DeonticCore

/-- The two conditions of § 92 Abs. 1 Satz 1 as Boolean facts about one proceeding. -/
structure Section92Facts where
  /-- Jede Partei obsiegt teils (Wenn jede Partei teils obsiegt). -/
  eachPartyPartlyWins : Bool
  /-- Jede Partei unterliegt teils (teils unterliegt). -/
  eachPartyPartlyLoses : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 92 Abs. 1 Satz 1 verdict. Silent when no party partly prevails;
    Holds only when both conditions hold; otherwise Negated. -/
def section92Verdict (f : Section92Facts) : StatutoryVerdict :=
  if f.eachPartyPartlyWins then
    (if f.eachPartyPartlyLoses then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Partial success only on the one side: § 92 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section92Facts :=
  { eachPartyPartlyWins := false, eachPartyPartlyLoses := true }

/-- Partial success without partial loss: the trigger holds, the second condition fails. -/
def factsNegated : Section92Facts :=
  { eachPartyPartlyWins := true, eachPartyPartlyLoses := false }

/-- Both parties partly prevail and partly lose (1 and 1 of 1 conditions). -/
def factsHolds : Section92Facts :=
  { eachPartyPartlyWins := true, eachPartyPartlyLoses := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section92Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section92Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section92Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the same partial-win fact, with partial loss added,
    flips the verdict from Negated to Holds. -/
theorem boundary_witness :
    section92Verdict factsNegated = StatutoryVerdict.negated ∧
    section92Verdict factsHolds = StatutoryVerdict.holds ∧
    factsNegated.eachPartyPartlyWins = factsHolds.eachPartyPartlyWins ∧
    factsNegated.eachPartyPartlyLoses ≠ factsHolds.eachPartyPartlyLoses := by
  decide

/-- Holds forces both § 92 Abs. 1 Satz 1 conditions. -/
theorem holds_requires_all_elements (f : Section92Facts)
    (h : section92Verdict f = StatutoryVerdict.holds) :
    f.eachPartyPartlyWins = true ∧ f.eachPartyPartlyLoses = true := by
  cases f with
  | mk w l =>
    cases w <;> cases l <;> revert h <;> decide

end NormVM.Clusters.ZpoS92
