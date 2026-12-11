import NormVM.DeonticCore

-- AktG § 173 Abs. 3 (Änderung eines geprüften Jahresabschlusses durch die Hauptversammlung):
-- formal conditions of effectiveness and nullity.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS173

open NormVM.DeonticCore

/-- Conditions of AktG § 173 Abs. 3 Satz 1 and Satz 2 as Boolean facts about one amendment. -/
structure Section173Facts where
  /-- Trigger: die Hauptversammlung ändert einen auf Grund gesetzlicher Verpflichtung geprüften Jahresabschluß. -/
  hvAmendsAuditedAnnualStatement : Bool
  /-- Satz 1: erneute Prüfung ergibt einen hinsichtlich der Änderungen uneingeschränkten Bestätigungsvermerk. -/
  reauditUnqualifiedOpinion : Bool
  /-- Satz 2: der Bestätigungsvermerk wird binnen zwei Wochen seit der Beschlußfassung erteilt. -/
  opinionWithinTwoWeeks : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the general meeting does not amend an audited annual statement;
    Holds when the renewed audit yields an unqualified opinion in time (resolutions effective, not void);
    otherwise Negated. -/
def section173Verdict (f : Section173Facts) : StatutoryVerdict :=
  if f.hvAmendsAuditedAnnualStatement then
    (if f.reauditUnqualifiedOpinion && f.opinionWithinTwoWeeks
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No amendment of an audited annual statement: § 173 Abs. 3 is not engaged. -/
def factsSilent : Section173Facts :=
  { hvAmendsAuditedAnnualStatement := false, reauditUnqualifiedOpinion := false,
    opinionWithinTwoWeeks := false }

/-- Amendment, unqualified opinion after re-audit, issued within two weeks. -/
def factsHolds : Section173Facts :=
  { hvAmendsAuditedAnnualStatement := true, reauditUnqualifiedOpinion := true,
    opinionWithinTwoWeeks := true }

/-- Same as factsHolds, but the opinion is issued only after two weeks. -/
def factsLate : Section173Facts :=
  { hvAmendsAuditedAnnualStatement := true, reauditUnqualifiedOpinion := true,
    opinionWithinTwoWeeks := false }

/-- Amendment with no unqualified opinion and no timely opinion. -/
def factsMultiFail : Section173Facts :=
  { hvAmendsAuditedAnnualStatement := true, reauditUnqualifiedOpinion := false,
    opinionWithinTwoWeeks := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section173Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section173Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section173Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the two-week condition from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section173Verdict factsHolds = StatutoryVerdict.holds ∧
    section173Verdict factsLate = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 3. -/
theorem holds_requires_all_elements (f : Section173Facts)
    (h : section173Verdict f = StatutoryVerdict.holds) :
    f.hvAmendsAuditedAnnualStatement = true ∧ f.reauditUnqualifiedOpinion = true ∧
    f.opinionWithinTwoWeeks = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the general meeting does not amend an audited annual statement. -/
theorem silent_requires_no_amendment (f : Section173Facts)
    (h : section173Verdict f = StatutoryVerdict.silent) :
    f.hvAmendsAuditedAnnualStatement = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS173
