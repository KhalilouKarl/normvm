# AktG § 57 — Keine Rückgewähr, keine Verzinsung der Einlagen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 57, 102849, 103648, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Den Aktionären dürfen die Einlagen nicht zurückgewährt werden. Als Rückgewähr gilt nicht die Zahlung des Erwerbspreises beim zulässigen Erwerb eigener Aktien. Satz 1 gilt nicht bei Leistungen, die bei Bestehen eines Beherrschungs- oder Gewinnabführungsvertrags (§ 291) erfolgen oder durch einen vollwertigen Gegenleistungs- oder Rückgewähranspruch gegen den Aktionär gedeckt sind. Satz 1 ist zudem nicht anzuwenden auf die Rückgewähr eines Aktionärsdarlehens und Leistungen auf Forderungen aus Rechtshandlungen, die einem Aktionärsdarlehen wirtschaftlich entsprechen.</P><P>(2) Den Aktionären dürfen Zinsen weder zugesagt noch ausgezahlt werden.</P><P>(3) Vor Auflösung der Gesellschaft darf unter die Aktionäre nur der Bilanzgewinn verteilt werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 57 Abs. 1 Satz 1** (Verbot der Rückgewähr der Einlagen an Aktionäre), together with the exceptions of Satz 2, 3 and 4 of the same Absatz. The other Absätze are out of scope: **Abs. 2** (Verbot der Zusage und Auszahlung von Zinsen an Aktionäre) and **Abs. 3** (Verteilung nur des Bilanzgewinns vor Auflösung der Gesellschaft) are not modelled here.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `einlage_rueckgewaehr` (trigger part) | BOOL | `Den Aktionären dürfen die Einlagen nicht zurückgewährt werden.` (Satz 1) | `einlageRueckgewaehr` |
| `erwerbspreis_eigene_aktien` (trigger part) | BOOL | `Als Rückgewähr gilt nicht die Zahlung des Erwerbspreises beim zulässigen Erwerb eigener Aktien.` (Satz 2) | `erwerbspreisEigeneAktien` |
| `beherrschungs_gewinnabfuehrung` | BOOL | `Satz 1 gilt nicht bei Leistungen, die bei Bestehen eines Beherrschungs- oder Gewinnabführungsvertrags (§ 291) erfolgen` (Satz 3) | `beherrschungGewinnabfuehrung` |
| `gegenleistung_gedeckt` | BOOL | `oder durch einen vollwertigen Gegenleistungs- oder Rückgewähranspruch gegen den Aktionär gedeckt sind` (Satz 3) | `gegenleistungGedeckt` |
| `aktionaerdarlehen` | BOOL | `Satz 1 ist zudem nicht anzuwenden auf die Rückgewähr eines Aktionärsdarlehens und Leistungen auf Forderungen aus Rechtshandlungen, die einem Aktionärsdarlehen wirtschaftlich entsprechen.` (Satz 4) | `aktionaerdarlehen` |

No element is an integer: the slice states no amount, period or count for this subsection. The consequence (the prohibition itself, `nicht zurückgewährt werden`) is not an input element; `Holds` means that the prohibition applies to the facts. Satz 2 is a negative definition of Rückgewähr and is therefore modelled in the trigger: a payment that is the Erwerbspreis of a permitted own-share acquisition does not engage the norm (`Silent`).

## Verdict rule

- **Trigger** (`einlage_rueckgewaehr` and not `erwerbspreis_eigene_aktien`): the benefit is a Rückgewähr in the sense of Satz 1. When the trigger fails the verdict is **`Silent`**.
- **`Holds`:** the trigger holds and none of the exceptions applies (`not beherrschungs_gewinnabfuehrung`, `not gegenleistung_gedeckt`, `not aktionaerdarlehen`). The Satz 1 prohibition applies.
- **`Negated`:** the trigger holds but at least one of the exceptions of Satz 3 or Satz 4 applies, so the Satz 1 prohibition does not apply to the facts.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS57`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same Rückgewähr without exception, `Holds`, versus the same Rückgewähr with a Beherrschungs- oder Gewinnabführungsvertrag, `Negated`. Only `beherrschungs_gewinnabfuehrung` differs.
- `holds_requires_all_elements`: `Holds` forces the Rückgewähr, the absence of the Erwerbspreis case and the absence of every exception.
- `silent_requires_no_ruckgewaehr`: `Silent` is reached only when the trigger part fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/aktiengesellschaft.json` (Gesellschaft, management board) and `seats/aktionaer.json` (Aktionär). Each alternative of Satz 3 and Satz 4 is named in the seat question of the corresponding element. `tests/mirror_cases.json` holds eight cases: `Holds`, `Negated` (all exceptions at once), two `Silent` cases (no Rückgewähr, and an Erwerbspreis payment), and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`, each exception flip gives `Negated`).

## Scope and limits

The verdict only states whether the conditions of Satz 1 to 4 are met in the input facts. It does not model how the facts are established, whether an Erwerbspreis acquisition was permissible under the other provisions of the Aktiengesetz, the valuation of a claim (`vollwertig`), the content of § 291, or the separate rules in Abs. 2 and Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
