import NormVM.DeonticCore

-- InsO § 55 Abs. 2 Satz 1 (Masseverbindlichkeit kraft Fiktion nach Verfahrenseröffnung).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.InsoS55

open NormVM.DeonticCore

/-- The three conditions of InsO § 55 Abs. 2 Satz 1 as Boolean facts about one liability. -/
structure Section55Facts where
  /-- Die Verbindlichkeit ist von einem vorläufigen Insolvenzverwalter begründet worden. -/
  begruendetVorlaeufig : Bool
  /-- Die Verfügungsbefugnis über das Vermögen des Schuldners ist auf ihn übergegangen. -/
  verfuegungsbefugnisUebergegangen : Bool
  /-- Die Verbindlichkeit besteht nach der Eröffnung des Verfahrens. -/
  verfahrenEroeffnet : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the liability was not created by a provisional
    administrator; Holds only when all three conditions hold; otherwise Negated. -/
def section55Verdict (f : Section55Facts) : StatutoryVerdict :=
  if f.begruendetVorlaeufig then
    (if f.verfuegungsbefugnisUebergegangen && f.verfahrenEroeffnet
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Liability not created by a provisional administrator: § 55(2) is not engaged. -/
def factsSilent : Section55Facts :=
  { begruendetVorlaeufig := false, verfuegungsbefugnisUebergegangen := true,
    verfahrenEroeffnet := true }

/-- Provisional administrator created the liability, but the proceedings are not yet opened. -/
def factsNoOpening : Section55Facts :=
  { begruendetVorlaeufig := true, verfuegungsbefugnisUebergegangen := true,
    verfahrenEroeffnet := false }

/-- Provisional administrator created the liability, with disposal power passed to him
    and proceedings opened (all three conditions). -/
def factsHolds : Section55Facts :=
  { begruendetVorlaeufig := true, verfuegungsbefugnisUebergegangen := true,
    verfahrenEroeffnet := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section55Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: opening of the proceedings is missing. -/
theorem negated_witness : section55Verdict factsNoOpening = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions hold. -/
theorem holds_witness : section55Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only the proceedings-opened element moves the verdict
    from Holds to Negated, and the two facts differ in exactly that one field. -/
theorem boundary_witness :
    section55Verdict factsHolds = StatutoryVerdict.holds ∧
    section55Verdict factsNoOpening = StatutoryVerdict.negated ∧
    factsNoOpening.begruendetVorlaeufig = factsHolds.begruendetVorlaeufig ∧
    factsNoOpening.verfuegungsbefugnisUebergegangen = factsHolds.verfuegungsbefugnisUebergegangen ∧
    factsNoOpening.verfahrenEroeffnet ≠ factsHolds.verfahrenEroeffnet := by
  decide

/-- Holds forces every § 55(2) Satz 1 condition, including the opening of the proceedings. -/
theorem holds_requires_all_elements (f : Section55Facts)
    (h : section55Verdict f = StatutoryVerdict.holds) :
    f.begruendetVorlaeufig = true ∧ f.verfuegungsbefugnisUebergegangen = true ∧
    f.verfahrenEroeffnet = true := by
  cases f with
  | mk b v e =>
    cases b <;> cases v <;> cases e <;> revert h <;> decide

/-- Silent is reached only when the liability was not created by a provisional administrator. -/
theorem silent_requires_no_provisional_creation (f : Section55Facts)
    (h : section55Verdict f = StatutoryVerdict.silent) :
    f.begruendetVorlaeufig = false := by
  cases f with
  | mk b v e =>
    cases b <;> cases v <;> cases e <;> revert h <;> decide

end NormVM.Clusters.InsoS55
