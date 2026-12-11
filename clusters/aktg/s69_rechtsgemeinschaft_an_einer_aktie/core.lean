import NormVM.DeonticCore

-- AktG § 69 Abs. 3 Satz 1 (Erklärung der Gesellschaft gegenüber einem Berechtigten): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS69

open NormVM.DeonticCore

/-- Conditions of AktG § 69 Abs. 3 Satz 1 as Boolean facts. -/
structure Section69Facts where
  /-- Trigger: die Gesellschaft hat eine Willenserklärung dem Aktionär gegenüber abzugeben. -/
  companyDeclarationToShareholder : Bool
  /-- Die Aktie steht mehreren Berechtigten zu (Abs. 3: "die Berechtigten"). -/
  sharedEntitlement : Bool
  /-- Die Berechtigten haben der Gesellschaft keinen gemeinschaftlichen Vertreter benannt. -/
  noCommonRepresentativeNamed : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no declaration to the shareholder is to be made;
    Holds when the shared entitlement and the absence of a named representative hold;
    otherwise Negated. -/
def section69Verdict (f : Section69Facts) : StatutoryVerdict :=
  if f.companyDeclarationToShareholder then
    (if f.sharedEntitlement && f.noCommonRepresentativeNamed then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No declaration to the shareholder: § 69 Abs. 3 Satz 1 is not engaged. -/
def factsSilent : Section69Facts :=
  { companyDeclarationToShareholder := false, sharedEntitlement := false,
    noCommonRepresentativeNamed := false }

/-- Declaration to the shareholder, shared entitlement, no common representative named. -/
def factsHolds : Section69Facts :=
  { companyDeclarationToShareholder := true, sharedEntitlement := true,
    noCommonRepresentativeNamed := true }

/-- Same as factsHolds, but the share belongs to one person only. -/
def factsSingleOwner : Section69Facts :=
  { companyDeclarationToShareholder := true, sharedEntitlement := false,
    noCommonRepresentativeNamed := true }

/-- Declaration to the shareholder, shared entitlement, but a common representative is named. -/
def factsRepresentativeNamed : Section69Facts :=
  { companyDeclarationToShareholder := true, sharedEntitlement := true,
    noCommonRepresentativeNamed := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section69Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section69Verdict factsSingleOwner = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section69Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the shared entitlement from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section69Verdict factsHolds = StatutoryVerdict.holds ∧
    section69Verdict factsSingleOwner = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 3 Satz 1. -/
theorem holds_requires_all_elements (f : Section69Facts)
    (h : section69Verdict f = StatutoryVerdict.holds) :
    f.companyDeclarationToShareholder = true ∧ f.sharedEntitlement = true ∧
    f.noCommonRepresentativeNamed = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no declaration to the shareholder is to be made. -/
theorem silent_requires_no_declaration (f : Section69Facts)
    (h : section69Verdict f = StatutoryVerdict.silent) :
    f.companyDeclarationToShareholder = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS69
