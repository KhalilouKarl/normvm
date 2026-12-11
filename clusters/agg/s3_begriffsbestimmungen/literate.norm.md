# AGG § 3 — Begriffsbestimmungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(agg, § 3, 4963, 7264, 28f399667634fbf6e99cf0640fc286ef3c3e5d32ab1b57b45c657c7b35e322b1) -->
```xml-slice
<Content><P>(1) Eine unmittelbare Benachteiligung liegt vor, wenn eine Person wegen eines in § 1 genannten Grundes eine weniger günstige Behandlung erfährt, als eine andere Person in einer vergleichbaren Situation erfährt, erfahren hat oder erfahren würde. Eine unmittelbare Benachteiligung wegen des Geschlechts liegt in Bezug auf § 2 Abs. 1 Nr. 1 bis 4 auch im Falle einer ungünstigeren Behandlung einer Frau wegen Schwangerschaft oder Mutterschaft vor.</P><P>(2) Eine mittelbare Benachteiligung liegt vor, wenn dem Anschein nach neutrale Vorschriften, Kriterien oder Verfahren Personen wegen eines in § 1 genannten Grundes gegenüber anderen Personen in besonderer Weise benachteiligen können, es sei denn, die betreffenden Vorschriften, Kriterien oder Verfahren sind durch ein rechtmäßiges Ziel sachlich gerechtfertigt und die Mittel sind zur Erreichung dieses Ziels angemessen und erforderlich.</P><P>(3) Eine Belästigung ist eine Benachteiligung, wenn unerwünschte Verhaltensweisen, die mit einem in § 1 genannten Grund in Zusammenhang stehen, bezwecken oder bewirken, dass die Würde der betreffenden Person verletzt und ein von Einschüchterungen, Anfeindungen, Erniedrigungen, Entwürdigungen oder Beleidigungen gekennzeichnetes Umfeld geschaffen wird.</P><P>(4) Eine sexuelle Belästigung ist eine Benachteiligung in Bezug auf § 2 Abs. 1 Nr. 1 bis 4, wenn ein unerwünschtes, sexuell bestimmtes Verhalten, wozu auch unerwünschte sexuelle Handlungen und Aufforderungen zu diesen, sexuell bestimmte körperliche Berührungen, Bemerkungen sexuellen Inhalts sowie unerwünschtes Zeigen und sichtbares Anbringen von pornographischen Darstellungen gehören, bezweckt oder bewirkt, dass die Würde der betreffenden Person verletzt wird, insbesondere wenn ein von Einschüchterungen, Anfeindungen, Erniedrigungen, Entwürdigungen oder Beleidigungen gekennzeichnetes Umfeld geschaffen wird.</P><P>(5) Die Anweisung zur Benachteiligung einer Person aus einem in § 1 genannten Grund gilt als Benachteiligung. Eine solche Anweisung liegt in Bezug auf § 2 Abs. 1 Nr. 1 bis 4 insbesondere vor, wenn jemand eine Person zu einem Verhalten bestimmt, das einen Beschäftigten oder eine Beschäftigte wegen eines in § 1 genannten Grundes benachteiligt oder benachteiligen kann.</P></Content>
```

## Modelled subsection

This cluster models **§ 3 Abs. 1** (unmittelbare Benachteiligung) only. The first sentence of the slice defines the three conditions below. The second sentence of Abs. 1 (Geschlecht, Schwangerschaft oder Mutterschaft) is out of scope. Abs. 2 (mittelbare Benachteiligung), Abs. 3 (Belästigung), Abs. 4 (sexuelle Belästigung) and Abs. 5 (Anweisung zur Benachteiligung) are out of scope and are not modelled here.

## Tatbestand → elements

| Element id | Kind | Words of the slice (Abs. 1) |
|---|---|---|
| `protected_ground` (E1, trigger) | BOOL | "wegen eines in § 1 genannten Grundes" |
| `less_favourable_treatment` (E2) | BOOL | "eine weniger günstige Behandlung erfährt" |
| `comparable_person` (E3) | BOOL | "als eine andere Person in einer vergleichbaren Situation erfährt, erfahren hat oder erfahren würde" |

No integer element is used. The slice of Abs. 1 states no number, amount, period or rate.

## Verdict rule

- **Silent:** `protected_ground` is false. The treatment is not linked to a ground named in § 1, so Abs. 1 is not engaged.
- **Holds:** `protected_ground`, `less_favourable_treatment` and `comparable_person` are all true.
- **Negated:** `protected_ground` is true and at least one of `less_favourable_treatment` or `comparable_person` is false.

The Lean function `NormVM.Clusters.AggS3.Export.evalVerdict` takes the three Booleans in this order and returns the same verdict. `tests/mirror_cases.json` holds six cases, and the kernel and Lean are checked against each of them.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness`, each decided by kernel evaluation.
- `boundary_witness`: all three elements (3 of 3, Holds) versus the same vector with `less_favourable_treatment` false (2 of 3, Negated).
- `holds_requires_all_elements` and `silent_requires_no_ground` as structural lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/klaeger.json` (claimant, affected person) and `seats/beklagter.json` (respondent, for example an employer) map the same three core fields. The comparator question in both seats covers all three statutory alternatives: "erfährt", "erfahren hat" and "erfahren würde".

## Scope and limits

- The verdict says only whether the three conditions of Abs. 1 are met. It does not decide whether a treatment is justified, whether an exception applies, or what legal consequence follows.
- Comparator facts, the ground and the treatment are supplied as Booleans. The cluster does not establish them.
- The protected grounds themselves are defined in § 1 and are not listed in this cluster.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
