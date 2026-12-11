import NormVM.DeonticCore

-- SGG § 145 Abs. 1 (Beschwerde gegen die Nichtzulassung der Berufung): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS145

open NormVM.DeonticCore

/-- The four elements of SGG § 145 Abs. 1 as Boolean facts about one case. -/
structure Sgg145Facts where
  /-- Trigger: die Nichtzulassung der Berufung durch das Sozialgericht. -/
  nichtzulassungBerufung : Bool
  /-- Die Beschwerde ist bei dem Landessozialgericht eingelegt. -/
  beschwerdeBeiLsg : Bool
  /-- Die Beschwerde ist schriftlich oder zu Protokoll des Urkundsbeamten eingelegt. -/
  beschwerdeFormZulaessig : Bool
  /-- Die Beschwerde ist innerhalb eines Monats nach Zustellung des vollständigen Urteils eingelegt. -/
  beschwerdeFristEingehalten : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all conditions hold;
    otherwise Negated. -/
def sgg145Verdict (f : Sgg145Facts) : StatutoryVerdict :=
  if f.nichtzulassungBerufung then
    (if f.beschwerdeBeiLsg && f.beschwerdeFormZulaessig && f.beschwerdeFristEingehalten
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Nichtzulassung: the rule is not engaged. -/
def factsSilent : Sgg145Facts :=
  { nichtzulassungBerufung := false, beschwerdeBeiLsg := false,
    beschwerdeFormZulaessig := false, beschwerdeFristEingehalten := false }

/-- Nichtzulassung present, but the complaint is not filed with the Landessozialgericht. -/
def factsWrongCourt : Sgg145Facts :=
  { nichtzulassungBerufung := true, beschwerdeBeiLsg := false,
    beschwerdeFormZulaessig := true, beschwerdeFristEingehalten := true }

/-- Nichtzulassung present, complaint filed with the Landessozialgericht in permitted form and in time. -/
def factsHolds : Sgg145Facts :=
  { nichtzulassungBerufung := true, beschwerdeBeiLsg := true,
    beschwerdeFormZulaessig := true, beschwerdeFristEingehalten := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg145Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: complaint filed with the wrong court. -/
theorem negated_witness : sgg145Verdict factsWrongCourt = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four elements met. -/
theorem holds_witness : sgg145Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the time-limit element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    sgg145Verdict factsHolds = StatutoryVerdict.holds ∧
    sgg145Verdict { factsHolds with beschwerdeFristEingehalten := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element, including the time-limit element. -/
theorem holds_requires_all_elements (f : Sgg145Facts)
    (h : sgg145Verdict f = StatutoryVerdict.holds) :
    f.nichtzulassungBerufung = true ∧ f.beschwerdeBeiLsg = true ∧
    f.beschwerdeFormZulaessig = true ∧ f.beschwerdeFristEingehalten = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.SggS145
