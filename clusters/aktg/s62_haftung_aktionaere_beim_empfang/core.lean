import NormVM.DeonticCore

-- AktG § 62 Abs. 1 (Rückgewähr verbotener Leistungen durch Aktionäre): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS62

open NormVM.DeonticCore

/-- Conditions of AktG § 62 Abs. 1 as Boolean facts about one shareholder and one benefit. -/
structure Section62Facts where
  /-- Trigger: der Aktionär hat von der Gesellschaft Leistungen empfangen. -/
  receivedBenefitFromCompany : Bool
  /-- Satz 1: die Leistungen wurden entgegen den Vorschriften dieses Gesetzes empfangen. -/
  benefitContraryToAktg : Bool
  /-- Satz 2: Beträge wurden als Gewinnanteile bezogen. -/
  receivedAsProfitShare : Bool
  /-- Satz 2: der Aktionär wusste oder wusste infolge von Fahrlässigkeit nicht, dass er nicht berechtigt war. -/
  knewOrNegligentlyUnaware : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the shareholder received no benefit from the company;
    Holds when the benefit was received contrary to the Act and, for profit shares,
    the shareholder knew or negligently did not know of the lack of entitlement;
    otherwise Negated. -/
def section62Verdict (f : Section62Facts) : StatutoryVerdict :=
  if f.receivedBenefitFromCompany then
    (if f.benefitContraryToAktg && (!f.receivedAsProfitShare || f.knewOrNegligentlyUnaware)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No benefit received from the company: § 62 Abs. 1 is not engaged. -/
def factsSilent : Section62Facts :=
  { receivedBenefitFromCompany := false, benefitContraryToAktg := false,
    receivedAsProfitShare := false, knewOrNegligentlyUnaware := false }

/-- Benefit received contrary to the Act, not as profit share (all conditions met). -/
def factsHolds : Section62Facts :=
  { receivedBenefitFromCompany := true, benefitContraryToAktg := true,
    receivedAsProfitShare := true, knewOrNegligentlyUnaware := true }

/-- Same as factsHolds, but the profit share was received without knowledge or negligent ignorance. -/
def factsProfitNoAwareness : Section62Facts :=
  { receivedBenefitFromCompany := true, benefitContraryToAktg := true,
    receivedAsProfitShare := true, knewOrNegligentlyUnaware := false }

/-- Benefit received, but not contrary to the Act. -/
def factsNotContrary : Section62Facts :=
  { receivedBenefitFromCompany := true, benefitContraryToAktg := false,
    receivedAsProfitShare := false, knewOrNegligentlyUnaware := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section62Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section62Verdict factsNotContrary = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section62Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the awareness element from present to absent, for a profit share,
    turns Holds into Negated. -/
theorem boundary_witness :
    section62Verdict factsHolds = StatutoryVerdict.holds ∧
    section62Verdict factsProfitNoAwareness = StatutoryVerdict.negated := by
  decide

/-- Holds forces receipt, contrary receipt, and either no profit share or awareness. -/
theorem holds_requires_all_elements (f : Section62Facts)
    (h : section62Verdict f = StatutoryVerdict.holds) :
    f.receivedBenefitFromCompany = true ∧ f.benefitContraryToAktg = true ∧
    (f.receivedAsProfitShare = false ∨ f.knewOrNegligentlyUnaware = true) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no benefit was received from the company. -/
theorem silent_requires_no_receipt (f : Section62Facts)
    (h : section62Verdict f = StatutoryVerdict.silent) :
    f.receivedBenefitFromCompany = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.AktgS62
