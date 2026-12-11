import NormVM.DeonticCore

-- VwVfG § 36 Abs. 1 Satz 1 (Nebenbestimmung zu einem Verwaltungsakt mit Anspruch).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS36

open NormVM.DeonticCore

/-- The three conditions of VwVfG § 36 Abs. 1 Satz 1 as Boolean facts about one act. -/
structure Section36Facts where
  /-- A1: ein Verwaltungsakt, auf den ein Anspruch besteht. -/
  claimExists : Bool
  /-- A2: der Verwaltungsakt wird mit einer Nebenbestimmung versehen. -/
  nebenbestimmungAttached : Bool
  /-- A3: durch Rechtsvorschrift zugelassen oder zur Sicherung der gesetzlichen Voraussetzungen. -/
  legitimateBasis : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 36 Abs. 1 Satz 1 verdict. Silent unless a claim-bound act carries an
    ancillary provision; Holds when that provision has a legitimate basis; otherwise Negated. -/
def section36Verdict (f : Section36Facts) : StatutoryVerdict :=
  if f.claimExists && f.nebenbestimmungAttached then
    (if f.legitimateBasis then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No claim-bound act with an ancillary provision: § 36 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section36Facts :=
  { claimExists := false, nebenbestimmungAttached := false, legitimateBasis := false }

/-- Claim-bound act with an ancillary provision that has no legal basis and no securing purpose. -/
def factsUnjustified : Section36Facts :=
  { claimExists := true, nebenbestimmungAttached := true, legitimateBasis := false }

/-- Claim-bound act with an ancillary provision permitted by law or securing requirements. -/
def factsJustified : Section36Facts :=
  { claimExists := true, nebenbestimmungAttached := true, legitimateBasis := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section36Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a claim-bound act with an unjustified ancillary provision. -/
theorem negated_witness : section36Verdict factsUnjustified = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a claim-bound act with a justified ancillary provision. -/
theorem holds_witness : section36Verdict factsJustified = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only the legitimate basis changes Negated to Holds. -/
theorem boundary_witness :
    section36Verdict factsUnjustified = StatutoryVerdict.negated ∧
    section36Verdict factsJustified = StatutoryVerdict.holds ∧
    factsUnjustified.claimExists = factsJustified.claimExists ∧
    factsUnjustified.nebenbestimmungAttached = factsJustified.nebenbestimmungAttached ∧
    factsUnjustified.legitimateBasis = false ∧ factsJustified.legitimateBasis = true := by
  decide

/-- Holds forces both claim and attachment and a legitimate basis. -/
theorem holds_requires_all_elements (f : Section36Facts)
    (h : section36Verdict f = StatutoryVerdict.holds) :
    f.claimExists = true ∧ f.nebenbestimmungAttached = true ∧ f.legitimateBasis = true := by
  cases f with
  | mk c n b =>
    cases c <;> cases n <;> cases b <;> revert h <;> decide

/-- Silent is reached only when the claim-bound attachment condition is absent. -/
theorem silent_requires_no_engagement (f : Section36Facts)
    (h : section36Verdict f = StatutoryVerdict.silent) :
    f.claimExists = false ∨ f.nebenbestimmungAttached = false := by
  cases f with
  | mk c n b =>
    cases c <;> cases n <;> cases b <;> revert h <;> decide

end NormVM.Clusters.VwvfgS36
