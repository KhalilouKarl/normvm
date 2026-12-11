import NormVM.DeonticCore

-- StGB § 284 Abs. 1 (unerlaubte Veranstaltung eines Glücksspiels): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StgbS284

open NormVM.DeonticCore

/-- The three conditions of § 284 Abs. 1 as Boolean facts about one case. -/
structure Section284Facts where
  /-- E1: veranstaltet oder hält ein Glücksspiel oder stellt die Einrichtungen hierzu bereit. -/
  glucksspielHandlung : Bool
  /-- E2: öffentlich. -/
  oeffentlich : Bool
  /-- E3: ohne behördliche Erlaubnis. -/
  ohneErlaubnis : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 284 Abs. 1 verdict. Silent when E1 fails; Holds only when E1 to E3 all hold;
    otherwise Negated. -/
def section284Verdict (f : Section284Facts) : StatutoryVerdict :=
  if f.glucksspielHandlung then
    (if f.oeffentlich && f.ohneErlaubnis then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No act of organising, holding or providing facilities: § 284 Abs. 1 is not engaged. -/
def factsSilent : Section284Facts :=
  { glucksspielHandlung := false, oeffentlich := false, ohneErlaubnis := false }

/-- Public act with an official permission: E3 fails. -/
def factsPermit : Section284Facts :=
  { glucksspielHandlung := true, oeffentlich := true, ohneErlaubnis := false }

/-- Public act without an official permission: all three conditions hold. -/
def factsHolds : Section284Facts :=
  { glucksspielHandlung := true, oeffentlich := true, ohneErlaubnis := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section284Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the same public act, but with an official permission. -/
theorem negated_witness : section284Verdict factsPermit = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a public act without an official permission. -/
theorem holds_witness : section284Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: factsHolds and factsPermit differ only in E3 (ohne behördliche Erlaubnis),
    and that single flip changes the verdict from Holds to Negated. -/
theorem boundary_witness :
    factsHolds.ohneErlaubnis = true ∧ factsPermit.ohneErlaubnis = false ∧
    factsHolds.glucksspielHandlung = factsPermit.glucksspielHandlung ∧
    factsHolds.oeffentlich = factsPermit.oeffentlich ∧
    section284Verdict factsHolds = StatutoryVerdict.holds ∧
    section284Verdict factsPermit = StatutoryVerdict.negated := by
  decide

/-- Holds forces every § 284 Abs. 1 condition. -/
theorem holds_requires_all_elements (f : Section284Facts)
    (h : section284Verdict f = StatutoryVerdict.holds) :
    f.glucksspielHandlung = true ∧ f.oeffentlich = true ∧ f.ohneErlaubnis = true := by
  cases f with
  | mk g o e =>
    cases g <;> cases o <;> cases e <;> revert h <;> decide

/-- Silent is reached only when E1 (the act) is absent. -/
theorem silent_requires_no_act (f : Section284Facts)
    (h : section284Verdict f = StatutoryVerdict.silent) :
    f.glucksspielHandlung = false := by
  cases f with
  | mk g o e =>
    cases g <;> cases o <;> cases e <;> revert h <;> decide

end NormVM.Clusters.StgbS284
