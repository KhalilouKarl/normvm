# EStG § 58 — Weitere Anwendung von Rechtsvorschriften, die vor Herstellung der Einheit Deutschlands in dem in Artikel 3 des Einigungsvertrages genannten Gebiet gegolten habe

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(estg, § 58, 1323571, 1325762, 4fe840484ba536a3fc53c61333ad1e92b96d0c3e739d9f1cf6ed3e256638cb51) -->
```xml-slice
<Content><P>(1) Die Vorschriften über Sonderabschreibungen nach § 3 Absatz 1 des Steueränderungsgesetzes vom 6. März 1990 (GBl. I Nr. 17 S. 136) in Verbindung mit § 7 der Durchführungsbestimmung zum Gesetz zur Änderung der Rechtsvorschriften über die Einkommen-, Körperschaft- und Vermögensteuer – Steueränderungsgesetz – vom 16. März 1990 (GBl. I Nr. 21 S. 195) sind auf Wirtschaftsgüter weiter anzuwenden, die nach dem 31. Dezember 1989 und vor dem 1. Januar 1991 in dem in Artikel 3 des Einigungsvertrages genannten Gebiet angeschafft oder hergestellt worden sind.</P><P>(2) <SUP class="Rec">1</SUP>Rücklagen nach § 3 Absatz 2 des Steueränderungsgesetzes vom 6. März 1990 (GBl. I Nr. 17 S. 136) in Verbindung mit § 8 der Durchführungsbestimmung zum Gesetz zur Änderung der Rechtsvorschriften über die Einkommen-, Körperschaft- und Vermögensteuer – Steueränderungsgesetz – vom 16. März 1990 (GBl. I Nr. 21 S. 195) dürfen, soweit sie zum 31. Dezember 1990 zulässigerweise gebildet worden sind, auch nach diesem Zeitpunkt fortgeführt werden. <SUP class="Rec">2</SUP>Sie sind spätestens im Veranlagungszeitraum 1995 gewinn- oder sonst einkünfteerhöhend aufzulösen. <SUP class="Rec">3</SUP>Sind vor dieser Auflösung begünstigte Wirtschaftsgüter angeschafft oder hergestellt worden, sind die in Rücklage eingestellten Beträge von den Anschaffungs- oder Herstellungskosten abzuziehen; die Rücklage ist in Höhe des abgezogenen Betrags im Veranlagungszeitraum der Anschaffung oder Herstellung gewinn- oder sonst einkünfteerhöhend aufzulösen.</P><P>(3) Die Vorschrift über den Steuerabzugsbetrag nach § 9 Absatz 1 der Durchführungsbestimmung zum Gesetz zur Änderung der Rechtsvorschriften über die Einkommen-, Körperschaft- und Vermögensteuer – Steueränderungsgesetz – vom 16. März 1990 (GBl. I Nr. 21 S. 195) ist für Steuerpflichtige weiter anzuwenden, die vor dem 1. Januar 1991 in dem in Artikel 3 des Einigungsvertrages genannten Gebiet eine Betriebsstätte begründet haben, wenn sie von dem Tag der Begründung der Betriebsstätte an zwei Jahre lang die Tätigkeit ausüben, die Gegenstand der Betriebsstätte ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 58 Abs. 1** (weitere Anwendung der Vorschriften über Sonderabschreibungen für Wirtschaftsgüter, die nach dem 31. Dezember 1989 und vor dem 1. Januar 1991 im Gebiet nach Artikel 3 des Einigungsvertrages angeschafft oder hergestellt worden sind). The rule of the sentence is: the special-depreciation provisions remain applicable (`sind ... weiter anzuwenden`) to assets that meet the acquisition conditions. The consequence `sind ... weiter anzuwenden` is not an input element.

Out of scope: Abs. 2 (continuation and dissolution of Rücklagen, including the Veranlagungszeitraum 1995 limit) and Abs. 3 (Steuerabzugsbetrag for a Betriebsstätte established before 1 January 1991). The statutory references to the 1990 Steueränderungsgesetz and its Durchführungsbestimmung are cross-references only and are not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `in_gebiet_angeschafft_oder_hergestellt` (trigger) | BOOL | `Wirtschaftsgüter weiter anzuwenden, die ... in dem in Artikel 3 des Einigungsvertrages genannten Gebiet angeschafft oder hergestellt worden sind` (one element for the alternative `angeschafft oder hergestellt` and the place) | `inTerritoryAcquired` |
| `anschaffung_herstellung_datum` | ISO_DATE (YYYYMMDD) | `nach dem 31. Dezember 1989 und vor dem 1. Januar 1991` (one date window, stated as two bounds of one element) | `acquisitionDate` |

The date window is modelled as one integer element with the two strict bounds `gt 19891231` (nach dem 31. Dezember 1989) and `lt 19910101` (vor dem 1. Januar 1991). No amount, rate or day count is stated in Abs. 1, so no EUR_CENTS, BPS or DAYS element is used.

## Verdict rule

- **`Holds`:** the trigger holds and the acquisition date lies strictly inside the window (`holds` = `all` of the trigger, `gt` 19891231 and `lt` 19910101).
- **`Negated`:** the trigger holds but the date lies on or outside the window bounds. Examples: 19891231 (the lower bound is excluded) and 19910101 (the upper bound is excluded).
- **`Silent`:** the trigger fails. The asset was not acquired or manufactured in the territory, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.EstgS58`):
- `holds_witness`, `negated_witness`, `silent_witness` (decided by kernel evaluation).
- `boundary_witness`: the same asset in the territory with the date 31 December 1989 (`Negated`) versus 1 January 1990 (`Holds`). Only the date differs.
- `holds_requires_trigger` and `holds_requires_window`: `Holds` forces the trigger and the window.
- `silent_requires_no_trigger`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same two core fields: `seats/steuerpflichtiger.json` (Steuerpflichtige Person) and `seats/finanzamt.json` (Finanzamt). Each seat question covers the full alternative of the trigger (angeschafft or hergestellt, in the territory) and the full date window. `tests/mirror_cases.json` holds seven cases: `Holds` (mid-window, first day, last day), `Negated` (date before and after the window), `Silent` (not in the territory, with two different dates), and the isolated flips from the `Holds` vector (trigger flip gives `Silent`, date flip gives `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not establish the facts (place and date of acquisition or manufacture), does not model the depreciation amounts, and does not model the Rücklagen of Abs. 2 or the Steuerabzugsbetrag of Abs. 3.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
