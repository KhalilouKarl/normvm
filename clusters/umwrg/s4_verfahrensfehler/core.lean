import NormVM.DeonticCore

-- UmwRG § 4 Absatz 1 Satz 1 (Verfahrensfehler): formal definition of the grounds
-- for demanding the annulment of an admissibility decision.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.UmwrgS4

open NormVM.DeonticCore

/-- The six modelled conditions of UmwRG § 4 Absatz 1 Satz 1 as Boolean facts. -/
structure Section4Facts where
  /-- E1: Entscheidung über die Zulässigkeit eines Vorhabens nach § 1 Absatz 1 Satz 1. -/
  decisionOnAdmissibility : Bool
  /-- E2: Nummer 1, erforderliche UVP oder erforderliche Vorprüfung weder durchgeführt noch nachgeholt. -/
  uvpOrVorpruefungNotDone : Bool
  /-- E3: Nummer 2, erforderliche Öffentlichkeitsbeteiligung weder durchgeführt noch nachgeholt. -/
  participationNotDone : Bool
  /-- E4: Nummer 3 Buchstabe a, anderer Verfahrensfehler nicht geheilt. -/
  otherDefectNotCured : Bool
  /-- E5: Nummer 3 Buchstabe b, Vergleichbarkeit nach Art und Schwere. -/
  otherDefectComparable : Bool
  /-- E6: Nummer 3 Buchstabe c, Beteiligungsmöglichkeit der Öffentlichkeit genommen. -/
  publicParticipationDenied : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no admissibility decision is present;
    Holds when Nummer 1 or Nummer 2 applies, or Nummer 3 applies in full;
    otherwise Negated. -/
def section4Verdict (f : Section4Facts) : StatutoryVerdict :=
  if f.decisionOnAdmissibility then
    (if f.uvpOrVorpruefungNotDone || f.participationNotDone
        || (f.otherDefectNotCured && f.otherDefectComparable && f.publicParticipationDenied)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No admissibility decision: § 4 Absatz 1 Satz 1 is not engaged. -/
def factsSilent : Section4Facts :=
  { decisionOnAdmissibility := false, uvpOrVorpruefungNotDone := false,
    participationNotDone := false, otherDefectNotCured := false,
    otherDefectComparable := false, publicParticipationDenied := false }

/-- Decision where the required UVP or Vorprüfung was not done (Nummer 1). -/
def factsNr1 : Section4Facts :=
  { decisionOnAdmissibility := true, uvpOrVorpruefungNotDone := true,
    participationNotDone := false, otherDefectNotCured := false,
    otherDefectComparable := false, publicParticipationDenied := false }

/-- Decision with no ground at all: the admissibility decision stands as far as this rule goes. -/
def factsNone : Section4Facts :=
  { decisionOnAdmissibility := true, uvpOrVorpruefungNotDone := false,
    participationNotDone := false, otherDefectNotCured := false,
    otherDefectComparable := false, publicParticipationDenied := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section4Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: an admissibility decision without any listed ground. -/
theorem negated_witness : section4Verdict factsNone = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: Nummer 1 applies. -/
theorem holds_witness : section4Verdict factsNr1 = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: adding the Nummer 1 ground flips Negated to Holds. -/
theorem boundary_witness :
    section4Verdict factsNone = StatutoryVerdict.negated ∧
    section4Verdict factsNr1 = StatutoryVerdict.holds := by
  decide

/-- Holds requires the admissibility decision and at least one ground that is met. -/
theorem holds_requires_decision_and_ground (f : Section4Facts)
    (h : section4Verdict f = StatutoryVerdict.holds) :
    f.decisionOnAdmissibility = true ∧
    (f.uvpOrVorpruefungNotDone = true ∨ f.participationNotDone = true ∨
      (f.otherDefectNotCured = true ∧ f.otherDefectComparable = true ∧
        f.publicParticipationDenied = true)) := by
  cases f with
  | mk d u p c k x =>
    cases d <;> cases u <;> cases p <;> cases c <;> cases k <;> cases x <;>
      revert h <;> decide

/-- Silent is reached only when no admissibility decision is present. -/
theorem silent_requires_no_decision (f : Section4Facts)
    (h : section4Verdict f = StatutoryVerdict.silent) :
    f.decisionOnAdmissibility = false := by
  cases f with
  | mk d u p c k x =>
    cases d <;> cases u <;> cases p <;> cases c <;> cases k <;> cases x <;>
      revert h <;> decide

end NormVM.Clusters.UmwrgS4
