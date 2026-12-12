import NormVM.DeonticCore

-- ZPO § 244 Abs. 2 Satz 1 und 2 (Verzögerte Anzeige eines neuen Anwalts): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS244

open NormVM.DeonticCore

/-- Conditions of ZPO § 244 Abs. 2 Satz 1 and 2 as Boolean facts about one proceeding. -/
structure Section244Facts where
  /-- Trigger: die Anzeige der Bestellung eines neuen Anwalts wird verzögert. -/
  anzeigeVerzoegert : Bool
  /-- Satz 1: auf Antrag des Gegners. -/
  antragDesGegners : Bool
  /-- Satz 1 und 2: dieser Aufforderung wird nicht Folge geleistet. -/
  aufforderungNichtBefolgt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the notice is not delayed;
    Holds only when the opposing party applied and the summons is not complied with;
    otherwise Negated. -/
def section244Verdict (f : Section244Facts) : StatutoryVerdict :=
  if f.anzeigeVerzoegert then
    (if f.antragDesGegners && f.aufforderungNichtBefolgt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Notice not delayed: Abs. 2 is not engaged. -/
def factsSilent : Section244Facts :=
  { anzeigeVerzoegert := false, antragDesGegners := false, aufforderungNichtBefolgt := false }

/-- Notice delayed, opposing party applies, summons not complied with (all conditions met). -/
def factsHolds : Section244Facts :=
  { anzeigeVerzoegert := true, antragDesGegners := true, aufforderungNichtBefolgt := true }

/-- Same as factsHolds, but no application by the opposing party. -/
def factsNoApplication : Section244Facts :=
  { anzeigeVerzoegert := true, antragDesGegners := false, aufforderungNichtBefolgt := true }

/-- Notice delayed and applied for, but the summons is complied with. -/
def factsComplied : Section244Facts :=
  { anzeigeVerzoegert := true, antragDesGegners := true, aufforderungNichtBefolgt := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section244Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section244Verdict factsNoApplication = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section244Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Antrag des Gegners from present to absent turns Holds
    into Negated. -/
theorem boundary_witness :
    section244Verdict factsHolds = StatutoryVerdict.holds ∧
    section244Verdict factsNoApplication = StatutoryVerdict.negated := by
  decide

/-- Holds forces the notice delay, the application of the opposing party and the
    non-compliance with the summons. -/
theorem holds_requires_all_elements (f : Section244Facts)
    (h : section244Verdict f = StatutoryVerdict.holds) :
    f.anzeigeVerzoegert = true ∧ f.antragDesGegners = true ∧
    f.aufforderungNichtBefolgt = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the notice is not delayed. -/
theorem silent_requires_no_delay (f : Section244Facts)
    (h : section244Verdict f = StatutoryVerdict.silent) :
    f.anzeigeVerzoegert = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS244
