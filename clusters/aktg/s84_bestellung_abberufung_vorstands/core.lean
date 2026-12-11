import NormVM.DeonticCore

-- AktG § 84 Abs. 4 (Widerruf der Bestellung zum Vorstandsmitglied): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS84

open NormVM.DeonticCore

/-- Conditions of AktG § 84 Abs. 4 as Boolean facts about one revocation decision. -/
structure Section84Facts where
  /-- Trigger: über den Widerruf der Bestellung zum Vorstandsmitglied ist zu entscheiden. -/
  revocationDecisionAtIssue : Bool
  /-- Satz 1: ein wichtiger Grund liegt vor. -/
  wichtigerGrundVorliegt : Bool
  /-- Satz 2: das Vertrauen ist aus offenbar unsachlichen Gründen entzogen worden. -/
  vertrauensentzugOffenbarUnsachlich : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no revocation decision is at issue;
    Holds only when an important reason exists and the trust-withdrawal exception is absent;
    otherwise Negated. -/
def section84Verdict (f : Section84Facts) : StatutoryVerdict :=
  if f.revocationDecisionAtIssue then
    (if f.wichtigerGrundVorliegt && !f.vertrauensentzugOffenbarUnsachlich
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No revocation decision at issue: § 84 Abs. 4 is not engaged. -/
def factsSilent : Section84Facts :=
  { revocationDecisionAtIssue := false, wichtigerGrundVorliegt := false,
    vertrauensentzugOffenbarUnsachlich := false }

/-- Revocation decision at issue, an important reason exists, and the exception is absent. -/
def factsHolds : Section84Facts :=
  { revocationDecisionAtIssue := true, wichtigerGrundVorliegt := true,
    vertrauensentzugOffenbarUnsachlich := false }

/-- Same as factsHolds, but the trust withdrawal was for manifestly unobjective reasons. -/
def factsExcepted : Section84Facts :=
  { revocationDecisionAtIssue := true, wichtigerGrundVorliegt := true,
    vertrauensentzugOffenbarUnsachlich := true }

/-- Revocation decision at issue, but no important reason exists. -/
def factsNoReason : Section84Facts :=
  { revocationDecisionAtIssue := true, wichtigerGrundVorliegt := false,
    vertrauensentzugOffenbarUnsachlich := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section84Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section84Verdict factsNoReason = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section84Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 2 exception from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section84Verdict factsHolds = StatutoryVerdict.holds ∧
    section84Verdict factsExcepted = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, an important reason, and the absence of the Satz 2 exception. -/
theorem holds_requires_all_elements (f : Section84Facts)
    (h : section84Verdict f = StatutoryVerdict.holds) :
    f.revocationDecisionAtIssue = true ∧ f.wichtigerGrundVorliegt = true ∧
    f.vertrauensentzugOffenbarUnsachlich = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no revocation decision is at issue. -/
theorem silent_requires_no_decision (f : Section84Facts)
    (h : section84Verdict f = StatutoryVerdict.silent) :
    f.revocationDecisionAtIssue = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS84
