import NormVM.DeonticCore

-- EStG § 1 Abs. 4 (beschränkte Einkommensteuerpflicht natürlicher Personen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS1

open NormVM.DeonticCore

/-- Conditions of EStG § 1 Abs. 4 as Boolean facts about one natural person. -/
structure Section1Abs4Facts where
  /-- Trigger: inländische Einkünfte im Sinne des § 49 haben. -/
  inlaendischeEinkuenfte : Bool
  /-- Abs. 4: im Inland weder einen Wohnsitz noch ihren gewöhnlichen Aufenthalt haben. -/
  keinWohnsitzAufenthaltInland : Bool
  /-- Abs. 4 "vorbehaltlich der Absätze 2 und 3 und des § 1a": der Vorbehalt greift nicht. -/
  vorbehaltNichtGreift : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no inländische Einkünfte im Sinne des § 49 are present;
    Holds only when the person has no Inlandswohnsitz and no gewöhnlichen Aufenthalt im Inland
    and the Vorbehalt does not apply; otherwise Negated. -/
def section1Abs4Verdict (f : Section1Abs4Facts) : StatutoryVerdict :=
  if f.inlaendischeEinkuenfte then
    (if f.keinWohnsitzAufenthaltInland && f.vorbehaltNichtGreift
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No domestic income within § 49: Abs. 4 is not engaged. -/
def factsSilent : Section1Abs4Facts :=
  { inlaendischeEinkuenfte := false, keinWohnsitzAufenthaltInland := false,
    vorbehaltNichtGreift := false }

/-- Domestic income, no domestic Wohnsitz or gewöhnlicher Aufenthalt, Vorbehalt not applicable. -/
def factsHolds : Section1Abs4Facts :=
  { inlaendischeEinkuenfte := true, keinWohnsitzAufenthaltInland := true,
    vorbehaltNichtGreift := true }

/-- Same as factsHolds, but Abs. 2 or Abs. 3 or § 1a applies (Vorbehalt present). -/
def factsVorbehalt : Section1Abs4Facts :=
  { inlaendischeEinkuenfte := true, keinWohnsitzAufenthaltInland := true,
    vorbehaltNichtGreift := false }

/-- Domestic income, but both the domestic-residence condition and the Vorbehalt fail. -/
def factsMultiFail : Section1Abs4Facts :=
  { inlaendischeEinkuenfte := true, keinWohnsitzAufenthaltInland := false,
    vorbehaltNichtGreift := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section1Abs4Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section1Abs4Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section1Abs4Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Vorbehalt element from applicable-not to applicable turns
    Holds into Negated. -/
theorem boundary_witness :
    section1Abs4Verdict factsHolds = StatutoryVerdict.holds ∧
    section1Abs4Verdict factsVorbehalt = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 4 and the Vorbehalt element. -/
theorem holds_requires_all_elements (f : Section1Abs4Facts)
    (h : section1Abs4Verdict f = StatutoryVerdict.holds) :
    f.inlaendischeEinkuenfte = true ∧ f.keinWohnsitzAufenthaltInland = true ∧
    f.vorbehaltNichtGreift = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger (domestic income within § 49) is absent. -/
theorem silent_requires_no_trigger (f : Section1Abs4Facts)
    (h : section1Abs4Verdict f = StatutoryVerdict.silent) :
    f.inlaendischeEinkuenfte = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS1
