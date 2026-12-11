import NormVM.DeonticCore

-- AktG § 100 Abs. 2 Satz 1 (persönliche Voraussetzungen, Ausschlussgründe): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS100

open NormVM.DeonticCore

/-- Conditions of AktG § 100 Abs. 2 Satz 1 as Boolean facts about one appointment. -/
structure Section100Facts where
  /-- Trigger: die Person soll als Aufsichtsratsmitglied bestellt werden. -/
  candidate : Bool
  /-- Nr. 1: bereits Aufsichtsratsmitglied in zehn Handelsgesellschaften. -/
  tenBoards : Bool
  /-- Nr. 2: gesetzlicher Vertreter eines von der Gesellschaft abhängigen Unternehmens. -/
  depRep : Bool
  /-- Nr. 3: gesetzlicher Vertreter einer anderen Kapitalgesellschaft mit Vorstandsmitglied im Aufsichtsrat. -/
  capRep : Bool
  /-- Nr. 4: in den letzten zwei Jahren Vorstandsmitglied derselben börsennotierten Gesellschaft. -/
  formerListed : Bool
  /-- Nr. 4, Ausnahme: Wahl auf Vorschlag von Aktionären mit mehr als 25 Prozent der Stimmrechte. -/
  electedOnProposal : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the person is not to be appointed to the Aufsichtsrat;
    Holds when the person is covered by one of the Nr. 1 to Nr. 4 disqualifications
    (Nr. 4 only without the 25-percent proposal exception); otherwise Negated. -/
def section100Verdict (f : Section100Facts) : StatutoryVerdict :=
  if f.candidate then
    (if f.tenBoards || f.depRep || f.capRep || (f.formerListed && !f.electedOnProposal)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No appointment to the Aufsichtsrat: § 100 Abs. 2 is not engaged. -/
def factsSilent : Section100Facts :=
  { candidate := false, tenBoards := false, depRep := false, capRep := false,
    formerListed := false, electedOnProposal := false }

/-- Appointment to be made, no disqualification condition present. -/
def factsNegated : Section100Facts :=
  { candidate := true, tenBoards := false, depRep := false, capRep := false,
    formerListed := false, electedOnProposal := false }

/-- Appointment to be made, Nr. 1 condition present (ten Aufsichtsrat seats). -/
def factsHolds : Section100Facts :=
  { candidate := true, tenBoards := true, depRep := false, capRep := false,
    formerListed := false, electedOnProposal := false }

/-- Appointment to be made, Nr. 4 condition present without the proposal exception. -/
def factsFormerListed : Section100Facts :=
  { candidate := true, tenBoards := false, depRep := false, capRep := false,
    formerListed := true, electedOnProposal := false }

/-- Same as factsFormerListed, but the Nr. 4 exception (proposal by shareholders over 25 percent) applies. -/
def factsFormerListedExcepted : Section100Facts :=
  { candidate := true, tenBoards := false, depRep := false, capRep := false,
    formerListed := true, electedOnProposal := true }

/-- Appointment to be made with several disqualification conditions present. -/
def factsMultiFail : Section100Facts :=
  { candidate := true, tenBoards := true, depRep := true, capRep := true,
    formerListed := true, electedOnProposal := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section100Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section100Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section100Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Holds witness with several disqualifications present. -/
theorem multi_holds_witness : section100Verdict factsMultiFail = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Nr. 4 exception from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section100Verdict factsFormerListed = StatutoryVerdict.holds ∧
    section100Verdict factsFormerListedExcepted = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the disqualification conditions
    (Nr. 4 counting only without the proposal exception). -/
theorem holds_requires_disqualifier (f : Section100Facts)
    (h : section100Verdict f = StatutoryVerdict.holds) :
    f.candidate = true ∧
    (f.tenBoards = true ∨ f.depRep = true ∨ f.capRep = true ∨
      (f.formerListed = true ∧ f.electedOnProposal = false)) := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

/-- Silent is reached only when the person is not to be appointed to the Aufsichtsrat. -/
theorem silent_requires_no_candidate (f : Section100Facts)
    (h : section100Verdict f = StatutoryVerdict.silent) :
    f.candidate = false := by
  cases f with
  | mk a b c d e g =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> revert h <;> decide

end NormVM.Clusters.AktgS100
