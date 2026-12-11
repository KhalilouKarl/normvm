import NormVM.DeonticCore

-- BauNVO § 14 Abs. 3 Satz 1: solar and CHP installations deemed Anlagen under Abs. 1 Satz 1.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BaunvoS14

open NormVM.DeonticCore

/-- The four conditions of § 14 Abs. 3 Satz 1 as Boolean facts about one installation. -/
structure Section14Facts where
  /-- Baulich untergeordnete Anlage zur Nutzung solarer Strahlungsenergie. -/
  solarUntergeordnet : Bool
  /-- In, an oder auf Dach- und Außenwandflächen oder KWK-Anlage innerhalb von Gebäuden. -/
  lageDachAussenwandOderKwk : Bool
  /-- Nicht bereits nach den §§ 2 bis 13 zulässig. -/
  nichtNach2bis13Zulaessig : Bool
  /-- Erzeugte Energie vollständig oder überwiegend in das öffentliche Netz eingespeist. -/
  einspeisungVollstOderUeberwiegend : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the installation is not subordinate solar use;
    Holds only when all four conditions hold; otherwise Negated. -/
def section14Verdict (f : Section14Facts) : StatutoryVerdict :=
  if f.solarUntergeordnet then
    (if f.lageDachAussenwandOderKwk && f.nichtNach2bis13Zulaessig && f.einspeisungVollstOderUeberwiegend
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a subordinate solar installation: § 14 Abs. 3 is not engaged. -/
def factsSilent : Section14Facts :=
  { solarUntergeordnet := false, lageDachAussenwandOderKwk := false,
    nichtNach2bis13Zulaessig := false, einspeisungVollstOderUeberwiegend := false }

/-- Roof-mounted subordinate solar installation that is not otherwise permitted, with no grid feed-in. -/
def factsNoFeed : Section14Facts :=
  { solarUntergeordnet := true, lageDachAussenwandOderKwk := true,
    nichtNach2bis13Zulaessig := true, einspeisungVollstOderUeberwiegend := false }

/-- All four conditions hold. -/
def factsHolds : Section14Facts :=
  { solarUntergeordnet := true, lageDachAussenwandOderKwk := true,
    nichtNach2bis13Zulaessig := true, einspeisungVollstOderUeberwiegend := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section14Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the same installation without grid feed-in. -/
theorem negated_witness : section14Verdict factsNoFeed = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four conditions hold. -/
theorem holds_witness : section14Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the grid feed-in condition changes Holds to Negated. -/
theorem boundary_witness :
    section14Verdict factsHolds = StatutoryVerdict.holds ∧
    section14Verdict factsNoFeed = StatutoryVerdict.negated ∧
    factsHolds.solarUntergeordnet = factsNoFeed.solarUntergeordnet ∧
    factsHolds.lageDachAussenwandOderKwk = factsNoFeed.lageDachAussenwandOderKwk ∧
    factsHolds.nichtNach2bis13Zulaessig = factsNoFeed.nichtNach2bis13Zulaessig := by
  decide

/-- Holds forces every § 14 Abs. 3 condition. -/
theorem holds_requires_all_elements (f : Section14Facts)
    (h : section14Verdict f = StatutoryVerdict.holds) :
    f.solarUntergeordnet = true ∧ f.lageDachAussenwandOderKwk = true ∧
    f.nichtNach2bis13Zulaessig = true ∧ f.einspeisungVollstOderUeberwiegend = true := by
  cases f with
  | mk s l n e =>
    cases s <;> cases l <;> cases n <;> cases e <;> revert h <;> decide

/-- Silent is reached only when the trigger condition (subordinate solar installation) fails. -/
theorem silent_requires_no_trigger (f : Section14Facts)
    (h : section14Verdict f = StatutoryVerdict.silent) :
    f.solarUntergeordnet = false := by
  cases f with
  | mk s l n e =>
    cases s <;> cases l <;> cases n <;> cases e <;> revert h <;> decide

end NormVM.Clusters.BaunvoS14
