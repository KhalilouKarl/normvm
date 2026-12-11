import NormVM.DeonticCore

-- JGG § 47 Abs. 1 Satz 1 (Einstellung des Verfahrens durch den Richter): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.JggS47

open NormVM.DeonticCore

/-- The five condition elements of JGG § 47 Abs. 1 Satz 1 as Boolean facts about one case. -/
structure Jgg47Facts where
  /-- Trigger: Die Anklage ist eingereicht. -/
  anklageEingereicht : Bool
  /-- Nr. 1: Die Voraussetzungen des § 153 StPO liegen vor. -/
  grund153StpoVoraussetzungen : Bool
  /-- Nr. 2: Eine erzieherische Maßnahme nach § 45 Abs. 2 ist bereits durchgeführt oder eingeleitet. -/
  grundErzieherischeMassnahme : Bool
  /-- Nr. 3: Der Richter hält ein Urteil für entbehrlich und ordnet eine Maßnahme nach § 45 Abs. 3 Satz 1 an. -/
  grundEntbehrlichUndMassnahme45_3 : Bool
  /-- Nr. 4: Der Angeklagte ist mangels Reife strafrechtlich nicht verantwortlich. -/
  grundMangelndeReife : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds when the trigger is present and at
    least one of the four alternatives Nr. 1 to Nr. 4 holds; otherwise Negated. -/
def jgg47Verdict (f : Jgg47Facts) : StatutoryVerdict :=
  if f.anklageEingereicht then
    (if f.grund153StpoVoraussetzungen || f.grundErzieherischeMassnahme
        || f.grundEntbehrlichUndMassnahme45_3 || f.grundMangelndeReife
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No indictment filed: the rule is not engaged. -/
def factsSilent : Jgg47Facts :=
  { anklageEingereicht := false, grund153StpoVoraussetzungen := false,
    grundErzieherischeMassnahme := false, grundEntbehrlichUndMassnahme45_3 := false,
    grundMangelndeReife := false }

/-- Indictment filed, but no alternative Nr. 1 to Nr. 4 is met. -/
def factsNoGround : Jgg47Facts :=
  { anklageEingereicht := true, grund153StpoVoraussetzungen := false,
    grundErzieherischeMassnahme := false, grundEntbehrlichUndMassnahme45_3 := false,
    grundMangelndeReife := false }

/-- Indictment filed and the § 153 StPO alternative (Nr. 1) is met. -/
def factsHolds : Jgg47Facts :=
  { anklageEingereicht := true, grund153StpoVoraussetzungen := true,
    grundErzieherischeMassnahme := false, grundEntbehrlichUndMassnahme45_3 := false,
    grundMangelndeReife := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : jgg47Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: indictment filed, no alternative met. -/
theorem negated_witness : jgg47Verdict factsNoGround = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: indictment filed and Nr. 1 met. -/
theorem holds_witness : jgg47Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: from the Negated case, setting only Nr. 4 (lack of maturity) to true flips
    Negated to Holds. -/
theorem boundary_witness :
    jgg47Verdict factsNoGround = StatutoryVerdict.negated ∧
    jgg47Verdict { factsNoGround with grundMangelndeReife := true } = StatutoryVerdict.holds := by
  decide

/-- Holds forces the trigger and at least one of the four alternatives. -/
theorem holds_requires_trigger_and_ground (f : Jgg47Facts)
    (h : jgg47Verdict f = StatutoryVerdict.holds) :
    f.anklageEingereicht = true ∧
    (f.grund153StpoVoraussetzungen || f.grundErzieherischeMassnahme
      || f.grundEntbehrlichUndMassnahme45_3 || f.grundMangelndeReife) = true := by
  cases f with
  | mk a g1 g2 g3 g4 =>
    cases a <;> cases g1 <;> cases g2 <;> cases g3 <;> cases g4 <;> revert h <;> decide

end NormVM.Clusters.JggS47
