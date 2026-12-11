import NormVM.DeonticCore

-- BVFG § 99 (Pflichtverletzung von Verwaltungsangehörigen): formal conditions of the single operative sentence.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BvfgS99

open NormVM.DeonticCore

/-- Conditions of BVFG § 99 as Boolean facts about one act of certificate issuance. -/
structure Section99Facts where
  /-- Trigger: die Person stellt Bescheinigungen für Personen aus. -/
  issuesCertificate : Bool
  /-- Die Person handelt als Verwaltungsangehöriger bei der Durchführung dieses Gesetzes. -/
  officialExecutingAct : Bool
  /-- Die Person weiß, dass die Personen kein Recht auf Erteilung der Bescheinigung haben. -/
  knowsNoEntitlement : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no certificate is issued;
    Holds only when the actor is an official executing the Act and knows of the missing entitlement;
    otherwise Negated. -/
def section99Verdict (f : Section99Facts) : StatutoryVerdict :=
  if f.issuesCertificate then
    (if f.officialExecutingAct && f.knowsNoEntitlement
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No certificate issued: § 99 is not engaged. -/
def factsSilent : Section99Facts :=
  { issuesCertificate := false, officialExecutingAct := false, knowsNoEntitlement := false }

/-- Official issues a certificate while knowing that no entitlement exists (all conditions met). -/
def factsHolds : Section99Facts :=
  { issuesCertificate := true, officialExecutingAct := true, knowsNoEntitlement := true }

/-- Same certificate issued by a person who does not act as an official executing the Act. -/
def factsNotOfficial : Section99Facts :=
  { issuesCertificate := true, officialExecutingAct := false, knowsNoEntitlement := true }

/-- Non-empty Holds witness. -/
theorem holds_witness : section99Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section99Verdict factsNotOfficial = StatutoryVerdict.negated := by
  decide

/-- Non-empty Silent witness. -/
theorem silent_witness : section99Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Boundary: flipping only the knowledge condition from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section99Verdict factsHolds = StatutoryVerdict.holds ∧
    section99Verdict { factsHolds with knowsNoEntitlement := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of § 99. -/
theorem holds_requires_all_elements (f : Section99Facts)
    (h : section99Verdict f = StatutoryVerdict.holds) :
    f.issuesCertificate = true ∧ f.officialExecutingAct = true ∧ f.knowsNoEntitlement = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.BvfgS99
