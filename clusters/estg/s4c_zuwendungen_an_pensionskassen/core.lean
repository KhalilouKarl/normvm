import NormVM.DeonticCore

-- EStG § 4c Abs. 1 Satz 1 and Abs. 2 (Zuwendungen an Pensionskassen als Betriebsausgaben).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS4c

open NormVM.DeonticCore

/-- Conditions of EStG § 4c Abs. 1 Satz 1 and Abs. 2 as Boolean facts about one contribution. -/
structure Section4cFacts where
  /-- Trigger: das Unternehmen leistet als Trägerunternehmen Zuwendungen an eine Pensionskasse. -/
  contributionToPensionskasse : Bool
  /-- Abs. 1 Satz 1: Verpflichtung in Satzung/Geschäftsplan, Anordnung der Aufsichtsbehörde, oder Abdeckung von Fehlbeträgen. -/
  contributionQualifyingBasis : Bool
  /-- Abs. 2: Leistungen der Kasse wären bei unmittelbarer Erbringung nicht betrieblich veranlasst. -/
  benefitsNotBusinessMotivated : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no contribution to a Pensionskasse is made by the Trägerunternehmen;
    Holds only when the qualifying basis holds and the Abs. 2 exclusion does not apply;
    otherwise Negated. -/
def section4cVerdict (f : Section4cFacts) : StatutoryVerdict :=
  if f.contributionToPensionskasse then
    (if f.contributionQualifyingBasis && !f.benefitsNotBusinessMotivated
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No contribution to a Pensionskasse: § 4c is not engaged. -/
def factsSilent : Section4cFacts :=
  { contributionToPensionskasse := false, contributionQualifyingBasis := false,
    benefitsNotBusinessMotivated := false }

/-- Contribution on a qualifying basis, benefits operationally motivated (all conditions met). -/
def factsHolds : Section4cFacts :=
  { contributionToPensionskasse := true, contributionQualifyingBasis := true,
    benefitsNotBusinessMotivated := false }

/-- Same as factsHolds, but the benefits would not be operationally motivated (Abs. 2). -/
def factsExcluded : Section4cFacts :=
  { contributionToPensionskasse := true, contributionQualifyingBasis := true,
    benefitsNotBusinessMotivated := true }

/-- Contribution without any qualifying basis and with non-operational benefits. -/
def factsMultiFail : Section4cFacts :=
  { contributionToPensionskasse := true, contributionQualifyingBasis := false,
    benefitsNotBusinessMotivated := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section4cVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section4cVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section4cVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Abs. 2 condition from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section4cVerdict factsHolds = StatutoryVerdict.holds ∧
    section4cVerdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the qualifying basis, and the absence of the Abs. 2 condition. -/
theorem holds_requires_all_elements (f : Section4cFacts)
    (h : section4cVerdict f = StatutoryVerdict.holds) :
    f.contributionToPensionskasse = true ∧ f.contributionQualifyingBasis = true ∧
    f.benefitsNotBusinessMotivated = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no contribution to a Pensionskasse is made. -/
theorem silent_requires_no_contribution (f : Section4cFacts)
    (h : section4cVerdict f = StatutoryVerdict.silent) :
    f.contributionToPensionskasse = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS4c
