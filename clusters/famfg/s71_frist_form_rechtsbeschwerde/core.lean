import NormVM.DeonticCore

-- FamFG § 71 Abs. 1 (Frist und Form der Rechtsbeschwerde): Einlegung.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS71

open NormVM.DeonticCore

/-- Conditions of FamFG § 71 Abs. 1 as Boolean facts about one Rechtsbeschwerde filing. -/
structure Section71Facts where
  /-- Trigger: eine Rechtsbeschwerde wird eingelegt. -/
  filingEngaged : Bool
  /-- Satz 1: Einlegung binnen einer Frist von einem Monat nach schriftlicher Bekanntgabe. -/
  filedWithinOneMonth : Bool
  /-- Satz 1: Einlegung durch Einreichen einer Beschwerdeschrift beim Rechtsbeschwerdegericht. -/
  filedByPetitionToRbg : Bool
  /-- Satz 2: Beschwerdeschrift enthält Bezeichnung des Beschlusses und Erklärung der Einlegung. -/
  petitionHasRequiredContent : Bool
  /-- Satz 3: Beschwerdeschrift ist unterschrieben. -/
  petitionSigned : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Rechtsbeschwerde is filed;
    Holds only when every condition of Abs. 1 holds; otherwise Negated. -/
def section71Verdict (f : Section71Facts) : StatutoryVerdict :=
  if f.filingEngaged then
    (if f.filedWithinOneMonth && f.filedByPetitionToRbg
        && f.petitionHasRequiredContent && f.petitionSigned
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Rechtsbeschwerde filed: § 71 Abs. 1 is not engaged. -/
def factsSilent : Section71Facts :=
  { filingEngaged := false, filedWithinOneMonth := false, filedByPetitionToRbg := false,
    petitionHasRequiredContent := false, petitionSigned := false }

/-- Filing within the one-month period, by petition to the Rechtsbeschwerdegericht,
    with required content and signature (all conditions met). -/
def factsHolds : Section71Facts :=
  { filingEngaged := true, filedWithinOneMonth := true, filedByPetitionToRbg := true,
    petitionHasRequiredContent := true, petitionSigned := true }

/-- Same filing, but the one-month period was not kept and the petition lacks content. -/
def factsMultiFail : Section71Facts :=
  { filingEngaged := true, filedWithinOneMonth := false, filedByPetitionToRbg := true,
    petitionHasRequiredContent := false, petitionSigned := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section71Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section71Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section71Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the one-month condition from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section71Verdict factsHolds = StatutoryVerdict.holds ∧
    section71Verdict { factsHolds with filedWithinOneMonth := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 and the trigger. -/
theorem holds_requires_all_elements (f : Section71Facts)
    (h : section71Verdict f = StatutoryVerdict.holds) :
    f.filingEngaged = true ∧ f.filedWithinOneMonth = true ∧
    f.filedByPetitionToRbg = true ∧ f.petitionHasRequiredContent = true ∧
    f.petitionSigned = true := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when no Rechtsbeschwerde is filed. -/
theorem silent_requires_no_filing (f : Section71Facts)
    (h : section71Verdict f = StatutoryVerdict.silent) :
    f.filingEngaged = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.FamfgS71
