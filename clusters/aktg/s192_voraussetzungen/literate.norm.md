# AktG § 192 — Voraussetzungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(aktg, § 192, 418585, 421058, e0f7c614e975f2359f99ce98a47785bd9a09806b0726c777762ab4de0f560ca6) -->
```xml-slice
<Content><P>(1) Die Hauptversammlung kann eine Erhöhung des Grundkapitals beschließen, die nur so weit durchgeführt werden soll, wie von einem Umtausch- oder Bezugsrecht Gebrauch gemacht wird, das die Gesellschaft hat oder auf die neuen Aktien (Bezugsaktien) einräumt (bedingte Kapitalerhöhung).</P><P>(2) Die bedingte Kapitalerhöhung soll nur zu folgenden Zwecken beschlossen werden: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">zur Gewährung von Umtausch- oder Bezugsrechten auf Grund von Wandelschuldverschreibungen;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">zur Vorbereitung des Zusammenschlusses mehrerer Unternehmen;</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">zur Gewährung von Bezugsrechten an Arbeitnehmer und Mitglieder der Geschäftsführung der Gesellschaft oder eines verbundenen Unternehmens im Wege des Zustimmungs- oder Ermächtigungsbeschlusses.</LA></DD></DL></P><P>(3) Der Nennbetrag des bedingten Kapitals darf sechzig vom Hundert und der Nennbetrag des nach <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>Absatz 2 Nummer 1 beschlossenen Kapitals die Hälfte,</LA></DD><DT>2.</DT><DD Font="normal"><LA>Absatz 2 Nummer 3 beschlossenen Kapitals zwanzig vom Hundert</LA></DD></DL>des Grundkapitals, das zur Zeit der Beschlussfassung über die bedingte Kapitalerhöhung vorhanden ist, nicht übersteigen. § 182 Abs. 1 Satz 5 gilt sinngemäß. Satz 1 gilt nicht für eine bedingte Kapitalerhöhung nach Absatz 2 Nummer 1, die nur zu dem Zweck beschlossen wird, der Gesellschaft einen Umtausch zu ermöglichen, zu dem sie für den Fall ihrer drohenden Zahlungsunfähigkeit oder zum Zweck der Abwendung einer Überschuldung berechtigt ist. Ist die Gesellschaft ein Institut im Sinne des § 1 Absatz 1b des Kreditwesengesetzes, gilt Satz 1 ferner nicht für eine bedingte Kapitalerhöhung nach Absatz 2 Nummer 1, die zu dem Zweck beschlossen wird, der Gesellschaft einen Umtausch zur Erfüllung bankaufsichtsrechtlicher oder zum Zweck der Restrukturierung oder Abwicklung erlassener Anforderungen zu ermöglichen. Eine Anrechnung von bedingtem Kapital, auf das Satz 3 oder Satz 4 Anwendung findet, auf sonstiges bedingtes Kapital erfolgt nicht.</P><P>(4) Ein Beschluß der Hauptversammlung, der dem Beschluß über die bedingte Kapitalerhöhung entgegensteht, ist nichtig.</P><P>(5) Die folgenden Vorschriften über das Bezugsrecht gelten sinngemäß für das Umtauschrecht.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 192 Abs. 3 Satz 1** (Höchstbetrag des bedingten Kapitals: der Nennbetrag des bedingten Kapitals darf sechzig vom Hundert des Grundkapitals, das zur Zeit der Beschlussfassung vorhanden ist, nicht übersteigen). The slice quotes the rule as `Der Nennbetrag des bedingten Kapitals darf sechzig vom Hundert ... des Grundkapitals, das zur Zeit der Beschlussfassung über die bedingte Kapitalerhöhung vorhanden ist, nicht übersteigen.`

Out of scope: Abs. 1 (definition), Abs. 2 (permitted purposes, phrased as `soll`), Abs. 3 Satz 1 for the one-half and twenty-per-cent sub-limits (`die Hälfte` for Abs. 2 Nr. 1, `zwanzig vom Hundert` for Abs. 2 Nr. 3), Abs. 3 Satz 3 (`§ 182 Abs. 1 Satz 5 gilt sinngemäß`), Abs. 3 Satz 5 (Anrechnung), Abs. 4 (nullity of a conflicting resolution) and Abs. 5 (Bezugsrecht). The exceptions of Satz 2 and Satz 3 are modelled only as the single Boolean `exception_satz2_or_3`; their own purpose and institution conditions are part of that input and are not checked separately.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `conditional_capital_resolution` (trigger) | BOOL | `Der Nennbetrag des bedingten Kapitals` (a conditional capital resolution is made, Abs. 3 Satz 1) | `conditionalCapitalResolution` |
| `exception_satz2_or_3` | BOOL | `Satz 1 gilt nicht für eine bedingte Kapitalerhöhung nach Absatz 2 Nummer 1 ...` (Satz 2) and `gilt Satz 1 ferner nicht ... Institut im Sinne des § 1 Absatz 1b des Kreditwesengesetzes` (Satz 3) | `exceptionSatz2Or3` |
| `conditional_nominal_cents` | EUR_CENTS (0 to 100000000) | `Der Nennbetrag des bedingten Kapitals` | `conditionalNominalCents` |
| `grundkapital_cents` | EUR_CENTS (0 to 100000000) | `des Grundkapitals, das zur Zeit der Beschlussfassung über die bedingte Kapitalerhöhung vorhanden ist` | `grundkapitalCents` |

The threshold `sechzig vom Hundert` is written in the expression as integer multiplication: the limit `nominal <= 60/100 * capital` is stated as `nominal * 100 <= capital * 60`. No other numbers are used. The consequence of the rule (`nicht übersteigen`) is not an input element.

## Verdict rule

- **`Holds`:** the trigger holds, and either `exception_satz2_or_3` holds or `conditional_nominal_cents * 100 <= grundkapital_cents * 60` (`holds` = `all` of the trigger and an `any` of the exception and the `le` comparison).
- **`Negated`:** the trigger holds, the exception does not hold, and the nominal amount exceeds 60 per cent of the share capital.
- **`Silent`:** the trigger fails. No conditional capital resolution is made, so Abs. 3 Satz 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.AktgS192`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: nominal amount 6000 cents versus 6001 cents with a share capital of 10000 cents. The first is `Holds` (exactly 60 per cent), the second `Negated`. Only `conditional_nominal_cents` differs.
- `holds_requires_trigger`: `Holds` is reached only when the trigger holds.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/gesellschaft.json` (Gesellschaft, management board) and `seats/aktionaer.json` (Aktionär). The exception question in each seat names both alternatives of the element (Satz 2 and Satz 3).

`tests/mirror_cases.json` holds nine cases: `Holds` at exactly 60 per cent, `Negated` above the limit, `Silent` without a resolution, `Holds` by exception above the limit, and one isolated flip per element from the `Holds` vector. The trigger flip gives `Silent`. The capital and nominal flips give `Negated`. The exception flip gives `Holds`, because the exception removes the limit of Satz 1 and does not turn the verdict into `Negated`.

## Scope and limits

The verdict only states whether the Abs. 3 Satz 1 limit is met in the input facts, with the Satz 2 and Satz 3 exceptions taken as given. It does not model the one-half and twenty-per-cent sub-limits, the purposes of Abs. 2, the nullity under Abs. 4, or the procedural steps of the resolution.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
