import NormVM.DeonticCore

-- AktG § 93 Abs. 1 Satz 2 (Pflichtverletzung liegt nicht vor bei unternehmerischer Entscheidung):
-- formal conditions only.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS93

open NormVM.DeonticCore

/-- Conditions of AktG § 93 Abs. 1 Satz 2 as Boolean facts about one act. -/
structure Section93Facts where
  /-- Trigger: es handelt sich um eine unternehmerische Entscheidung. -/
  unternehmerischeEntscheidung : Bool
  /-- Satz 2: das Vorstandsmitglied durfte vernünftigerweise annehmen, so zu handeln. -/
  vernuenftigAngenommen : Bool
  /-- Satz 2: die Handlung beruht auf angemessener Information. -/
  angemesseneInformation : Bool
  /-- Satz 2: die Handlung erfolgt zum Wohle der Gesellschaft. -/
  wohlDerGesellschaft : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no unternehmerische Entscheidung is at issue;
    Holds only when every condition of Satz 2 holds;
    otherwise Negated. -/
def section93Verdict (f : Section93Facts) : StatutoryVerdict :=
  if f.unternehmerischeEntscheidung then
    (if f.vernuenftigAngenommen && f.angemesseneInformation && f.wohlDerGesellschaft
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No unternehmerische Entscheidung: § 93 Abs. 1 Satz 2 is not engaged. -/
def factsSilent : Section93Facts :=
  { unternehmerischeEntscheidung := false, vernuenftigAngenommen := false,
    angemesseneInformation := false, wohlDerGesellschaft := false }

/-- Unternehmerische Entscheidung with all Satz 2 conditions met. -/
def factsHolds : Section93Facts :=
  { unternehmerischeEntscheidung := true, vernuenftigAngenommen := true,
    angemesseneInformation := true, wohlDerGesellschaft := true }

/-- Same as factsHolds, but the belief condition is not met. -/
def factsBeliefFails : Section93Facts :=
  { unternehmerischeEntscheidung := true, vernuenftigAngenommen := false,
    angemesseneInformation := true, wohlDerGesellschaft := true }

/-- Unternehmerische Entscheidung with several Satz 2 conditions failing. -/
def factsMultiFail : Section93Facts :=
  { unternehmerischeEntscheidung := true, vernuenftigAngenommen := true,
    angemesseneInformation := false, wohlDerGesellschaft := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section93Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section93Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section93Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the belief condition from present to absent turns Holds into
    Negated. -/
theorem boundary_witness :
    section93Verdict factsHolds = StatutoryVerdict.holds ∧
    section93Verdict factsBeliefFails = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and every condition of Satz 2. -/
theorem holds_requires_all_elements (f : Section93Facts)
    (h : section93Verdict f = StatutoryVerdict.holds) :
    f.unternehmerischeEntscheidung = true ∧ f.vernuenftigAngenommen = true ∧
    f.angemesseneInformation = true ∧ f.wohlDerGesellschaft = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_decision (f : Section93Facts)
    (h : section93Verdict f = StatutoryVerdict.silent) :
    f.unternehmerischeEntscheidung = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.AktgS93
