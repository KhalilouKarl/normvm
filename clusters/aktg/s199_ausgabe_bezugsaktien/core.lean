import NormVM.DeonticCore

-- AktG § 199 Abs. 2 (Ausgabe von Bezugsaktien gegen Wandelschuldverschreibungen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS199

open NormVM.DeonticCore

/-- Conditions of AktG § 199 Abs. 2 as Boolean facts about one issuance. -/
structure Section199Facts where
  /-- Trigger: Bezugsaktien werden gegen Wandelschuldverschreibungen ausgegeben. -/
  issuedAgainstConvertibleBonds : Bool
  /-- Satz 1: der Unterschied ist aus einer anderen Gewinnrücklage oder durch Zuzahlung gedeckt. -/
  differenceCovered : Bool
  /-- Satz 2: der Gesamtbetrag der Schuldverschreibungen erreicht den geringsten Ausgabebetrag insgesamt. -/
  bondTotalReachesMinIssueAmount : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no issuance against convertible bonds takes place;
    Holds when the difference is covered or the Satz 2 exception applies;
    otherwise Negated. -/
def section199Verdict (f : Section199Facts) : StatutoryVerdict :=
  if f.issuedAgainstConvertibleBonds then
    (if f.differenceCovered || f.bondTotalReachesMinIssueAmount
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No issuance against convertible bonds: § 199 Abs. 2 is not engaged. -/
def factsSilent : Section199Facts :=
  { issuedAgainstConvertibleBonds := false, differenceCovered := false,
    bondTotalReachesMinIssueAmount := false }

/-- Issuance against convertible bonds with the difference covered by another revenue reserve
    or additional payment; the Satz 2 exception does not apply. -/
def factsHolds : Section199Facts :=
  { issuedAgainstConvertibleBonds := true, differenceCovered := true,
    bondTotalReachesMinIssueAmount := false }

/-- Issuance against convertible bonds where the difference is not covered, but the total
    amount of the bonds reaches the lowest issue amount of the shares in total. -/
def factsExceptionHolds : Section199Facts :=
  { issuedAgainstConvertibleBonds := true, differenceCovered := false,
    bondTotalReachesMinIssueAmount := true }

/-- Issuance against convertible bonds with neither the coverage nor the Satz 2 exception. -/
def factsNegated : Section199Facts :=
  { issuedAgainstConvertibleBonds := true, differenceCovered := false,
    bondTotalReachesMinIssueAmount := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section199Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section199Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section199Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the coverage element from present to absent turns Holds into Negated
    (the Satz 2 exception is absent in both vectors). -/
theorem boundary_witness :
    section199Verdict factsHolds = StatutoryVerdict.holds ∧
    section199Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the two alternatives (coverage or Satz 2 exception). -/
theorem holds_requires_trigger_and_alternative (f : Section199Facts)
    (h : section199Verdict f = StatutoryVerdict.holds) :
    f.issuedAgainstConvertibleBonds = true ∧
    (f.differenceCovered = true ∨ f.bondTotalReachesMinIssueAmount = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no issuance against convertible bonds takes place. -/
theorem silent_requires_no_trigger (f : Section199Facts)
    (h : section199Verdict f = StatutoryVerdict.silent) :
    f.issuedAgainstConvertibleBonds = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS199
