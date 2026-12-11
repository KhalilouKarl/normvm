import NormVM.DeonticCore

-- GWB § 19 Abs. 2 Nr. 3 (Verbotenes Verhalten von marktbeherrschenden Unternehmen):
-- formal restatement of the four conditions and the three-valued verdict.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.GwbS19

open NormVM.DeonticCore

/-- The four conditions of GWB § 19 Abs. 2 Nr. 3 as Boolean facts about one case. -/
structure Facts where
  /-- E1: ein marktbeherrschendes Unternehmen als Anbieter oder Nachfrager. -/
  marktbeherrschend : Bool
  /-- E2: das Unternehmen fordert selbst auf vergleichbaren Märkten von gleichartigen Abnehmern Entgelte oder Geschäftsbedingungen. -/
  vergleichsentgelteBestehen : Bool
  /-- E3: es fordert ungünstigere Entgelte oder Geschäftsbedingungen als nach E2. -/
  ungunstigerGefordert : Bool
  /-- E4: der Unterschied ist sachlich gerechtfertigt (Ausnahme "es sei denn"). -/
  sachlichGerechtfertigt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when E1 fails; Holds when E1, E2, E3 hold and E4 does not;
    otherwise Negated. -/
def gwbS19Verdict (f : Facts) : StatutoryVerdict :=
  if f.marktbeherrschend then
    (if f.vergleichsentgelteBestehen && f.ungunstigerGefordert && !f.sachlichGerechtfertigt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a market-dominant undertaking: the norm is not engaged. -/
def factsSilent : Facts :=
  { marktbeherrschend := false, vergleichsentgelteBestehen := false,
    ungunstigerGefordert := false, sachlichGerechtfertigt := false }

/-- Dominant undertaking, but no comparable terms with similar customers exist: not Holds. -/
def factsNoComparison : Facts :=
  { marktbeherrschend := true, vergleichsentgelteBestehen := false,
    ungunstigerGefordert := false, sachlichGerechtfertigt := false }

/-- Dominant undertaking demanding less favourable terms, no objective justification (4 of 4 satisfied
    with E4 false). -/
def factsAbuse : Facts :=
  { marktbeherrschend := true, vergleichsentgelteBestehen := true,
    ungunstigerGefordert := true, sachlichGerechtfertigt := false }

/-- Same as factsAbuse, but the difference is objectively justified. -/
def factsJustified : Facts :=
  { marktbeherrschend := true, vergleichsentgelteBestehen := true,
    ungunstigerGefordert := true, sachlichGerechtfertigt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : gwbS19Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: no comparison exists, so the Holds conditions fail. -/
theorem negated_witness : gwbS19Verdict factsNoComparison = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: unfavourable demand without objective justification. -/
theorem holds_witness : gwbS19Verdict factsAbuse = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only E3 (ungünstigere Forderung) from true to false moves Holds to Negated. -/
theorem boundary_witness :
    gwbS19Verdict factsAbuse = StatutoryVerdict.holds ∧
    gwbS19Verdict { factsAbuse with ungunstigerGefordert := false } = StatutoryVerdict.negated := by
  decide

/-- Justification boundary: flipping only E4 from false to true moves Holds to Negated. -/
theorem justification_witness :
    gwbS19Verdict factsAbuse = StatutoryVerdict.holds ∧
    gwbS19Verdict factsJustified = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition: dominance, comparison, unfavourable demand, and no justification. -/
theorem holds_requires_all_elements (f : Facts)
    (h : gwbS19Verdict f = StatutoryVerdict.holds) :
    f.marktbeherrschend = true ∧ f.vergleichsentgelteBestehen = true ∧
    f.ungunstigerGefordert = true ∧ f.sachlichGerechtfertigt = false := by
  cases f with
  | mk m v u g =>
    cases m <;> cases v <;> cases u <;> cases g <;> revert h <;> decide

/-- Silent is reached only when E1 (marktbeherrschende Stellung) is absent. -/
theorem silent_requires_not_dominant (f : Facts)
    (h : gwbS19Verdict f = StatutoryVerdict.silent) :
    f.marktbeherrschend = false := by
  cases f with
  | mk m v u g =>
    cases m <;> cases v <;> cases u <;> cases g <;> revert h <;> decide

end NormVM.Clusters.GwbS19
