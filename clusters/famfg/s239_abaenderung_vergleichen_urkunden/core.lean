import NormVM.DeonticCore

-- FamFG § 239 Abs. 1 (Abänderung von Vergleichen und Urkunden): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS239

open NormVM.DeonticCore

/-- Conditions of FamFG § 239 Abs. 1 as Boolean facts about one request for modification. -/
structure Section239Facts where
  /-- Trigger: ein Vergleich nach § 794 Abs. 1 Nr. 1 der Zivilprozessordnung oder eine vollstreckbare Urkunde. -/
  instrumentSettlementOrDeed : Bool
  /-- Abs. 1 Satz 1: Verpflichtung zu künftig fällig werdenden wiederkehrenden Leistungen. -/
  recurringFutureObligation : Bool
  /-- Abs. 1 Satz 2: der Antragsteller trägt Tatsachen vor, die die Abänderung rechtfertigen. -/
  factsJustifyChange : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the instrument is neither a settlement under § 794 Abs. 1 Nr. 1 ZPO
    nor an enforceable deed; Holds only when the recurring obligation and the presented facts both hold;
    otherwise Negated. -/
def section239Verdict (f : Section239Facts) : StatutoryVerdict :=
  if f.instrumentSettlementOrDeed then
    (if f.recurringFutureObligation && f.factsJustifyChange
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No settlement and no enforceable deed: § 239 Abs. 1 is not engaged. -/
def factsSilent : Section239Facts :=
  { instrumentSettlementOrDeed := false, recurringFutureObligation := false,
    factsJustifyChange := false }

/-- Instrument with a recurring future obligation and presented facts justifying the change. -/
def factsHolds : Section239Facts :=
  { instrumentSettlementOrDeed := true, recurringFutureObligation := true,
    factsJustifyChange := true }

/-- Same as factsHolds, but no facts justifying the change are presented. -/
def factsNoFacts : Section239Facts :=
  { instrumentSettlementOrDeed := true, recurringFutureObligation := true,
    factsJustifyChange := false }

/-- Instrument without a recurring future obligation and without presented facts. -/
def factsMultiFail : Section239Facts :=
  { instrumentSettlementOrDeed := true, recurringFutureObligation := false,
    factsJustifyChange := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section239Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section239Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section239Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the presented facts from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section239Verdict factsHolds = StatutoryVerdict.holds ∧
    section239Verdict factsNoFacts = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1. -/
theorem holds_requires_all_elements (f : Section239Facts)
    (h : section239Verdict f = StatutoryVerdict.holds) :
    f.instrumentSettlementOrDeed = true ∧ f.recurringFutureObligation = true ∧
    f.factsJustifyChange = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the instrument is not a settlement or enforceable deed. -/
theorem silent_requires_no_instrument (f : Section239Facts)
    (h : section239Verdict f = StatutoryVerdict.silent) :
    f.instrumentSettlementOrDeed = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS239
