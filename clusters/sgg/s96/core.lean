import NormVM.DeonticCore

-- SGG § 96 Abs. 1 (neuer Verwaltungsakt im Klageverfahren): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS96

open NormVM.DeonticCore

/-- The three conditions of SGG § 96 Abs. 1 as Boolean facts about one administrative act. -/
structure SggS96Facts where
  /-- E1: ein neuer Verwaltungsakt ist nach Klageerhebung ergangen (trigger). -/
  newActAfterKlage : Bool
  /-- E2: der neue Verwaltungsakt ist nach Erlass des Widerspruchsbescheides ergangen. -/
  issuedAfterWiderspruch : Bool
  /-- E3: der neue Verwaltungsakt ändert oder ersetzt den angefochtenen Verwaltungsakt. -/
  amendsOrReplaces : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 96 Abs. 1 verdict. Silent when no new act after filing is present;
    Holds only when all three conditions hold; otherwise Negated. -/
def sgg96Verdict (f : SggS96Facts) : StatutoryVerdict :=
  if f.newActAfterKlage then
    (if f.issuedAfterWiderspruch && f.amendsOrReplaces
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No new act after filing: § 96 Abs. 1 is not engaged. -/
def factsSilent : SggS96Facts :=
  { newActAfterKlage := false, issuedAfterWiderspruch := false, amendsOrReplaces := false }

/-- New act after filing, issued after the objection decision, but not amending or replacing. -/
def factsNoAmend : SggS96Facts :=
  { newActAfterKlage := true, issuedAfterWiderspruch := true, amendsOrReplaces := false }

/-- New act after filing, all three conditions met. -/
def factsAct : SggS96Facts :=
  { newActAfterKlage := true, issuedAfterWiderspruch := true, amendsOrReplaces := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgg96Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the new act does not amend or replace the contested act. -/
theorem negated_witness : sgg96Verdict factsNoAmend = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions met. -/
theorem holds_witness : sgg96Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two inputs differ only in amendsOrReplaces,
    and the verdict flips from Negated to Holds. -/
theorem boundary_witness :
    sgg96Verdict factsNoAmend = StatutoryVerdict.negated ∧
    sgg96Verdict factsAct = StatutoryVerdict.holds ∧
    factsNoAmend.newActAfterKlage = factsAct.newActAfterKlage ∧
    factsNoAmend.issuedAfterWiderspruch = factsAct.issuedAfterWiderspruch := by
  decide

/-- Holds forces every § 96 Abs. 1 condition. -/
theorem holds_requires_all_elements (f : SggS96Facts)
    (h : sgg96Verdict f = StatutoryVerdict.holds) :
    f.newActAfterKlage = true ∧ f.issuedAfterWiderspruch = true ∧
    f.amendsOrReplaces = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no new act after filing is present. -/
theorem silent_requires_no_new_act (f : SggS96Facts)
    (h : sgg96Verdict f = StatutoryVerdict.silent) :
    f.newActAfterKlage = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.SggS96
