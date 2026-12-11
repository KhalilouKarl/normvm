import NormVM.DeonticCore

-- AktG § 115 Abs. 1 (Kredit an Aufsichtsratsmitglieder): conditions of Satz 1, 3, 4 and 5 as Boolean facts.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS115

open NormVM.DeonticCore

/-- Conditions of AktG § 115 Abs. 1 as Boolean facts about one credit grant. -/
structure Section115Facts where
  /-- Trigger: die Gesellschaft gewährt einem Aufsichtsratsmitglied Kredit. -/
  creditToBoardMember : Bool
  /-- Satz 1: Einwilligung des Aufsichtsrats. -/
  supervisoryBoardConsent : Bool
  /-- Satz 3: Einwilligung für bestimmte Kreditgeschäfte oder Arten von Kreditgeschäften. -/
  consentSpecificCredit : Bool
  /-- Satz 3: Einwilligung nicht für länger als drei Monate im Voraus erteilt. -/
  consentMaxThreeMonthsAhead : Bool
  /-- Satz 4: Beschluss regelt Verzinsung und Rückzahlung. -/
  interestRepaymentResolved : Bool
  /-- Satz 5: Ausnahme für den Einzelkaufmann mit Warenkredit. -/
  einzelkaufmannGoodsException : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no credit to a board member is granted;
    Holds when the credit is covered by the Satz 5 exception or by a consent
    meeting every condition of Satz 1, 3 and 4; otherwise Negated. -/
def section115Verdict (f : Section115Facts) : StatutoryVerdict :=
  if f.creditToBoardMember then
    (if f.einzelkaufmannGoodsException
        || (f.supervisoryBoardConsent && f.consentSpecificCredit
            && f.consentMaxThreeMonthsAhead && f.interestRepaymentResolved)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No credit to a board member: § 115 Abs. 1 is not engaged. -/
def factsSilent : Section115Facts :=
  { creditToBoardMember := false, supervisoryBoardConsent := false, consentSpecificCredit := false,
    consentMaxThreeMonthsAhead := false, interestRepaymentResolved := false,
    einzelkaufmannGoodsException := false }

/-- Credit to a board member with a complete consent (all conditions met), no exception. -/
def factsHolds : Section115Facts :=
  { creditToBoardMember := true, supervisoryBoardConsent := true, consentSpecificCredit := true,
    consentMaxThreeMonthsAhead := true, interestRepaymentResolved := true,
    einzelkaufmannGoodsException := false }

/-- Same credit as factsHolds, but without the supervisory board consent. -/
def factsConsentMissing : Section115Facts :=
  { creditToBoardMember := true, supervisoryBoardConsent := false, consentSpecificCredit := true,
    consentMaxThreeMonthsAhead := true, interestRepaymentResolved := true,
    einzelkaufmannGoodsException := false }

/-- Credit to a board member with no consent at all, and no exception. -/
def factsNegated : Section115Facts :=
  { creditToBoardMember := true, supervisoryBoardConsent := false, consentSpecificCredit := false,
    consentMaxThreeMonthsAhead := false, interestRepaymentResolved := false,
    einzelkaufmannGoodsException := false }

/-- Holds through the Satz 5 exception alone, without any consent. -/
def factsExceptionHolds : Section115Facts :=
  { creditToBoardMember := true, supervisoryBoardConsent := false, consentSpecificCredit := false,
    consentMaxThreeMonthsAhead := false, interestRepaymentResolved := false,
    einzelkaufmannGoodsException := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section115Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section115Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section115Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: removing only the supervisory board consent turns Holds into Negated. -/
theorem boundary_witness :
    section115Verdict factsHolds = StatutoryVerdict.holds ∧
    section115Verdict factsConsentMissing = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, and either the Satz 5 exception or every consent condition. -/
theorem holds_requires_trigger_and_condition (f : Section115Facts)
    (h : section115Verdict f = StatutoryVerdict.holds) :
    f.creditToBoardMember = true ∧
    (f.einzelkaufmannGoodsException = true ∨
      (f.supervisoryBoardConsent = true ∧ f.consentSpecificCredit = true ∧
       f.consentMaxThreeMonthsAhead = true ∧ f.interestRepaymentResolved = true)) := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

/-- Silent is reached only when no credit to a board member is granted. -/
theorem silent_requires_no_credit (f : Section115Facts)
    (h : section115Verdict f = StatutoryVerdict.silent) :
    f.creditToBoardMember = false := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

end NormVM.Clusters.AktgS115
