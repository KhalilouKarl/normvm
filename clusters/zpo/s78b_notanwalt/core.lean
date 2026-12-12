import NormVM.DeonticCore

-- ZPO § 78b Abs. 1 (Beiordnung eines Rechtsanwalts): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS78b

open NormVM.DeonticCore

/-- Conditions of ZPO § 78b Abs. 1 Satz 1 as Boolean facts about one party in one Rechtszug. -/
structure Section78bFacts where
  /-- Trigger: Insoweit eine Vertretung durch Anwälte geboten ist. -/
  lawyerRepresentationRequired : Bool
  /-- Auf ihren Antrag. -/
  applicationFiled : Bool
  /-- Die Partei findet einen zu ihrer Vertretung bereiten Rechtsanwalt nicht. -/
  noWillingLawyerFound : Bool
  /-- Die Rechtsverfolgung oder Rechtsverteidigung erscheint nicht mutwillig oder aussichtslos. -/
  notFrivolousOrHopeless : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no lawyer representation is required;
    Holds only when every condition of Abs. 1 Satz 1 holds;
    otherwise Negated. -/
def section78bVerdict (f : Section78bFacts) : StatutoryVerdict :=
  if f.lawyerRepresentationRequired then
    (if f.applicationFiled && f.noWillingLawyerFound && f.notFrivolousOrHopeless
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No lawyer representation required: § 78b Abs. 1 is not engaged. -/
def factsSilent : Section78bFacts :=
  { lawyerRepresentationRequired := false, applicationFiled := false,
    noWillingLawyerFound := false, notFrivolousOrHopeless := false }

/-- Representation by a lawyer is required, the party applies, finds no willing lawyer,
    and the pursuit or defence is neither frivolous nor hopeless (all conditions met). -/
def factsHolds : Section78bFacts :=
  { lawyerRepresentationRequired := true, applicationFiled := true,
    noWillingLawyerFound := true, notFrivolousOrHopeless := true }

/-- Same as factsHolds, but no application has been filed. -/
def factsNoApplication : Section78bFacts :=
  { lawyerRepresentationRequired := true, applicationFiled := false,
    noWillingLawyerFound := true, notFrivolousOrHopeless := true }

/-- Several conditions failing: no application, the party found a willing lawyer,
    and the pursuit is frivolous or hopeless. -/
def factsMultiFail : Section78bFacts :=
  { lawyerRepresentationRequired := true, applicationFiled := false,
    noWillingLawyerFound := false, notFrivolousOrHopeless := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section78bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section78bVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section78bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the application element from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section78bVerdict factsHolds = StatutoryVerdict.holds ∧
    section78bVerdict factsNoApplication = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section78bFacts)
    (h : section78bVerdict f = StatutoryVerdict.holds) :
    f.lawyerRepresentationRequired = true ∧ f.applicationFiled = true ∧
    f.noWillingLawyerFound = true ∧ f.notFrivolousOrHopeless = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no lawyer representation is required. -/
theorem silent_requires_no_representation (f : Section78bFacts)
    (h : section78bVerdict f = StatutoryVerdict.silent) :
    f.lawyerRepresentationRequired = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.ZpoS78b
