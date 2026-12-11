import NormVM.DeonticCore

-- StGB § 52 Abs. 4 (Nebenstrafen, Nebenfolgen und Maßnahmen): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StgbS52

open NormVM.DeonticCore

/-- The three conditions of § 52 Abs. 4 as Boolean facts about one ancillary item. -/
structure Section52Facts where
  /-- Nebenstrafe, Nebenfolge oder Maßnahme (§ 11 Absatz 1 Nummer 8). -/
  ancillarySanction : Bool
  /-- Eines der anwendbaren Gesetze schreibt dies vor. -/
  prescribedByApplicableLaw : Bool
  /-- Eines der anwendbaren Gesetze lässt dies zu. -/
  permittedByApplicableLaw : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the item is not an ancillary penalty,
    consequence or measure; Holds when at least one applicable law prescribes or
    permits it; otherwise Negated. -/
def section52Verdict (f : Section52Facts) : StatutoryVerdict :=
  if f.ancillarySanction then
    (if f.prescribedByApplicableLaw || f.permittedByApplicableLaw
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not an ancillary item: § 52 Abs. 4 is not engaged. -/
def factsSilent : Section52Facts :=
  { ancillarySanction := false, prescribedByApplicableLaw := false,
    permittedByApplicableLaw := false }

/-- Ancillary item with no statutory basis in any applicable law. -/
def factsNoBasis : Section52Facts :=
  { ancillarySanction := true, prescribedByApplicableLaw := false,
    permittedByApplicableLaw := false }

/-- Ancillary item that an applicable law prescribes. -/
def factsPrescribed : Section52Facts :=
  { ancillarySanction := true, prescribedByApplicableLaw := true,
    permittedByApplicableLaw := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section52Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: an ancillary item without any statutory basis. -/
theorem negated_witness : section52Verdict factsNoBasis = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: an ancillary item that an applicable law prescribes. -/
theorem holds_witness : section52Verdict factsPrescribed = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the prescribing condition from the Holds vector
    yields the Negated vector. -/
theorem boundary_witness :
    section52Verdict factsPrescribed = StatutoryVerdict.holds ∧
    section52Verdict { factsPrescribed with prescribedByApplicableLaw := false }
      = StatutoryVerdict.negated := by
  decide

/-- Holds forces the ancillary condition. -/
theorem holds_requires_ancillary (f : Section52Facts)
    (h : section52Verdict f = StatutoryVerdict.holds) :
    f.ancillarySanction = true := by
  cases f with
  | mk a p z =>
    cases a <;> cases p <;> cases z <;> revert h <;> decide

/-- Holds forces at least one applicable-law alternative (prescribed or permitted). -/
theorem holds_requires_some_alternative (f : Section52Facts)
    (h : section52Verdict f = StatutoryVerdict.holds) :
    f.prescribedByApplicableLaw = true ∨ f.permittedByApplicableLaw = true := by
  cases f with
  | mk a p z =>
    cases a <;> cases p <;> cases z <;> revert h <;> decide

end NormVM.Clusters.StgbS52
