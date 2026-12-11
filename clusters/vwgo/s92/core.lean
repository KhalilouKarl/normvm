import NormVM.DeonticCore

-- VwGO § 92 Abs. 2 (Klage gilt als zurückgenommen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS92

open NormVM.DeonticCore

/-- Conditions of VwGO § 92 Abs. 2 Satz 1 as Boolean facts about one action. -/
structure Section92Facts where
  /-- Trigger: das Gericht hat den Kläger zur Betreibung des Verfahrens aufgefordert. -/
  courtRequestIssued : Bool
  /-- Satz 1: der Kläger betreibt das Verfahren trotz Aufforderung nicht. -/
  proceedingsNotPursued : Bool
  /-- Satz 1: das Nichtbetreiben dauert länger als zwei Monate. -/
  longerThanTwoMonths : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no court request was issued;
    Holds only when the non-pursuit lasts longer than two months after the request;
    otherwise Negated. -/
def section92Verdict (f : Section92Facts) : StatutoryVerdict :=
  if f.courtRequestIssued then
    (if f.proceedingsNotPursued && f.longerThanTwoMonths
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No court request: § 92 Abs. 2 is not engaged. -/
def factsSilent : Section92Facts :=
  { courtRequestIssued := false, proceedingsNotPursued := false, longerThanTwoMonths := false }

/-- Court request issued, the plaintiff does not pursue the proceedings and this lasts longer
    than two months (all conditions met). -/
def factsHolds : Section92Facts :=
  { courtRequestIssued := true, proceedingsNotPursued := true, longerThanTwoMonths := true }

/-- Same as factsHolds, but the non-pursuit does not last longer than two months. -/
def factsNotLongEnough : Section92Facts :=
  { courtRequestIssued := true, proceedingsNotPursued := true, longerThanTwoMonths := false }

/-- Court request issued, but the plaintiff pursues the proceedings and the duration
    condition is absent (several conditions failing). -/
def factsMultiFail : Section92Facts :=
  { courtRequestIssued := true, proceedingsNotPursued := false, longerThanTwoMonths := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section92Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section92Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section92Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the duration condition from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section92Verdict factsHolds = StatutoryVerdict.holds ∧
    section92Verdict factsNotLongEnough = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 2 Satz 1. -/
theorem holds_requires_all_elements (f : Section92Facts)
    (h : section92Verdict f = StatutoryVerdict.holds) :
    f.courtRequestIssued = true ∧ f.proceedingsNotPursued = true ∧
    f.longerThanTwoMonths = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no court request was issued. -/
theorem silent_requires_no_request (f : Section92Facts)
    (h : section92Verdict f = StatutoryVerdict.silent) :
    f.courtRequestIssued = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwgoS92
