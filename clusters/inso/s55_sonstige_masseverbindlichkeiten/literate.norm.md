# InsO § 55 — Sonstige Masseverbindlichkeiten

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(inso, § 55, 94201, 96612, 0d9d8900a42f7a597979a82f32652bf8ffb6f2c5c52ad03c0f3c75ac8582e9e7) -->
```xml-slice
<Content><P>(1) Masseverbindlichkeiten sind weiter die Verbindlichkeiten: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die durch Handlungen des Insolvenzverwalters oder in anderer Weise durch die Verwaltung, Verwertung und Verteilung der Insolvenzmasse begründet werden, ohne zu den Kosten des Insolvenzverfahrens zu gehören;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">aus gegenseitigen Verträgen, soweit deren Erfüllung zur Insolvenzmasse verlangt wird oder für die Zeit nach der Eröffnung des Insolvenzverfahrens erfolgen muß;</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">aus einer ungerechtfertigten Bereicherung der Masse.</LA></DD></DL></P><P>(2) Verbindlichkeiten, die von einem vorläufigen Insolvenzverwalter begründet worden sind, auf den die Verfügungsbefugnis über das Vermögen des Schuldners übergegangen ist, gelten nach der Eröffnung des Verfahrens als Masseverbindlichkeiten. Gleiches gilt für Verbindlichkeiten aus einem Dauerschuldverhältnis, soweit der vorläufige Insolvenzverwalter für das von ihm verwaltete Vermögen die Gegenleistung in Anspruch genommen hat.</P><P>(3) Gehen nach Absatz 2 begründete Ansprüche auf Arbeitsentgelt nach § 169 des Dritten Buches Sozialgesetzbuch auf die Bundesagentur für Arbeit über, so kann die Bundesagentur diese nur als Insolvenzgläubiger geltend machen. Satz 1 gilt entsprechend für die in § 175 Absatz 1 des Dritten Buches Sozialgesetzbuch bezeichneten Ansprüche, soweit diese gegenüber dem Schuldner bestehen bleiben.</P><P>(4) Umsatzsteuerverbindlichkeiten des Insolvenzschuldners, die von einem vorläufigen Insolvenzverwalter oder vom Schuldner mit Zustimmung eines vorläufigen Insolvenzverwalters oder vom Schuldner nach Bestellung eines vorläufigen Sachwalters begründet worden sind, gelten nach Eröffnung des Insolvenzverfahrens als Masseverbindlichkeit. Den Umsatzsteuerverbindlichkeiten stehen die folgenden Verbindlichkeiten gleich: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">sonstige Ein- und Ausfuhrabgaben,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">bundesgesetzlich geregelte Verbrauchsteuern,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">die Luftverkehr- und die Kraftfahrzeugsteuer und</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">die Lohnsteuer.</LA></DD></DL></P></Content>
```

## Scope: modelled subsection

Modelled: **§ 55 Abs. 2 Satz 1** (Verbindlichkeiten eines vorläufigen Insolvenzverwalters gelten nach Verfahrenseröffnung als Masseverbindlichkeiten). Out of scope: § 55 Abs. 1 (Nr. 1 bis 3), § 55 Abs. 2 Satz 2 (Dauerschuldverhältnisse), § 55 Abs. 3 (Sozialversicherungs- und Arbeitsentgeltansprüche) and § 55 Abs. 4 (Umsatzsteuerverbindlichkeiten). Abs. 1 is not modelled because its three categories are alternatives joined by Nr. 1 to 3, not one conjunction.

## Tatbestand → elements

| Element id | Statutory words (verbatim from the slice) | Kind |
|---|---|---|
| `begruendet_vorlaeufig` (trigger) | „Verbindlichkeiten, die von einem vorläufigen Insolvenzverwalter begründet worden sind“ | BOOL |
| `verfuegungsbefugnis_uebergegangen` | „auf den die Verfügungsbefugnis über das Vermögen des Schuldners übergegangen ist“ | BOOL |
| `verfahren_eroeffnet` | „nach der Eröffnung des Verfahrens“ | BOOL |

The consequence „gelten … als Masseverbindlichkeiten“ is not an element. `Holds` means that the consequence applies.

## Verdict rule

- **Silent:** `begruendet_vorlaeufig` is false. § 55 Abs. 2 Satz 1 is not engaged.
- **Holds:** `begruendet_vorlaeufig` is true and both `verfuegungsbefugnis_uebergegangen` and `verfahren_eroeffnet` are true.
- **Negated:** `begruendet_vorlaeufig` is true and at least one of the other two elements is false.

No integer element is needed, because Abs. 2 Satz 1 states no amount, period or rate.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the same liability with and without the opening of the proceedings differs in exactly that element (Holds versus Negated).
- `holds_requires_all_elements` and `silent_requires_no_provisional_creation` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds six distinct input vectors: C1 Holds; C2 to C4 flip one element of C1 each (Negated, Negated, Silent); C5 and C6 cover the remaining Negated and Silent vectors.

## Opposing seats

`seats/insolvenzverwalter.json` (provisional administrator) and `seats/masseglaeubiger.json` (creditor of the liability) map the same three core fields.

## Scope and limits

The three elements are conditions only. The model does not decide whether a liability falls under Abs. 1, Abs. 2 Satz 2, Abs. 3 or Abs. 4, and does not decide the content of „Verfügungsbefugnis“ or the timing of „Eröffnung“ beyond the Boolean input.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
