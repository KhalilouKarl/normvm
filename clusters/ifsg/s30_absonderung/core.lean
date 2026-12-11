import NormVM.DeonticCore

-- IfSG § 30 Abs. 1 Satz 2 (zweiter Halbsatz, Ausscheider): formal condition set.
-- Research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.IfsgS30

open NormVM.DeonticCore

/-- The three conditions of the Ausscheider proviso in § 30 Abs. 1 Satz 2 as Boolean facts. -/
structure Section30Facts where
  /-- Die Person ist ein Ausscheider (Trigger). -/
  ausscheider : Bool
  /-- Andere Schutzmaßnahmen werden nicht befolgt, nicht befolgen können oder nicht befolgen würden. -/
  schutzmassnahmenNichtBefolgt : Bool
  /-- Dadurch wird die Umgebung gefährdet. -/
  umgebungGefaehrdet : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the person is no Ausscheider;
    Holds only when both further conditions also hold; otherwise Negated. -/
def section30Verdict (f : Section30Facts) : StatutoryVerdict :=
  if f.ausscheider then
    (if f.schutzmassnahmenNichtBefolgt && f.umgebungGefaehrdet
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not an Ausscheider: the proviso is not engaged. -/
def factsSilent : Section30Facts :=
  { ausscheider := false, schutzmassnahmenNichtBefolgt := false, umgebungGefaehrdet := false }

/-- Ausscheider, but no failure of other protective measures and no endangerment. -/
def factsNegated : Section30Facts :=
  { ausscheider := true, schutzmassnahmenNichtBefolgt := false, umgebungGefaehrdet := false }

/-- Ausscheider with failing protective measures and endangered environment. -/
def factsHolds : Section30Facts :=
  { ausscheider := true, schutzmassnahmenNichtBefolgt := true, umgebungGefaehrdet := true }

/-- Ausscheider with failing protective measures but no endangerment. -/
def factsNoEndangerment : Section30Facts :=
  { ausscheider := true, schutzmassnahmenNichtBefolgt := true, umgebungGefaehrdet := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section30Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section30Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section30Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: removing only the endangerment condition flips Holds to Negated. -/
theorem boundary_witness :
    section30Verdict factsHolds = StatutoryVerdict.holds ∧
    section30Verdict factsNoEndangerment = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of the proviso. -/
theorem holds_requires_all_elements (f : Section30Facts)
    (h : section30Verdict f = StatutoryVerdict.holds) :
    f.ausscheider = true ∧ f.schutzmassnahmenNichtBefolgt = true ∧
    f.umgebungGefaehrdet = true := by
  cases f with
  | mk a s u =>
    cases a <;> cases s <;> cases u <;> revert h <;> decide

/-- Silent is reached only when the person is no Ausscheider. -/
theorem silent_requires_not_ausscheider (f : Section30Facts)
    (h : section30Verdict f = StatutoryVerdict.silent) :
    f.ausscheider = false := by
  cases f with
  | mk a s u =>
    cases a <;> cases s <;> cases u <;> revert h <;> decide

end NormVM.Clusters.IfsgS30
