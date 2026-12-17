import NormVM.DeonticCore

-- WissZeitVG § 2 Abs. 2 (Befristung wegen Drittmittelfinanzierung): formal test of four conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.WisszeitvgS2

open NormVM.DeonticCore

/-- The four conditions of WissZeitVG § 2 Abs. 2 as Boolean facts about one fixed-term contract. -/
structure Section2Facts where
  /-- E1: Beschäftigung überwiegend aus Mitteln Dritter finanziert (trigger). -/
  thirdPartyFunded : Bool
  /-- E2: Arbeitsvertrag des in § 1 Abs. 1 Satz 1 genannten Personals. -/
  personnelInScope : Bool
  /-- E3: Finanzierung für eine bestimmte Aufgabe und Zeitdauer bewilligt. -/
  fundingApproved : Bool
  /-- E4: überwiegend der Zweckbestimmung dieser Mittel entsprechend beschäftigt. -/
  employedPerPurpose : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict for Abs. 2. Silent when the funding trigger (E1) is absent;
    Holds only when E1 to E4 all hold; otherwise Negated. -/
def section2Verdict (f : Section2Facts) : StatutoryVerdict :=
  if f.thirdPartyFunded then
    (if f.personnelInScope && f.fundingApproved && f.employedPerPurpose
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No third-party funding: Abs. 2 is not engaged. -/
def factsSilent : Section2Facts :=
  { thirdPartyFunded := false, personnelInScope := false, fundingApproved := false,
    employedPerPurpose := false }

/-- Funded contract, but the funding is not approved for a defined task and period (E3 fails). -/
def factsNoApproval : Section2Facts :=
  { thirdPartyFunded := true, personnelInScope := true, fundingApproved := false,
    employedPerPurpose := true }

/-- All four conditions hold. -/
def factsHolds : Section2Facts :=
  { thirdPartyFunded := true, personnelInScope := true, fundingApproved := true,
    employedPerPurpose := true }

/-- Same as factsHolds except E4 (employment per purpose) fails. -/
def factsNoPurpose : Section2Facts :=
  { factsHolds with employedPerPurpose := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section2Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: funded, but the funding is not approved for task and period. -/
theorem negated_witness : section2Verdict factsNoApproval = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four conditions hold. -/
theorem holds_witness : section2Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: two inputs differing only in E4 (employment per purpose) get different verdicts. -/
theorem boundary_witness :
    section2Verdict factsHolds = StatutoryVerdict.holds ∧
    section2Verdict factsNoPurpose = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition E1 to E4. -/
theorem holds_requires_all_elements (f : Section2Facts)
    (h : section2Verdict f = StatutoryVerdict.holds) :
    f.thirdPartyFunded = true ∧ f.personnelInScope = true ∧
    f.fundingApproved = true ∧ f.employedPerPurpose = true := by
  cases f with
  | mk t p a e =>
    cases t <;> cases p <;> cases a <;> cases e <;> revert h <;> decide

/-- Silent is reached only when the funding trigger E1 is absent. -/
theorem silent_requires_no_funding (f : Section2Facts)
    (h : section2Verdict f = StatutoryVerdict.silent) :
    f.thirdPartyFunded = false := by
  cases f with
  | mk t p a e =>
    cases t <;> cases p <;> cases a <;> cases e <;> revert h <;> decide

end NormVM.Clusters.WisszeitvgS2
