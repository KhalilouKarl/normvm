import NormVM.DeonticCore

-- VwGO § 70 Abs. 1 (Form und Frist des Widerspruchs): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS70

open NormVM.DeonticCore

/-- Conditions of VwGO § 70 Abs. 1 as Boolean facts about one objection. -/
structure Section70Facts where
  /-- Trigger: ein Widerspruch gegen den Verwaltungsakt wird erhoben. -/
  widerspruchErhoben : Bool
  /-- Innerhalb eines Monats nach Bekanntgabe an den Beschwerten. -/
  innerhalbEinesMonats : Bool
  /-- Schriftlich, elektronisch, schriftformersetzend oder zur Niederschrift. -/
  zulaessigeForm : Bool
  /-- Bei der erlassenden Behörde oder bei der Behörde des Widerspruchsbescheids. -/
  beiZustaendigerBehoerde : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no objection is raised; Holds only when the
    period, the permitted form and the place of filing are all met; otherwise Negated. -/
def section70Verdict (f : Section70Facts) : StatutoryVerdict :=
  if f.widerspruchErhoben then
    (if f.innerhalbEinesMonats && f.zulaessigeForm && f.beiZustaendigerBehoerde
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No objection raised: § 70 Abs. 1 is not engaged. -/
def factsSilent : Section70Facts :=
  { widerspruchErhoben := false, innerhalbEinesMonats := false, zulaessigeForm := false,
    beiZustaendigerBehoerde := false }

/-- Objection raised within the month, in a permitted form, at a permitted authority. -/
def factsHolds : Section70Facts :=
  { widerspruchErhoben := true, innerhalbEinesMonats := true, zulaessigeForm := true,
    beiZustaendigerBehoerde := true }

/-- Same as factsHolds, but filed after the one-month period. -/
def factsLate : Section70Facts :=
  { widerspruchErhoben := true, innerhalbEinesMonats := false, zulaessigeForm := true,
    beiZustaendigerBehoerde := true }

/-- Several conditions failing: late, impermissible form, and wrong authority. -/
def factsMultiFail : Section70Facts :=
  { widerspruchErhoben := true, innerhalbEinesMonats := false, zulaessigeForm := false,
    beiZustaendigerBehoerde := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section70Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section70Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section70Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the one-month condition from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section70Verdict factsHolds = StatutoryVerdict.holds ∧
    section70Verdict factsLate = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and every condition of Abs. 1 Satz 1 and the place of filing. -/
theorem holds_requires_all_elements (f : Section70Facts)
    (h : section70Verdict f = StatutoryVerdict.holds) :
    f.widerspruchErhoben = true ∧ f.innerhalbEinesMonats = true ∧
    f.zulaessigeForm = true ∧ f.beiZustaendigerBehoerde = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no objection is raised. -/
theorem silent_requires_no_objection (f : Section70Facts)
    (h : section70Verdict f = StatutoryVerdict.silent) :
    f.widerspruchErhoben = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.VwgoS70
