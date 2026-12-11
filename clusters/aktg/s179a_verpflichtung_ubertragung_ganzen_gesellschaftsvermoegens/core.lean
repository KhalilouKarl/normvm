import NormVM.DeonticCore

-- AktG § 179a Abs. 2 Satz 1 and Satz 3 (Auslegung des Übertragungsvertrags): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS179a

open NormVM.DeonticCore

/-- Conditions of AktG § 179a Abs. 1 Satz 1 (trigger) and Abs. 2 Satz 1 and Satz 3 as Boolean facts. -/
structure Section179aFacts where
  /-- Trigger: Vertrag, durch den sich die Aktiengesellschaft zur Übertragung des ganzen
      Gesellschaftsvermögens verpflichtet. -/
  wholeAssetsContract : Bool
  /-- Trigger: die Übertragung fällt nicht unter die Vorschriften des Umwandlungsgesetzes. -/
  outsideUmwg : Bool
  /-- Satz 3 Ausnahme: der Vertrag ist für denselben Zeitraum über die Internetseite zugänglich. -/
  websiteAccessSamePeriod : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the Abs. 1 contract is not present; Holds when the
    duty to lay the contract out applies (no website exception); otherwise Negated. -/
def section179aVerdict (f : Section179aFacts) : StatutoryVerdict :=
  if f.wholeAssetsContract then
    (if f.outsideUmwg then
      (if f.websiteAccessSamePeriod then StatutoryVerdict.negated else StatutoryVerdict.holds)
     else StatutoryVerdict.silent)
  else StatutoryVerdict.silent

/-- No whole-assets contract: § 179a Abs. 2 is not engaged. -/
def factsSilent : Section179aFacts :=
  { wholeAssetsContract := false, outsideUmwg := false, websiteAccessSamePeriod := false }

/-- Contract within the scope of Abs. 1, outside UmwG, no website exception: Holds. -/
def factsHolds : Section179aFacts :=
  { wholeAssetsContract := true, outsideUmwg := true, websiteAccessSamePeriod := false }

/-- Same contract, but accessible on the company website for the same period: Negated. -/
def factsWebsite : Section179aFacts :=
  { wholeAssetsContract := true, outsideUmwg := true, websiteAccessSamePeriod := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section179aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section179aVerdict factsWebsite = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section179aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 3 website exception from absent to present turns
    Holds into Negated. -/
theorem boundary_witness :
    section179aVerdict factsHolds = StatutoryVerdict.holds ∧
    section179aVerdict factsWebsite = StatutoryVerdict.negated := by
  decide

/-- Holds forces the Abs. 1 contract conditions and the absence of the Satz 3 exception. -/
theorem holds_requires_all_elements (f : Section179aFacts)
    (h : section179aVerdict f = StatutoryVerdict.holds) :
    f.wholeAssetsContract = true ∧ f.outsideUmwg = true ∧
    f.websiteAccessSamePeriod = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS179a
