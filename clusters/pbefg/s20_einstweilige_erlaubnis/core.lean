import NormVM.DeonticCore

-- PBefG § 20 Abs. 1 Satz 1 (einstweilige Erlaubnis): formal condition test for the rule.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.PbefgS20

open NormVM.DeonticCore

/-- The three condition elements of PBefG § 20 Abs. 1 Satz 1 as Boolean facts about one case. -/
structure Pbefg20Facts where
  /-- Trigger: sofortige Einrichtung, Erweiterung oder wesentliche Änderung eines Straßenbahn-,
      Obusverkehrs oder Linienverkehrs mit Kraftfahrzeugen liegt im öffentlichen Verkehrsinteresse. -/
  verkehrsinteresseSofortig : Bool
  /-- Die handelnde Stelle ist die Genehmigungsbehörde, in deren Bezirk der Verkehr betrieben werden soll. -/
  genehmigungsbehoerdeImBezirk : Bool
  /-- Die Voraussetzungen des § 13 Abs. 1 oder Abs. 1a sind erfüllt. -/
  voraussetzungen13Erfuellt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three conditions hold;
    otherwise Negated. -/
def pbefg20Verdict (f : Pbefg20Facts) : StatutoryVerdict :=
  if f.verkehrsinteresseSofortig then
    (if f.genehmigungsbehoerdeImBezirk && f.voraussetzungen13Erfuellt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No public-interest trigger: the rule is not engaged. -/
def factsSilent : Pbefg20Facts :=
  { verkehrsinteresseSofortig := false, genehmigungsbehoerdeImBezirk := false,
    voraussetzungen13Erfuellt := false }

/-- Trigger present, but the acting body is not the approval authority of the district. -/
def factsNoDistrictAuthority : Pbefg20Facts :=
  { verkehrsinteresseSofortig := true, genehmigungsbehoerdeImBezirk := false,
    voraussetzungen13Erfuellt := true }

/-- Trigger present, district authority acting, § 13 requirements met: all conditions hold. -/
def factsHolds : Pbefg20Facts :=
  { verkehrsinteresseSofortig := true, genehmigungsbehoerdeImBezirk := true,
    voraussetzungen13Erfuellt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : pbefg20Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: district authority missing. -/
theorem negated_witness : pbefg20Verdict factsNoDistrictAuthority = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions met. -/
theorem holds_witness : pbefg20Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the § 13 element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    pbefg20Verdict factsHolds = StatutoryVerdict.holds ∧
    pbefg20Verdict { factsHolds with voraussetzungen13Erfuellt := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element. -/
theorem holds_requires_all_elements (f : Pbefg20Facts)
    (h : pbefg20Verdict f = StatutoryVerdict.holds) :
    f.verkehrsinteresseSofortig = true ∧ f.genehmigungsbehoerdeImBezirk = true ∧
    f.voraussetzungen13Erfuellt = true := by
  cases f with
  | mk t g v =>
    cases t <;> cases g <;> cases v <;> revert h <;> decide

end NormVM.Clusters.PbefgS20
