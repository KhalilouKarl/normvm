import NormVM.DeonticCore

-- ZPO § 116 Nr. 2 (Prozesskostenhilfe fuer eine juristische Person oder parteifaehige Vereinigung):
-- formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS116

open NormVM.DeonticCore

/-- Conditions of ZPO § 116 Nr. 2 as Boolean facts about one applicant party. -/
structure Section116Facts where
  /-- Trigger: die Partei ist eine juristische Person oder parteifaehige Vereinigung. -/
  legalPersonOrAssociation : Bool
  /-- Gruendung und Ansaessigkeit im Inland, in einem anderen EU-Mitgliedstaat
      oder in einem anderen EWR-Vertragsstaat. -/
  foundedAndSeatedInScope : Bool
  /-- Die Kosten koennen weder von der Partei noch von den wirtschaftlich Beteiligten
      aufgebracht werden. -/
  costsNotRaisable : Bool
  /-- Die Unterlassung der Rechtsverfolgung oder Rechtsverteidigung wuerde allgemeinen
      Interessen zuwiderlaufen. -/
  omissionContrary : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the party is neither a juristische Person nor a
    parteifaehige Vereinigung; Holds only when every condition of Nr. 2 holds; otherwise Negated. -/
def section116Verdict (f : Section116Facts) : StatutoryVerdict :=
  if f.legalPersonOrAssociation then
    (if f.foundedAndSeatedInScope && f.costsNotRaisable && f.omissionContrary
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Applicant is a natural person and none of the other conditions is met: Nr. 2 not engaged. -/
def factsSilent : Section116Facts :=
  { legalPersonOrAssociation := false, foundedAndSeatedInScope := false,
    costsNotRaisable := false, omissionContrary := false }

/-- Legal person, seated in scope, costs not raisable, omission contrary to general interests. -/
def factsHolds : Section116Facts :=
  { legalPersonOrAssociation := true, foundedAndSeatedInScope := true,
    costsNotRaisable := true, omissionContrary := true }

/-- Same as factsHolds, but the costs can be raised by the party or the beneficiaries. -/
def factsCostsRaisable : Section116Facts :=
  { legalPersonOrAssociation := true, foundedAndSeatedInScope := true,
    costsNotRaisable := false, omissionContrary := true }

/-- Legal person with several conditions failing (not seated in scope, costs raisable,
    omission not contrary to general interests). -/
def factsMultiFail : Section116Facts :=
  { legalPersonOrAssociation := true, foundedAndSeatedInScope := false,
    costsNotRaisable := false, omissionContrary := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section116Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section116Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section116Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the costs condition from not raisable to raisable turns
    Holds into Negated. -/
theorem boundary_witness :
    section116Verdict factsHolds = StatutoryVerdict.holds ∧
    section116Verdict factsCostsRaisable = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Nr. 2. -/
theorem holds_requires_all_elements (f : Section116Facts)
    (h : section116Verdict f = StatutoryVerdict.holds) :
    f.legalPersonOrAssociation = true ∧ f.foundedAndSeatedInScope = true ∧
    f.costsNotRaisable = true ∧ f.omissionContrary = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the trigger (legal person or party association) fails. -/
theorem silent_requires_trigger_absent (f : Section116Facts)
    (h : section116Verdict f = StatutoryVerdict.silent) :
    f.legalPersonOrAssociation = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.ZpoS116
