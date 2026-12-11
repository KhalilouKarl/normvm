import NormVM.DeonticCore

-- EStG § 63 Abs. 1 (Berücksichtigung von Kindern): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS63

open NormVM.DeonticCore

/-- Conditions of EStG § 63 Abs. 1 as Boolean facts about one child. -/
structure Section63Facts where
  /-- Trigger: das Kind gehört zu einer Kategorie der Aufzählung in Satz 1 Nr. 1 bis 3. -/
  listedChildCategory : Bool
  /-- Satz 3 und 4: Identifizierung (IdNr, bzw. anderer geeigneter Weise bei nicht steuerpflichtigem Kind). -/
  identifiedForConsideration : Bool
  /-- Satz 6: Wohnsitz oder gewöhnlicher Aufenthalt im Geltungsbereich, oder Haushalt eines Berechtigten. -/
  residenceOrHousehold : Bool
  /-- Satz 7: Kind im Sinne von § 2 Abs. 4 Satz 2 BKGG (Ausschluss). -/
  bkggS2Abs4Child : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the child is not in a listed category;
    Holds only when the identification and residence-or-household conditions hold and the
    BKGG exclusion is absent; otherwise Negated. -/
def section63Verdict (f : Section63Facts) : StatutoryVerdict :=
  if f.listedChildCategory then
    (if f.identifiedForConsideration && f.residenceOrHousehold && !f.bkggS2Abs4Child
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No listed child category: § 63 Abs. 1 is not engaged. -/
def factsSilent : Section63Facts :=
  { listedChildCategory := false, identifiedForConsideration := false,
    residenceOrHousehold := false, bkggS2Abs4Child := false }

/-- Listed child, identified, residing in scope, not a BKGG child: all conditions met. -/
def factsHolds : Section63Facts :=
  { listedChildCategory := true, identifiedForConsideration := true,
    residenceOrHousehold := true, bkggS2Abs4Child := false }

/-- Same as factsHolds, but without residence in scope and without household membership. -/
def factsNoResidence : Section63Facts :=
  { listedChildCategory := true, identifiedForConsideration := true,
    residenceOrHousehold := false, bkggS2Abs4Child := false }

/-- Several conditions failing: not identified and BKGG child. -/
def factsMultiFail : Section63Facts :=
  { listedChildCategory := true, identifiedForConsideration := false,
    residenceOrHousehold := false, bkggS2Abs4Child := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section63Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section63Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section63Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the residence-or-household condition from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section63Verdict factsHolds = StatutoryVerdict.holds ∧
    section63Verdict factsNoResidence = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 and the absence of the BKGG exclusion. -/
theorem holds_requires_all_elements (f : Section63Facts)
    (h : section63Verdict f = StatutoryVerdict.holds) :
    f.listedChildCategory = true ∧ f.identifiedForConsideration = true ∧
    f.residenceOrHousehold = true ∧ f.bkggS2Abs4Child = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the child is not in a listed category. -/
theorem silent_requires_no_category (f : Section63Facts)
    (h : section63Verdict f = StatutoryVerdict.silent) :
    f.listedChildCategory = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.EstgS63
