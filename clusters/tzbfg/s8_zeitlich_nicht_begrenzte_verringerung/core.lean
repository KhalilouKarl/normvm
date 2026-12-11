import NormVM.DeonticCore

-- TzBfG § 8 Abs. 4 Satz 1 und 2: Zustimmungspflicht des Arbeitgebers und betriebliche Gründe.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TzbfgS8

open NormVM.DeonticCore

/-- The three § 8 Abs. 4 elements as Boolean facts about one request. -/
structure Section8Facts where
  /-- Trigger: die Verringerung entspricht den Wünschen des Arbeitnehmers. -/
  wunschVerringerung : Bool
  /-- Betrieblicher Grund (a): Organisation, Arbeitsablauf oder Sicherheit im Betrieb wesentlich beeinträchtigt. -/
  beeintraechtigungBetrieb : Bool
  /-- Betrieblicher Grund (b): unverhältnismäßige Kosten verursacht. -/
  unverhaeltnismaessigeKosten : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 8 Abs. 4 verdict. Silent when no requested reduction is present;
    Holds when the request is present and no operational ground applies; otherwise Negated. -/
def section8Verdict (f : Section8Facts) : StatutoryVerdict :=
  if f.wunschVerringerung then
    (if !f.beeintraechtigungBetrieb && !f.unverhaeltnismaessigeKosten
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No requested reduction: § 8 Abs. 4 is not engaged. -/
def factsSilent : Section8Facts :=
  { wunschVerringerung := false, beeintraechtigungBetrieb := false,
    unverhaeltnismaessigeKosten := false }

/-- Requested reduction with no operational ground. -/
def factsHolds : Section8Facts :=
  { wunschVerringerung := true, beeintraechtigungBetrieb := false,
    unverhaeltnismaessigeKosten := false }

/-- Requested reduction with a materially impaired establishment. -/
def factsImpairment : Section8Facts :=
  { wunschVerringerung := true, beeintraechtigungBetrieb := true,
    unverhaeltnismaessigeKosten := false }

/-- Requested reduction with disproportionate costs. -/
def factsCosts : Section8Facts :=
  { wunschVerringerung := true, beeintraechtigungBetrieb := false,
    unverhaeltnismaessigeKosten := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section8Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: an operational ground is present. -/
theorem negated_witness : section8Verdict factsImpairment = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: request present, no operational ground. -/
theorem holds_witness : section8Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only the impairment element from false to true
    turns Holds into Negated. -/
theorem boundary_witness :
    section8Verdict factsHolds = StatutoryVerdict.holds ∧
    section8Verdict factsImpairment = StatutoryVerdict.negated ∧
    factsHolds.wunschVerringerung = factsImpairment.wunschVerringerung ∧
    factsHolds.unverhaeltnismaessigeKosten = factsImpairment.unverhaeltnismaessigeKosten ∧
    factsHolds.beeintraechtigungBetrieb = false ∧
    factsImpairment.beeintraechtigungBetrieb = true := by
  decide

/-- Second boundary transition: flipping only the cost element turns Holds into Negated. -/
theorem boundary_witness_costs :
    section8Verdict factsHolds = StatutoryVerdict.holds ∧
    section8Verdict factsCosts = StatutoryVerdict.negated ∧
    factsHolds.unverhaeltnismaessigeKosten = false ∧
    factsCosts.unverhaeltnismaessigeKosten = true := by
  decide

/-- Holds forces the request and the absence of both operational grounds. -/
theorem holds_requires_all_elements (f : Section8Facts)
    (h : section8Verdict f = StatutoryVerdict.holds) :
    f.wunschVerringerung = true ∧ f.beeintraechtigungBetrieb = false ∧
    f.unverhaeltnismaessigeKosten = false := by
  cases f with
  | mk w b k =>
    cases w <;> cases b <;> cases k <;> revert h <;> decide

/-- Silent is reached only when no requested reduction is present. -/
theorem silent_requires_no_request (f : Section8Facts)
    (h : section8Verdict f = StatutoryVerdict.silent) :
    f.wunschVerringerung = false := by
  cases f with
  | mk w b k =>
    cases w <;> cases b <;> cases k <;> revert h <;> decide

end NormVM.Clusters.TzbfgS8
