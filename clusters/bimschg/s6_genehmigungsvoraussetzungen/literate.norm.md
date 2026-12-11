# BImSchG § 6 — Genehmigungsvoraussetzungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bimschg, § 6, 70967, 73225, 6aafe9f4c40b53ec13d1b6d7875c3a36a6d390dd32da63d22d983f3839869b48) -->
```xml-slice
<Content><P>(1) Die Genehmigung ist zu erteilen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">sichergestellt ist, dass die sich aus § 5 und einer auf Grund des § 7 oder § 7a erlassenen Rechtsverordnung ergebenden Pflichten erfüllt werden, und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">andere öffentlich-rechtliche Vorschriften und Belange des Arbeitsschutzes der Errichtung und dem Betrieb der Anlage nicht entgegenstehen.</LA></DD></DL></P><P>(2) Bei Anlagen, die unterschiedlichen Betriebsweisen dienen, in denen unterschiedliche Stoffe eingesetzt werden oder in denen modulare Prozesseinheiten flexibel verschaltet werden (Mehrzweck-, Vielstoffanlagen oder modulare Anlagen), ist die Genehmigung auf Antrag des Vorhabenträgers auf die unterschiedlichen Betriebsweisen, Stoffe und Verschaltungsmöglichkeiten der modularen Prozesseinheiten zu erstrecken, wenn die Voraussetzungen nach Absatz 1 für alle erfassten Betriebsweisen, Stoffe und Verschaltungsmöglichkeiten der modularen Prozesseinheiten erfüllt sind.</P><P>(3) Eine beantragte Änderungsgenehmigung darf auch dann nicht versagt werden, wenn zwar nach ihrer Durchführung nicht alle Immissionswerte einer Verwaltungsvorschrift nach § 48 oder einer Rechtsverordnung nach § 48a eingehalten werden, wenn aber <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der Immissionsbeitrag der Anlage unter Beachtung des § 17 Absatz 3a Satz 3 durch das Vorhaben deutlich und über das durch nachträgliche Anordnungen nach § 17 Absatz 1 durchsetzbare Maß reduziert wird,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">weitere Maßnahmen zur Luftreinhaltung, insbesondere Maßnahmen, die über den Stand der Technik bei neu zu errichtenden Anlagen hinausgehen, durchgeführt werden,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">der Antragsteller darüber hinaus einen Immissionsmanagementplan zur Verringerung seines Verursacheranteils vorlegt, um eine spätere Einhaltung der Anforderungen nach § 5 Absatz 1 Nummer 1 zu erreichen, und</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">die konkreten Umstände einen Widerruf der Genehmigung nicht erfordern.</LA></DD></DL></P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 6 Absatz 3** (Änderungsgenehmigung trotz nicht eingehaltener Immissionswerte). Absatz 1 (Genehmigungsvoraussetzungen) and Absatz 2 (Mehrzweck- und modulare Anlagen) are out of scope of this cluster.

| Element id | Kind | Statutory words in the slice | Role |
|---|---|---|---|
| `immissionswerte_nicht_eingehalten` (E0) | BOOL | "wenn zwar nach ihrer Durchführung nicht alle Immissionswerte einer Verwaltungsvorschrift nach § 48 oder einer Rechtsverordnung nach § 48a eingehalten werden" | Trigger |
| `immissionsbeitrag_reduziert` (E1) | BOOL | Nr. 1: "der Immissionsbeitrag der Anlage ... durch das Vorhaben deutlich und über das durch nachträgliche Anordnungen nach § 17 Absatz 1 durchsetzbare Maß reduziert wird" | Condition, Holds |
| `weitere_luftreinhaltung` (E2) | BOOL | Nr. 2: "weitere Maßnahmen zur Luftreinhaltung, insbesondere Maßnahmen, die über den Stand der Technik bei neu zu errichtenden Anlagen hinausgehen, durchgeführt werden" | Condition, Holds |
| `immissionsmanagementplan` (E3) | BOOL | Nr. 3: "der Antragsteller darüber hinaus einen Immissionsmanagementplan zur Verringerung seines Verursacheranteils vorlegt" | Condition, Holds |
| `keine_widerrufsgruende` (E4) | BOOL | Nr. 4: "die konkreten Umstände einen Widerruf der Genehmigung nicht erfordern" | Condition, Holds |

The statute states no numeric threshold in Absatz 3, so every element is BOOL. The numbers in the slice (§ 5, § 17, § 48, § 48a) are cross-references, not thresholds.

## Verdict rule

- **`Silent`:** `immissionswerte_nicht_eingehalten` is false. The Absatz 3 rule is not engaged.
- **`Holds`:** the trigger and all of Nr. 1 to 4 hold. The text's consequence ("darf auch dann nicht versagt werden") applies.
- **`Negated`:** the trigger holds but at least one of Nr. 1 to 4 fails.

The verdict is `Holds` only if every listed condition holds. Consequence words of the statute ("darf ... nicht versagt werden") are not elements.

## Witnesses

`core.lean` proves `silent_witness`, `negated_witness` (Nr. 3 missing, 4 of 5 elements), `holds_witness` (all five), `boundary_witness` (the two inputs differ only in `immissionsmanagementplan`, verdict flips Holds to Negated), and the structural lemmas `holds_requires_all_elements` and `silent_requires_no_trigger`. `export.lean` restates the verdict with three `decide` witnesses.

## Scope limits

- Only Absatz 3 is modelled. Absatz 1 and Absatz 2 are not formalized here.
- Terms such as "deutlich" (Nr. 1) and "Stand der Technik" (Nr. 2) are taken as Boolean facts; the cluster does not decide their content.
- The cluster does not model § 17, § 48 or § 48a; their names appear only in the element descriptions.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
