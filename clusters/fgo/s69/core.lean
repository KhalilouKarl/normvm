import NormVM.DeonticCore

-- FGO § 69 Abs. 1 Satz 1 (keine aufschiebende Wirkung der Klage): formal test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FgoS69

open NormVM.DeonticCore

/-- The three conditions of FGO § 69 Abs. 1 Satz 1 as Boolean facts about one case. -/
structure Facts where
  /-- E1: Durch Erhebung der Klage. -/
  klageErhoben : Bool
  /-- E2: Klage gegen den angefochtenen Verwaltungsakt. -/
  klageGegenVerwaltungsakt : Bool
  /-- E3: Vorbehalt des Absatzes 5 (Klage gegen Untersagung des Gewerbebetriebes oder der Berufsausübung). -/
  untersagungNachAbs5 : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no action has been filed;
    Holds when E2 holds and the Abs. 5 reservation does not apply; otherwise Negated. -/
def fgo69Verdict (f : Facts) : StatutoryVerdict :=
  if f.klageErhoben then
    (if f.klageGegenVerwaltungsakt && !f.untersagungNachAbs5
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No action filed: the norm is not engaged. -/
def factsSilent : Facts :=
  { klageErhoben := false, klageGegenVerwaltungsakt := false, untersagungNachAbs5 := false }

/-- Action against a contested act, no Abs. 5 reservation (Holds). -/
def factsAct : Facts :=
  { klageErhoben := true, klageGegenVerwaltungsakt := true, untersagungNachAbs5 := false }

/-- Action against a prohibition of trade or profession under Abs. 5 (Negated). -/
def factsProhibition : Facts :=
  { klageErhoben := true, klageGegenVerwaltungsakt := true, untersagungNachAbs5 := true }

/-- Action filed but not directed against a contested act (Negated). -/
def factsNoAct : Facts :=
  { klageErhoben := true, klageGegenVerwaltungsakt := false, untersagungNachAbs5 := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : fgo69Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the Abs. 5 reservation displaces Abs. 1. -/
theorem negated_witness : fgo69Verdict factsProhibition = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: an action against a contested act without the reservation. -/
theorem holds_witness : fgo69Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only the Abs. 5 reservation turns Holds into Negated. -/
theorem boundary_witness :
    fgo69Verdict factsAct = StatutoryVerdict.holds ∧
    fgo69Verdict factsProhibition = StatutoryVerdict.negated ∧
    factsAct.klageErhoben = factsProhibition.klageErhoben ∧
    factsAct.klageGegenVerwaltungsakt = factsProhibition.klageGegenVerwaltungsakt ∧
    factsAct.untersagungNachAbs5 = false ∧ factsProhibition.untersagungNachAbs5 = true := by
  decide

/-- Holds forces E1 and E2 and excludes the Abs. 5 reservation. -/
theorem holds_requires_all_elements (f : Facts)
    (h : fgo69Verdict f = StatutoryVerdict.holds) :
    f.klageErhoben = true ∧ f.klageGegenVerwaltungsakt = true ∧
    f.untersagungNachAbs5 = false := by
  cases f with
  | mk a b c => cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no action has been filed. -/
theorem silent_requires_no_action (f : Facts)
    (h : fgo69Verdict f = StatutoryVerdict.silent) :
    f.klageErhoben = false := by
  cases f with
  | mk a b c => cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FgoS69
