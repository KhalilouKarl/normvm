import NormVM.DeonticCore

-- EStG § 64 Abs. 3 Satz 1 und 2 (Kindergeld bei Unterhaltsrenten): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS64

open NormVM.DeonticCore

/-- Conditions of EStG § 64 Abs. 3 Satz 1 and 2 as facts about one child.
    Amounts are integers in EUR cents. -/
structure Section64Facts where
  /-- Trigger: das Kind ist nicht in den Haushalt eines Berechtigten aufgenommen (Satz 1). -/
  childOutsideHousehold : Bool
  /-- Unterhaltsrente, die diese berechtigte Person dem Kind zahlt (0 bei keiner Zahlung). -/
  ownRenteCents : Int
  /-- Höchste Unterhaltsrente, die eine andere berechtigte Person dem Kind zahlt (0 bei keiner Zahlung). -/
  highestOtherRenteCents : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the child is in an entitled person's household, or when
    the two amounts are equal (Abs. 3 Satz 3 governs then). Holds when this person's pension is
    strictly higher than the highest pension of the others. Otherwise Negated. -/
def section64Verdict (f : Section64Facts) : StatutoryVerdict :=
  if f.childOutsideHousehold && decide (f.ownRenteCents ≠ f.highestOtherRenteCents) then
    (if decide (f.highestOtherRenteCents < f.ownRenteCents) then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Child in an entitled person's household: § 64 Abs. 3 is not engaged. -/
def factsSilent : Section64Facts :=
  { childOutsideHousehold := false, ownRenteCents := 50000, highestOtherRenteCents := 30000 }

/-- Child outside all entitled households; this person pays the highest pension. -/
def factsHolds : Section64Facts :=
  { childOutsideHousehold := true, ownRenteCents := 50000, highestOtherRenteCents := 30000 }

/-- Same as factsHolds, but another entitled person pays a higher pension. -/
def factsOutbid : Section64Facts :=
  { childOutsideHousehold := true, ownRenteCents := 50000, highestOtherRenteCents := 60000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section64Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section64Verdict factsOutbid = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section64Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the same child, with this person's pension raised by one cent above the
    other pension (30001 vs 30000), turns Silent (equal amounts, Satz 3) into Holds. -/
theorem boundary_witness :
    section64Verdict { childOutsideHousehold := true, ownRenteCents := 30000,
                       highestOtherRenteCents := 30000 } = StatutoryVerdict.silent ∧
    section64Verdict { childOutsideHousehold := true, ownRenteCents := 30001,
                       highestOtherRenteCents := 30000 } = StatutoryVerdict.holds := by
  decide

/-- Holds forces the trigger and a strictly higher own pension than the highest other pension. -/
theorem holds_requires_all_elements (f : Section64Facts)
    (h : section64Verdict f = StatutoryVerdict.holds) :
    f.childOutsideHousehold = true ∧ f.highestOtherRenteCents < f.ownRenteCents := by
  unfold section64Verdict at h
  split at h
  · rename_i hT
    split at h
    · rename_i hL
      constructor
      · exact ((Bool.and_eq_true _ _).mp hT).1
      · exact of_decide_eq_true hL
    · cases h
  · cases h

end NormVM.Clusters.EstgS64
