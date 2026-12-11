import NormVM.DeonticCore

-- StPO § 353 Abs. 2 (Aufhebung der Feststellungen): formal definition of the three conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StpoS353

open NormVM.DeonticCore

/-- The three conditions of StPO § 353 Abs. 2 as Boolean facts about one judgment. -/
structure Section353Facts where
  /-- C1: die dem Urteil zugrunde liegenden Feststellungen (trigger). -/
  underlyingFindings : Bool
  /-- C2: Feststellungen werden durch die Gesetzesverletzung betroffen. -/
  findingsAffected : Bool
  /-- C3: Gesetzesverletzung, wegen deren das Urteil aufgehoben wird. -/
  violationGroundsReversal : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no underlying findings exist;
    Holds only when all three conditions hold; otherwise Negated. -/
def section353Verdict (f : Section353Facts) : StatutoryVerdict :=
  if f.underlyingFindings then
    (if f.findingsAffected && f.violationGroundsReversal
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No underlying findings: § 353 Abs. 2 is not engaged. -/
def factsSilent : Section353Facts :=
  { underlyingFindings := false, findingsAffected := false, violationGroundsReversal := false }

/-- Findings exist, but the violation does not affect them (2 of 3 conditions). -/
def factsUnaffected : Section353Facts :=
  { underlyingFindings := true, findingsAffected := false, violationGroundsReversal := true }

/-- All three conditions hold. -/
def factsAll : Section353Facts :=
  { underlyingFindings := true, findingsAffected := true, violationGroundsReversal := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section353Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section353Verdict factsUnaffected = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section353Verdict factsAll = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two inputs differ only in C2 (findingsAffected);
    C2 true gives Holds, C2 false gives Negated. -/
theorem boundary_witness :
    section353Verdict factsAll = StatutoryVerdict.holds ∧
    section353Verdict factsUnaffected = StatutoryVerdict.negated ∧
    factsAll.underlyingFindings = factsUnaffected.underlyingFindings ∧
    factsAll.violationGroundsReversal = factsUnaffected.violationGroundsReversal ∧
    factsAll.findingsAffected = true ∧ factsUnaffected.findingsAffected = false := by
  decide

/-- Holds forces every condition of § 353 Abs. 2. -/
theorem holds_requires_all_elements (f : Section353Facts)
    (h : section353Verdict f = StatutoryVerdict.holds) :
    f.underlyingFindings = true ∧ f.findingsAffected = true ∧
    f.violationGroundsReversal = true := by
  cases f with
  | mk u a v =>
    cases u <;> cases a <;> cases v <;> revert h <;> decide

/-- Silent is reached only when no underlying findings exist. -/
theorem silent_requires_no_findings (f : Section353Facts)
    (h : section353Verdict f = StatutoryVerdict.silent) :
    f.underlyingFindings = false := by
  cases f with
  | mk u a v =>
    cases u <;> cases a <;> cases v <;> revert h <;> decide

end NormVM.Clusters.StpoS353
