import NormVM.DeonticCore

-- BVFG § 27 Abs. 1 Satz 1 (Aufnahmebescheid auf Antrag): formal definition of the conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BvfgS27

open NormVM.DeonticCore

/-- The four Boolean facts of BVFG § 27 Abs. 1 Satz 1 about one application. -/
structure Section27Facts where
  /-- E1 (trigger): Der Aufnahmebescheid wird auf Antrag erteilt. -/
  antragGestellt : Bool
  /-- E2: Personen mit Wohnsitz in den Aussiedlungsgebieten. -/
  wohnsitzAussiedlungsgebiet : Bool
  /-- E3: nach Begründung des ständigen Aufenthalts im Geltungsbereich des Gesetzes. -/
  staendigerAufenthaltBegruendet : Bool
  /-- E4: die Voraussetzungen als Spätaussiedler erfüllen. -/
  spaetaussiedlerVoraussetzungen : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 27 Abs. 1 Satz 1 verdict. Silent when no application is made;
    Holds only when all of E2 to E4 hold as well; otherwise Negated. -/
def section27Verdict (f : Section27Facts) : StatutoryVerdict :=
  if f.antragGestellt then
    (if f.wohnsitzAussiedlungsgebiet && f.staendigerAufenthaltBegruendet && f.spaetaussiedlerVoraussetzungen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application: § 27 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section27Facts :=
  { antragGestellt := false, wohnsitzAussiedlungsgebiet := false,
    staendigerAufenthaltBegruendet := false, spaetaussiedlerVoraussetzungen := false }

/-- Application made, but residence in the resettlement areas is missing (Negated). -/
def factsNoWohnsitz : Section27Facts :=
  { antragGestellt := true, wohnsitzAussiedlungsgebiet := false,
    staendigerAufenthaltBegruendet := true, spaetaussiedlerVoraussetzungen := true }

/-- Application made, Spätaussiedler requirements not met (Negated). -/
def factsNoSpaetaussiedler : Section27Facts :=
  { antragGestellt := true, wohnsitzAussiedlungsgebiet := true,
    staendigerAufenthaltBegruendet := true, spaetaussiedlerVoraussetzungen := false }

/-- All four elements hold (Holds). -/
def factsAll : Section27Facts :=
  { antragGestellt := true, wohnsitzAussiedlungsgebiet := true,
    staendigerAufenthaltBegruendet := true, spaetaussiedlerVoraussetzungen := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section27Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section27Verdict factsNoWohnsitz = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section27Verdict factsAll = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two inputs differ only in spaetaussiedlerVoraussetzungen,
    and the verdict flips from Negated to Holds. -/
theorem boundary_witness :
    section27Verdict factsNoSpaetaussiedler = StatutoryVerdict.negated ∧
    section27Verdict factsAll = StatutoryVerdict.holds := by
  decide

/-- Holds forces every element of § 27 Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section27Facts)
    (h : section27Verdict f = StatutoryVerdict.holds) :
    f.antragGestellt = true ∧ f.wohnsitzAussiedlungsgebiet = true ∧
    f.staendigerAufenthaltBegruendet = true ∧ f.spaetaussiedlerVoraussetzungen = true := by
  cases f with
  | mk a w s p =>
    cases a <;> cases w <;> cases s <;> cases p <;> revert h <;> decide

/-- Silent is reached only when no application is made. -/
theorem silent_requires_no_application (f : Section27Facts)
    (h : section27Verdict f = StatutoryVerdict.silent) :
    f.antragGestellt = false := by
  cases f with
  | mk a w s p =>
    cases a <;> cases w <;> cases s <;> cases p <;> revert h <;> decide

end NormVM.Clusters.BvfgS27
