import NormVM.DeonticCore

-- BauNVO § 15 Abs. 1: Unzulässigkeit baulicher und sonstiger Anlagen nach der Eigenart des Baugebiets.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BaunvoS15

open NormVM.DeonticCore

/-- The four conditions of BauNVO § 15 Abs. 1 as Boolean facts about one installation. -/
structure Section15Facts where
  /-- E1: Anlage aus den §§ 2 bis 14 aufgeführt. -/
  inSections2To14 : Bool
  /-- E2: widerspricht der Eigenart des Baugebiets nach Anzahl, Lage, Umfang oder Zweckbestimmung. -/
  widerspruchEigenart : Bool
  /-- E3: Belästigungen oder Störungen gehen aus, oder die Anlage wird solchen ausgesetzt. -/
  belaestigungOderStoerungBezug : Bool
  /-- E4: diese Belästigungen oder Störungen sind unzumutbar (Baugebiet selbst oder Umgebung). -/
  unzumutbarNachEigenart : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict of § 15 Abs. 1. Silent when the installation is not in §§ 2 to 14;
    Holds when E2 holds, or when E4 and E3 both hold; otherwise Negated. -/
def section15Verdict (f : Section15Facts) : StatutoryVerdict :=
  if f.inSections2To14 then
    (if f.widerspruchEigenart || (f.unzumutbarNachEigenart && f.belaestigungOderStoerungBezug)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Installation outside §§ 2 to 14: § 15 is not engaged. -/
def factsSilent : Section15Facts :=
  { inSections2To14 := false, widerspruchEigenart := false,
    belaestigungOderStoerungBezug := true, unzumutbarNachEigenart := true }

/-- Installation in §§ 2 to 14 that contradicts the Eigenart (E2 alone). -/
def factsWiderspruch : Section15Facts :=
  { inSections2To14 := true, widerspruchEigenart := true,
    belaestigungOderStoerungBezug := false, unzumutbarNachEigenart := false }

/-- Installation in §§ 2 to 14 with unreasonable nuisances (E3 and E4). -/
def factsStoerung : Section15Facts :=
  { inSections2To14 := true, widerspruchEigenart := false,
    belaestigungOderStoerungBezug := true, unzumutbarNachEigenart := true }

/-- Same as factsStoerung, but the nuisances are not unreasonable (E4 flipped). -/
def factsStoerungZumutbar : Section15Facts :=
  { inSections2To14 := true, widerspruchEigenart := false,
    belaestigungOderStoerungBezug := true, unzumutbarNachEigenart := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section15Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: in scope, but no contradiction and the nuisances are reasonable. -/
theorem negated_witness : section15Verdict factsStoerungZumutbar = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: contradiction with the Eigenart alone. -/
theorem holds_witness : section15Verdict factsWiderspruch = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only E4 (unzumutbar) changes Holds to Negated. -/
theorem boundary_witness :
    section15Verdict factsStoerung = StatutoryVerdict.holds ∧
    section15Verdict factsStoerungZumutbar = StatutoryVerdict.negated := by
  decide

/-- Holds forces E1: the installation must be listed in §§ 2 to 14. -/
theorem holds_requires_scope (f : Section15Facts)
    (h : section15Verdict f = StatutoryVerdict.holds) :
    f.inSections2To14 = true := by
  cases f with
  | mk e w b u =>
    cases e <;> cases w <;> cases b <;> cases u <;> revert h <;> decide

/-- Silent is reached only when E1 fails. -/
theorem silent_requires_out_of_scope (f : Section15Facts)
    (h : section15Verdict f = StatutoryVerdict.silent) :
    f.inSections2To14 = false := by
  cases f with
  | mk e w b u =>
    cases e <;> cases w <;> cases b <;> cases u <;> revert h <;> decide

end NormVM.Clusters.BaunvoS15
