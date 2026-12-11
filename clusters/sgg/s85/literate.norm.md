# SGG § 85 — Ruhend gestellte Widersprüche (Abs. 4 Satz 1)

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 85, 120258, 123405, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Wird der Widerspruch für begründet erachtet, so ist ihm abzuhelfen.</P><P>(2) Wird dem Widerspruch nicht abgeholfen, so erläßt den Widerspruchsbescheid <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die nächsthöhere Behörde oder, wenn diese eine oberste Bundes- oder eine oberste Landesbehörde ist, die Behörde, die den Verwaltungsakt erlassen hat,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">in Angelegenheiten der Sozialversicherung die von der Vertreterversammlung bestimmte Stelle,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">in Angelegenheiten der Bundesagentur für Arbeit mit Ausnahme der Angelegenheiten nach dem Zweiten Buch Sozialgesetzbuch die von dem Vorstand bestimmte Stelle,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">in Angelegenheiten der kommunalen Selbstverwaltung die Selbstverwaltungsbehörde, soweit nicht durch Gesetz anderes bestimmt wird.</LA></DD></DL>Abweichend von Satz 1 Nr. 1 ist in Angelegenheiten nach dem Zweiten Buch Sozialgesetzbuch und, soweit Landesrecht nichts Abweichendes vorsieht, in Angelegenheiten nach dem Vierten Kapitel des Zwölften Buches Sozialgesetzbuch der zuständige Träger, der den dem Widerspruch zugrunde liegenden Verwaltungsakt erlassen hat, auch für die Entscheidung über den Widerspruch zuständig; § 44b Abs. 1 Satz 3 des Zweiten Buches Sozialgesetzbuch bleibt unberührt. Vorschriften, nach denen im Vorverfahren Ausschüsse oder Beiräte an die Stelle einer Behörde treten, bleiben unberührt. Die Ausschüsse oder Beiräte können abweichend von Satz 1 Nr. 1 auch bei der Behörde gebildet werden, die den Verwaltungsakt erlassen hat.</P><P>(3) Der Widerspruchsbescheid ist schriftlich zu erlassen, zu begründen und den Beteiligten bekanntzugeben. Nimmt die Behörde eine Zustellung vor, gelten die §§ 2 bis 10 des Verwaltungszustellungsgesetzes. § 5 Abs. 4 des Verwaltungszustellungsgesetzes und § 178 Abs. 1 Nr. 2 der Zivilprozessordnung sind auf die nach § 73 Abs. 2 Satz 2 Nr. 3 bis 9 als Bevollmächtigte zugelassenen Personen entsprechend anzuwenden. Die Beteiligten sind hierbei über die Zulässigkeit der Klage, die einzuhaltende Frist und den Sitz des zuständigen Gerichts zu belehren.</P><P>(4) Über ruhend gestellte Widersprüche kann durch eine öffentlich bekannt gegebene Allgemeinverfügung entschieden werden, wenn die den angefochtenen Verwaltungsakten zugrunde liegende Gesetzeslage durch eine Entscheidung des Bundesverfassungsgerichts bestätigt wurde, Widerspruchsbescheide gegenüber einer Vielzahl von Widerspruchsführern zur gleichen Zeit ergehen müssen und durch sie die Rechtsstellung der Betroffenen ausschließlich nach einem für alle identischen Maßstab verändert wird. Die öffentliche Bekanntgabe erfolgt durch Veröffentlichung der Entscheidung über den Internetauftritt der Behörde, im Bundesanzeiger und in mindestens drei überregional erscheinenden Tageszeitungen. Auf die öffentliche Bekanntgabe, den Ort ihrer Bekanntgabe sowie die Klagefrist des § 87 Abs. 1 Satz 3 ist bereits in der Ruhensmitteilung hinzuweisen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 85 Abs. 4 Satz 1** (Entscheidung über ruhend gestellte Widersprüche durch eine öffentlich bekannt gegebene Allgemeinverfügung). The other parts are out of scope: § 85 Abs. 1 (Abhilfe), Abs. 2 (Erlass des Widerspruchsbescheids durch die Stellen Nr. 1 bis 4), Abs. 3 (Form, Zustellung und Belehrung), and Abs. 4 Satz 2 (Form der öffentlichen Bekanntgabe und Hinweispflicht). The legal consequence of Satz 1 (die Entscheidung kann durch Allgemeinverfügung ergehen) is not an element; `Holds` means that the consequence applies.

| Element id | Words of the slice (Abs. 4 Satz 1) | Kind | Role |
|---|---|---|---|
| `widerspruch_ruhend` | „Über ruhend gestellte Widersprüche“ | BOOL | `trigger` |
| `bverfg_bestaetigt` | „wenn die den angefochtenen Verwaltungsakten zugrunde liegende Gesetzeslage durch eine Entscheidung des Bundesverfassungsgerichts bestätigt wurde“ | BOOL | condition in `holds` |
| `vielzahl_gleichzeitig` | „Widerspruchsbescheide gegenüber einer Vielzahl von Widerspruchsführern zur gleichen Zeit ergehen müssen“ | BOOL | condition in `holds` |
| `ausschliesslich_identischer_massstab` | „durch sie die Rechtsstellung der Betroffenen ausschließlich nach einem für alle identischen Maßstab verändert wird“ | BOOL | condition in `holds` |

The slice states no number in Abs. 4 Satz 1, so no integer element is used.

## Verdict rule

- **`Silent`:** `widerspruch_ruhend` is false. The rule is not engaged.
- **`Holds`:** the trigger is true, and `bverfg_bestaetigt`, `vielzahl_gleichzeitig` and `ausschliesslich_identischer_massstab` are all true.
- **`Negated`:** the trigger is true, but at least one of the three conditions is false.

`export.lean` implements `evalVerdict` in this element order. `tests/mirror_cases.json` holds seven cases: one Holds, two Silent (trigger absent, all false), three Negated (one isolated flip per condition), and one Negated with only the trigger set.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: the Holds case, and the same case with only `ausschliesslich_identischer_massstab` set to false, which gives Negated.
- `holds_requires_all_elements` as a general lemma.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats

`seats/behoerde.json` (Behörde, die über die Ruhendstellung und die Allgemeinverfügung entscheidet) and `seats/betroffene_person.json` (Widerspruchsführer) map the same four core fields. The trigger question names the single statutory alternative „ruhend gestellt“. The bundesverfassungsgerichtliche Bestätigung question, the Vielzahl question and the identischer-Maßstab question each restate their full statutory condition.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
