import NormVM.DeonticCore

-- VwGO § 154 Abs. 2 (Kosten eines ohne Erfolg eingelegten Rechtsmittels): formal rule and verdict.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS154

open NormVM.DeonticCore

/-- The two elements of VwGO § 154 Abs. 2 Satz 1 as Boolean facts about one case.
    The cost consequence (costs fall on the filer) is the legal effect of the rule and
    is therefore not a separate element: Holds means that consequence applies. -/
structure Section154Facts where
  /-- E1 (trigger): ein Rechtsmittel ist eingelegt. -/
  rechtsmittelEingelegt : Bool
  /-- E2: das Rechtsmittel blieb ohne Erfolg. -/
  ohneErfolg : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 154 Abs. 2 verdict. Silent when no appeal is filed;
    Holds when the appeal is filed and unsuccessful, so that the costs fall on its filer;
    otherwise Negated. -/
def section154Verdict (f : Section154Facts) : StatutoryVerdict :=
  if f.rechtsmittelEingelegt then
    (if f.ohneErfolg then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No appeal filed at all: § 154 Abs. 2 is not engaged. -/
def factsSilent : Section154Facts :=
  { rechtsmittelEingelegt := false, ohneErfolg := false }

/-- Appeal filed, but it was successful (not ohne Erfolg); the cost rule is not met. -/
def factsSuccessful : Section154Facts :=
  { rechtsmittelEingelegt := true, ohneErfolg := false }

/-- Unsuccessful appeal: the costs fall on its filer. -/
def factsUnsuccessful : Section154Facts :=
  { rechtsmittelEingelegt := true, ohneErfolg := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section154Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a successful appeal is not covered by the unsuccessful-appeal rule. -/
theorem negated_witness : section154Verdict factsSuccessful = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: an unsuccessful appeal, so the costs fall on its filer. -/
theorem holds_witness : section154Verdict factsUnsuccessful = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two inputs differ only in E2 (ohne Erfolg);
    making the appeal unsuccessful flips Negated to Holds. -/
theorem boundary_witness :
    section154Verdict factsSuccessful = StatutoryVerdict.negated ∧
    section154Verdict factsUnsuccessful = StatutoryVerdict.holds ∧
    factsSuccessful.rechtsmittelEingelegt = factsUnsuccessful.rechtsmittelEingelegt ∧
    factsSuccessful.ohneErfolg = false ∧ factsUnsuccessful.ohneErfolg = true := by
  decide

/-- Holds forces both elements: an appeal was filed and it was unsuccessful. -/
theorem holds_requires_all_elements (f : Section154Facts)
    (h : section154Verdict f = StatutoryVerdict.holds) :
    f.rechtsmittelEingelegt = true ∧ f.ohneErfolg = true := by
  cases f with
  | mk r o =>
    cases r <;> cases o <;> revert h <;> decide

/-- Silent is reached only when no appeal is filed. -/
theorem silent_requires_no_appeal (f : Section154Facts)
    (h : section154Verdict f = StatutoryVerdict.silent) :
    f.rechtsmittelEingelegt = false := by
  cases f with
  | mk r o =>
    cases r <;> cases o <;> revert h <;> decide

end NormVM.Clusters.VwgoS154
