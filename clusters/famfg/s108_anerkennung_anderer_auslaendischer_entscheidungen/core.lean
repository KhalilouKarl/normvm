import NormVM.DeonticCore

-- FamFG § 108 Abs. 2 (Antrag auf Entscheidung über Anerkennung oder Nichtanerkennung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS108

open NormVM.DeonticCore

/-- Conditions of FamFG § 108 Abs. 2 Satz 1 and Satz 3 as Boolean facts about one application. -/
structure Section108Facts where
  /-- Trigger: Beteiligte, die ein rechtliches Interesse haben. -/
  legalInterest : Bool
  /-- Satz 1: die Entscheidung hat keinen vermögensrechtlichen Inhalt. -/
  nonMonetaryDecision : Bool
  /-- Satz 3: Anerkennung einer Annahme als Kind, Angenommener unter 18 Jahren zur Zeit der Annahme. -/
  adoptionMinorCarveOut : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the party has no legal interest (norm not engaged);
    Holds only when the decision is non-monetary and the adoption carve-out is absent;
    otherwise Negated. -/
def section108Verdict (f : Section108Facts) : StatutoryVerdict :=
  if f.legalInterest then
    (if f.nonMonetaryDecision && !f.adoptionMinorCarveOut
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No legal interest: the application right of Abs. 2 Satz 1 is not engaged. -/
def factsSilent : Section108Facts :=
  { legalInterest := false, nonMonetaryDecision := false, adoptionMinorCarveOut := false }

/-- Legal interest, non-monetary decision, no adoption carve-out (all conditions met). -/
def factsHolds : Section108Facts :=
  { legalInterest := true, nonMonetaryDecision := true, adoptionMinorCarveOut := false }

/-- Same as factsHolds, but the Satz 3 adoption carve-out applies. -/
def factsAdoptionCarveOut : Section108Facts :=
  { legalInterest := true, nonMonetaryDecision := true, adoptionMinorCarveOut := true }

/-- Legal interest, but the decision is of monetary-law content and the carve-out applies. -/
def factsMultiFail : Section108Facts :=
  { legalInterest := true, nonMonetaryDecision := false, adoptionMinorCarveOut := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section108Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section108Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section108Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 3 adoption carve-out from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section108Verdict factsHolds = StatutoryVerdict.holds ∧
    section108Verdict factsAdoptionCarveOut = StatutoryVerdict.negated := by
  decide

/-- Holds forces the legal interest, the non-monetary character and the absence of the carve-out. -/
theorem holds_requires_all_elements (f : Section108Facts)
    (h : section108Verdict f = StatutoryVerdict.holds) :
    f.legalInterest = true ∧ f.nonMonetaryDecision = true ∧
    f.adoptionMinorCarveOut = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the party has no legal interest. -/
theorem silent_requires_no_interest (f : Section108Facts)
    (h : section108Verdict f = StatutoryVerdict.silent) :
    f.legalInterest = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS108
