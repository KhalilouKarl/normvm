# MarkenG § 8 — Absolute Schutzhindernisse

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(markeng, § 8, 62670, 67571, a9445cc09c1274d63d95abf0b5c1ddb3bcfb3f90e5aabab9d3839ed4382e0f51) -->
```xml-slice
<Content><P>(1) Von der Eintragung sind als Marke schutzfähige Zeichen im Sinne des § 3 ausgeschlossen, die nicht geeignet sind, in dem Register so dargestellt zu werden, dass die zuständigen Behörden und das Publikum den Gegenstand des Schutzes klar und eindeutig bestimmen können.</P><P>(2) Von der Eintragung ausgeschlossen sind Marken, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">denen für die Waren oder Dienstleistungen jegliche Unterscheidungskraft fehlt,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die ausschließlich aus Zeichen oder Angaben bestehen, die im Verkehr zur Bezeichnung der Art, der Beschaffenheit, der Menge, der Bestimmung, des Wertes, der geographischen Herkunft, der Zeit der Herstellung der Waren oder der Erbringung der Dienstleistungen oder zur Bezeichnung sonstiger Merkmale der Waren oder Dienstleistungen dienen können,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">die ausschließlich aus Zeichen oder Angaben bestehen, die im allgemeinen Sprachgebrauch oder in den redlichen und ständigen Verkehrsgepflogenheiten zur Bezeichnung der Waren oder Dienstleistungen üblich geworden sind,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">die geeignet sind, das Publikum insbesondere über die Art, die Beschaffenheit oder die geographische Herkunft der Waren oder Dienstleistungen zu täuschen,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">die gegen die öffentliche Ordnung oder die gegen die guten Sitten verstoßen,</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">die Staatswappen, Staatsflaggen oder andere staatliche Hoheitszeichen oder Wappen eines inländischen Ortes oder eines inländischen Gemeinde- oder weiteren Kommunalverbandes enthalten,</LA></DD><DT>7.</DT><DD Font="normal"><LA Size="normal">die amtliche Prüf- oder Gewährzeichen enthalten,</LA></DD><DT>8.</DT><DD Font="normal"><LA Size="normal">die Wappen, Flaggen oder andere Kennzeichen, Siegel oder Bezeichnungen internationaler zwischenstaatlicher Organisationen enthalten,</LA></DD><DT>9.</DT><DD Font="normal"><LA Size="normal">die nach deutschem Recht, nach Rechtsvorschriften der Europäischen Union oder nach internationalen Übereinkünften, denen die Europäische Union oder die Bundesrepublik Deutschland angehört, und die Ursprungsbezeichnungen und geografische Angaben schützen, von der Eintragung ausgeschlossen sind,</LA></DD><DT>10.</DT><DD Font="normal"><LA Size="normal">die nach Rechtsvorschriften der Europäischen Union oder von internationalen Übereinkünften, denen die Europäische Union angehört, und die dem Schutz von traditionellen Bezeichnungen für Weine dienen, von der Eintragung ausgeschlossen sind,</LA></DD><DT>11.</DT><DD Font="normal"><LA Size="normal">die nach Rechtsvorschriften der Europäischen Union oder nach internationalen Übereinkünften, denen die Europäische Union angehört, und die dem Schutz von traditionellen Spezialitäten dienen, von der Eintragung ausgeschlossen sind,</LA></DD><DT>12.</DT><DD Font="normal"><LA Size="normal">die aus einer im Einklang mit deutschem Recht, mit den Rechtsvorschriften der Europäischen Union oder mit internationalen Übereinkünften, denen die Europäische Union oder die Bundesrepublik Deutschland angehört, zu Sortenschutzrechten eingetragenen früheren Sortenbezeichnung bestehen oder diese in ihren wesentlichen Elementen wiedergeben und die sich auf Pflanzensorten derselben Art oder eng verwandter Arten beziehen,</LA></DD><DT>13.</DT><DD Font="normal"><LA Size="normal">deren Benutzung ersichtlich nach sonstigen Vorschriften im öffentlichen Interesse untersagt werden kann, oder</LA></DD><DT>14.</DT><DD Font="normal"><LA Size="normal">die bösgläubig angemeldet worden sind.</LA></DD></DL></P><P>(3) Absatz 2 Nr. 1, 2 und 3 findet keine Anwendung, wenn die Marke sich vor dem Zeitpunkt der Entscheidung über die Eintragung infolge ihrer Benutzung für die Waren oder Dienstleistungen, für die sie angemeldet worden ist, in den beteiligten Verkehrskreisen durchgesetzt hat.</P><P>(4) Absatz 2 Nr. 6, 7 und 8 ist auch anzuwenden, wenn die Marke die Nachahmung eines dort aufgeführten Zeichens enthält. Absatz 2 Nr. 6, 7 und 8 ist nicht anzuwenden, wenn der Anmelder befugt ist, in der Marke eines der dort aufgeführten Zeichen zu führen, selbst wenn es mit einem anderen der dort aufgeführten Zeichen verwechselt werden kann. Absatz 2 Nr. 7 ist ferner nicht anzuwenden, wenn die Waren oder Dienstleistungen, für die die Marke angemeldet worden ist, mit denen, für die das Prüf- oder Gewährzeichen eingeführt ist, weder identisch noch diesen ähnlich sind. Absatz 2 Nr. 8 ist ferner nicht anzuwenden, wenn die angemeldete Marke nicht geeignet ist, beim Publikum den unzutreffenden Eindruck einer Verbindung mit der internationalen zwischenstaatlichen Organisation hervorzurufen.</P></Content>
```

