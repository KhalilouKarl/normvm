import NormVM.DeonticCore

-- ZPO § 709 Satz 1 (vorläufige Vollstreckbarkeit gegen Sicherheitsleistung).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS709

open NormVM.DeonticCore

/-- The two elements of § 709 Satz 1 as Boolean facts about one judgment. -/
structure Section709Facts where
  /-- E1: über die vorläufige Vollstreckbarkeit dieses Urteils ist zu entscheiden (Trigger). -/
  judgmentRequiresRuling : Bool
  /-- E2: das Urteil ist eines der in § 708 aufgeführten Urteile. -/
  listedInS708 : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 709 Satz 1 verdict. Silent when E1 fails;
    Negated when E1 holds and E2 holds (§ 709 Satz 1 does not apply);
    Holds when E1 holds and E2 fails. -/
def section709Verdict (f : Section709Facts) : StatutoryVerdict :=
  if f.judgmentRequiresRuling then
    (if f.listedInS708 then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

/-- No ruling on provisional enforceability is to be made: § 709 Satz 1 is not engaged. -/
def factsSilent : Section709Facts :=
  { judgmentRequiresRuling := false, listedInS708 := false }

/-- Judgment listed in § 708: § 709 Satz 1 does not apply. -/
def factsNegated : Section709Facts :=
  { judgmentRequiresRuling := true, listedInS708 := true }

/-- Judgment requiring a ruling and not listed in § 708 ("andere Urteile"). -/
def factsHolds : Section709Facts :=
  { judgmentRequiresRuling := true, listedInS708 := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section709Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section709Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section709Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two inputs differ only in E2 (listed in § 708),
    and the verdict flips from Holds to Negated. -/
theorem boundary_witness :
    factsHolds.judgmentRequiresRuling = factsNegated.judgmentRequiresRuling ∧
    factsHolds.listedInS708 = false ∧ factsNegated.listedInS708 = true ∧
    section709Verdict factsHolds = StatutoryVerdict.holds ∧
    section709Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element of the rule: E1 holds and E2 fails. -/
theorem holds_requires_all_elements (f : Section709Facts)
    (h : section709Verdict f = StatutoryVerdict.holds) :
    f.judgmentRequiresRuling = true ∧ f.listedInS708 = false := by
  cases f with
  | mk a s =>
    cases a <;> cases s <;> revert h <;> decide

/-- Silent is reached only when E1 fails. -/
theorem silent_requires_no_ruling (f : Section709Facts)
    (h : section709Verdict f = StatutoryVerdict.silent) :
    f.judgmentRequiresRuling = false := by
  cases f with
  | mk a s =>
    cases a <;> cases s <;> revert h <;> decide

end NormVM.Clusters.ZpoS709
