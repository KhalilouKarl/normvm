import NormVM.DeonticCore

-- VwGO § 68 Abs. 1 Satz 1 (Vorverfahren vor der Anfechtungsklage): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS68

open NormVM.DeonticCore

/-- Conditions of VwGO § 68 Abs. 1 Satz 1 as Boolean facts about one action for annulment. -/
structure Section68Facts where
  /-- Trigger: gegen den Verwaltungsakt wird Anfechtungsklage erhoben. -/
  anfechtungsklageErhoben : Bool
  /-- Satz 1, erste Alternative: ein Gesetz bestimmt, dass es einer Nachprüfung nicht bedarf. -/
  gesetzBestimmtEntfall : Bool
  /-- Nr. 1: Verwaltungsakt von oberster Bundes- oder Landesbehörde erlassen, kein Gesetz schreibt Nachprüfung vor. -/
  oberstBehoerdeOhneNachpruefung : Bool
  /-- Nr. 2: Abhilfe- oder Widerspruchsbescheid enthält erstmalig eine Beschwer. -/
  erstmaligeBeschwer : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no action for annulment is brought;
    Holds when no exemption from the preliminary procedure applies;
    otherwise Negated. -/
def section68Verdict (f : Section68Facts) : StatutoryVerdict :=
  if f.anfechtungsklageErhoben then
    (if !f.gesetzBestimmtEntfall && !f.oberstBehoerdeOhneNachpruefung && !f.erstmaligeBeschwer
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No action for annulment: § 68 Abs. 1 is not engaged. -/
def factsSilent : Section68Facts :=
  { anfechtungsklageErhoben := false, gesetzBestimmtEntfall := false,
    oberstBehoerdeOhneNachpruefung := false, erstmaligeBeschwer := false }

/-- Action brought, no exemption applies: the preliminary procedure is required. -/
def factsHolds : Section68Facts :=
  { anfechtungsklageErhoben := true, gesetzBestimmtEntfall := false,
    oberstBehoerdeOhneNachpruefung := false, erstmaligeBeschwer := false }

/-- Same as factsHolds, but the objection decision contains a grievance for the first time (Nr. 2). -/
def factsErstmalig : Section68Facts :=
  { anfechtungsklageErhoben := true, gesetzBestimmtEntfall := false,
    oberstBehoerdeOhneNachpruefung := false, erstmaligeBeschwer := true }

/-- Several exemptions present at once. -/
def factsMultiExempt : Section68Facts :=
  { anfechtungsklageErhoben := true, gesetzBestimmtEntfall := true,
    oberstBehoerdeOhneNachpruefung := true, erstmaligeBeschwer := true }

/-- Silent with all exemptions present: the trigger governs. -/
def factsSilentWithExemptions : Section68Facts :=
  { anfechtungsklageErhoben := false, gesetzBestimmtEntfall := true,
    oberstBehoerdeOhneNachpruefung := true, erstmaligeBeschwer := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section68Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section68Verdict factsMultiExempt = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section68Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only Nr. 2 (erstmalige Beschwer) from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section68Verdict factsHolds = StatutoryVerdict.holds ∧
    section68Verdict factsErstmalig = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and the absence of every exemption. -/
theorem holds_requires_all_elements (f : Section68Facts)
    (h : section68Verdict f = StatutoryVerdict.holds) :
    f.anfechtungsklageErhoben = true ∧ f.gesetzBestimmtEntfall = false ∧
    f.oberstBehoerdeOhneNachpruefung = false ∧ f.erstmaligeBeschwer = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no action for annulment is brought. -/
theorem silent_requires_no_action (f : Section68Facts)
    (h : section68Verdict f = StatutoryVerdict.silent) :
    f.anfechtungsklageErhoben = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.VwgoS68
