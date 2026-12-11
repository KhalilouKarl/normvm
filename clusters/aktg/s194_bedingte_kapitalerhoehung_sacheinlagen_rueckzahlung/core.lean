import NormVM.DeonticCore

-- AktG § 194 Abs. 1 (Sacheinlage bei der bedingten Kapitalerhöhung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS194

open NormVM.DeonticCore

/-- Conditions of AktG § 194 Abs. 1 as Boolean facts about one conditional capital increase. -/
structure Section194Facts where
  /-- Trigger: eine Sacheinlage wird gemacht. -/
  sacheinlageGemacht : Bool
  /-- Satz 1: Gegenstand, Person des Erwerbs und Nennbetrag (bzw. Zahl der Aktien) im Beschluss festgesetzt. -/
  festsetzungImBeschluss : Bool
  /-- Satz 3: Einbringung von Sacheinlagen ausdrücklich und ordnungsgemäß bekanntgemacht. -/
  bekanntmachungSacheinlage : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Sacheinlage is made;
    Holds only when the resolution fixes the required particulars and the announcement was made;
    otherwise Negated. -/
def section194Verdict (f : Section194Facts) : StatutoryVerdict :=
  if f.sacheinlageGemacht then
    (if f.festsetzungImBeschluss && f.bekanntmachungSacheinlage
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Sacheinlage is made: § 194 Abs. 1 is not engaged. -/
def factsSilent : Section194Facts :=
  { sacheinlageGemacht := false, festsetzungImBeschluss := false, bekanntmachungSacheinlage := false }

/-- Sacheinlage with all conditions met. -/
def factsHolds : Section194Facts :=
  { sacheinlageGemacht := true, festsetzungImBeschluss := true, bekanntmachungSacheinlage := true }

/-- Same as factsHolds, but the announcement of the Sacheinlage is missing. -/
def factsNoAnnouncement : Section194Facts :=
  { sacheinlageGemacht := true, festsetzungImBeschluss := true, bekanntmachungSacheinlage := false }

/-- Sacheinlage with several conditions failing. -/
def factsMultiFail : Section194Facts :=
  { sacheinlageGemacht := true, festsetzungImBeschluss := false, bekanntmachungSacheinlage := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section194Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section194Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section194Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the announcement element from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section194Verdict factsHolds = StatutoryVerdict.holds ∧
    section194Verdict factsNoAnnouncement = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both conditions of Abs. 1. -/
theorem holds_requires_all_elements (f : Section194Facts)
    (h : section194Verdict f = StatutoryVerdict.holds) :
    f.sacheinlageGemacht = true ∧ f.festsetzungImBeschluss = true ∧
    f.bekanntmachungSacheinlage = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no Sacheinlage is made. -/
theorem silent_requires_no_sacheinlage (f : Section194Facts)
    (h : section194Verdict f = StatutoryVerdict.silent) :
    f.sacheinlageGemacht = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS194
