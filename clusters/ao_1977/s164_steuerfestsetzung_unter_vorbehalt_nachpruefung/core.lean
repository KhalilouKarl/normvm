import NormVM.DeonticCore

-- AO 1977 § 164 Abs. 3 Satz 3: Aufhebung des Vorbehalts der Nachprüfung nach Außenprüfung.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.Ao1977S164

open NormVM.DeonticCore

/-- The three conditions of AO 1977 § 164 Abs. 3 Satz 3 as Boolean facts. -/
structure Ao164Facts where
  /-- Auslöser: ein Vorbehalt der Nachprüfung besteht. -/
  vorbehaltBesteht : Bool
  /-- Nach einer Außenprüfung. -/
  aussenpruefungErfolgt : Bool
  /-- Änderungen gegenüber der Steuerfestsetzung ergeben sich. -/
  aenderungenErgebenSich : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no reservation of review exists;
    Holds when the audit took place and no changes arise; otherwise Negated. -/
def ao164Verdict (f : Ao164Facts) : StatutoryVerdict :=
  if f.vorbehaltBesteht then
    (if f.aussenpruefungErfolgt && !f.aenderungenErgebenSich
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Reservation in place, audit done, no changes: the reservation is lifted (Holds). -/
def factsHolds : Ao164Facts :=
  { vorbehaltBesteht := true, aussenpruefungErfolgt := true, aenderungenErgebenSich := false }

/-- Same as factsHolds, but no external audit took place (one element flipped). -/
def factsNoAudit : Ao164Facts :=
  { vorbehaltBesteht := true, aussenpruefungErfolgt := false, aenderungenErgebenSich := false }

/-- No reservation of review at all: the norm is not engaged (Silent). -/
def factsSilent : Ao164Facts :=
  { vorbehaltBesteht := false, aussenpruefungErfolgt := false, aenderungenErgebenSich := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : ao164Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: no audit took place. -/
theorem negated_witness : ao164Verdict factsNoAudit = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: audit done and no changes arise. -/
theorem holds_witness : ao164Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the audit element moves Holds to Negated. -/
theorem boundary_witness :
    ao164Verdict factsHolds = StatutoryVerdict.holds ∧
    ao164Verdict factsNoAudit = StatutoryVerdict.negated ∧
    factsHolds.vorbehaltBesteht = factsNoAudit.vorbehaltBesteht ∧
    factsHolds.aenderungenErgebenSich = factsNoAudit.aenderungenErgebenSich ∧
    factsHolds.aussenpruefungErfolgt = true ∧ factsNoAudit.aussenpruefungErfolgt = false := by
  decide

/-- Holds forces the reservation, the audit, and the absence of changes. -/
theorem holds_requires_all_elements (f : Ao164Facts)
    (h : ao164Verdict f = StatutoryVerdict.holds) :
    f.vorbehaltBesteht = true ∧ f.aussenpruefungErfolgt = true ∧
    f.aenderungenErgebenSich = false := by
  cases f with
  | mk v a c =>
    cases v <;> cases a <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no reservation of review exists. -/
theorem silent_requires_no_reservation (f : Ao164Facts)
    (h : ao164Verdict f = StatutoryVerdict.silent) :
    f.vorbehaltBesteht = false := by
  cases f with
  | mk v a c =>
    cases v <;> cases a <;> cases c <;> revert h <;> decide

end NormVM.Clusters.Ao1977S164
