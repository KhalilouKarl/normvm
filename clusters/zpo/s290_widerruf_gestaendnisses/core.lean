import NormVM.DeonticCore

-- ZPO § 290 (Widerruf des Geständnisses): Wirksamkeit eines Widerrufs gerichtlicher Geständnisse.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS290

open NormVM.DeonticCore

/-- Conditions of ZPO § 290 Satz 1 (nur dann Einfluss) and Satz 2 as Boolean facts. -/
structure Section290Facts where
  /-- Trigger: ein Widerruf des gerichtlichen Geständnisses ist erklärt. -/
  widerrufErklaert : Bool
  /-- Die widerrufende Partei beweist, dass das Geständnis der Wahrheit nicht entspricht. -/
  unwahrheitBewiesen : Bool
  /-- Die widerrufende Partei beweist, dass das Geständnis durch einen Irrtum veranlasst ist. -/
  irrtumBewiesen : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no revocation has been declared;
    Holds only when both proofs are established; otherwise Negated. -/
def section290Verdict (f : Section290Facts) : StatutoryVerdict :=
  if f.widerrufErklaert then
    (if f.unwahrheitBewiesen && f.irrtumBewiesen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No revocation declared: § 290 is not engaged. -/
def factsSilent : Section290Facts :=
  { widerrufErklaert := false, unwahrheitBewiesen := false, irrtumBewiesen := false }

/-- Revocation declared and both proofs established (all conditions met). -/
def factsHolds : Section290Facts :=
  { widerrufErklaert := true, unwahrheitBewiesen := true, irrtumBewiesen := true }

/-- Revocation declared, proof of error established, but no proof of untruth. -/
def factsNoUnwahrheit : Section290Facts :=
  { widerrufErklaert := true, unwahrheitBewiesen := false, irrtumBewiesen := true }

/-- Revocation declared, proof of untruth established, but no proof of error. -/
def factsNoIrrtum : Section290Facts :=
  { widerrufErklaert := true, unwahrheitBewiesen := true, irrtumBewiesen := false }

/-- Revocation declared with neither proof established. -/
def factsNoProof : Section290Facts :=
  { widerrufErklaert := true, unwahrheitBewiesen := false, irrtumBewiesen := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section290Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section290Verdict factsNoProof = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section290Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the proof of error from established to not established
    turns Holds into Negated. -/
theorem boundary_witness :
    section290Verdict factsHolds = StatutoryVerdict.holds ∧
    section290Verdict factsNoIrrtum = StatutoryVerdict.negated := by
  decide

/-- Holds forces the revocation and both proofs. -/
theorem holds_requires_all_elements (f : Section290Facts)
    (h : section290Verdict f = StatutoryVerdict.holds) :
    f.widerrufErklaert = true ∧ f.unwahrheitBewiesen = true ∧ f.irrtumBewiesen = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no revocation has been declared. -/
theorem silent_requires_no_revocation (f : Section290Facts)
    (h : section290Verdict f = StatutoryVerdict.silent) :
    f.widerrufErklaert = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS290
