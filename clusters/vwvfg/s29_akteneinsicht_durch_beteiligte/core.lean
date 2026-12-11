import NormVM.DeonticCore

-- VwVfG § 29 Abs. 1 (Akteneinsicht durch Beteiligte): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS29

open NormVM.DeonticCore

/-- Conditions of VwVfG § 29 Abs. 1 as Boolean facts about one file request. -/
structure Section29Facts where
  /-- Trigger: die Akten betreffen das Verfahren (Abs. 1 Satz 1). -/
  fileConcernsProceeding : Bool
  /-- Die anfragende Person ist Beteiligte des Verfahrens (Abs. 1 Satz 1). -/
  isBeteiligter : Bool
  /-- Die Kenntnis ist zur Geltendmachung oder Verteidigung rechtlicher Interessen erforderlich (Abs. 1 Satz 1). -/
  knowledgeNeeded : Bool
  /-- Entwürfe zu Entscheidungen oder Arbeiten zu ihrer unmittelbaren Vorbereitung vor Abschluss des Verwaltungsverfahrens (Abs. 1 Satz 2). -/
  draftException : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the files do not concern the proceeding;
    Holds only when every condition holds and the draft exception is absent;
    otherwise Negated. -/
def section29Verdict (f : Section29Facts) : StatutoryVerdict :=
  if f.fileConcernsProceeding then
    (if f.isBeteiligter && f.knowledgeNeeded && !f.draftException
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No file concerning the proceeding: § 29 Abs. 1 is not engaged. -/
def factsSilent : Section29Facts :=
  { fileConcernsProceeding := false, isBeteiligter := false, knowledgeNeeded := false,
    draftException := false }

/-- Beteiligte, knowledge needed, files concern the proceeding, no draft exception. -/
def factsHolds : Section29Facts :=
  { fileConcernsProceeding := true, isBeteiligter := true, knowledgeNeeded := true,
    draftException := false }

/-- Same as factsHolds, but the draft exception applies. -/
def factsDraft : Section29Facts :=
  { fileConcernsProceeding := true, isBeteiligter := true, knowledgeNeeded := true,
    draftException := true }

/-- Several conditions failing: not a Beteiligter, knowledge not needed, draft exception applies. -/
def factsMultiFail : Section29Facts :=
  { fileConcernsProceeding := true, isBeteiligter := false, knowledgeNeeded := false,
    draftException := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section29Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section29Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section29Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the draft exception from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section29Verdict factsHolds = StatutoryVerdict.holds ∧
    section29Verdict factsDraft = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 and the absence of the draft exception. -/
theorem holds_requires_all_elements (f : Section29Facts)
    (h : section29Verdict f = StatutoryVerdict.holds) :
    f.fileConcernsProceeding = true ∧ f.isBeteiligter = true ∧
    f.knowledgeNeeded = true ∧ f.draftException = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the files do not concern the proceeding. -/
theorem silent_requires_no_file (f : Section29Facts)
    (h : section29Verdict f = StatutoryVerdict.silent) :
    f.fileConcernsProceeding = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.VwvfgS29
