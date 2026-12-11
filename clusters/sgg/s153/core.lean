import NormVM.DeonticCore

-- SGG § 153 Abs. 4 (Berufung durch Beschluss beim Landessozialgericht): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS153

open NormVM.DeonticCore

/-- Conditions of SGG § 153 Abs. 4 Satz 1 and Satz 2 as Boolean facts about one appeal. -/
structure Section153Facts where
  /-- Trigger: über die Berufung vor dem Landessozialgericht ist zu entscheiden. -/
  appealBeforeLsg : Bool
  /-- Satz 1: die Berufung einstimmig für unbegründet halten. -/
  unanimousUnfounded : Bool
  /-- Satz 1: eine mündliche Verhandlung nicht für erforderlich halten. -/
  oralHearingNotRequired : Bool
  /-- Satz 2: die Beteiligten sind vorher zu hören. -/
  partiesHeardBeforehand : Bool
  /-- Satz 1: Ausnahme, der Fall des § 105 Abs. 2 Satz 1 liegt vor. -/
  excluded105Abs2Case : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no appeal is to be decided by the LSG;
    Holds only when every condition holds and the § 105 Abs. 2 Satz 1 exception is absent;
    otherwise Negated. -/
def section153Verdict (f : Section153Facts) : StatutoryVerdict :=
  if f.appealBeforeLsg then
    (if f.unanimousUnfounded && f.oralHearingNotRequired && f.partiesHeardBeforehand
        && !f.excluded105Abs2Case
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No appeal before the LSG: § 153 Abs. 4 is not engaged. -/
def factsSilent : Section153Facts :=
  { appealBeforeLsg := false, unanimousUnfounded := false, oralHearingNotRequired := false,
    partiesHeardBeforehand := false, excluded105Abs2Case := false }

/-- Appeal with unanimous view that it is unfounded and no oral hearing needed, parties heard,
    no exception (all conditions met). -/
def factsHolds : Section153Facts :=
  { appealBeforeLsg := true, unanimousUnfounded := true, oralHearingNotRequired := true,
    partiesHeardBeforehand := true, excluded105Abs2Case := false }

/-- Same as factsHolds, but the § 105 Abs. 2 Satz 1 exception applies. -/
def factsExcluded : Section153Facts :=
  { appealBeforeLsg := true, unanimousUnfounded := true, oralHearingNotRequired := true,
    partiesHeardBeforehand := true, excluded105Abs2Case := true }

/-- Appeal with several conditions failing (not unanimous, oral hearing still considered
    required, parties not heard). -/
def factsMultiFail : Section153Facts :=
  { appealBeforeLsg := true, unanimousUnfounded := false, oralHearingNotRequired := false,
    partiesHeardBeforehand := false, excluded105Abs2Case := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section153Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section153Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section153Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the § 105 Abs. 2 Satz 1 exception from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section153Verdict factsHolds = StatutoryVerdict.holds ∧
    section153Verdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 4 and the absence of the § 105 Abs. 2 Satz 1 exception. -/
theorem holds_requires_all_elements (f : Section153Facts)
    (h : section153Verdict f = StatutoryVerdict.holds) :
    f.appealBeforeLsg = true ∧ f.unanimousUnfounded = true ∧
    f.oralHearingNotRequired = true ∧ f.partiesHeardBeforehand = true ∧
    f.excluded105Abs2Case = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when no appeal is to be decided by the LSG. -/
theorem silent_requires_no_appeal (f : Section153Facts)
    (h : section153Verdict f = StatutoryVerdict.silent) :
    f.appealBeforeLsg = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.SggS153
