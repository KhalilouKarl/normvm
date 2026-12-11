import NormVM.DeonticCore

-- TzBfG § 14 Abs. 1 (Zulässigkeit der Befristung mit sachlichem Grund).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TzbfgS14

open NormVM.DeonticCore

/-- The elements of TzBfG § 14 Abs. 1 as Boolean facts about one employment contract. -/
structure Section14Facts where
  /-- Befristung eines Arbeitsvertrages liegt vor (Trigger). -/
  befristungArbeitsvertrag : Bool
  /-- Nr. 1: betrieblicher Bedarf nur vorübergehend. -/
  grundVoruebergehenderBedarf : Bool
  /-- Nr. 3: Vertretung eines anderen Arbeitnehmers. -/
  grundVertretung : Bool
  /-- Nr. 5: Befristung zur Erprobung. -/
  grundErprobung : Bool
  /-- Weitere sachliche Gründe (Nr. 2, 4, 6, 7, 8 oder sonstige). -/
  weitererSachlicherGrund : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 14 Abs. 1 verdict. Silent when no Befristung is at issue;
    Holds when a Befristung is at issue and at least one sachlicher Grund is present;
    otherwise Negated. -/
def section14Verdict (f : Section14Facts) : StatutoryVerdict :=
  if f.befristungArbeitsvertrag then
    (if f.grundVoruebergehenderBedarf || f.grundVertretung || f.grundErprobung || f.weitererSachlicherGrund
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Befristung at issue: § 14 Abs. 1 is not engaged. -/
def factsSilent : Section14Facts :=
  { befristungArbeitsvertrag := false, grundVoruebergehenderBedarf := false,
    grundVertretung := false, grundErprobung := false, weitererSachlicherGrund := false }

/-- Befristung without any sachlicher Grund. -/
def factsNoGround : Section14Facts :=
  { befristungArbeitsvertrag := true, grundVoruebergehenderBedarf := false,
    grundVertretung := false, grundErprobung := false, weitererSachlicherGrund := false }

/-- Befristung justified by Nr. 1 (nur vorübergehender Bedarf). -/
def factsBedarf : Section14Facts :=
  { befristungArbeitsvertrag := true, grundVoruebergehenderBedarf := true,
    grundVertretung := false, grundErprobung := false, weitererSachlicherGrund := false }

/-- Befristung with only the Erprobung ground added to factsNoGround. -/
def factsErprobung : Section14Facts :=
  { befristungArbeitsvertrag := true, grundVoruebergehenderBedarf := false,
    grundVertretung := false, grundErprobung := true, weitererSachlicherGrund := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section14Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a Befristung with no sachlicher Grund. -/
theorem negated_witness : section14Verdict factsNoGround = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a Befristung justified by Nr. 1. -/
theorem holds_witness : section14Verdict factsBedarf = StatutoryVerdict.holds := by
  decide

/-- Boundary: factsNoGround and factsErprobung differ only in grundErprobung;
    adding that single ground flips Negated to Holds. -/
theorem boundary_witness :
    section14Verdict factsNoGround = StatutoryVerdict.negated ∧
    section14Verdict factsErprobung = StatutoryVerdict.holds ∧
    factsErprobung.grundErprobung = true ∧ factsNoGround.grundErprobung = false := by
  decide

/-- Holds forces the Befristung element and at least one sachlicher Grund. -/
theorem holds_requires_befristung_and_ground (f : Section14Facts)
    (h : section14Verdict f = StatutoryVerdict.holds) :
    f.befristungArbeitsvertrag = true ∧
    (f.grundVoruebergehenderBedarf || f.grundVertretung || f.grundErprobung || f.weitererSachlicherGrund) = true := by
  cases f with
  | mk b n v e w =>
    cases b <;> cases n <;> cases v <;> cases e <;> cases w <;> revert h <;> decide

/-- Silent is reached only when no Befristung is at issue. -/
theorem silent_requires_no_befristung (f : Section14Facts)
    (h : section14Verdict f = StatutoryVerdict.silent) :
    f.befristungArbeitsvertrag = false := by
  cases f with
  | mk b n v e w =>
    cases b <;> cases n <;> cases v <;> cases e <;> cases w <;> revert h <;> decide

end NormVM.Clusters.TzbfgS14
