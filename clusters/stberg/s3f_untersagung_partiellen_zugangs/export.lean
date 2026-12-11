import NormVM.DeonticCore

-- Public verified interface for the StBerG § 3f cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StbergS3f.Export

open NormVM.DeonticCore

def clusterId : String := "stberg_s3f_untersagung_partiellen_zugangs"
def statutoryCitation : String := "StBerG § 3f"

/-- Verdict from the six § 3f elements, in the same order as manifest.json and core.lean. -/
def evalVerdict (partiallyLicensed bannedInHomeMemberState lacksGermanLanguageSkills
    repeatedIncorrectTitle exceedsLimitedScope grave3eBreach : Bool) : StatutoryVerdict :=
  if partiallyLicensed then
    (if bannedInHomeMemberState || lacksGermanLanguageSkills || repeatedIncorrectTitle
        || exceedsLimitedScope || grave3eBreach
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StbergS3f.Export
