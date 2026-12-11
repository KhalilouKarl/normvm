import NormVM.DeonticCore

-- SGG § 173 Sätze 1 und 2 (Beschwerdefrist und Beschwerdeform): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS173

open NormVM.DeonticCore

/-- The three condition elements of SGG § 173 Sätze 1 und 2 as Boolean facts about one case. -/
structure Sgg173Facts where
  /-- Trigger: die Beschwerde betrifft eine Entscheidung des Sozialgerichts. -/
  beschwerdeGegenSgEntscheidung : Bool
  /-- Beschwerde binnen eines Monats nach Bekanntgabe beim Sozialgericht eingelegt,
      oder innerhalb der Frist beim Landessozialgericht eingelegt. -/
  fristGewahrt : Bool
  /-- Beschwerde schriftlich oder zu Protokoll des Urkundsbeamten der Geschäftsstelle eingelegt. -/
  formEingehalten : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all three conditions hold;
    otherwise Negated. -/
def sgg173Verdict (f : Sgg173Facts) : StatutoryVerdict :=
  if f.beschwerdeGegenSgEntscheidung then
    (if f.fristGewahrt && f.formEingehalten
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No complaint against a Sozialgericht decision: the rule is not engaged. -/
def factsSilent : Sgg173Facts :=
  { beschwerdeGegenSgEntscheidung := false, fristGewahrt := false,
    formEingehalten := false }

/-- Complaint against a Sozialgericht decision, but the time limit is not kept. -/
def factsFristVersaeumt : Sgg173Facts :=
  { beschwerdeGegenSgEntscheidung := true, fristGewahrt := false,
    formEingehalten := true }

/-- Complaint against a Sozialgericht decision, time limit kept, form kept: all conditions met. -/
def factsHolds : Sgg173Facts :=
  { beschwerdeGegenSgEntscheidung := true, fristGewahrt := true,
    formEingehalten := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg173Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: time limit not kept. -/
theorem negated_witness : sgg173Verdict factsFristVersaeumt = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions met. -/
theorem holds_witness : sgg173Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the frist element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    sgg173Verdict factsHolds = StatutoryVerdict.holds ∧
    sgg173Verdict { factsHolds with fristGewahrt := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition element, including the form condition. -/
theorem holds_requires_all_elements (f : Sgg173Facts)
    (h : sgg173Verdict f = StatutoryVerdict.holds) :
    f.beschwerdeGegenSgEntscheidung = true ∧ f.fristGewahrt = true ∧
    f.formEingehalten = true := by
  cases f with
  | mk t fr fo =>
    cases t <;> cases fr <;> cases fo <;> revert h <;> decide

end NormVM.Clusters.SggS173
