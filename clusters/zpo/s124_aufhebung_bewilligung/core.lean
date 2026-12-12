import NormVM.DeonticCore

-- ZPO § 124 Abs. 2 (Aufhebung der Bewilligung wegen Beweiserhebung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS124

open NormVM.DeonticCore

/-- Conditions of ZPO § 124 Abs. 2 as Boolean facts about one requested evidence taking. -/
structure Section124Facts where
  /-- Trigger: die Partei hat eine Beweiserhebung beantragt. -/
  evidenceRequestedByParty : Bool
  /-- Die Beweiserhebung beruht auf Umständen, die im Zeitpunkt der Bewilligung noch nicht
      berücksichtigt werden konnten. -/
  basedOnUnconsideredCircumstances : Bool
  /-- Keine hinreichende Aussicht auf Erfolg, oder Beweisantritt mutwillig. -/
  noProspectOrFrivolous : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no evidence was requested by the party;
    Holds when every condition of Abs. 2 holds; otherwise Negated. -/
def section124Verdict (f : Section124Facts) : StatutoryVerdict :=
  if f.evidenceRequestedByParty then
    (if f.basedOnUnconsideredCircumstances && f.noProspectOrFrivolous
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No evidence request by the party: § 124 Abs. 2 is not engaged. -/
def factsSilent : Section124Facts :=
  { evidenceRequestedByParty := false, basedOnUnconsideredCircumstances := false,
    noProspectOrFrivolous := false }

/-- Evidence request on unconsidered circumstances, without sufficient prospect (all conditions met). -/
def factsHolds : Section124Facts :=
  { evidenceRequestedByParty := true, basedOnUnconsideredCircumstances := true,
    noProspectOrFrivolous := true }

/-- Same as factsHolds, but the evidence offers a sufficient prospect and is not frivolous. -/
def factsProspect : Section124Facts :=
  { evidenceRequestedByParty := true, basedOnUnconsideredCircumstances := true,
    noProspectOrFrivolous := false }

/-- Evidence request that neither rests on unconsidered circumstances nor lacks prospect. -/
def factsBothFail : Section124Facts :=
  { evidenceRequestedByParty := true, basedOnUnconsideredCircumstances := false,
    noProspectOrFrivolous := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section124Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section124Verdict factsBothFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section124Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the prospect-or-frivolous condition from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section124Verdict factsHolds = StatutoryVerdict.holds ∧
    section124Verdict factsProspect = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 2 to hold. -/
theorem holds_requires_all_elements (f : Section124Facts)
    (h : section124Verdict f = StatutoryVerdict.holds) :
    f.evidenceRequestedByParty = true ∧ f.basedOnUnconsideredCircumstances = true ∧
    f.noProspectOrFrivolous = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the party has not requested evidence. -/
theorem silent_requires_no_request (f : Section124Facts)
    (h : section124Verdict f = StatutoryVerdict.silent) :
    f.evidenceRequestedByParty = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS124
