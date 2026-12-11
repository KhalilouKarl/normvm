import NormVM.DeonticCore

-- VwGO § 134 Abs. 1 Satz 1 (Sprungrevision): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS134

open NormVM.DeonticCore

/-- Conditions of VwGO § 134 Abs. 1 Satz 1 as Boolean facts about one judgment. -/
structure Section134Facts where
  /-- Trigger: gegen das Urteil eines Verwaltungsgerichts (§ 49 Nr. 2). -/
  gegenVgUrteil : Bool
  /-- Kläger und Beklagter stimmen der Einlegung der Sprungrevision schriftlich zu. -/
  zustimmungBeiderSchriftlich : Bool
  /-- Zulassung durch das Verwaltungsgericht im Urteil oder auf Antrag durch Beschluß. -/
  zulassungDurchVg : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the judgment is not one of an administrative court;
    Holds only when consent of both parties and admission are both present;
    otherwise Negated. -/
def section134Verdict (f : Section134Facts) : StatutoryVerdict :=
  if f.gegenVgUrteil then
    (if f.zustimmungBeiderSchriftlich && f.zulassungDurchVg then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a judgment of an administrative court: Abs. 1 is not engaged. -/
def factsSilent : Section134Facts :=
  { gegenVgUrteil := false, zustimmungBeiderSchriftlich := false, zulassungDurchVg := false }

/-- Judgment of an administrative court with written consent of both parties and admission. -/
def factsHolds : Section134Facts :=
  { gegenVgUrteil := true, zustimmungBeiderSchriftlich := true, zulassungDurchVg := true }

/-- Same as factsHolds, but the admission is absent. -/
def factsNoAdmission : Section134Facts :=
  { gegenVgUrteil := true, zustimmungBeiderSchriftlich := true, zulassungDurchVg := false }

/-- Judgment of an administrative court with neither consent nor admission. -/
def factsNoConsentNoAdmission : Section134Facts :=
  { gegenVgUrteil := true, zustimmungBeiderSchriftlich := false, zulassungDurchVg := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section134Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness :
    section134Verdict factsNoConsentNoAdmission = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section134Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the admission from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section134Verdict factsHolds = StatutoryVerdict.holds ∧
    section134Verdict factsNoAdmission = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the consent of both parties and the admission. -/
theorem holds_requires_all_elements (f : Section134Facts)
    (h : section134Verdict f = StatutoryVerdict.holds) :
    f.gegenVgUrteil = true ∧ f.zustimmungBeiderSchriftlich = true ∧
    f.zulassungDurchVg = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section134Facts)
    (h : section134Verdict f = StatutoryVerdict.silent) :
    f.gegenVgUrteil = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwgoS134
