import NormVM.DeonticCore

-- ZPO § 543 Abs. 1 (Zulassungsrevision): formal admission test for the Revision.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS543

open NormVM.DeonticCore

/-- The three elements of § 543 Abs. 1 as Boolean facts about one case. -/
structure Section543Facts where
  /-- E1: eine Revision steht in Frage (Abs. 1 Satz 1). -/
  revisionInQuestion : Bool
  /-- E2: das Berufungsgericht hat in dem Urteil zugelassen (Nr. 1). -/
  berufungsgerichtZugelassen : Bool
  /-- E3: das Revisionsgericht hat auf Beschwerde gegen die Nichtzulassung zugelassen (Nr. 2). -/
  revisionsgerichtZugelassen : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 543 Abs. 1 verdict. Silent when no Revision is in question;
    Holds when the Revision is in question and at least one admission is present;
    otherwise Negated. -/
def section543Verdict (f : Section543Facts) : StatutoryVerdict :=
  if f.revisionInQuestion then
    (if f.berufungsgerichtZugelassen || f.revisionsgerichtZugelassen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Revision in question: § 543 Abs. 1 is not engaged. -/
def factsSilent : Section543Facts :=
  { revisionInQuestion := false, berufungsgerichtZugelassen := true,
    revisionsgerichtZugelassen := true }

/-- Revision in question, but no admission by either court. -/
def factsNoAdmission : Section543Facts :=
  { revisionInQuestion := true, berufungsgerichtZugelassen := false,
    revisionsgerichtZugelassen := false }

/-- Revision in question, admitted by the Revisionsgericht on complaint (Nr. 2 only). -/
def factsBeschwerde : Section543Facts :=
  { revisionInQuestion := true, berufungsgerichtZugelassen := false,
    revisionsgerichtZugelassen := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section543Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: no admission by either court. -/
theorem negated_witness : section543Verdict factsNoAdmission = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: admission on complaint by the Revisionsgericht. -/
theorem holds_witness : section543Verdict factsBeschwerde = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: switching only the Revisionsgericht admission (Nr. 2)
    from absent to present flips Negated to Holds. -/
theorem boundary_witness :
    section543Verdict factsNoAdmission = StatutoryVerdict.negated ∧
    section543Verdict factsBeschwerde = StatutoryVerdict.holds ∧
    factsNoAdmission.revisionInQuestion = factsBeschwerde.revisionInQuestion ∧
    factsNoAdmission.berufungsgerichtZugelassen = factsBeschwerde.berufungsgerichtZugelassen ∧
    factsNoAdmission.revisionsgerichtZugelassen = false ∧
    factsBeschwerde.revisionsgerichtZugelassen = true := by
  decide

/-- Holds forces E1 and at least one of the two admissions (Nr. 1 or Nr. 2). -/
theorem holds_requires_revision_and_admission (f : Section543Facts)
    (h : section543Verdict f = StatutoryVerdict.holds) :
    f.revisionInQuestion = true ∧
    (f.berufungsgerichtZugelassen = true ∨ f.revisionsgerichtZugelassen = true) := by
  cases f with
  | mk r b c =>
    cases r <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no Revision is in question. -/
theorem silent_requires_no_revision (f : Section543Facts)
    (h : section543Verdict f = StatutoryVerdict.silent) :
    f.revisionInQuestion = false := by
  cases f with
  | mk r b c =>
    cases r <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS543
