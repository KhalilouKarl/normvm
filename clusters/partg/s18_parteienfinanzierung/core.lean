import NormVM.DeonticCore

-- PartG § 18 Abs. 1 Satz 2 (Maßstäbe für die Verteilung staatlicher Mittel): formal definition.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.PartgS18Parteienfinanzierung

open NormVM.DeonticCore

/-- Inputs for one distribution of state funds to a party under § 18 Abs. 1. -/
structure ParteienfinanzierungFacts where
  /-- Scope: state funds (staatliche Mittel) are being distributed to a party. -/
  distributesStateFunds : Bool
  /-- Maßstab 1: electoral success at European, Bundestag and Landtag elections. -/
  electoralSuccess : Bool
  /-- Maßstab 2: sum of member and mandate-holder contributions (Mitglieds- und Mandatsträgerbeiträge). -/
  memberAndMandateContributions : Bool
  /-- Maßstab 3: extent of donations collected by the party (eingeworbene Spenden). -/
  donationsCollected : Bool
  deriving DecidableEq, Repr

/-- Number of the three statutory Maßstäbe that the distribution uses (0 to 3). -/
def ParteienfinanzierungFacts.satisfiedCount (f : ParteienfinanzierungFacts) : Nat :=
  cond f.electoralSuccess 1 0 + cond f.memberAndMandateContributions 1 0
    + cond f.donationsCollected 1 0

/-- Three-valued verdict. Silent when no distribution of state funds is in scope;
    Holds when all three listed Maßstäbe are used; otherwise Negated. -/
def parteienfinanzierungVerdict (f : ParteienfinanzierungFacts) : StatutoryVerdict :=
  if f.distributesStateFunds then
    (if f.electoralSuccess && f.memberAndMandateContributions && f.donationsCollected
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No distribution of state funds: § 18 is not engaged. -/
def factsSilent : ParteienfinanzierungFacts :=
  { distributesStateFunds := false, electoralSuccess := false,
    memberAndMandateContributions := false, donationsCollected := false }

/-- Two of the three Maßstäbe used; the donations criterion is missing. -/
def factsTwoCriteria : ParteienfinanzierungFacts :=
  { distributesStateFunds := true, electoralSuccess := true,
    memberAndMandateContributions := true, donationsCollected := false }

/-- All three Maßstäbe used. -/
def factsAllCriteria : ParteienfinanzierungFacts :=
  { distributesStateFunds := true, electoralSuccess := true,
    memberAndMandateContributions := true, donationsCollected := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : parteienfinanzierungVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a distribution that uses only two of the three Maßstäbe. -/
theorem negated_witness : parteienfinanzierungVerdict factsTwoCriteria = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a distribution that uses all three Maßstäbe. -/
theorem holds_witness : parteienfinanzierungVerdict factsAllCriteria = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at the count of Maßstäbe, 2 versus 3 satisfied:
    adding the donations criterion flips Negated to Holds. -/
theorem boundary_witness :
    factsTwoCriteria.satisfiedCount = 2 ∧ factsAllCriteria.satisfiedCount = 3 ∧
    parteienfinanzierungVerdict factsTwoCriteria = StatutoryVerdict.negated ∧
    parteienfinanzierungVerdict factsAllCriteria = StatutoryVerdict.holds ∧
    factsAllCriteria.satisfiedCount = factsTwoCriteria.satisfiedCount + 1 := by
  decide

end NormVM.Clusters.PartgS18Parteienfinanzierung
