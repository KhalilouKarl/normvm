import NormVM.DeonticCore

-- AktG § 183 Abs. 1 (Kapitalerhöhung mit Sacheinlagen: Festsetzungen und Bekanntmachung).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS183

open NormVM.DeonticCore

/-- Conditions of AktG § 183 Abs. 1 as Boolean facts about one capital increase. -/
structure Section183Facts where
  /-- Trigger: eine Sacheinlage (§ 27 Abs. 1 und 2) wird gemacht. -/
  sacheinlageMade : Bool
  /-- Satz 1: Gegenstand, einbringende Person und Nennbetrag (bzw. Zahl der Aktien) im Beschluss festgesetzt. -/
  determinationsFixed : Bool
  /-- Satz 2: Einbringung und Festsetzungen ausdrücklich und ordnungsgemäß bekanntgemacht. -/
  announcedExpresslyProperly : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Sacheinlage is made;
    Holds only when the determinations are fixed and the announcement is express and proper;
    otherwise Negated. -/
def section183Verdict (f : Section183Facts) : StatutoryVerdict :=
  if f.sacheinlageMade then
    (if f.determinationsFixed && f.announcedExpresslyProperly
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Sacheinlage: § 183 Abs. 1 is not engaged. -/
def factsSilent : Section183Facts :=
  { sacheinlageMade := false, determinationsFixed := false, announcedExpresslyProperly := false }

/-- Sacheinlage made, determinations fixed, announcement express and proper (all conditions met). -/
def factsHolds : Section183Facts :=
  { sacheinlageMade := true, determinationsFixed := true, announcedExpresslyProperly := true }

/-- Same as factsHolds, but the announcement is not express and proper. -/
def factsNotAnnounced : Section183Facts :=
  { sacheinlageMade := true, determinationsFixed := true, announcedExpresslyProperly := false }

/-- Sacheinlage made, but no determinations fixed and no proper announcement. -/
def factsMultiFail : Section183Facts :=
  { sacheinlageMade := true, determinationsFixed := false, announcedExpresslyProperly := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section183Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section183Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section183Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the announcement element from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section183Verdict factsHolds = StatutoryVerdict.holds ∧
    section183Verdict factsNotAnnounced = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the determinations and the announcement. -/
theorem holds_requires_all_elements (f : Section183Facts)
    (h : section183Verdict f = StatutoryVerdict.holds) :
    f.sacheinlageMade = true ∧ f.determinationsFixed = true ∧
    f.announcedExpresslyProperly = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no Sacheinlage is made. -/
theorem silent_requires_no_sacheinlage (f : Section183Facts)
    (h : section183Verdict f = StatutoryVerdict.silent) :
    f.sacheinlageMade = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS183
