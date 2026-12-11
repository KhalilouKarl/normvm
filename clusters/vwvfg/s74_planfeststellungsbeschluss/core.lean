import NormVM.DeonticCore

-- VwVfG § 74 Absatz 1 Satz 2 und 3 (Maßgeblichkeit des Stichtags).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS74

open NormVM.DeonticCore

/-- The three § 74 Absatz 1 Satz 2 und 3 elements as Boolean facts about one plan approval. -/
structure Section74Facts where
  /-- Auf entsprechendes Verlangen des Trägers des Vorhabens (Satz 2). -/
  verlangenDesTraegers : Bool
  /-- Stichtag nach Satz 2 liegt länger als zwölf Monate zurück (Satz 3). -/
  stichtagMehrAlsZwoelfMonate : Bool
  /-- Planung nach § 73c wurde geändert (Satz 3). -/
  planungNach73cGeaendert : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent without a request; Holds when the request is made and
    neither exception applies; otherwise Negated. -/
def section74Verdict (f : Section74Facts) : StatutoryVerdict :=
  if f.verlangenDesTraegers then
    (if (!f.stichtagMehrAlsZwoelfMonate) && (!f.planungNach73cGeaendert)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Base vector: request made, no exception applies. -/
def factsHolds : Section74Facts :=
  { verlangenDesTraegers := true, stichtagMehrAlsZwoelfMonate := false,
    planungNach73cGeaendert := false }

/-- Request made, but the reference date lies more than twelve months back. -/
def factsStichtagOld : Section74Facts :=
  { verlangenDesTraegers := true, stichtagMehrAlsZwoelfMonate := true,
    planungNach73cGeaendert := false }

/-- No request: § 74 Absatz 1 Satz 2 is not engaged. -/
def factsSilent : Section74Facts :=
  { verlangenDesTraegers := false, stichtagMehrAlsZwoelfMonate := false,
    planungNach73cGeaendert := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section74Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the request is made, but the reference date is too old. -/
theorem negated_witness : section74Verdict factsStichtagOld = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section74Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only the twelve-month element turns Holds into Negated. -/
theorem boundary_witness :
    section74Verdict factsHolds = StatutoryVerdict.holds ∧
    section74Verdict factsStichtagOld = StatutoryVerdict.negated ∧
    factsHolds.verlangenDesTraegers = factsStichtagOld.verlangenDesTraegers ∧
    factsHolds.planungNach73cGeaendert = factsStichtagOld.planungNach73cGeaendert := by
  decide

/-- Holds forces the request and the absence of both exceptions. -/
theorem holds_requires_all_elements (f : Section74Facts)
    (h : section74Verdict f = StatutoryVerdict.holds) :
    f.verlangenDesTraegers = true ∧ f.stichtagMehrAlsZwoelfMonate = false ∧
    f.planungNach73cGeaendert = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwvfgS74
