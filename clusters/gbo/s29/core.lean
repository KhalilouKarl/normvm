import NormVM.DeonticCore

-- GBO § 29 Abs. 1 (Nachweis durch öffentliche Urkunden): formal test of the proof requirement.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.GboS29

open NormVM.DeonticCore

/-- The three elements of GBO § 29 Abs. 1 as Boolean facts about one registration request. -/
structure Gbo29Facts where
  /-- Eine Eintragung soll vorgenommen werden (trigger). -/
  registrationSought : Bool
  /-- Eintragungsbewilligung oder sonstige Erklärungen durch öffentliche oder öffentlich beglaubigte Urkunden nachgewiesen. -/
  declarationsByPublicDocument : Bool
  /-- Andere Voraussetzungen: offenkundig bei dem Grundbuchamt oder durch öffentliche Urkunden nachgewiesen. -/
  otherRequirementsEvidentOrProved : Bool
  deriving DecidableEq, Repr

/-- Number of the three elements that hold (0 to 3); the trigger counts as one. -/
def Gbo29Facts.satisfiedCount (f : Gbo29Facts) : Nat :=
  cond f.registrationSought 1 0 + cond f.declarationsByPublicDocument 1 0
    + cond f.otherRequirementsEvidentOrProved 1 0

/-- Three-valued verdict. Silent when no registration is sought;
    Holds only when both proof elements hold; otherwise Negated. -/
def gbo29Verdict (f : Gbo29Facts) : StatutoryVerdict :=
  if f.registrationSought then
    (if f.declarationsByPublicDocument && f.otherRequirementsEvidentOrProved
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No registration sought: § 29 Abs. 1 is not engaged. -/
def factsSilent : Gbo29Facts :=
  { registrationSought := false, declarationsByPublicDocument := false,
    otherRequirementsEvidentOrProved := false }

/-- Registration sought, but the declarations are not proved by public documents. -/
def factsNegated : Gbo29Facts :=
  { registrationSought := true, declarationsByPublicDocument := false,
    otherRequirementsEvidentOrProved := true }

/-- Registration sought, declarations proved, other requirements evident or proved. -/
def factsHolds : Gbo29Facts :=
  { registrationSought := true, declarationsByPublicDocument := true,
    otherRequirementsEvidentOrProved := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : gbo29Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the declarations are not proved by public documents. -/
theorem negated_witness : gbo29Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : gbo29Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 2 versus 3 satisfied elements:
    proving the declarations by public document flips Negated to Holds. -/
theorem boundary_witness :
    factsNegated.satisfiedCount = 2 ∧ factsHolds.satisfiedCount = 3 ∧
    gbo29Verdict factsNegated = StatutoryVerdict.negated ∧
    gbo29Verdict factsHolds = StatutoryVerdict.holds ∧
    factsHolds.satisfiedCount = factsNegated.satisfiedCount + 1 := by
  decide

/-- Holds forces every element of § 29 Abs. 1, including both proof elements. -/
theorem holds_requires_all_elements (f : Gbo29Facts)
    (h : gbo29Verdict f = StatutoryVerdict.holds) :
    f.registrationSought = true ∧ f.declarationsByPublicDocument = true ∧
    f.otherRequirementsEvidentOrProved = true := by
  cases f with
  | mk r d o =>
    cases r <;> cases d <;> cases o <;> revert h <;> decide

/-- Silent is reached only when no registration is sought. -/
theorem silent_requires_no_registration (f : Gbo29Facts)
    (h : gbo29Verdict f = StatutoryVerdict.silent) :
    f.registrationSought = false := by
  cases f with
  | mk r d o =>
    cases r <;> cases d <;> cases o <;> revert h <;> decide

end NormVM.Clusters.GboS29
