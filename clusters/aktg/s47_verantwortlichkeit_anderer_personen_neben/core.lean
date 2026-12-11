import NormVM.DeonticCore

-- AktG § 47 Satz 1 Nr. 2 (Verantwortlichkeit anderer Personen neben den Gründern): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS47

open NormVM.DeonticCore

/-- Conditions of AktG § 47 Satz 1 Nr. 2 as Boolean facts about one person. -/
structure Section47Facts where
  /-- Trigger: die Person ist weder Gründer noch eine Person, für deren Rechnung die Gründer Aktien übernommen haben. -/
  beyondFoundersScope : Bool
  /-- Nr. 2: die Schädigung der Gesellschaft erfolgt vorsätzlich oder grobfahrlässig. -/
  damageIntentionalOrGrossNegligence : Bool
  /-- Nr. 2: die Schädigung erfolgt durch Einlagen oder Sachübernahmen. -/
  damageViaContributionsOrAssetTransfers : Bool
  /-- Nr. 2: die Person hat an der Schädigung wissentlich mitgewirkt. -/
  knowinglyParticipatedInDamage : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger fails; Holds only when every Nr. 2 condition
    holds; otherwise Negated. -/
def section47Verdict (f : Section47Facts) : StatutoryVerdict :=
  if f.beyondFoundersScope then
    (if f.damageIntentionalOrGrossNegligence && f.damageViaContributionsOrAssetTransfers
        && f.knowinglyParticipatedInDamage
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Person is a founder or a person for whose account the founders took shares: not engaged. -/
def factsSilent : Section47Facts :=
  { beyondFoundersScope := false, damageIntentionalOrGrossNegligence := false,
    damageViaContributionsOrAssetTransfers := false, knowinglyParticipatedInDamage := false }

/-- Person beyond the founders, with all Nr. 2 conditions met. -/
def factsHolds : Section47Facts :=
  { beyondFoundersScope := true, damageIntentionalOrGrossNegligence := true,
    damageViaContributionsOrAssetTransfers := true, knowinglyParticipatedInDamage := true }

/-- Same as factsHolds, but the person did not knowingly participate in the damage. -/
def factsNotKnowing : Section47Facts :=
  { beyondFoundersScope := true, damageIntentionalOrGrossNegligence := true,
    damageViaContributionsOrAssetTransfers := true, knowinglyParticipatedInDamage := false }

/-- Person beyond the founders with several Nr. 2 conditions failing. -/
def factsMultiFail : Section47Facts :=
  { beyondFoundersScope := true, damageIntentionalOrGrossNegligence := true,
    damageViaContributionsOrAssetTransfers := false, knowinglyParticipatedInDamage := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section47Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section47Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section47Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the knowing participation from present to absent turns Holds
    into Negated. -/
theorem boundary_witness :
    section47Verdict factsHolds = StatutoryVerdict.holds ∧
    section47Verdict factsNotKnowing = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element of Nr. 2 and the trigger. -/
theorem holds_requires_all_elements (f : Section47Facts)
    (h : section47Verdict f = StatutoryVerdict.holds) :
    f.beyondFoundersScope = true ∧ f.damageIntentionalOrGrossNegligence = true ∧
    f.damageViaContributionsOrAssetTransfers = true ∧ f.knowinglyParticipatedInDamage = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_outside_scope (f : Section47Facts)
    (h : section47Verdict f = StatutoryVerdict.silent) :
    f.beyondFoundersScope = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.AktgS47
