import NormVM.DeonticCore

-- VwGO § 16 (Richter im Nebenamt bei dem OVG und dem VG): conditions of the single sentence.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS16

open NormVM.DeonticCore

/-- Conditions of VwGO § 16 as Boolean facts about one proposed appointment. -/
structure Section16Facts where
  /-- Trigger: die Ernennung betrifft das OVG oder das VG. -/
  atOvgOrVg : Bool
  /-- Auf Lebenszeit ernannter Richter eines anderen Gerichts oder ordentlicher Professor des Rechts. -/
  qualifiedPerson : Bool
  /-- Für eine bestimmte Zeit von mindestens zwei Jahren. -/
  fixedTermAtLeastTwoYears : Bool
  /-- Längstens für die Dauer des Hauptamts. -/
  termNotLongerThanMainOffice : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the appointment does not concern the OVG or VG;
    Holds only when every condition holds; otherwise Negated. -/
def section16Verdict (f : Section16Facts) : StatutoryVerdict :=
  if f.atOvgOrVg then
    (if f.qualifiedPerson && f.fixedTermAtLeastTwoYears && f.termNotLongerThanMainOffice
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No appointment at the OVG or VG: § 16 is not engaged. -/
def factsSilent : Section16Facts :=
  { atOvgOrVg := false, qualifiedPerson := false, fixedTermAtLeastTwoYears := false,
    termNotLongerThanMainOffice := false }

/-- Appointment at the OVG or VG with all conditions met. -/
def factsHolds : Section16Facts :=
  { atOvgOrVg := true, qualifiedPerson := true, fixedTermAtLeastTwoYears := true,
    termNotLongerThanMainOffice := true }

/-- Same as factsHolds, but the term is longer than the duration of the main office. -/
def factsTermTooLong : Section16Facts :=
  { atOvgOrVg := true, qualifiedPerson := true, fixedTermAtLeastTwoYears := true,
    termNotLongerThanMainOffice := false }

/-- Appointment at the OVG or VG with the person not qualified and no fixed term of two years. -/
def factsMultiFail : Section16Facts :=
  { atOvgOrVg := true, qualifiedPerson := false, fixedTermAtLeastTwoYears := true,
    termNotLongerThanMainOffice := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section16Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section16Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section16Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the upper limit of the term (not longer than the main office)
    turns Holds into Negated. -/
theorem boundary_witness :
    section16Verdict factsHolds = StatutoryVerdict.holds ∧
    section16Verdict factsTermTooLong = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of the sentence. -/
theorem holds_requires_all_elements (f : Section16Facts)
    (h : section16Verdict f = StatutoryVerdict.holds) :
    f.atOvgOrVg = true ∧ f.qualifiedPerson = true ∧
    f.fixedTermAtLeastTwoYears = true ∧ f.termNotLongerThanMainOffice = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the appointment does not concern the OVG or VG. -/
theorem silent_requires_no_trigger (f : Section16Facts)
    (h : section16Verdict f = StatutoryVerdict.silent) :
    f.atOvgOrVg = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.VwgoS16
