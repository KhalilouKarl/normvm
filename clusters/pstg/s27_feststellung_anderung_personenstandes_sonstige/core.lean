import NormVM.DeonticCore

-- PStG § 27 Abs. 2 (Anerkennung der Mutterschaft beim Geburtseintrag): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.PstgS27

open NormVM.DeonticCore

/-- The four elements of PStG § 27 Abs. 2 as Boolean facts about one case. -/
structure Pstg27Facts where
  /-- Trigger: Anerkennung der Mutterschaft zu einem Kinde liegt vor. -/
  mutterschaftAnerkannt : Bool
  /-- Mündlicher oder schriftlicher Antrag der Mutter oder des Kindes. -/
  antragMutterOderKind : Bool
  /-- Geltend gemacht, dass der maßgebliche Elternteil eine fremde Staatsangehörigkeit besitzt. -/
  auslaendischeStaatsangehoerigkeitGeltend : Bool
  /-- Das Heimatrecht dieses Elternteils sieht eine Anerkennung der Mutterschaft vor. -/
  heimatrechtAnerkennungVorgesehen : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all four elements hold;
    otherwise Negated. -/
def pstg27Verdict (f : Pstg27Facts) : StatutoryVerdict :=
  if f.mutterschaftAnerkannt then
    (if f.antragMutterOderKind && f.auslaendischeStaatsangehoerigkeitGeltend
        && f.heimatrechtAnerkennungVorgesehen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No recognition of motherhood at issue: the rule is not engaged. -/
def factsSilent : Pstg27Facts :=
  { mutterschaftAnerkannt := false, antragMutterOderKind := false,
    auslaendischeStaatsangehoerigkeitGeltend := false,
    heimatrechtAnerkennungVorgesehen := false }

/-- Recognition at issue, but no application by the mother or the child. -/
def factsNoAntrag : Pstg27Facts :=
  { mutterschaftAnerkannt := true, antragMutterOderKind := false,
    auslaendischeStaatsangehoerigkeitGeltend := true,
    heimatrechtAnerkennungVorgesehen := true }

/-- Recognition at issue, application made, all conditions met. -/
def factsHolds : Pstg27Facts :=
  { mutterschaftAnerkannt := true, antragMutterOderKind := true,
    auslaendischeStaatsangehoerigkeitGeltend := true,
    heimatrechtAnerkennungVorgesehen := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : pstg27Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: no application. -/
theorem negated_witness : pstg27Verdict factsNoAntrag = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four elements met. -/
theorem holds_witness : pstg27Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the Heimatrecht element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    pstg27Verdict factsHolds = StatutoryVerdict.holds ∧
    pstg27Verdict { factsHolds with heimatrechtAnerkennungVorgesehen := false }
      = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element, including the trigger. -/
theorem holds_requires_all_elements (f : Pstg27Facts)
    (h : pstg27Verdict f = StatutoryVerdict.holds) :
    f.mutterschaftAnerkannt = true ∧ f.antragMutterOderKind = true ∧
    f.auslaendischeStaatsangehoerigkeitGeltend = true ∧
    f.heimatrechtAnerkennungVorgesehen = true := by
  cases f with
  | mk t a g e =>
    cases t <;> cases a <;> cases g <;> cases e <;> revert h <;> decide

end NormVM.Clusters.PstgS27
