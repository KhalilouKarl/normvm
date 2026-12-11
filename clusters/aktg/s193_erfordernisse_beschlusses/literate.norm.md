# AktG § 193 — Erfordernisse des Beschlusses

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 193, 421317, 422665, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Der Beschluß über die bedingte Kapitalerhöhung bedarf einer Mehrheit, die mindestens drei Viertel des bei der Beschlußfassung vertretenen Grundkapitals umfaßt. Die Satzung kann eine größere Kapitalmehrheit und weitere Erfordernisse bestimmen. § 182 Abs. 2 und § 187 Abs. 2 gelten.</P><P>(2) Im Beschluß müssen auch festgestellt werden <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der Zweck der bedingten Kapitalerhöhung;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">der Kreis der Bezugsberechtigten;</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">der Ausgabebetrag oder die Grundlagen, nach denen dieser Betrag errechnet wird; bei einer bedingten Kapitalerhöhung für die Zwecke des § 192 Abs. 2 Nr. 1 genügt es, wenn in dem Beschluss oder in dem damit verbundenen Beschluss nach § 221 der Mindestausgabebetrag oder die Grundlagen für die Festlegung des Ausgabebetrags oder des Mindestausgabebetrags bestimmt werden; sowie</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">bei Beschlüssen nach § 192 Abs. 2 Nr. 3 auch die Aufteilung der Bezugsrechte auf Mitglieder der Geschäftsführungen und Arbeitnehmer, Erfolgsziele, Erwerbs- und Ausübungszeiträume und Wartezeit für die erstmalige Ausübung (mindestens vier Jahre).</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 193 Abs. 1 Satz 1** (Mehrheit für den Beschluss über die bedingte Kapitalerhöhung). The operative condition is `eine Mehrheit, die mindestens drei Viertel des bei der Beschlußfassung vertretenen Grundkapitals umfaßt`. The consequence (the resolution requires that majority) is not an input element.

Out of scope: Satz 2 (`Die Satzung kann eine größere Kapitalmehrheit und weitere Erfordernisse bestimmen.`), which would replace the threshold by a statute-given alternative and is not modelled. Satz 3 (`§ 182 Abs. 2 und § 187 Abs. 2 gelten.`) is a cross-reference and is not modelled. Abs. 2 (contents of the resolution) is out of scope.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `conditional_capital_resolution` (trigger) | BOOL | `Der Beschluß über die bedingte Kapitalerhöhung` | `conditionalCapitalResolution` |
| `represented_capital_bps` | BPS (0 to 10000) | `mindestens drei Viertel des bei der Beschlußfassung vertretenen Grundkapitals` | `representedCapitalBps` |

The threshold `drei Viertel` is written as 7500 basis points (three quarters of 10000). No other number is taken from the slice. The integer element is the share of the represented capital in basis points; the threshold is `7500` (`ge`).

## Verdict rule

- **`Holds`:** the trigger holds and `represented_capital_bps` is at least 7500 (`holds` = `all` of the trigger and `ge(represented_capital_bps, 7500)`).
- **`Negated`:** the trigger holds but the share is below 7500 (for example `7499`, the isolated boundary).
- **`Silent`:** the trigger fails. The resolution is not one on a conditional capital increase, so § 193 Abs. 1 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS193`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same resolution at 7500 basis points, `Holds`, versus 7499 basis points, `Negated`. Only `represented_capital_bps` differs.
- `holds_requires_threshold`: `Holds` forces the trigger and a share of at least 7500 basis points.
- `silent_requires_no_resolution`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same two core fields: `seats/befuerworter.json` (Befürwortende Aktionärin oder Aktionär) and `seats/widersprechender.json` (Widersprechende Aktionärin oder Aktionär). `tests/mirror_cases.json` holds seven cases: `Holds` at the threshold and above it, `Negated` at 7499 (isolated flip of the share), `Negated` at a simple majority (5000) and at zero, `Silent` with the trigger flipped (7500) and with no share (0).

## Scope and limits

The verdict only states whether the condition of Abs. 1 Satz 1 is met in the input facts. It does not model the articles of association (Satz 2), the cross-referenced provisions (Satz 3), how the share of represented capital is established, or the procedural consequences of a resolution.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
