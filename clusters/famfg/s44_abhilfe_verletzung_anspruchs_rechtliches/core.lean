import NormVM.DeonticCore

-- FamFG § 44 Abs. 1 (Fortführung des Verfahrens nach Rüge wegen Verletzung des rechtlichen Gehörs): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS44

open NormVM.DeonticCore

/-- Conditions of FamFG § 44 Abs. 1 as Boolean facts about one complaint (Rüge). -/
structure Section44Facts where
  /-- Trigger: die Rüge eines durch eine Entscheidung beschwerten Beteiligten. -/
  ruegeErhoben : Bool
  /-- Satz 1 Nr. 1: kein Rechtsmittel, kein Rechtsbehelf und keine andere Abänderungsmöglichkeit. -/
  keinRechtsmittel : Bool
  /-- Satz 1 Nr. 2: Verletzung des rechtlichen Gehörs in entscheidungserheblicher Weise. -/
  gehoerVerletzt : Bool
  /-- Satz 2: die angegriffene Entscheidung ist nicht eine der Endentscheidung vorausgehende Entscheidung. -/
  challengedNotPreceding : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no complaint is raised by an aggrieved party;
    Holds only when every condition of Abs. 1 holds; otherwise Negated. -/
def section44Verdict (f : Section44Facts) : StatutoryVerdict :=
  if f.ruegeErhoben then
    (if f.keinRechtsmittel && f.gehoerVerletzt && f.challengedNotPreceding
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No complaint raised: § 44 Abs. 1 is not engaged. -/
def factsSilent : Section44Facts :=
  { ruegeErhoben := false, keinRechtsmittel := false, gehoerVerletzt := false,
    challengedNotPreceding := false }

/-- Complaint raised and every condition of Abs. 1 met. -/
def factsHolds : Section44Facts :=
  { ruegeErhoben := true, keinRechtsmittel := true, gehoerVerletzt := true,
    challengedNotPreceding := true }

/-- Same as factsHolds, but the challenged decision precedes the final decision. -/
def factsPreceding : Section44Facts :=
  { ruegeErhoben := true, keinRechtsmittel := true, gehoerVerletzt := true,
    challengedNotPreceding := false }

/-- Complaint raised with several conditions failing. -/
def factsMultiFail : Section44Facts :=
  { ruegeErhoben := true, keinRechtsmittel := false, gehoerVerletzt := false,
    challengedNotPreceding := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section44Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section44Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section44Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 2 condition from holding to failing turns Holds into Negated. -/
theorem boundary_witness :
    section44Verdict factsHolds = StatutoryVerdict.holds ∧
    section44Verdict factsPreceding = StatutoryVerdict.negated := by
  decide

/-- Holds forces the complaint and every condition of Abs. 1. -/
theorem holds_requires_all_elements (f : Section44Facts)
    (h : section44Verdict f = StatutoryVerdict.holds) :
    f.ruegeErhoben = true ∧ f.keinRechtsmittel = true ∧
    f.gehoerVerletzt = true ∧ f.challengedNotPreceding = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no complaint is raised. -/
theorem silent_requires_no_complaint (f : Section44Facts)
    (h : section44Verdict f = StatutoryVerdict.silent) :
    f.ruegeErhoben = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.FamfgS44
