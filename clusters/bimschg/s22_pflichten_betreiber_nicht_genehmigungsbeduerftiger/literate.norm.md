# BImSchG § 22 — Pflichten der Betreiber nicht genehmigungsbedürftiger Anlagen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bimschg, § 22, 159304, 161037, 6aafe9f4c40b53ec13d1b6d7875c3a36a6d390dd32da63d22d983f3839869b48) -->
```xml-slice
<Content><P>(1) Nicht genehmigungsbedürftige Anlagen sind so zu errichten und zu betreiben, dass <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">schädliche Umwelteinwirkungen verhindert werden, die nach dem Stand der Technik vermeidbar sind,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">nach dem Stand der Technik unvermeidbare schädliche Umwelteinwirkungen auf ein Mindestmaß beschränkt werden und</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">die beim Betrieb der Anlagen entstehenden Abfälle ordnungsgemäß beseitigt werden können.</LA></DD></DL>Die Bundesregierung wird ermächtigt, nach Anhörung der beteiligten Kreise (§ 51) durch Rechtsverordnung mit Zustimmung des Bundesrates auf Grund der Art oder Menge aller oder einzelner anfallender Abfälle die Anlagen zu bestimmen, für die die Anforderungen des § 5 Absatz 1 Nummer 3 entsprechend gelten. Für Anlagen, die nicht gewerblichen Zwecken dienen und nicht im Rahmen wirtschaftlicher Unternehmungen Verwendung finden, gilt die Verpflichtung des Satzes 1 nur, soweit sie auf die Verhinderung oder Beschränkung von schädlichen Umwelteinwirkungen durch Luftverunreinigungen, Geräusche oder von Funkanlagen ausgehende nichtionisierende Strahlen gerichtet ist.</P><P>(1a) Geräuscheinwirkungen, die von Kindertageseinrichtungen, Kinderspielplätzen und ähnlichen Einrichtungen wie beispielsweise Ballspielplätzen durch Kinder hervorgerufen werden, sind im Regelfall keine schädliche Umwelteinwirkung. Bei der Beurteilung der Geräuscheinwirkungen dürfen Immissionsgrenz- und -richtwerte nicht herangezogen werden.</P><P>(2) Weitergehende öffentlich-rechtliche Vorschriften bleiben unberührt.</P></Content>
```


## Modelled subsection

This cluster models **§ 22 Abs. 1a Satz 1 und 2** only. The Abs. 1a text is the statement that noise impacts from children's facilities are, as a rule, not harmful environmental impacts, and that immission limit and guide values may not be used in that assessment. The other subsections are out of scope: Abs. 1 Satz 1 Nr. 1 to 3 (duties of operation), Abs. 1 Satz 2 (ordinance power and non-commercial installations), and Abs. 2 (other public-law rules).

## Tatbestand → elements

Each element is a condition taken from the slice. The legal consequence (the presumption that the impacts are, as a rule, not harmful) is not an element. It is what `holds` expresses.

| Element id | Kind | Statutory words in the slice | Role |
|---|---|---|---|
| `noise_impact` | BOOL | „Geräuscheinwirkungen, die … hervorgerufen werden“ | trigger (E1) |
| `child_facility` | BOOL | „von Kindertageseinrichtungen, Kinderspielplätzen und ähnlichen Einrichtungen wie beispielsweise Ballspielplätzen“ | condition (E2) |
| `caused_by_children` | BOOL | „durch Kinder hervorgerufen“ | condition (E3) |

Seat questions cover every alternative of E2: Kindertageseinrichtungen, Kinderspielplätze and ähnliche Einrichtungen (for example Ballspielplätze).

## Verdict rule

- `Silent`: E1 is false. Abs. 1a is not engaged.
- `Holds`: E1, E2 and E3 all hold. The presumption of Abs. 1a Satz 1 applies.
- `Negated`: E1 holds, but E2 or E3 fails. The presumption does not apply to these impacts.

The rule is implemented identically in `core.lean` (`section22Verdict`) and `export.lean` (`evalVerdict`).

## Witnesses

`core.lean`:
- `silent_witness`: no noise impact.
- `negated_witness`: noise from children, not from a children's facility.
- `holds_witness`: all three elements hold.
- `boundary_witness`: two inputs differ only in `child_facility`, giving `Holds` and `Negated`.
- `holds_requires_all_elements` and `silent_requires_no_impact` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Tests

`tests/mirror_cases.json` holds six cases: Holds (C1), Negated with one element flipped (C2, C3), Silent by flipping the trigger (C4), Negated with two elements false (C5), and Silent with all elements false (C6).

## Opposing seats

- `seats/betreiber.json`: the operator of the installation.
- `seats/behoerde.json`: the supervising authority.

Both map the same three core fields under their own wording.

## Scope limits

- Not modelled: the duties in Abs. 1 Satz 1 Nr. 1 to 3, the ordinance power in Abs. 1 Satz 2, and Abs. 2.
- The second sentence of Abs. 1a (immission limit and guide values may not be used) is a rule of assessment, not a condition, and is not an element.
- The words „im Regelfall“ state a presumption. The model returns `Holds` for that presumption only when all conditions are met. It does not model exceptions to the presumption.
- No numerical thresholds appear in this subsection, so no integer elements are used.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
