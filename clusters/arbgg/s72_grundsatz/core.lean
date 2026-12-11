import NormVM.DeonticCore

-- ArbGG § 72 Abs. 1 (Revisionszulassung im Endurteil eines Landesarbeitsgerichts).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ArbggS72

open NormVM.DeonticCore

/-- The three elements of § 72 Abs. 1 Satz 1 as Boolean facts about one judgment. -/
structure ArbggS72Facts where
  /-- E1: Endurteil eines Landesarbeitsgerichts. -/
  lagEndurteil : Bool
  /-- E2: die Revision ist im Urteil des Landesarbeitsgerichts zugelassen. -/
  zugelassenImLagUrteil : Bool
  /-- E3: die Revision ist im Beschluß des Bundesarbeitsgerichts nach § 72a Abs. 5 Satz 2 zugelassen. -/
  zugelassenImBagBeschluss : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Endurteil of a Landesarbeitsgericht is present;
    Holds when at least one admission (E2 or E3) is present; otherwise Negated. -/
def arbggS72Verdict (f : ArbggS72Facts) : StatutoryVerdict :=
  if f.lagEndurteil then
    (if f.zugelassenImLagUrteil || f.zugelassenImBagBeschluss
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Endurteil of a Landesarbeitsgericht: § 72 Abs. 1 is not engaged. -/
def factsSilent : ArbggS72Facts :=
  { lagEndurteil := false, zugelassenImLagUrteil := false, zugelassenImBagBeschluss := false }

/-- Endurteil without any admission: the appeal is not admitted. -/
def factsNotAdmitted : ArbggS72Facts :=
  { lagEndurteil := true, zugelassenImLagUrteil := false, zugelassenImBagBeschluss := false }

/-- Endurteil with admission in the Landesarbeitsgericht judgment. -/
def factsAdmitted : ArbggS72Facts :=
  { lagEndurteil := true, zugelassenImLagUrteil := true, zugelassenImBagBeschluss := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : arbggS72Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: an Endurteil without admission. -/
theorem negated_witness : arbggS72Verdict factsNotAdmitted = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: an Endurteil with admission in the LAG judgment. -/
theorem holds_witness : arbggS72Verdict factsAdmitted = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only E2 from false to true flips Negated to Holds. -/
theorem boundary_witness :
    arbggS72Verdict factsNotAdmitted = StatutoryVerdict.negated ∧
    arbggS72Verdict factsAdmitted = StatutoryVerdict.holds ∧
    factsNotAdmitted.lagEndurteil = factsAdmitted.lagEndurteil ∧
    factsNotAdmitted.zugelassenImLagUrteil = false ∧
    factsAdmitted.zugelassenImLagUrteil = true ∧
    factsNotAdmitted.zugelassenImBagBeschluss = factsAdmitted.zugelassenImBagBeschluss := by
  decide

/-- Holds forces the Endurteil element (E1). -/
theorem holds_requires_endurteil (f : ArbggS72Facts)
    (h : arbggS72Verdict f = StatutoryVerdict.holds) :
    f.lagEndurteil = true := by
  cases f with
  | mk e a b => cases e <;> cases a <;> cases b <;> revert h <;> decide

/-- Holds forces at least one admission (E2 or E3). -/
theorem holds_requires_admission (f : ArbggS72Facts)
    (h : arbggS72Verdict f = StatutoryVerdict.holds) :
    (f.zugelassenImLagUrteil || f.zugelassenImBagBeschluss) = true := by
  cases f with
  | mk e a b => cases e <;> cases a <;> cases b <;> revert h <;> decide

end NormVM.Clusters.ArbggS72
