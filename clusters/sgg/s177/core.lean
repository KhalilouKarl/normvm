import NormVM.DeonticCore

-- SGG § 177 (Nicht-Anfechtbarkeit von Entscheidungen des LSG mit der Beschwerde an das BSG).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS177

open NormVM.DeonticCore

/-- The four elements of the SGG § 177 bar as Boolean facts about one challenge. -/
structure Sgg177Facts where
  /-- E1: Entscheidung des Landessozialgerichts, seines Vorsitzenden oder des Berichterstatters. -/
  lsgDecision : Bool
  /-- E2: Anfechtung mit der Beschwerde an das Bundessozialgericht. -/
  bsgBeschwerde : Bool
  /-- E3: Fall des Vorbehalts nach § 160a Abs. 1 dieses Gesetzes. -/
  vorbehalt160a : Bool
  /-- E4: Fall des Vorbehalts nach § 17a Abs. 4 Satz 4 des Gerichtsverfassungsgesetzes. -/
  vorbehalt17aGvg : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 177 verdict. Silent when no LSG decision is present;
    Holds only when E2 holds and neither reservation (E3, E4) applies; otherwise Negated. -/
def sgg177Verdict (f : Sgg177Facts) : StatutoryVerdict :=
  if f.lsgDecision then
    (if f.bsgBeschwerde && !f.vorbehalt160a && !f.vorbehalt17aGvg
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No LSG decision at all: § 177 is not engaged. -/
def factsSilent : Sgg177Facts :=
  { lsgDecision := false, bsgBeschwerde := false, vorbehalt160a := false, vorbehalt17aGvg := false }

/-- Base case: LSG decision, challenged by Beschwerde to the BSG, no reservation applies. -/
def factsBar : Sgg177Facts :=
  { lsgDecision := true, bsgBeschwerde := true, vorbehalt160a := false, vorbehalt17aGvg := false }

/-- Same LSG decision, but a reservation under § 160a Abs. 1 applies. -/
def factsReserved160a : Sgg177Facts :=
  { lsgDecision := true, bsgBeschwerde := true, vorbehalt160a := true, vorbehalt17aGvg := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg177Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the LSG decision applies, but the reservation of § 160a Abs. 1 is met. -/
theorem negated_witness : sgg177Verdict factsReserved160a = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: LSG decision, Beschwerde to the BSG, no reservation. -/
theorem holds_witness : sgg177Verdict factsBar = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: adding the reservation of § 160a Abs. 1 flips Holds to Negated. -/
theorem boundary_witness :
    sgg177Verdict factsBar = StatutoryVerdict.holds ∧
    sgg177Verdict factsReserved160a = StatutoryVerdict.negated ∧
    factsBar.vorbehalt160a = false ∧ factsReserved160a.vorbehalt160a = true := by
  decide

/-- Holds forces E1 and E2 and excludes both reservations. -/
theorem holds_requires_elements (f : Sgg177Facts)
    (h : sgg177Verdict f = StatutoryVerdict.holds) :
    f.lsgDecision = true ∧ f.bsgBeschwerde = true ∧
    f.vorbehalt160a = false ∧ f.vorbehalt17aGvg = false := by
  cases f with
  | mk l b v w =>
    cases l <;> cases b <;> cases v <;> cases w <;> revert h <;> decide

/-- Silent is reached only when no LSG decision is present. -/
theorem silent_requires_no_lsg_decision (f : Sgg177Facts)
    (h : sgg177Verdict f = StatutoryVerdict.silent) :
    f.lsgDecision = false := by
  cases f with
  | mk l b v w =>
    cases l <;> cases b <;> cases v <;> cases w <;> revert h <;> decide

end NormVM.Clusters.SggS177
