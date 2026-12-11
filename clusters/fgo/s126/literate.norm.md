# FGO § 126 Abs. 4 — Zurückweisung der Revision trotz Rechtsverletzung (Formal Specification)

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(fgo, § 126, 143422, 144901, 0ca08cc0abd790da04ce3d8f7707950c8e837234a28a50669a02118729abcafe) -->
```xml-slice
<Content><P>(1) Ist die Revision unzulässig, so verwirft der Bundesfinanzhof sie durch Beschluss.</P><P>(2) Ist die Revision unbegründet, so weist der Bundesfinanzhof sie zurück.</P><P>(3) Ist die Revision begründet, so kann der Bundesfinanzhof <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">in der Sache selbst entscheiden oder</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">das angefochtene Urteil aufheben und die Sache zur anderweitigen Verhandlung und Entscheidung zurückverweisen.</LA></DD> </DL>Der Bundesfinanzhof verweist den Rechtsstreit zurück, wenn der in dem Revisionsverfahren nach § 123 Abs. 1 Satz 2 Beigeladene ein berechtigtes Interesse daran hat.</P><P>(4) Ergeben die Entscheidungsgründe zwar eine Verletzung des bestehenden Rechts, stellt sich die Entscheidung selbst aber aus anderen Gründen als richtig dar, so ist die Revision zurückzuweisen.</P><P>(5) Das Gericht, an das die Sache zur anderweitigen Verhandlung und Entscheidung zurückverwiesen ist, hat seiner Entscheidung die rechtliche Beurteilung des Bundesfinanzhofs zugrunde zu legen.</P><P>(6) Die Entscheidung über die Revision bedarf keiner Begründung, soweit der Bundesfinanzhof Rügen von Verfahrensmängeln nicht für durchgreifend erachtet. Das gilt nicht für Rügen nach § 119 und, wenn mit der Revision ausschließlich Verfahrensmängel geltend gemacht werden, für Rügen, auf denen die Zulassung der Revision beruht.</P></Content>
```

## Modelled subsection

Only **Abs. 4** is modelled. Its operative rule is: the grounds show a violation of existing law, but the decision is correct for other reasons, so the revision is dismissed (`ist die Revision zurückzuweisen`). Abs. 1, 2, 3, 5 and 6 are out of scope.

## Tatbestand → elements

| Element | Statutory words (from the slice) | Kind | Lean field |
|---|---|---|---|
| E1 `rechtsverletzung_in_gruenden` | „Ergeben die Entscheidungsgründe zwar eine Verletzung des bestehenden Rechts" | BOOL | `rechtsverletzungInGruenden` |
| E2 `richtig_aus_anderen_gruenden` | „stellt sich die Entscheidung selbst aber aus anderen Gründen als richtig dar" | BOOL | `richtigAusAnderenGruenden` |

The consequence („so ist die Revision zurückzuweisen") is not an input. It is the verdict `Holds`.

## Verdict rule

- **`Silent`:** E1 is false. The condition of Abs. 4 is not met, so the norm is not engaged (trigger).
- **`Holds`:** E1 and E2 are both true. The revision is dismissed under Abs. 4.
- **`Negated`:** E1 is true but E2 is false. The decision does not stand for other reasons, so Abs. 4 does not apply.

## Witnesses

`core.lean`:
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: E2 flipped from false to true with E1 held at true (Negated to Holds).
- `holds_requires_all_elements` and `silent_requires_no_trigger` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/klaeger.json` (Kläger) and `seats/beklagter.json` (Beklagter) project onto the same two core fields. Each seat covers the full statutory wording of its element. Neither element has an „oder" alternative.

## Scope limits

- Only the two conditions of Abs. 4 are inputs. No numeric threshold appears in Abs. 4, so no integer element is used.
- The concept of a violation of existing law (E1) is not further defined here. It is taken as a Boolean input.
- The procedural rules of Abs. 5 and 6 are not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
