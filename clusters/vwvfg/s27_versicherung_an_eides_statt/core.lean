import NormVM.DeonticCore

-- VwVfG § 27 Abs. 1 (Versicherung an Eides statt zur Ermittlung des Sachverhalts): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS27

open NormVM.DeonticCore

/-- Conditions of VwVfG § 27 Abs. 1 Satz 1 and Satz 3 as Boolean facts about one request. -/
structure Section27Facts where
  /-- Trigger: die Behörde verlangt oder nimmt eine Versicherung an Eides statt ab. -/
  affirmationRequested : Bool
  /-- Satz 1: Abnahme durch Gesetz oder Rechtsverordnung vorgesehen. -/
  providedByLaw : Bool
  /-- Satz 1: Behörde durch Rechtsvorschrift für zuständig erklärt. -/
  authorityCompetentByLaw : Bool
  /-- Satz 3: eidesunfähige Person im Sinne des § 393 der Zivilprozessordnung. -/
  personEidesunfaehig : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the authority does not require or take an affirmation;
    Holds only when the law provides for it, the authority is competent and the person is not
    eidesunfähig; otherwise Negated. -/
def section27Verdict (f : Section27Facts) : StatutoryVerdict :=
  if f.affirmationRequested then
    (if f.providedByLaw && f.authorityCompetentByLaw && !f.personEidesunfaehig
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No affirmation requested: § 27 Abs. 1 is not engaged. -/
def factsSilent : Section27Facts :=
  { affirmationRequested := false, providedByLaw := false, authorityCompetentByLaw := false,
    personEidesunfaehig := false }

/-- Affirmation requested, law provides for it, authority competent, person not eidesunfähig. -/
def factsHolds : Section27Facts :=
  { affirmationRequested := true, providedByLaw := true, authorityCompetentByLaw := true,
    personEidesunfaehig := false }

/-- Same as factsHolds, but the person is eidesunfähig. -/
def factsEidesunfaehig : Section27Facts :=
  { affirmationRequested := true, providedByLaw := true, authorityCompetentByLaw := true,
    personEidesunfaehig := true }

/-- Affirmation requested, without legal provision and without competence, person eidesunfähig. -/
def factsMultiFail : Section27Facts :=
  { affirmationRequested := true, providedByLaw := false, authorityCompetentByLaw := false,
    personEidesunfaehig := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section27Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section27Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section27Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the eidesunfähig element from absent to present turns Holds into
    Negated. -/
theorem boundary_witness :
    section27Verdict factsHolds = StatutoryVerdict.holds ∧
    section27Verdict factsEidesunfaehig = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1 and the absence of the Satz 3 bar. -/
theorem holds_requires_all_elements (f : Section27Facts)
    (h : section27Verdict f = StatutoryVerdict.holds) :
    f.affirmationRequested = true ∧ f.providedByLaw = true ∧
    f.authorityCompetentByLaw = true ∧ f.personEidesunfaehig = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no affirmation is requested. -/
theorem silent_requires_no_request (f : Section27Facts)
    (h : section27Verdict f = StatutoryVerdict.silent) :
    f.affirmationRequested = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.VwvfgS27
