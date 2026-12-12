import NormVM.DeonticCore

-- ZPO § 751 Abs. 2 (Vollstreckung bei einer dem Gläubiger obliegenden Sicherheitsleistung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS751

open NormVM.DeonticCore

/-- Conditions of ZPO § 751 Abs. 2 as Boolean facts about one enforcement measure. -/
structure Section751Facts where
  /-- Trigger: die Vollstreckung hängt von einer dem Gläubiger obliegenden Sicherheitsleistung ab. -/
  sicherheitsleistungVollstreckung : Bool
  /-- Die Sicherheitsleistung ist durch eine öffentliche oder öffentlich beglaubigte Urkunde nachgewiesen. -/
  urkundeNachgewiesen : Bool
  /-- Eine Abschrift dieser Urkunde ist bereits zugestellt oder wird gleichzeitig zugestellt. -/
  abschriftZugestellt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the enforcement does not depend on a security to be
    provided by the creditor; Holds only when proof and service of the copy both hold;
    otherwise Negated. -/
def section751Verdict (f : Section751Facts) : StatutoryVerdict :=
  if f.sicherheitsleistungVollstreckung then
    (if f.urkundeNachgewiesen && f.abschriftZugestellt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No security dependence: § 751 Abs. 2 is not engaged. -/
def factsSilent : Section751Facts :=
  { sicherheitsleistungVollstreckung := false, urkundeNachgewiesen := false,
    abschriftZugestellt := false }

/-- Security dependence with proof by document and service of the copy (all conditions met). -/
def factsHolds : Section751Facts :=
  { sicherheitsleistungVollstreckung := true, urkundeNachgewiesen := true,
    abschriftZugestellt := true }

/-- Same as factsHolds, but the copy has not been served. -/
def factsNoService : Section751Facts :=
  { sicherheitsleistungVollstreckung := true, urkundeNachgewiesen := true,
    abschriftZugestellt := false }

/-- Security dependence with neither proof by document nor service of the copy. -/
def factsMultiFail : Section751Facts :=
  { sicherheitsleistungVollstreckung := true, urkundeNachgewiesen := false,
    abschriftZugestellt := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section751Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section751Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section751Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the service of the copy from served to not served turns
    Holds into Negated. -/
theorem boundary_witness :
    section751Verdict factsHolds = StatutoryVerdict.holds ∧
    section751Verdict factsNoService = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both conditions of Abs. 2. -/
theorem holds_requires_all_elements (f : Section751Facts)
    (h : section751Verdict f = StatutoryVerdict.holds) :
    f.sicherheitsleistungVollstreckung = true ∧ f.urkundeNachgewiesen = true ∧
    f.abschriftZugestellt = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section751Facts)
    (h : section751Verdict f = StatutoryVerdict.silent) :
    f.sicherheitsleistungVollstreckung = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS751
