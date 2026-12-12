import NormVM.DeonticCore

-- ZPO § 538 Abs. 2 (Zurückverweisung durch das Berufungsgericht): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS538

open NormVM.DeonticCore

/-- Conditions of ZPO § 538 Abs. 2 as Boolean facts about one appeal. -/
structure Section538Facts where
  /-- Trigger: die weitere Verhandlung der Sache ist erforderlich. -/
  furtherHearingRequired : Bool
  /-- Abs. 2 Nr. 1 bis 6: einer der Gründe liegt vor. -/
  groundNr1to6 : Bool
  /-- Abs. 2 Nr. 7: Teilurteil entgegen den Voraussetzungen des § 301. -/
  groundNr7Teilurteil : Bool
  /-- Abs. 2 nach Nr. 7: eine Partei beantragt die Zurückverweisung. -/
  partyRequestsRemand : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no further hearing is required;
    Holds when a ground in Nr. 1 to 6 or Nr. 7 applies and a request is made
    (the request is not needed in the case of Nr. 7);
    otherwise Negated. -/
def section538Verdict (f : Section538Facts) : StatutoryVerdict :=
  if f.furtherHearingRequired then
    (if (f.groundNr1to6 || f.groundNr7Teilurteil)
        && (f.partyRequestsRemand || f.groundNr7Teilurteil)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No further hearing required: § 538 Abs. 2 is not engaged. -/
def factsSilent : Section538Facts :=
  { furtherHearingRequired := false, groundNr1to6 := false, groundNr7Teilurteil := false,
    partyRequestsRemand := false }

/-- Ground in Nr. 1 to 6 and a party request (all conditions met). -/
def factsHolds : Section538Facts :=
  { furtherHearingRequired := true, groundNr1to6 := true, groundNr7Teilurteil := false,
    partyRequestsRemand := true }

/-- Same as factsHolds, but no party requests the remand. -/
def factsNoRequest : Section538Facts :=
  { furtherHearingRequired := true, groundNr1to6 := true, groundNr7Teilurteil := false,
    partyRequestsRemand := false }

/-- Nr. 7 partial judgment without any request (no request needed in that case). -/
def factsNr7 : Section538Facts :=
  { furtherHearingRequired := true, groundNr1to6 := false, groundNr7Teilurteil := true,
    partyRequestsRemand := false }

/-- Ground in Nr. 1 to 6 is absent and no Nr. 7 partial judgment: several conditions fail. -/
def factsMultiFail : Section538Facts :=
  { furtherHearingRequired := true, groundNr1to6 := false, groundNr7Teilurteil := false,
    partyRequestsRemand := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section538Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section538Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section538Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: removing only the party request turns Holds into Negated. -/
theorem boundary_witness :
    section538Verdict factsHolds = StatutoryVerdict.holds ∧
    section538Verdict factsNoRequest = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, a ground in Nr. 1 to 6 or Nr. 7, and a request or Nr. 7. -/
theorem holds_requires_all_elements (f : Section538Facts)
    (h : section538Verdict f = StatutoryVerdict.holds) :
    f.furtherHearingRequired = true ∧
    (f.groundNr1to6 || f.groundNr7Teilurteil) = true ∧
    (f.partyRequestsRemand || f.groundNr7Teilurteil) = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no further hearing is required. -/
theorem silent_requires_no_trigger (f : Section538Facts)
    (h : section538Verdict f = StatutoryVerdict.silent) :
    f.furtherHearingRequired = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.ZpoS538
