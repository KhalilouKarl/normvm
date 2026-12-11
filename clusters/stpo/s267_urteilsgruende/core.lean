import NormVM.DeonticCore

-- StPO § 267 Abs. 2 Satz 1: Urteilsgründe zu in der Verhandlung behaupteten Umständen.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StpoS267

open NormVM.DeonticCore

/-- The three elements of § 267 Abs. 2 Satz 1 as Boolean facts about one asserted circumstance. -/
structure Section267Facts where
  /-- E1: Umstände, die in der Verhandlung behauptet worden sind (trigger). -/
  behauptet : Bool
  /-- E2: vom Strafgesetz besonders vorgesehene Umstände. -/
  besonderVorgesehen : Bool
  /-- E3: Umstände, welche die Strafbarkeit ausschließen, vermindern oder erhöhen. -/
  wirktAufStrafbarkeit : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no circumstance was asserted at trial;
    Holds only when E1 to E3 all hold; otherwise Negated. -/
def section267Verdict (f : Section267Facts) : StatutoryVerdict :=
  if f.behauptet then
    (if f.besonderVorgesehen && f.wirktAufStrafbarkeit
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No circumstance asserted at trial: § 267 Abs. 2 is not engaged. -/
def factsSilent : Section267Facts :=
  { behauptet := false, besonderVorgesehen := false, wirktAufStrafbarkeit := false }

/-- Asserted circumstance that is not specially provided for by statute (E2 fails). -/
def factsGeneralClaim : Section267Facts :=
  { behauptet := true, besonderVorgesehen := false, wirktAufStrafbarkeit := true }

/-- Asserted circumstance specially provided for by statute and bearing on criminal liability. -/
def factsSpecial : Section267Facts :=
  { behauptet := true, besonderVorgesehen := true, wirktAufStrafbarkeit := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section267Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a general claim without statutory special provision. -/
theorem negated_witness : section267Verdict factsGeneralClaim = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: asserted statutory circumstance bearing on criminal liability. -/
theorem holds_witness : section267Verdict factsSpecial = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two inputs share E1 and E3 and differ only in E2
    (not specially provided, Negated, versus specially provided, Holds). -/
theorem boundary_witness :
    section267Verdict factsGeneralClaim = StatutoryVerdict.negated ∧
    section267Verdict factsSpecial = StatutoryVerdict.holds ∧
    factsGeneralClaim.behauptet = factsSpecial.behauptet ∧
    factsGeneralClaim.wirktAufStrafbarkeit = factsSpecial.wirktAufStrafbarkeit ∧
    factsGeneralClaim.besonderVorgesehen = false ∧
    factsSpecial.besonderVorgesehen = true := by
  decide

/-- Holds forces every § 267 Abs. 2 element. -/
theorem holds_requires_all_elements (f : Section267Facts)
    (h : section267Verdict f = StatutoryVerdict.holds) :
    f.behauptet = true ∧ f.besonderVorgesehen = true ∧ f.wirktAufStrafbarkeit = true := by
  cases f with
  | mk b v w =>
    cases b <;> cases v <;> cases w <;> revert h <;> decide

/-- Silent is reached only when no circumstance was asserted at trial. -/
theorem silent_requires_no_claim (f : Section267Facts)
    (h : section267Verdict f = StatutoryVerdict.silent) :
    f.behauptet = false := by
  cases f with
  | mk b v w =>
    cases b <;> cases v <;> cases w <;> revert h <;> decide

end NormVM.Clusters.StpoS267
