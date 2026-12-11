import NormVM.DeonticCore

-- IfSG § 6 Abs. 1 Satz 1 Nr. 1a Buchst. b (Clostridioides-difficile-Infektion mit klinisch schwerem Verlauf): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.IfsgS6

open NormVM.DeonticCore

/-- Conditions of IfSG § 6 Abs. 1 Satz 1 Nr. 1a Buchst. b as Boolean facts about one case. -/
structure Section6Facts where
  /-- Trigger: Clostridioides-difficile-Infektion (Nr. 1a Buchst. b). -/
  cdiInfection : Bool
  /-- Buchst. b Satz 2: ein klinisch schwerer Verlauf liegt vor (aa bis dd). -/
  severeCourse : Bool
  /-- Nr. 1a: die Erkrankung oder der Tod in Bezug auf die Krankheit. -/
  illnessOrDeath : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the infection is not a Clostridioides-difficile infection;
    Holds only when the severe course and the reportable event are both present;
    otherwise Negated. -/
def section6Verdict (f : Section6Facts) : StatutoryVerdict :=
  if f.cdiInfection then
    (if f.severeCourse && f.illnessOrDeath then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a Clostridioides-difficile infection: Nr. 1a Buchst. b is not engaged. -/
def factsSilent : Section6Facts :=
  { cdiInfection := false, severeCourse := false, illnessOrDeath := false }

/-- Clostridioides-difficile infection with a severe course and a reportable event (all conditions met). -/
def factsHolds : Section6Facts :=
  { cdiInfection := true, severeCourse := true, illnessOrDeath := true }

/-- Same as factsHolds, but no clinically severe course is present. -/
def factsNoSevere : Section6Facts :=
  { cdiInfection := true, severeCourse := false, illnessOrDeath := true }

/-- Clostridioides-difficile infection with neither a severe course nor a reportable event. -/
def factsMultiFail : Section6Facts :=
  { cdiInfection := true, severeCourse := false, illnessOrDeath := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section6Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section6Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section6Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the severe course from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section6Verdict factsHolds = StatutoryVerdict.holds ∧
    section6Verdict factsNoSevere = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Nr. 1a Buchst. b. -/
theorem holds_requires_all_elements (f : Section6Facts)
    (h : section6Verdict f = StatutoryVerdict.holds) :
    f.cdiInfection = true ∧ f.severeCourse = true ∧ f.illnessOrDeath = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the infection is not a Clostridioides-difficile infection. -/
theorem silent_requires_no_cdi (f : Section6Facts)
    (h : section6Verdict f = StatutoryVerdict.silent) :
    f.cdiInfection = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.IfsgS6
