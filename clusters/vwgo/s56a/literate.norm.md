# VwGO § 56a — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 56a, 81378, 83309, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Sind gleiche Bekanntgaben an mehr als fünfzig Personen erforderlich, kann das Gericht für das weitere Verfahren die Bekanntgabe durch öffentliche Bekanntmachung anordnen. In dem Beschluß muß bestimmt werden, in welchen Tageszeitungen die Bekanntmachungen veröffentlicht werden; dabei sind Tageszeitungen vorzusehen, die in dem Bereich verbreitet sind, in dem sich die Entscheidung voraussichtlich auswirken wird. Der Beschluß ist den Beteiligten zuzustellen. Die Beteiligten sind darauf hinzuweisen, auf welche Weise die weiteren Bekanntgaben bewirkt werden und wann das Dokument als zugestellt gilt. Der Beschluß ist unanfechtbar. Das Gericht kann den Beschluß jederzeit aufheben; es muß ihn aufheben, wenn die Voraussetzungen des Satzes 1 nicht vorlagen oder nicht mehr vorliegen.</P><P>(2) Die öffentliche Bekanntmachung erfolgt durch Aushang an der Gerichtstafel oder durch Veröffentlichung in einem elektronischen Informations- und Kommunikationssystem, das im Gericht öffentlich zugänglich ist und durch Veröffentlichung im Bundesanzeiger sowie in den im Beschluss nach Absatz 1 Satz 2 bestimmten Tageszeitungen. Bei einer Entscheidung genügt die öffentliche Bekanntmachung der Entscheidungsformel und der Rechtsbehelfsbelehrung. Statt des bekannt zu machenden Dokuments kann eine Benachrichtigung öffentlich bekannt gemacht werden, in der angegeben ist, wo das Dokument eingesehen werden kann. Eine Terminbestimmung oder Ladung muss im vollständigen Wortlaut öffentlich bekannt gemacht werden.</P><P>(3) Das Dokument gilt als an dem Tage zugestellt, an dem seit dem Tage der Veröffentlichung im Bundesanzeiger zwei Wochen verstrichen sind; darauf ist in jeder Veröffentlichung hinzuweisen. Nach der öffentlichen Bekanntmachung einer Entscheidung können die Beteiligten eine Ausfertigung schriftlich anfordern; darauf ist in der Veröffentlichung gleichfalls hinzuweisen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 56a Abs. 1 Satz 1** (Anordnung der öffentlichen Bekanntmachung durch das Gericht, wenn gleiche Bekanntgaben an mehr als fünfzig Personen erforderlich sind). Satz 1 carries the conditions of the rule: `Sind gleiche Bekanntgaben an mehr als fünfzig Personen erforderlich, kann das Gericht für das weitere Verfahren die Bekanntgabe durch öffentliche Bekanntmachung anordnen.` The court's power to order the notice is the legal consequence and is not an input element.

Out of scope: Abs. 1 Satz 2 (content of the Beschluss on the daily newspapers), Satz 3 (service of the Beschluss on the parties), Satz 4 (unappealability), Satz 5 (the court may repeal the Beschluss; the repeal condition refers back to the conditions of Satz 1 and is not modelled as a separate rule), Abs. 2 (form of the public notice) and Abs. 3 (fiction of service).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `same_notices_required` (trigger) | BOOL | `Sind gleiche Bekanntgaben … erforderlich` | `sameNoticesRequired` |
| `recipient_count` | ENUM (integer, `min` 0, technical `max` 1000000) | `an mehr als fünfzig Personen` | `recipientCount` |

`recipient_count` is an integer count of persons, the only integer kind that fits a count in the kernel (`ENUM`, as in other clusters). The threshold `fünfzig` (50) is stated in the slice and is used as written: the rule requires a count strictly greater than 50 (`gt` 50). No other number is introduced. The count is a condition of the same statutory requirement, modelled separately because the kernel needs a typed integer for the threshold. The modelling choice is recorded in the report to the maintainer.

## Verdict rule

- **`Holds`:** `same_notices_required` holds and `recipient_count` is greater than 50 (`holds` = `all` of the trigger and `gt(recipient_count, 50)`).
- **`Negated`:** `same_notices_required` holds but `recipient_count` is 50 or less.
- **`Silent`:** `same_notices_required` does not hold. The public notice under Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwgoS56a`):
- `silent_witness`, `negated_witness` (count 50), `holds_witness` (count 51), decided by kernel evaluation.
- `boundary_witness`: the same proceeding with the count at 51 (`Holds`) versus 50 (`Negated`). Only `recipient_count` differs, at the threshold `fünfzig`.
- `holds_requires_all_elements`: `Holds` forces the trigger and a count above fifty.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same two core fields: `seats/gericht.json` (Gericht) and `seats/beteiligter.json` (Beteiligter). `tests/mirror_cases.json` holds six cases: `Holds` at the threshold and above it (51, 1000), `Negated` at the threshold (50) and with no recipients (0), `Silent` with the trigger false, and the isolated flip of the trigger from the `Holds` vector (`Silent`). The isolated flip of the count from the `Holds` vector (51 to 50) is case `VWGO56A-C2-EXACTLY-FIFTY-NEGATED`.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the number of persons is established, whether the court exercises its discretion to order the public notice, the content of the Beschluss, or the fiction of service under Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
