import NormVM.DeonticCore

-- VwGO § 126 Abs. 2 Satz 1 (Berufung gilt als zurückgenommen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS126

open NormVM.DeonticCore

/-- Conditions of VwGO § 126 Abs. 2 Satz 1 as Boolean facts about one appeal. -/
structure Section126Facts where
  /-- Trigger: das Gericht hat den Berufungskläger zur Betreibung des Verfahrens aufgefordert. -/
  courtRequestIssued : Bool
  /-- Der Berufungskläger betreibt das Verfahren nicht. -/
  appellantNotPursuing : Bool
  /-- Das Verfahren wird länger als drei Monate nicht betrieben. -/
  notPursuedBeyondThreeMonths : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no court request was issued;
    Holds only when the appellant does not pursue the proceedings and this lasts longer than three months;
    otherwise Negated. -/
def section126Verdict (f : Section126Facts) : StatutoryVerdict :=
  if f.courtRequestIssued then
    (if f.appellantNotPursuing && f.notPursuedBeyondThreeMonths
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No court request: § 126 Abs. 2 Satz 1 is not engaged. -/
def factsSilent : Section126Facts :=
  { courtRequestIssued := false, appellantNotPursuing := false, notPursuedBeyondThreeMonths := false }

/-- Court request issued, appellant does not pursue the proceedings for more than three months (all conditions met). -/
def factsHolds : Section126Facts :=
  { courtRequestIssued := true, appellantNotPursuing := true, notPursuedBeyondThreeMonths := true }

/-- Same as factsHolds, but the non-pursuit has not yet lasted longer than three months. -/
def factsNotBeyond : Section126Facts :=
  { courtRequestIssued := true, appellantNotPursuing := true, notPursuedBeyondThreeMonths := false }

/-- Court request issued, but the appellant pursues the proceedings and no duration condition is met. -/
def factsMultiFail : Section126Facts :=
  { courtRequestIssued := true, appellantNotPursuing := false, notPursuedBeyondThreeMonths := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section126Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section126Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section126Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the three-month duration condition from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section126Verdict factsHolds = StatutoryVerdict.holds ∧
    section126Verdict factsNotBeyond = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 2 Satz 1 and the court request. -/
theorem holds_requires_all_elements (f : Section126Facts)
    (h : section126Verdict f = StatutoryVerdict.holds) :
    f.courtRequestIssued = true ∧ f.appellantNotPursuing = true ∧
    f.notPursuedBeyondThreeMonths = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no court request was issued. -/
theorem silent_requires_no_request (f : Section126Facts)
    (h : section126Verdict f = StatutoryVerdict.silent) :
    f.courtRequestIssued = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwgoS126
