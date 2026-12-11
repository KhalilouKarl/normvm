import NormVM.DeonticCore

-- IfSG § 8 Abs. 3 Satz 1 (Entfallen der Meldepflicht bei Nachweis): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.IfsgS8

open NormVM.DeonticCore

/-- Conditions of IfSG § 8 Abs. 3 Satz 1 as Boolean facts about one reporting duty. -/
structure Section8Facts where
  /-- Trigger: dem Meldepflichtigen liegt ein Nachweis vor. -/
  nachweisVorliegt : Bool
  /-- Der Nachweis betrifft, dass die Meldung bereits erfolgte. -/
  meldungBereitsErfolgt : Bool
  /-- Der Nachweis betrifft, dass andere als die bereits gemeldeten Angaben nicht erhoben wurden. -/
  andereAngabenNichtErhoben : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no proof is held by the reporting person;
    Holds only when the proof covers both facts; otherwise Negated. -/
def section8Verdict (f : Section8Facts) : StatutoryVerdict :=
  if f.nachweisVorliegt then
    (if f.meldungBereitsErfolgt && f.andereAngabenNichtErhoben
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No proof held: § 8 Abs. 3 Satz 1 is not engaged. -/
def factsSilent : Section8Facts :=
  { nachweisVorliegt := false, meldungBereitsErfolgt := false, andereAngabenNichtErhoben := false }

/-- Proof held and covering both facts: the exemption applies. -/
def factsHolds : Section8Facts :=
  { nachweisVorliegt := true, meldungBereitsErfolgt := true, andereAngabenNichtErhoben := true }

/-- Proof held, but the report was not yet made (the other fact still holds). -/
def factsReportNotMade : Section8Facts :=
  { nachweisVorliegt := true, meldungBereitsErfolgt := false, andereAngabenNichtErhoben := true }

/-- Proof held, with both covered facts failing. -/
def factsMultiFail : Section8Facts :=
  { nachweisVorliegt := true, meldungBereitsErfolgt := false, andereAngabenNichtErhoben := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section8Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section8Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section8Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the report-already-made fact from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section8Verdict factsHolds = StatutoryVerdict.holds ∧
    section8Verdict factsReportNotMade = StatutoryVerdict.negated := by
  decide

/-- Holds forces the proof and both covered facts. -/
theorem holds_requires_all_elements (f : Section8Facts)
    (h : section8Verdict f = StatutoryVerdict.holds) :
    f.nachweisVorliegt = true ∧ f.meldungBereitsErfolgt = true ∧
    f.andereAngabenNichtErhoben = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no proof is held. -/
theorem silent_requires_no_proof (f : Section8Facts)
    (h : section8Verdict f = StatutoryVerdict.silent) :
    f.nachweisVorliegt = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.IfsgS8
