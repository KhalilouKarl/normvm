import NormVM.DeonticCore

-- AVBFernwärmeV § 30 (Zahlungsverweigerung): formal condition test for the objection rule.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AvbfernwRmevS30

open NormVM.DeonticCore

/-- The three elements of AVBFernwärmeV § 30 as Boolean facts about one case. -/
structure Avbfernw30Facts where
  /-- Trigger: Einwand gegen Rechnungen oder Abschlagsberechnungen erhoben. -/
  einwandErhoben : Bool
  /-- Aus den Umständen ergibt sich, dass offensichtliche Fehler vorliegen (Nr. 1). -/
  offensichtlicherFehler : Bool
  /-- Zahlungsaufschub oder Zahlungsverweigerung wird innerhalb von zwei Jahren nach Zugang
      der fehlerhaften Rechnung oder Abschlagsberechnung geltend gemacht (Nr. 2). -/
  fristEingehalten : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all conditions hold;
    otherwise Negated. -/
def avbfernw30Verdict (f : Avbfernw30Facts) : StatutoryVerdict :=
  if f.einwandErhoben then
    (if f.offensichtlicherFehler && f.fristEingehalten
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No objection raised: the rule is not engaged. -/
def factsSilent : Avbfernw30Facts :=
  { einwandErhoben := false, offensichtlicherFehler := false,
    fristEingehalten := false }

/-- Objection raised, but no obvious error and the time limit missed: Negated. -/
def factsNegated : Avbfernw30Facts :=
  { einwandErhoben := true, offensichtlicherFehler := false,
    fristEingehalten := false }

/-- Objection raised, obvious error shown, asserted within two years: all conditions met. -/
def factsHolds : Avbfernw30Facts :=
  { einwandErhoben := true, offensichtlicherFehler := true,
    fristEingehalten := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : avbfernw30Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : avbfernw30Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions met. -/
theorem holds_witness : avbfernw30Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the time-limit element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    avbfernw30Verdict factsHolds = StatutoryVerdict.holds ∧
    avbfernw30Verdict { factsHolds with fristEingehalten := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element, including the trigger. -/
theorem holds_requires_all_elements (f : Avbfernw30Facts)
    (h : avbfernw30Verdict f = StatutoryVerdict.holds) :
    f.einwandErhoben = true ∧ f.offensichtlicherFehler = true ∧
    f.fristEingehalten = true := by
  cases f with
  | mk e o r =>
    cases e <;> cases o <;> cases r <;> revert h <;> decide

end NormVM.Clusters.AvbfernwRmevS30
