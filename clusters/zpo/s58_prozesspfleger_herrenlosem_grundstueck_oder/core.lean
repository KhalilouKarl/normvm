import NormVM.DeonticCore

-- ZPO § 58 Abs. 1 (Prozesspfleger bei herrenlosem Grundstück): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS58

open NormVM.DeonticCore

/-- Conditions of ZPO § 58 Abs. 1 Satz 1 as Boolean facts about one action. -/
structure Section58Facts where
  /-- Trigger: ein Recht an einem Grundstück soll im Wege der Klage geltend gemacht werden. -/
  claimLandRightInSuit : Bool
  /-- Das Grundstück ist von dem bisherigen Eigentümer nach § 928 BGB aufgegeben. -/
  landAbandonedByOwner : Bool
  /-- Das Grundstück ist von dem Aneignungsberechtigten noch nicht erworben worden. -/
  notYetAcquiredByAppropriator : Bool
  /-- Die Bestellung erfolgt auf Antrag. -/
  onApplication : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no right in land is to be asserted by action;
    Holds only when the abandonment, the non-acquisition and the application are all present;
    otherwise Negated. -/
def section58Verdict (f : Section58Facts) : StatutoryVerdict :=
  if f.claimLandRightInSuit then
    (if f.landAbandonedByOwner && f.notYetAcquiredByAppropriator && f.onApplication
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No right in land is to be asserted by action: § 58 Abs. 1 is not engaged. -/
def factsSilent : Section58Facts :=
  { claimLandRightInSuit := false, landAbandonedByOwner := false,
    notYetAcquiredByAppropriator := false, onApplication := false }

/-- Action on a right in land, land abandoned, not yet acquired, appointment on application. -/
def factsHolds : Section58Facts :=
  { claimLandRightInSuit := true, landAbandonedByOwner := true,
    notYetAcquiredByAppropriator := true, onApplication := true }

/-- Same as factsHolds, but the land was not abandoned by the former owner. -/
def factsNotAbandoned : Section58Facts :=
  { claimLandRightInSuit := true, landAbandonedByOwner := false,
    notYetAcquiredByAppropriator := true, onApplication := true }

/-- Action on a right in land with several conditions failing. -/
def factsMultiFail : Section58Facts :=
  { claimLandRightInSuit := true, landAbandonedByOwner := false,
    notYetAcquiredByAppropriator := false, onApplication := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section58Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section58Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section58Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the abandonment from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section58Verdict factsHolds = StatutoryVerdict.holds ∧
    section58Verdict factsNotAbandoned = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section58Facts)
    (h : section58Verdict f = StatutoryVerdict.holds) :
    f.claimLandRightInSuit = true ∧ f.landAbandonedByOwner = true ∧
    f.notYetAcquiredByAppropriator = true ∧ f.onApplication = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no right in land is to be asserted by action. -/
theorem silent_requires_no_claim (f : Section58Facts)
    (h : section58Verdict f = StatutoryVerdict.silent) :
    f.claimLandRightInSuit = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.ZpoS58
