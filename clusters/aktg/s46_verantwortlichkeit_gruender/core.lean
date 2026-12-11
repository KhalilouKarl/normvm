import NormVM.DeonticCore

-- AktG § 46 Abs. 4 (Haftung der Gründer für den Ausfall einer Sacheinlage): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS46

open NormVM.DeonticCore

/-- Conditions of AktG § 46 Abs. 4 as Boolean facts about one shortfall. -/
structure Section46Facts where
  /-- Trigger: der Gesellschaft entsteht ein Ausfall. -/
  shortfallArises : Bool
  /-- Ursache: ein Aktionär ist zahlungsunfähig oder unfähig, eine Sacheinlage zu leisten. -/
  shortfallByShareholderIncapacity : Bool
  /-- Gründer hat die Beteiligung in Kenntnis der Unfähigkeit angenommen. -/
  founderAcceptedWithKnowledge : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no shortfall arises; Holds only when every condition
    holds; otherwise Negated. -/
def section46Verdict (f : Section46Facts) : StatutoryVerdict :=
  if f.shortfallArises then
    (if f.shortfallByShareholderIncapacity && f.founderAcceptedWithKnowledge
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No shortfall: § 46 Abs. 4 is not engaged. -/
def factsSilent : Section46Facts :=
  { shortfallArises := false, shortfallByShareholderIncapacity := false,
    founderAcceptedWithKnowledge := false }

/-- Shortfall caused by shareholder incapacity, founder accepted with knowledge: all conditions met. -/
def factsHolds : Section46Facts :=
  { shortfallArises := true, shortfallByShareholderIncapacity := true,
    founderAcceptedWithKnowledge := true }

/-- Same as factsHolds, but the founder did not accept the participation with knowledge. -/
def factsNoKnowledge : Section46Facts :=
  { shortfallArises := true, shortfallByShareholderIncapacity := true,
    founderAcceptedWithKnowledge := false }

/-- Shortfall arises, but no shareholder incapacity and no knowledge. -/
def factsMultiFail : Section46Facts :=
  { shortfallArises := true, shortfallByShareholderIncapacity := false,
    founderAcceptedWithKnowledge := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section46Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section46Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section46Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the founder's knowledge from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section46Verdict factsHolds = StatutoryVerdict.holds ∧
    section46Verdict factsNoKnowledge = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 4. -/
theorem holds_requires_all_elements (f : Section46Facts)
    (h : section46Verdict f = StatutoryVerdict.holds) :
    f.shortfallArises = true ∧ f.shortfallByShareholderIncapacity = true ∧
    f.founderAcceptedWithKnowledge = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no shortfall arises. -/
theorem silent_requires_no_shortfall (f : Section46Facts)
    (h : section46Verdict f = StatutoryVerdict.silent) :
    f.shortfallArises = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS46
