# UmwRG § 2 — Rechtsbehelfe von Vereinigungen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(umwrg, § 2, 14881, 19141, e531163d8a202e0bfe402a85295595999d1c51c82d98dce82bf75eec61aae0a9) -->
```xml-slice
<Content><P>(1) Eine nach § 3 anerkannte inländische oder ausländische Vereinigung kann, ohne eine Verletzung in eigenen Rechten geltend machen zu müssen, Rechtsbehelfe nach Maßgabe der Verwaltungsgerichtsordnung gegen eine Entscheidung nach § 1 Absatz 1 Satz 1, Absatz 1a Satz 1 oder gegen deren Unterlassen einlegen, wenn die Vereinigung <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">geltend macht, dass eine Entscheidung nach § 1 Absatz 1 Satz 1, Absatz 1a Satz 1 oder deren Unterlassen Rechtsvorschriften, die für die Entscheidung von Bedeutung sein können, widerspricht,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">geltend macht, in ihrem gemäß § 3 Absatz 1 Satz 3 festgelegten Aufgabenbereich durch die Entscheidung nach § 1 Absatz 1 Satz 1, Absatz 1a Satz 1 oder durch deren Unterlassen berührt zu sein, und</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">im Fall eines Verfahrens nach <DL Font="normal" Type="alpha"><DT>a)</DT><DD Font="normal"><LA Size="normal">§ 1 Absatz 1 Satz 1 zur Beteiligung berechtigt war;</LA></DD><DT>b)</DT><DD Font="normal"><LA Size="normal">§ 1 Absatz 1a Satz 1 Nummer 2 Buchstabe a oder b mit einem Beteiligungsverfahren, das die Mindestvoraussetzungen des § 42 des Gesetzes über die Umweltverträglichkeitsprüfung erfüllt, zur Beteiligung berechtigt war und sie sich hierbei in der Sache gemäß den geltenden Rechtsvorschriften geäußert hat oder ihr entgegen den geltenden Rechtsvorschriften keine Gelegenheit zur Äußerung gegeben worden ist.</LA></DD></DL>Bei Rechtsbehelfen gegen eine Entscheidung nach § 1 Absatz 1a Satz 1 oder gegen deren Unterlassen muss die Vereinigung zudem die Verletzung umweltbezogener Rechtsvorschriften geltend machen.</LA></DD></DL></P><P>(2) Eine Vereinigung, die nicht nach § 3 anerkannt ist, kann einen Rechtsbehelf nach Absatz 1 nur dann einlegen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">sie bei Einlegung des Rechtsbehelfs die Voraussetzungen für eine Anerkennung erfüllt,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">sie einen Antrag auf Anerkennung gestellt hat und</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">über eine Anerkennung aus Gründen, die von der Vereinigung nicht zu vertreten sind, noch nicht entschieden ist.</LA></DD></DL>Bei einer ausländischen Vereinigung gelten die Voraussetzungen der Nummer 3 als erfüllt. Mit der Bestandskraft einer die Anerkennung versagenden Entscheidung wird der Rechtsbehelf unzulässig.</P><P>(3) Ist eine Entscheidung nach § 1 Absatz 1 Satz 1 oder Absatz 1a Satz 1 nach den geltenden Rechtsvorschriften weder öffentlich bekannt gemacht noch der Vereinigung bekannt gegeben worden, so müssen Widerspruch oder Klage binnen eines Jahres erhoben werden, nachdem die Vereinigung von der Entscheidung Kenntnis erlangt hat oder hätte erlangen können. Widerspruch oder Klage gegen eine Entscheidung nach § 1 Absatz 1a Satz 1 Nummer 3 oder 6 müssen jedoch spätestens binnen zweier Jahre, nachdem der Verwaltungsakt erteilt wurde, erhoben werden. Satz 1 gilt entsprechend, wenn eine Entscheidung nach § 1 Absatz 1 Satz 1 oder Absatz 1a Satz 1 entgegen geltenden Rechtsvorschriften nicht getroffen worden ist und die Vereinigung von diesem Umstand Kenntnis erlangt hat oder hätte erlangen können.</P><P>(4) Rechtsbehelfe nach Absatz 1 sind begründet, soweit der Verstoß Belange berührt, die zu dem gemäß § 3 Absatz 1 Satz 3 festgelegten Aufgabenbereich der Vereinigung gehören, und <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Entscheidung nach § 1 Absatz 1 Satz 1 oder deren Unterlassen gegen Rechtsvorschriften verstößt, die für diese Entscheidung von Bedeutung sind, oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Entscheidung nach § 1 Absatz 1a Satz 1 oder deren Unterlassen gegen umweltbezogene Rechtsvorschriften verstößt, die für diese Entscheidung von Bedeutung sind.</LA></DD></DL>Bei Entscheidungen nach § 1 Absatz 1 Satz 1 Nummer 1 muss zudem eine Pflicht zur Durchführung einer Umweltprüfung im Sinne von § 2 Absatz 10 des Gesetzes über die Umweltverträglichkeitsprüfung bestehen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 2 Absatz 1 Satz 1** (the operative rule of Absatz 1, appeal by a recognized association against a decision under § 1 Absatz 1 Satz 1 or its omission). Out of scope: § 2 Absatz 1 Satz 1 as it refers to § 1 Absatz 1a Satz 1, the environmental-claim sentence of Absatz 1, Absatz 1 Satz 1 Nummer 3 Buchstabe b, Absatz 2 (non-recognized associations), Absatz 3 (deadlines) and Absatz 4 (grounds of merit).

Element-by-element mapping to `tatbestand.elements[]`:

| Element id | Statutory words (slice) | Kind |
|---|---|---|
| `recognized_par3` (E1) | "Eine nach § 3 anerkannte inländische oder ausländische Vereinigung" | BOOL |
| `decision_or_omission` (E2, trigger) | "Rechtsbehelfe nach Maßgabe der Verwaltungsgerichtsordnung gegen eine Entscheidung nach § 1 Absatz 1 Satz 1 … oder gegen deren Unterlassen" (only the § 1 Absatz 1 Satz 1 branch is modelled) | BOOL |
| `claims_conflict_law` (E3, Nummer 1) | "geltend macht, dass eine Entscheidung nach § 1 Absatz 1 Satz 1 … Rechtsvorschriften, die für die Entscheidung von Bedeutung sein können, widerspricht" | BOOL |
| `claims_affected_task_area` (E4, Nummer 2) | "geltend macht, in ihrem gemäß § 3 Absatz 1 Satz 3 festgelegten Aufgabenbereich … berührt zu sein" | BOOL |
| `participation_right_par1` (E5, Nummer 3 Buchstabe a) | "im Fall eines Verfahrens nach § 1 Absatz 1 Satz 1 zur Beteiligung berechtigt war" | BOOL |

No element is an integer: Absatz 1 states no number, so no integer kind is used. The words "anerkannte" (E1) and "berührt zu sein" (E4) carry conditions. The legal consequence in the first sentence of Absatz 1, that the association may lodge the appeal, is not an element; `Holds` already means that it applies.

## Verdict rule

- **`Silent`:** E2 (the trigger) is false. No appeal against a decision under § 1 Absatz 1 Satz 1 or its omission, so the modelled rule is not engaged.
- **`Holds`:** E2 is true and E1, E3, E4 and E5 are all true. The `holds` expression is `all` over the five elements; Nummern 1 and 2 are joined by "und" in the slice and Nummer 3 follows them cumulatively.
- **`Negated`:** E2 is true and at least one of E1, E3, E4, E5 is false.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness` (`factsFull` with `recognizedPar3 := false`), `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: `factsFull` (Holds) versus the same facts with `claimsConflictLaw := false` (Negated), two inputs differing in exactly one element.
- `holds_requires_all_elements` and `silent_requires_no_decision` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Open points

- Element E5 is modelled on Nummer 3 Buchstabe a only. Buchstabe b (procedures under § 1 Absatz 1a) is out of scope and not represented.
- E2 is modelled as the § 1 Absatz 1 Satz 1 branch. The § 1 Absatz 1a Satz 1 branch in the same sentence is out of scope.
- The phrase "im Fall eines Verfahrens" in Nummer 3 is read as a condition that E5 states directly; the case of no procedure at all is not separately modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
