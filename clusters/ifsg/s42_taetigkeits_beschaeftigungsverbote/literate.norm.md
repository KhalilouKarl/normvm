# IfSG § 42 — Tätigkeits- und Beschäftigungsverbote

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(ifsg, § 42, 329249, 333377, adf805a010ea86340579dda84192645c4c2253ab17bfb619dc59cdbaa74ddad5) -->
```xml-slice
<Content><P>(1) Personen, die <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">an Typhus abdominalis, Paratyphus, Cholera, Shigellenruhr, Salmonellose, einer anderen infektiösen Gastroenteritis oder Virushepatitis A oder E erkrankt oder dessen verdächtig sind,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">an infizierten Wunden oder an Hautkrankheiten erkrankt sind, bei denen die Möglichkeit besteht, dass deren Krankheitserreger über Lebensmittel übertragen werden können,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">die Krankheitserreger Shigellen, Salmonellen, enterohämorrhagische Escherichia coli oder Choleravibrionen ausscheiden,</LA></DD></DL>dürfen nicht tätig sein oder beschäftigt werden <DL Font="normal" Type="arabic"><DT>a)</DT><DD Font="normal"><LA Size="normal">beim Herstellen, Behandeln oder Inverkehrbringen der in Absatz 2 genannten Lebensmittel, wenn sie dabei mit diesen in Berührung kommen, oder</LA></DD><DT>b)</DT><DD Font="normal"><LA Size="normal">in Küchen von Gaststätten und sonstigen Einrichtungen mit oder zur Gemeinschaftsverpflegung.</LA></DD></DL>Satz 1 gilt entsprechend für Personen, die mit Bedarfsgegenständen, die für die dort genannten Tätigkeiten verwendet werden, so in Berührung kommen, dass eine Übertragung von Krankheitserregern auf die Lebensmittel im Sinne des Absatzes 2 zu befürchten ist. Die Sätze 1 und 2 gelten nicht für den privaten hauswirtschaftlichen Bereich.</P><P>(2) Lebensmittel im Sinne des Absatzes 1 sind <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Fleisch, Geflügelfleisch und Erzeugnisse daraus</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Milch und Erzeugnisse auf Milchbasis</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Fische, Krebse oder Weichtiere und Erzeugnisse daraus</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">Eiprodukte</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">Säuglings- und Kleinkindernahrung</LA></DD><DT>6.</DT><DD Font="normal"><LA Size="normal">Speiseeis und Speiseeishalberzeugnisse</LA></DD><DT>7.</DT><DD Font="normal"><LA Size="normal">Backwaren mit nicht durchgebackener oder durcherhitzter Füllung oder Auflage</LA></DD><DT>8.</DT><DD Font="normal"><LA Size="normal">Feinkost-, Rohkost- und Kartoffelsalate, Marinaden, Mayonnaisen, andere emulgierte Soßen, Nahrungshefen</LA></DD><DT>9.</DT><DD Font="normal"><LA Size="normal">Sprossen und Keimlinge zum Rohverzehr sowie Samen zur Herstellung von Sprossen und Keimlingen zum Rohverzehr.</LA></DD></DL></P><P>(3) Personen, die in amtlicher Eigenschaft, auch im Rahmen ihrer Ausbildung, mit den in Absatz 2 bezeichneten Lebensmitteln oder mit Bedarfsgegenständen im Sinne des Absatzes 1 Satz 2 in Berührung kommen, dürfen ihre Tätigkeit nicht ausüben, wenn sie an einer der in Absatz 1 Nr. 1 genannten Krankheiten erkrankt oder dessen verdächtig sind, an einer der in Absatz 1 Nr. 2 genannten Krankheiten erkrankt sind oder die in Absatz 1 Nr. 3 genannten Krankheitserreger ausscheiden.</P><P>(4) Das Gesundheitsamt kann Ausnahmen von den Verboten nach dieser Vorschrift zulassen, wenn Maßnahmen durchgeführt werden, mit denen eine Übertragung der aufgeführten Erkrankungen und Krankheitserreger verhütet werden kann.</P><P>(5) Das Bundesministerium für Gesundheit wird ermächtigt, durch Rechtsverordnung mit Zustimmung des Bundesrates den Kreis der in Absatz 1 Nr. 1 und 2 genannten Krankheiten, der in Absatz 1 Nr. 3 genannten Krankheitserreger und der in Absatz 2 genannten Lebensmittel einzuschränken, wenn epidemiologische Erkenntnisse dies zulassen, oder zu erweitern, wenn dies zum Schutz der menschlichen Gesundheit vor einer Gefährdung durch Krankheitserreger erforderlich ist. In dringenden Fällen kann zum Schutz der Bevölkerung die Rechtsverordnung ohne Zustimmung des Bundesrates erlassen werden. Eine auf der Grundlage des Satzes 2 erlassene Verordnung tritt ein Jahr nach ihrem Inkrafttreten außer Kraft; ihre Geltungsdauer kann mit Zustimmung des Bundesrates verlängert werden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 42 Abs. 1 Satz 1 und Satz 3** (Tätigkeits- und Beschäftigungsverbot für bestimmte erkrankte oder ausscheidende Personen im Umgang mit Lebensmitteln und in Gemeinschaftsküchen). The prohibition in Satz 1 carries the conditions of the rule (`Personen, die ... dürfen nicht tätig sein oder beschäftigt werden`). The exception in Satz 3 (`Die Sätze 1 und 2 gelten nicht für den privaten hauswirtschaftlichen Bereich.`) is modelled as a Boolean exclusion.

Out of scope: Abs. 1 Satz 2 (extension to persons in contact with Bedarfsgegenstände under the condition `zu befürchten ist`), Abs. 2 (the list of Lebensmittel, which defines the object of the activity and is not modelled as a separate element), Abs. 3 (persons acting in an official capacity), Abs. 4 (exceptions granted by the Gesundheitsamt), and Abs. 5 (authorisation to issue a Rechtsverordnung).

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `infection_condition` (trigger) | BOOL | `Personen, die an Typhus abdominalis, ... erkrankt oder dessen verdächtig sind` (Nr. 1), `an infizierten Wunden oder an Hautkrankheiten erkrankt sind` (Nr. 2), `die Krankheitserreger Shigellen, Salmonellen, ... ausscheiden` (Nr. 3) | `infectionCondition` |
| `food_or_kitchen_activity` | BOOL | `beim Herstellen, Behandeln oder Inverkehrbringen der in Absatz 2 genannten Lebensmittel, wenn sie dabei mit diesen in Berührung kommen` (Buchstabe a) oder `in Küchen von Gaststätten und sonstigen Einrichtungen mit oder zur Gemeinschaftsverpflegung` (Buchstabe b) | `foodOrKitchenActivity` |
| `private_household_area` | BOOL | `Die Sätze 1 und 2 gelten nicht für den privaten hauswirtschaftlichen Bereich.` | `privateHouseholdArea` |

The three alternatives of Nr. 1 to 3 lead to the same prohibition, so they form one element. Likewise Buchstabe a and b form one element. No element is an integer: the slice states no day, amount or rate. The consequence (`dürfen nicht tätig sein oder beschäftigt werden`) is not an input element. `Holds` means that the prohibition applies.

## Verdict rule

- **`Holds`:** `infection_condition` holds, `food_or_kitchen_activity` holds, and `private_household_area` does not hold (`holds` = `all` of the two positive elements and `not` of the exception).
- **`Negated`:** the trigger holds but the activity is outside Buchstabe a and b, or the private household exception applies.
- **`Silent`:** the trigger fails. The person is not affected by a listed condition, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.IfsgS42`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same person in the same kind of activity with the exception absent (`Holds`) versus the activity outside Buchstabe a and b (`Negated`). Only `food_or_kitchen_activity` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger, the activity and the absence of the exception.
- `silent_requires_no_condition`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/gesundheitsamt.json` (Gesundheitsamt) and `seats/betroffene_person.json` (betroffene Person). `tests/mirror_cases.json` holds seven cases: `Holds`, three `Negated` cases (private household, no qualifying activity, both), three `Silent` cases, and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the others give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 Satz 1 are met in the input facts. It does not model how the infection status is established, the content of the Lebensmittel list in Abs. 2, the granting of exceptions under Abs. 4, or the consequences for an individual employment relationship.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
