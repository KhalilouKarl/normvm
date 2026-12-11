import NormVM.DeonticCore

-- ZPO § 251 Abs. 1 (Ruhen des Verfahrens auf übereinstimmenden Antrag): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS251

open NormVM.DeonticCore

/-- Conditions of ZPO § 251 Abs. 1 Satz 1 as Boolean facts about one proceeding. -/
structure Section251Facts where
  /-- Trigger: beide Parteien beantragen das Ruhen des Verfahrens. -/
  bothPartiesApply : Bool
  /-- Wegen Schwebens von Vergleichsverhandlungen oder aus sonstigen wichtigen Gründen. -/
  settlementOrImportantReason : Bool
  /-- Es ist anzunehmen, dass diese Anordnung zweckmäßig ist. -/
  orderExpedient : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the parties do not both apply;
    Holds only when the reason and the expedience assumption are both present;
    otherwise Negated. -/
def section251Verdict (f : Section251Facts) : StatutoryVerdict :=
  if f.bothPartiesApply then
    (if f.settlementOrImportantReason && f.orderExpedient
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No joint application of both parties: § 251 Abs. 1 is not engaged. -/
def factsSilent : Section251Facts :=
  { bothPartiesApply := false, settlementOrImportantReason := false, orderExpedient := false }

/-- Both parties apply, settlement negotiations are pending, and the order is expedient. -/
def factsHolds : Section251Facts :=
  { bothPartiesApply := true, settlementOrImportantReason := true, orderExpedient := true }

/-- Both parties apply and a reason exists, but the expedience assumption fails. -/
def factsNotExpedient : Section251Facts :=
  { bothPartiesApply := true, settlementOrImportantReason := true, orderExpedient := false }

/-- Both parties apply, but neither settlement negotiations nor other important reasons exist. -/
def factsNoReason : Section251Facts :=
  { bothPartiesApply := true, settlementOrImportantReason := false, orderExpedient := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section251Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section251Verdict factsNoReason = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section251Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the expedience assumption from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section251Verdict factsHolds = StatutoryVerdict.holds ∧
    section251Verdict factsNotExpedient = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section251Facts)
    (h : section251Verdict f = StatutoryVerdict.holds) :
    f.bothPartiesApply = true ∧ f.settlementOrImportantReason = true ∧
    f.orderExpedient = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the parties do not both apply. -/
theorem silent_requires_no_joint_application (f : Section251Facts)
    (h : section251Verdict f = StatutoryVerdict.silent) :
    f.bothPartiesApply = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS251
