import NormVM.DeonticCore

-- FamFG § 150 Abs. 2 (Kosten nach Abweisung oder Rücknahme des Scheidungsantrags): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS150

open NormVM.DeonticCore

/-- Conditions of FamFG § 150 Abs. 2 as Boolean facts about one divorce petition. -/
structure Section150Facts where
  /-- Trigger, Satz 1: der Scheidungsantrag wird abgewiesen oder zurückgenommen. -/
  antragAbgewiesenOderZurueckgenommen : Bool
  /-- Satz 2: die Scheidungsanträge beider Ehegatten werden zurückgenommen oder abgewiesen. -/
  beideAntraegeBetroffen : Bool
  /-- Satz 2: das Verfahren in der Hauptsache ist erledigt. -/
  hauptsacheErledigt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the petition is neither dismissed nor withdrawn;
    Holds only when Satz 1 applies and neither Satz 2 case is present;
    otherwise Negated. -/
def section150Verdict (f : Section150Facts) : StatutoryVerdict :=
  if f.antragAbgewiesenOderZurueckgenommen then
    (if !f.beideAntraegeBetroffen && !f.hauptsacheErledigt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Petition neither dismissed nor withdrawn: Abs. 2 is not engaged. -/
def factsSilent : Section150Facts :=
  { antragAbgewiesenOderZurueckgenommen := false, beideAntraegeBetroffen := false,
    hauptsacheErledigt := false }

/-- Petition of one spouse withdrawn or dismissed, no Satz 2 case. -/
def factsHolds : Section150Facts :=
  { antragAbgewiesenOderZurueckgenommen := true, beideAntraegeBetroffen := false,
    hauptsacheErledigt := false }

/-- Same as factsHolds, but both spouses' petitions are withdrawn or dismissed. -/
def factsBothPetitions : Section150Facts :=
  { antragAbgewiesenOderZurueckgenommen := true, beideAntraegeBetroffen := true,
    hauptsacheErledigt := false }

/-- Same as factsHolds, but the proceedings are resolved in the main matter. -/
def factsSettled : Section150Facts :=
  { antragAbgewiesenOderZurueckgenommen := true, beideAntraegeBetroffen := false,
    hauptsacheErledigt := true }

/-- Petition dismissed or withdrawn with both Satz 2 cases present. -/
def factsMultiFail : Section150Facts :=
  { antragAbgewiesenOderZurueckgenommen := true, beideAntraegeBetroffen := true,
    hauptsacheErledigt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section150Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section150Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section150Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 2 element beideAntraegeBetroffen from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section150Verdict factsHolds = StatutoryVerdict.holds ∧
    section150Verdict factsBothPetitions = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and the absence of both Satz 2 cases. -/
theorem holds_requires_all_elements (f : Section150Facts)
    (h : section150Verdict f = StatutoryVerdict.holds) :
    f.antragAbgewiesenOderZurueckgenommen = true ∧
    f.beideAntraegeBetroffen = false ∧
    f.hauptsacheErledigt = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section150Facts)
    (h : section150Verdict f = StatutoryVerdict.silent) :
    f.antragAbgewiesenOderZurueckgenommen = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS150
