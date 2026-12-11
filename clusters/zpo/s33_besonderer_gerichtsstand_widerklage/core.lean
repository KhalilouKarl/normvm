import NormVM.DeonticCore

-- ZPO § 33 Abs. 1 and Abs. 2 (Widerklage beim Gericht der Klage): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS33

open NormVM.DeonticCore

/-- Conditions of ZPO § 33 Abs. 1 (trigger and connection) and the Abs. 2 exception as Boolean facts. -/
structure Section33Facts where
  /-- Trigger: im Verfahren über die Klage wird eine Widerklage erhoben. -/
  counterclaimInAction : Bool
  /-- Abs. 1: der Gegenanspruch steht mit dem Klageanspruch oder mit den Verteidigungsmitteln in Zusammenhang. -/
  counterclaimConnected : Bool
  /-- Abs. 2: die Vereinbarung nach § 40 Abs. 2 ist für eine Klage wegen des Gegenanspruchs unzulässig. -/
  para40Abs2AgreementInadmissible : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no counterclaim is raised in the proceedings on the claim;
    Holds only when the counterclaim is connected and the Abs. 2 exception is absent;
    otherwise Negated. -/
def section33Verdict (f : Section33Facts) : StatutoryVerdict :=
  if f.counterclaimInAction then
    (if f.counterclaimConnected && !f.para40Abs2AgreementInadmissible
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No counterclaim in the proceedings: § 33 is not engaged. -/
def factsSilent : Section33Facts :=
  { counterclaimInAction := false, counterclaimConnected := false,
    para40Abs2AgreementInadmissible := false }

/-- Counterclaim raised, connected, and no Abs. 2 exception (all conditions met). -/
def factsHolds : Section33Facts :=
  { counterclaimInAction := true, counterclaimConnected := true,
    para40Abs2AgreementInadmissible := false }

/-- Same as factsHolds, but the Abs. 2 exception applies. -/
def factsExcluded : Section33Facts :=
  { counterclaimInAction := true, counterclaimConnected := true,
    para40Abs2AgreementInadmissible := true }

/-- Counterclaim raised but not connected, and the Abs. 2 exception applies. -/
def factsMultiFail : Section33Facts :=
  { counterclaimInAction := true, counterclaimConnected := false,
    para40Abs2AgreementInadmissible := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section33Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section33Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section33Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Abs. 2 exception from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section33Verdict factsHolds = StatutoryVerdict.holds ∧
    section33Verdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 and the absence of the Abs. 2 exception. -/
theorem holds_requires_all_elements (f : Section33Facts)
    (h : section33Verdict f = StatutoryVerdict.holds) :
    f.counterclaimInAction = true ∧ f.counterclaimConnected = true ∧
    f.para40Abs2AgreementInadmissible = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no counterclaim is raised in the proceedings on the claim. -/
theorem silent_requires_no_counterclaim (f : Section33Facts)
    (h : section33Verdict f = StatutoryVerdict.silent) :
    f.counterclaimInAction = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS33
