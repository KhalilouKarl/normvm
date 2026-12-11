import NormVM.DeonticCore

-- ZPO § 97 Abs. 1 (Rechtsmittelkosten): formal definition of the cost allocation rule.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.
-- Only subsection (1) is modelled. Subsections (2) and (3) are out of scope.

namespace NormVM.Clusters.ZpoS97

open NormVM.DeonticCore

/-- The three elements of ZPO § 97 Abs. 1 as Boolean facts about one procedural situation. -/
structure Section97Facts where
  /-- E1: ein Rechtsmittel ist eingelegt (Tatbestand, Ausgangspunkt der Regel). -/
  rechtsmittelEingelegt : Bool
  /-- E2: das Rechtsmittel ist ohne Erfolg geblieben. -/
  ohneErfolg : Bool
  /-- E3: die Partei ist diejenige, die das Rechtsmittel eingelegt hat. -/
  parteiHatEingelegt : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 97 Abs. 1 verdict. Silent when no Rechtsmittel is filed;
    Holds when the Rechtsmittel failed and the party is its filer; otherwise Negated. -/
def section97Verdict (f : Section97Facts) : StatutoryVerdict :=
  if f.rechtsmittelEingelegt then
    (if f.ohneErfolg && f.parteiHatEingelegt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Rechtsmittel filed: § 97 Abs. 1 is not engaged. -/
def factsSilent : Section97Facts :=
  { rechtsmittelEingelegt := false, ohneErfolg := false, parteiHatEingelegt := false }

/-- Own Rechtsmittel that was successful: the cost rule does not apply to the filer. -/
def factsNegated : Section97Facts :=
  { rechtsmittelEingelegt := true, ohneErfolg := false, parteiHatEingelegt := true }

/-- Own Rechtsmittel that failed (all three elements hold). -/
def factsHolds : Section97Facts :=
  { rechtsmittelEingelegt := true, ohneErfolg := true, parteiHatEingelegt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section97Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section97Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section97Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transitions. Flipping ohneErfolg alone turns Holds into Negated;
    flipping rechtsmittelEingelegt alone turns Holds into Silent. -/
theorem boundary_witness :
    section97Verdict factsHolds = StatutoryVerdict.holds ∧
    section97Verdict { factsHolds with ohneErfolg := false } = StatutoryVerdict.negated ∧
    section97Verdict { factsHolds with rechtsmittelEingelegt := false } = StatutoryVerdict.silent := by
  decide

/-- Holds forces every § 97 Abs. 1 element. -/
theorem holds_requires_all_elements (f : Section97Facts)
    (h : section97Verdict f = StatutoryVerdict.holds) :
    f.rechtsmittelEingelegt = true ∧ f.ohneErfolg = true ∧ f.parteiHatEingelegt = true := by
  cases f with
  | mk r o p =>
    cases r <;> cases o <;> cases p <;> revert h <;> decide

/-- Silent is reached only when no Rechtsmittel is filed. -/
theorem silent_requires_no_appeal (f : Section97Facts)
    (h : section97Verdict f = StatutoryVerdict.silent) :
    f.rechtsmittelEingelegt = false := by
  cases f with
  | mk r o p =>
    cases r <;> cases o <;> cases p <;> revert h <;> decide

end NormVM.Clusters.ZpoS97
