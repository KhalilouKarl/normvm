import NormVM.DeonticCore

-- ZPO § 256 Abs. 1 (Feststellungsklage): formal definition and interest test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS256

open NormVM.DeonticCore

/-- The two conditions of ZPO § 256 Abs. 1 as Boolean facts about one claim. -/
structure Section256Facts where
  /-- Trigger: Klage auf Feststellung des Bestehens oder Nichtbestehens eines Rechtsverhältnisses,
      auf Anerkennung einer Urkunde oder auf Feststellung ihrer Unechtheit. -/
  claimOnRelationOrDocument : Bool
  /-- Kläger hat ein rechtliches Interesse daran, dass die Feststellung alsbald erfolgt. -/
  plaintiffLegalInterest : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 256 Abs. 1 verdict. Silent when the claim is not of a declaratory type;
    Holds only when the plaintiff's legal interest is also present; otherwise Negated. -/
def section256Verdict (f : Section256Facts) : StatutoryVerdict :=
  if f.claimOnRelationOrDocument then
    (if f.plaintiffLegalInterest then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No declaratory claim at all: § 256 Abs. 1 is not engaged. -/
def factsSilent : Section256Facts :=
  { claimOnRelationOrDocument := false, plaintiffLegalInterest := false }

/-- Declaratory claim without a legal interest in prompt determination. -/
def factsNoInterest : Section256Facts :=
  { claimOnRelationOrDocument := true, plaintiffLegalInterest := false }

/-- Declaratory claim with a legal interest in prompt determination. -/
def factsHolds : Section256Facts :=
  { claimOnRelationOrDocument := true, plaintiffLegalInterest := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section256Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a declaratory claim without the legal interest. -/
theorem negated_witness : section256Verdict factsNoInterest = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a declaratory claim with the legal interest. -/
theorem holds_witness : section256Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two inputs differ only in the legal interest,
    and the verdict flips from Negated to Holds. -/
theorem boundary_witness :
    factsHolds.claimOnRelationOrDocument = factsNoInterest.claimOnRelationOrDocument ∧
    factsHolds.plaintiffLegalInterest = true ∧
    factsNoInterest.plaintiffLegalInterest = false ∧
    section256Verdict factsNoInterest = StatutoryVerdict.negated ∧
    section256Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Holds forces both conditions, including the plaintiff's legal interest. -/
theorem holds_requires_all_elements (f : Section256Facts)
    (h : section256Verdict f = StatutoryVerdict.holds) :
    f.claimOnRelationOrDocument = true ∧ f.plaintiffLegalInterest = true := by
  cases f with
  | mk c i =>
    cases c <;> cases i <;> revert h <;> decide

/-- Silent is reached only when no declaratory claim is present. -/
theorem silent_requires_no_claim (f : Section256Facts)
    (h : section256Verdict f = StatutoryVerdict.silent) :
    f.claimOnRelationOrDocument = false := by
  cases f with
  | mk c i =>
    cases c <;> cases i <;> revert h <;> decide

end NormVM.Clusters.ZpoS256
