# EStG § 85 — Kinderzulage

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 85, 1369310, 1371055, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) <SUP class="Rec">1</SUP>Die Kinderzulage beträgt für jedes Kind, für das gegenüber dem Zulageberechtigten Kindergeld festgesetzt wird, jährlich 185 Euro. <SUP class="Rec">2</SUP>Für ein nach dem 31. Dezember 2007 geborenes Kind erhöht sich die Kinderzulage nach Satz 1 auf 300 Euro. <SUP class="Rec">3</SUP>Der Anspruch auf Kinderzulage entfällt für den Veranlagungszeitraum, für den das Kindergeld insgesamt zurückgefordert wird. <SUP class="Rec">4</SUP>Erhalten mehrere Zulageberechtigte für dasselbe Kind Kindergeld, steht die Kinderzulage demjenigen zu, dem gegenüber für den ersten Anspruchszeitraum (§ 66 Absatz 2) im Kalenderjahr Kindergeld festgesetzt worden ist.</P><P>(2) <SUP class="Rec">1</SUP>Bei Eltern verschiedenen Geschlechts, die miteinander verheiratet sind, nicht dauernd getrennt leben (§ 26 Absatz 1) und ihren Wohnsitz oder gewöhnlichen Aufenthalt in einem Mitgliedstaat der Europäischen Union oder einem Staat haben, auf den das Abkommen über den Europäischen Wirtschaftsraum (EWR-Abkommen) anwendbar ist, wird die Kinderzulage der Mutter zugeordnet, auf Antrag beider Eltern dem Vater. <SUP class="Rec">2</SUP>Bei Eltern gleichen Geschlechts, die miteinander verheiratet sind oder eine Lebenspartnerschaft führen, nicht dauernd getrennt leben (§ 26 Absatz 1) und ihren Wohnsitz oder gewöhnlichen Aufenthalt in einem Mitgliedstaat der Europäischen Union oder einem Staat haben, auf den das EWR-Abkommen anwendbar ist, ist die Kinderzulage dem Elternteil zuzuordnen, dem gegenüber das Kindergeld festgesetzt wird, auf Antrag beider Eltern dem anderen Elternteil. <SUP class="Rec">3</SUP>Der Antrag kann für ein abgelaufenes Beitragsjahr nicht zurückgenommen werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 85 Abs. 1 Satz 1, Satz 3 und Satz 4** (Kinderzulage für das Kind, Entfallen des Anspruchs bei vollständiger Rückforderung, Zuordnung bei mehreren Zulageberechtigten). The operative rule is Satz 1 (`Die Kinderzulage beträgt für jedes Kind, für das gegenüber dem Zulageberechtigten Kindergeld festgesetzt wird`). Its conditions are read together with Satz 3 and Satz 4, which state when the entitlement is lost or allocated to one claimant.

Out of scope: the amounts (185 Euro in Satz 1, 300 Euro in Satz 2) which are consequences and not inputs; Abs. 1 Satz 2 (birth date after 31 December 2007) because it only changes the amount; Abs. 2 (allocation between parents of different or of the same sex). The Veranlagungszeitraum in Satz 3 is not modelled as a separate element.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `kindergeld_festgesetzt` (trigger) | BOOL | `für das gegenüber dem Zulageberechtigten Kindergeld festgesetzt wird` (Satz 1) | `kindergeldFestgesetzt` |
| `kindergeld_insgesamt_zurueckgefordert` | BOOL | `das Kindergeld insgesamt zurückgefordert wird` (Satz 3) | `kindergeldInsgesamtZurueckgefordert` |
| `mehrere_zulageberechtigte_fuer_dasselbe_kind` | BOOL | `Erhalten mehrere Zulageberechtigte für dasselbe Kind Kindergeld` (Satz 4) | `mehrereZulageberechtigte` |
| `erster_anspruchszeitraum_kindergeld_festgesetzt` | BOOL | `dem gegenüber für den ersten Anspruchszeitraum (§ 66 Absatz 2) im Kalenderjahr Kindergeld festgesetzt worden ist` (Satz 4) | `ersterAnspruchszeitraumFestgesetzt` |

No element is an integer: the conditions of this subsection are qualitative. The consequence (`beträgt … Euro`, `steht … zu`, `entfällt`) is not an input element. `Holds` means that the conditions for the Kinderzulage are met.

## Verdict rule

- **`Holds`:** `holds` = `all` of: `kindergeld_festgesetzt`; `not` `kindergeld_insgesamt_zurueckgefordert`; `any` of (`not` `mehrere_zulageberechtigte_fuer_dasselbe_kind`, `erster_anspruchszeitraum_kindergeld_festgesetzt`). The last part reflects Satz 4: with several claimants, the first Anspruchszeitraum decides.
- **`Negated`:** the trigger holds but the Kindergeld is reclaimed in full, or several claimants exist and this claimant is not the one for the first Anspruchszeitraum. Example: `ESTG85-C4-RECLAIMED-IN-FULL-NEGATED`.
- **`Silent`:** the trigger fails. No Kindergeld is festgesetzt for the child vis-à-vis the Zulageberechtigte, so § 85 Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS85`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: a single claimant (`factsHolds`, `Holds`) versus several claimants where this one is not the first (`factsMultiNotFirst`, `Negated`). Only `mehrere_zulageberechtigte_fuer_dasselbe_kind` differs.
- `boundary_witness_first`: several claimants where this one is the first (`factsMultiFirst`, `Holds`) versus the same claimant not the first (`factsMultiNotFirst`, `Negated`). Only `erster_anspruchszeitraum_kindergeld_festgesetzt` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the absence of full reclaim, and the Satz 4 alternative.
- `silent_requires_trigger_absent`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/zulageberechtigter.json` (Zulageberechtigter) and `seats/familienkasse.json` (Familienkasse). `tests/mirror_cases.json` holds seven cases: three `Holds` (single claimant, several claimants with first Anspruchszeitraum, single claimant with the first-period flag), `Negated` for full reclaim, `Negated` for several claimants not first, and two `Silent` cases with the trigger absent. The isolated flips are: trigger flip from the single-claimant `Holds` vector gives `ESTG85-C6-NO-KINDERGELD-SILENT`; reclaim flip gives `ESTG85-C4-RECLAIMED-IN-FULL-NEGATED`; multiple-claimant flip gives `ESTG85-C5-MULTIPLE-NOT-FIRST-NEGATED`. The first-period flip has no isolated `Holds` starting point in the single-claimant vector (the flag has no effect without several claimants), so it is taken from the multiple-claimant `Holds` vector; that flip yields the same input vector as `ESTG85-C5-MULTIPLE-NOT-FIRST-NEGATED`, which therefore covers both Satz 4 boundaries.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1, 3 and 4 are met in the input facts. It does not model how the Kindergeld is festgesetzt or reclaimed, the Veranlagungszeitraum, the amount of the allowance, or the allocation rules in Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