## Modelled subsection

This cluster models **Abs. 1 only** (Satz 1: Zeichen, die nicht geeignet sind, im Register so dargestellt zu werden, dass Behörden und Publikum den Gegenstand des Schutzes klar und eindeutig bestimmen können). Abs. 2 (Nr. 1 bis 14), Abs. 3 (Verkehrsdurchsetzung) und Abs. 4 (Nachahmung von Hoheitszeichen) sind out of scope and are not modelled here.

## Tatbestand → elements

| Element id | Kind | Statutory words (Abs. 1, from the slice) |
|---|---|---|
| `is_protectable_sign` (E1, trigger) | BOOL | "schutzfähige Zeichen im Sinne des § 3" |
| `authorities_cannot_determine` (E2) | BOOL | "nicht geeignet, in dem Register so dargestellt zu werden, dass die zuständigen Behörden … den Gegenstand des Schutzes klar und eindeutig bestimmen können" (authority limb) |
| `public_cannot_determine` (E3) | BOOL | "… dass … das Publikum den Gegenstand des Schutzes klar und eindeutig bestimmen können" (public limb) |

No integer elements: Abs. 1 states no number, day count, amount or rate.

## Verdict rule

- `trigger`: `is_protectable_sign`. If false, the verdict is **Silent** (§ 8 Abs. 1 not engaged).
- `holds`: `is_protectable_sign` **and** (`authorities_cannot_determine` **or** `public_cannot_determine`). If true, the verdict is **Holds** (the exclusion from registration under Abs. 1 applies).
- Otherwise **Negated** (sign is protectable and clearly determinable by both authorities and the public).

Interpretive choice (see Streitstand note below): the words "nicht geeignet … dass [Behörden und Publikum] … bestimmen können" are read as failing when the register representation fails for **either** group. The Lean export and the Rust kernel both encode this OR reading.

## Verified witnesses

`core.lean` proves `silent_witness`, `negated_witness` and `holds_witness` by `decide`, a `boundary_witness` (Holds vs Negated, differing only in E2), and the structural lemmas `holds_requires_sign_and_failure` and `silent_requires_not_protectable`.

`export.lean` restates the verdict function as `evalVerdict` and proves `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Scope limits

- Only Abs. 1 is modelled. The exclusion grounds of Abs. 2 and the exception in Abs. 3 are not part of this cluster.
- The element "is protectable under § 3" is an input condition. Whether a given sign meets § 3 is not decided here.
- The legal consequence (exclusion from registration) is not an input. `Holds` is the only expression of it.

## Streitstand note

Whether the authority limb and the public limb are alternatives (either failing suffices, as modelled) or must both be assessed separately is not decided here. Recording such a split in `registers/forks.json` is outside this cluster's target folder and is left to a follow-up.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
