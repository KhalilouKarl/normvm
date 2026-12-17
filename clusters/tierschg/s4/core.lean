import NormVM.DeonticCore

-- TierSchG § 4 Abs. 1 Satz 2 (Tötung ohne Betäubung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TierschgS4

open NormVM.DeonticCore

/-- Conditions of TierSchG § 4 Abs. 1 Satz 2 as Boolean facts about one killing. -/
structure Section4Facts where
  /-- Trigger part 1: die Tötung eines Wirbeltieres erfolgt ohne Betäubung. -/
  killedWithoutAnaesthesia : Bool
  /-- Trigger part 2: die Tötung ist zulässig (Jagd, andere Rechtsvorschrift, Schädlingsbekämpfung). -/
  lawfulHuntLawOrPestControl : Bool
  /-- Satz 2 condition: nicht mehr als unvermeidbare Schmerzen entstehen. -/
  onlyUnavoidablePain : Bool
  deriving DecidableEq, Repr

/-- Silent unless both trigger parts hold; Holds only when additionally only unavoidable pain
    arises; otherwise Negated. -/
def section4Verdict (f : Section4Facts) : StatutoryVerdict :=
  if f.killedWithoutAnaesthesia && f.lawfulHuntLawOrPestControl then
    (if f.onlyUnavoidablePain then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Killing with anaesthesia: the Satz 2 rule is not engaged. -/
def factsSilent : Section4Facts :=
  { killedWithoutAnaesthesia := false, lawfulHuntLawOrPestControl := false,
    onlyUnavoidablePain := false }

/-- Lawful killing without anaesthesia with only unavoidable pain (all conditions met). -/
def factsHolds : Section4Facts :=
  { killedWithoutAnaesthesia := true, lawfulHuntLawOrPestControl := true,
    onlyUnavoidablePain := true }

/-- Same as factsHolds, but more than unavoidable pain arises. -/
def factsPainful : Section4Facts :=
  { killedWithoutAnaesthesia := true, lawfulHuntLawOrPestControl := true,
    onlyUnavoidablePain := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section4Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section4Verdict factsPainful = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section4Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the pain condition from unavoidable to more than unavoidable
    turns Holds into Negated. -/
theorem boundary_witness :
    section4Verdict factsHolds = StatutoryVerdict.holds ∧
    section4Verdict factsPainful = StatutoryVerdict.negated := by
  decide

/-- Holds forces both trigger parts and the unavoidable-pain condition. -/
theorem holds_requires_all_elements (f : Section4Facts)
    (h : section4Verdict f = StatutoryVerdict.holds) :
    f.killedWithoutAnaesthesia = true ∧ f.lawfulHuntLawOrPestControl = true ∧
    f.onlyUnavoidablePain = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger does not hold. -/
theorem silent_requires_no_trigger (f : Section4Facts)
    (h : section4Verdict f = StatutoryVerdict.silent) :
    (f.killedWithoutAnaesthesia && f.lawfulHuntLawOrPestControl) = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.TierschgS4
