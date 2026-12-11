import NormVM.DeonticCore

-- AktG § 180 Abs. 1 and Abs. 2 (Zustimmung der betroffenen Aktionäre): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS180

open NormVM.DeonticCore

/-- Conditions of AktG § 180 as Boolean facts about one resolution. -/
structure Section180Facts where
  /-- Abs. 1 (trigger): der Beschluß auferlegt Aktionären Nebenverpflichtungen. -/
  imposesSideObligations : Bool
  /-- Abs. 2 (trigger): der Beschluß bindet die Übertragung von Namensaktien oder
      Zwischenscheinen an die Zustimmung der Gesellschaft. -/
  bindsShareTransferToCompanyConsent : Bool
  /-- Abs. 1 and Abs. 2: die Zustimmung aller betroffenen Aktionäre liegt vor. -/
  allAffectedShareholdersConsented : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when neither trigger holds; Holds when a trigger holds and
    the consent of all affected shareholders is given; otherwise Negated. -/
def section180Verdict (f : Section180Facts) : StatutoryVerdict :=
  if f.imposesSideObligations || f.bindsShareTransferToCompanyConsent then
    (if f.allAffectedShareholdersConsented then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Neither trigger holds: § 180 is not engaged. -/
def factsSilent : Section180Facts :=
  { imposesSideObligations := false, bindsShareTransferToCompanyConsent := false,
    allAffectedShareholdersConsented := false }

/-- Abs. 1 trigger holds and consent of all affected shareholders is given. -/
def factsHolds : Section180Facts :=
  { imposesSideObligations := true, bindsShareTransferToCompanyConsent := false,
    allAffectedShareholdersConsented := true }

/-- Same as factsHolds, but the consent of all affected shareholders is absent. -/
def factsNoConsent : Section180Facts :=
  { imposesSideObligations := true, bindsShareTransferToCompanyConsent := false,
    allAffectedShareholdersConsented := false }

/-- No trigger, consent present: still Silent. -/
def factsSilentWithConsent : Section180Facts :=
  { imposesSideObligations := false, bindsShareTransferToCompanyConsent := false,
    allAffectedShareholdersConsented := true }

/-- Abs. 2 trigger alone holds and consent is given. -/
def factsShareTransferHolds : Section180Facts :=
  { imposesSideObligations := false, bindsShareTransferToCompanyConsent := true,
    allAffectedShareholdersConsented := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section180Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section180Verdict factsNoConsent = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section180Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the consent element from present to absent turns Holds into
    Negated. -/
theorem boundary_witness :
    section180Verdict factsHolds = StatutoryVerdict.holds ∧
    section180Verdict factsNoConsent = StatutoryVerdict.negated := by
  decide

/-- Holds forces a trigger and the consent of all affected shareholders. -/
theorem holds_requires_all_elements (f : Section180Facts)
    (h : section180Verdict f = StatutoryVerdict.holds) :
    f.allAffectedShareholdersConsented = true ∧
    (f.imposesSideObligations = true ∨ f.bindsShareTransferToCompanyConsent = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when neither trigger holds. -/
theorem silent_requires_no_trigger (f : Section180Facts)
    (h : section180Verdict f = StatutoryVerdict.silent) :
    f.imposesSideObligations = false ∧ f.bindsShareTransferToCompanyConsent = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS180
