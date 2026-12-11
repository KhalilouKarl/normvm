import NormVM.DeonticCore

-- AktG § 132 Abs. 2 (Antragsberechtigung für die gerichtliche Entscheidung über das Auskunftsrecht).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS132

open NormVM.DeonticCore

/-- Conditions of AktG § 132 Abs. 2 as Boolean facts about one application. -/
structure Section132Facts where
  /-- Trigger: ein Antrag auf gerichtliche Entscheidung ist gestellt. -/
  antragGestellt : Bool
  /-- Satz 1, erste Alternative: dem Aktionär ist die verlangte Auskunft nicht gegeben worden. -/
  auskunftNichtGegeben : Bool
  /-- Satz 1, zweite Alternative: über den Gegenstand der Tagesordnung ist Beschluss gefasst worden. -/
  beschlussZumTagesordnungspunkt : Bool
  /-- Satz 1 zweite Alternative bzw. Satz 2 Nr. 2: Widerspruch erklärt (Niederschrift bzw. elektronisch). -/
  widerspruchErklaert : Bool
  /-- Letzter Satz: der Antrag ist binnen zwei Wochen nach der Hauptversammlung gestellt. -/
  antragBinnenZweiWochen : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no application is filed; Holds only when the application
    is within the time limit and either the refusal or the objection-after-resolution alternative
    is met; otherwise Negated. -/
def aktg132Verdict (f : Section132Facts) : StatutoryVerdict :=
  if f.antragGestellt then
    (if (f.auskunftNichtGegeben || (f.beschlussZumTagesordnungspunkt && f.widerspruchErklaert))
        && f.antragBinnenZweiWochen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application filed: Abs. 2 is not engaged. -/
def factsSilent : Section132Facts :=
  { antragGestellt := false, auskunftNichtGegeben := false, beschlussZumTagesordnungspunkt := false,
    widerspruchErklaert := false, antragBinnenZweiWochen := false }

/-- Application within time, refusal given (first alternative). -/
def factsHolds : Section132Facts :=
  { antragGestellt := true, auskunftNichtGegeben := true, beschlussZumTagesordnungspunkt := false,
    widerspruchErklaert := false, antragBinnenZweiWochen := true }

/-- Application within time, resolution passed and objection entered (second alternative). -/
def factsHoldsObjection : Section132Facts :=
  { antragGestellt := true, auskunftNichtGegeben := false, beschlussZumTagesordnungspunkt := true,
    widerspruchErklaert := true, antragBinnenZweiWochen := true }

/-- Application filed, but neither alternative is met. -/
def factsNegated : Section132Facts :=
  { antragGestellt := true, auskunftNichtGegeben := false, beschlussZumTagesordnungspunkt := false,
    widerspruchErklaert := false, antragBinnenZweiWochen := false }

/-- Same as factsHolds, but the time limit is missed. -/
def factsLate : Section132Facts :=
  { antragGestellt := true, auskunftNichtGegeben := true, beschlussZumTagesordnungspunkt := false,
    widerspruchErklaert := false, antragBinnenZweiWochen := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : aktg132Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : aktg132Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : aktg132Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the time limit from within to beyond two weeks turns Holds into Negated. -/
theorem boundary_witness :
    aktg132Verdict factsHolds = StatutoryVerdict.holds ∧
    aktg132Verdict factsLate = StatutoryVerdict.negated := by
  decide

/-- Holds forces the application, the time limit, and one of the two alternatives. -/
theorem holds_requires_all_elements (f : Section132Facts)
    (h : aktg132Verdict f = StatutoryVerdict.holds) :
    f.antragGestellt = true ∧ f.antragBinnenZweiWochen = true ∧
    (f.auskunftNichtGegeben = true ∨
      (f.beschlussZumTagesordnungspunkt = true ∧ f.widerspruchErklaert = true)) := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when no application is filed. -/
theorem silent_requires_no_application (f : Section132Facts)
    (h : aktg132Verdict f = StatutoryVerdict.silent) :
    f.antragGestellt = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.AktgS132
