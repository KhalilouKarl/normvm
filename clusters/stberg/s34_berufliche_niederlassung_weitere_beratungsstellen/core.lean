import NormVM.DeonticCore

-- StBerG § 34 Abs. 2 (weitere Beratungsstellen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS34

open NormVM.DeonticCore

/-- Conditions of StBerG § 34 Abs. 2 as Boolean facts about one further advisory office. -/
structure Section34Facts where
  /-- Trigger: eine weitere Beratungsstelle wird unterhalten. -/
  weitereBeratungsstelle : Bool
  /-- Satz 1: die Erfüllung der Berufspflichten wird nicht beeinträchtigt. -/
  berufspflichtenNichtBeeintraechtigt : Bool
  /-- Satz 2: Leiter ist ein anderer Steuerberater mit Niederlassung am Ort oder im Nahbereich. -/
  leiterErfuelltAnforderung : Bool
  /-- Satz 3: Lage in einem anderen EU- oder EWR-Staat oder in der Schweiz (Satz 2 gilt nicht). -/
  lageEuEwrOderSchweiz : Bool
  /-- Satz 4: die zuständige Kammer hat auf Antrag eine Ausnahme von Satz 2 zugelassen. -/
  kammerAusnahmeZugelassen : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no further office is maintained;
    Holds when Satz 1 is met and at least one of the Satz 2 alternatives
    (leader requirement, Satz 3 location, Satz 4 chamber exception) holds;
    otherwise Negated. -/
def section34Verdict (f : Section34Facts) : StatutoryVerdict :=
  if f.weitereBeratungsstelle then
    (if f.berufspflichtenNichtBeeintraechtigt
        && (f.leiterErfuelltAnforderung || f.lageEuEwrOderSchweiz || f.kammerAusnahmeZugelassen)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No further office maintained: § 34 Abs. 2 is not engaged. -/
def factsSilent : Section34Facts :=
  { weitereBeratungsstelle := false, berufspflichtenNichtBeeintraechtigt := false,
    leiterErfuelltAnforderung := false, lageEuEwrOderSchweiz := false,
    kammerAusnahmeZugelassen := false }

/-- Further office with Satz 1 met and a qualified leader (Satz 2 met). -/
def factsHolds : Section34Facts :=
  { weitereBeratungsstelle := true, berufspflichtenNichtBeeintraechtigt := true,
    leiterErfuelltAnforderung := true, lageEuEwrOderSchweiz := false,
    kammerAusnahmeZugelassen := false }

/-- Further office with Satz 1 not met and no leader requirement and no exception. -/
def factsMultiFail : Section34Facts :=
  { weitereBeratungsstelle := true, berufspflichtenNichtBeeintraechtigt := false,
    leiterErfuelltAnforderung := false, lageEuEwrOderSchweiz := false,
    kammerAusnahmeZugelassen := false }

/-- Satz 1 met, but no Satz 2 alternative holds: Negated. -/
def factsNoLeader : Section34Facts :=
  { weitereBeratungsstelle := true, berufspflichtenNichtBeeintraechtigt := true,
    leiterErfuelltAnforderung := false, lageEuEwrOderSchweiz := false,
    kammerAusnahmeZugelassen := false }

/-- Same as factsNoLeader, but the office lies in another EU member state (Satz 3). -/
def factsEuLocation : Section34Facts :=
  { weitereBeratungsstelle := true, berufspflichtenNichtBeeintraechtigt := true,
    leiterErfuelltAnforderung := false, lageEuEwrOderSchweiz := true,
    kammerAusnahmeZugelassen := false }

/-- Same as factsNoLeader, but the Kammer has granted an exception (Satz 4). -/
def factsChamberException : Section34Facts :=
  { weitereBeratungsstelle := true, berufspflichtenNichtBeeintraechtigt := true,
    leiterErfuelltAnforderung := false, lageEuEwrOderSchweiz := false,
    kammerAusnahmeZugelassen := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section34Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section34Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section34Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the Negated vector factsNoLeader becomes Holds when only the Satz 3 location
    is flipped to true, and the Satz 4 chamber exception alone does the same. -/
theorem boundary_witness :
    section34Verdict factsNoLeader = StatutoryVerdict.negated ∧
    section34Verdict factsEuLocation = StatutoryVerdict.holds ∧
    section34Verdict factsChamberException = StatutoryVerdict.holds := by
  decide

/-- Holds forces Satz 1 and at least one Satz 2 alternative. -/
theorem holds_requires_all_elements (f : Section34Facts)
    (h : section34Verdict f = StatutoryVerdict.holds) :
    f.weitereBeratungsstelle = true ∧ f.berufspflichtenNichtBeeintraechtigt = true ∧
    (f.leiterErfuelltAnforderung = true ∨ f.lageEuEwrOderSchweiz = true ∨
      f.kammerAusnahmeZugelassen = true) := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when no further office is maintained. -/
theorem silent_requires_no_office (f : Section34Facts)
    (h : section34Verdict f = StatutoryVerdict.silent) :
    f.weitereBeratungsstelle = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.StbergS34
