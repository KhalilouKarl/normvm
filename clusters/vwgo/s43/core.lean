import NormVM.DeonticCore

-- VwGO § 43 Abs. 2 (Ausschluss der Feststellungsklage bei Gestaltungs- oder Leistungsklage): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS43

open NormVM.DeonticCore

/-- Conditions of VwGO § 43 Abs. 2 as Boolean facts about one declaratory request. -/
structure Section43Facts where
  /-- Trigger: die Feststellung wird begehrt (Abs. 1 Feststellungsklage). -/
  feststellungBegehrt : Bool
  /-- Satz 1: der Kläger kann seine Rechte durch Gestaltungs- oder Leistungsklage verfolgen
      oder hätte sie verfolgen können. -/
  rechteDurchLeistungOderGestaltung : Bool
  /-- Satz 2: die Feststellung der Nichtigkeit eines Verwaltungsakts wird begehrt (Ausnahme). -/
  nichtigkeitVaBegehrt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no determination is sought;
    Holds only when the subsidiarity condition of Satz 1 is met and the Satz 2 exception is absent;
    otherwise Negated. -/
def section43Verdict (f : Section43Facts) : StatutoryVerdict :=
  if f.feststellungBegehrt then
    (if f.rechteDurchLeistungOderGestaltung && !f.nichtigkeitVaBegehrt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No determination sought: § 43 Abs. 2 is not engaged. -/
def factsSilent : Section43Facts :=
  { feststellungBegehrt := false, rechteDurchLeistungOderGestaltung := false,
    nichtigkeitVaBegehrt := false }

/-- Determination sought, subsidiary action available, no nullity exception (all conditions met). -/
def factsHolds : Section43Facts :=
  { feststellungBegehrt := true, rechteDurchLeistungOderGestaltung := true,
    nichtigkeitVaBegehrt := false }

/-- Same as factsHolds, but the Satz 2 exception (nullity of an administrative act) applies. -/
def factsExcluded : Section43Facts :=
  { feststellungBegehrt := true, rechteDurchLeistungOderGestaltung := true,
    nichtigkeitVaBegehrt := true }

/-- Determination sought, but no subsidiary action available and the exception applies
    as well (several conditions not met). -/
def factsMultiFail : Section43Facts :=
  { feststellungBegehrt := true, rechteDurchLeistungOderGestaltung := false,
    nichtigkeitVaBegehrt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section43Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section43Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section43Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 2 exception from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section43Verdict factsHolds = StatutoryVerdict.holds ∧
    section43Verdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces the Satz 1 condition, the determination sought, and the absence of the Satz 2 exception. -/
theorem holds_requires_all_elements (f : Section43Facts)
    (h : section43Verdict f = StatutoryVerdict.holds) :
    f.feststellungBegehrt = true ∧ f.rechteDurchLeistungOderGestaltung = true ∧
    f.nichtigkeitVaBegehrt = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no determination is sought. -/
theorem silent_requires_no_determination (f : Section43Facts)
    (h : section43Verdict f = StatutoryVerdict.silent) :
    f.feststellungBegehrt = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwgoS43
