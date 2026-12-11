# VwGO § 80 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwgo, § 80, 111415, 115608, e76cbf736a136024eac2ef22e81ccc74515c0d54c197189c6517db76ce584e3c) -->
```xml-slice
<Content><P>(1) Widerspruch und Anfechtungsklage haben aufschiebende Wirkung. Das gilt auch bei rechtsgestaltenden und feststellenden Verwaltungsakten sowie bei Verwaltungsakten mit Doppelwirkung (§ 80a).</P><P>(2) Die aufschiebende Wirkung entfällt nur <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">bei der Anforderung von öffentlichen Abgaben und Kosten,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">bei unaufschiebbaren Anordnungen und Maßnahmen von Polizeivollzugsbeamten,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">in anderen durch Bundesgesetz oder für Landesrecht durch Landesgesetz vorgeschriebenen Fällen, insbesondere für Widersprüche und Klagen Dritter gegen Verwaltungsakte, die Investitionen oder die Schaffung von Arbeitsplätzen betreffen,</LA></DD><DT>3a.</DT><DD Font="normal"><LA Size="normal">für Widersprüche und Klagen Dritter gegen Verwaltungsakte, die die Zulassung von Vorhaben betreffend Bundesverkehrswege und Mobilfunknetze zum Gegenstand haben und die nicht unter Nummer 3 fallen,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">in den Fällen, in denen die sofortige Vollziehung im öffentlichen Interesse oder im überwiegenden Interesse eines Beteiligten von der Behörde, die den Verwaltungsakt erlassen oder über den Widerspruch zu entscheiden hat, besonders angeordnet wird.</LA></DD></DL>Die Länder können auch bestimmen, daß Rechtsbehelfe keine aufschiebende Wirkung haben, soweit sie sich gegen Maßnahmen richten, die in der Verwaltungsvollstreckung durch die Länder nach Bundesrecht getroffen werden.</P><P>(3) In den Fällen des Absatzes 2 Satz 1 Nummer 4 ist das besondere Interesse an der sofortigen Vollziehung des Verwaltungsakts schriftlich zu begründen. Einer besonderen Begründung bedarf es nicht, wenn die Behörde bei Gefahr im Verzug, insbesondere bei drohenden Nachteilen für Leben, Gesundheit oder Eigentum vorsorglich eine als solche bezeichnete Notstandsmaßnahme im öffentlichen Interesse trifft.</P><P>(4) Die Behörde, die den Verwaltungsakt erlassen oder über den Widerspruch zu entscheiden hat, kann in den Fällen des Absatzes 2 die Vollziehung aussetzen, soweit nicht bundesgesetzlich etwas anderes bestimmt ist. Bei der Anforderung von öffentlichen Abgaben und Kosten kann sie die Vollziehung auch gegen Sicherheit aussetzen. Die Aussetzung soll bei öffentlichen Abgaben und Kosten erfolgen, wenn ernstliche Zweifel an der Rechtmäßigkeit des angegriffenen Verwaltungsakts bestehen oder wenn die Vollziehung für den Abgaben- oder Kostenpflichtigen eine unbillige, nicht durch überwiegende öffentliche Interessen gebotene Härte zur Folge hätte.</P><P>(5) Auf Antrag kann das Gericht der Hauptsache die aufschiebende Wirkung in den Fällen des Absatzes 2 Satz 1 Nummer 1 bis 3a ganz oder teilweise anordnen, im Falle des Absatzes 2 Satz 1 Nummer 4 ganz oder teilweise wiederherstellen. Der Antrag ist schon vor Erhebung der Anfechtungsklage zulässig. Ist der Verwaltungsakt im Zeitpunkt der Entscheidung schon vollzogen, so kann das Gericht die Aufhebung der Vollziehung anordnen. Die Wiederherstellung der aufschiebenden Wirkung kann von der Leistung einer Sicherheit oder von anderen Auflagen abhängig gemacht werden. Sie kann auch befristet werden.</P><P>(6) In den Fällen des Absatzes 2 Satz 1 Nummer 1 ist der Antrag nach Absatz 5 nur zulässig, wenn die Behörde einen Antrag auf Aussetzung der Vollziehung ganz oder zum Teil abgelehnt hat. Das gilt nicht, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Behörde über den Antrag ohne Mitteilung eines zureichenden Grundes in angemessener Frist sachlich nicht entschieden hat oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">eine Vollstreckung droht.</LA></DD></DL></P><P>(7) Das Gericht der Hauptsache kann Beschlüsse über Anträge nach Absatz 5 jederzeit ändern oder aufheben. Jeder Beteiligte kann die Änderung oder Aufhebung wegen veränderter oder im ursprünglichen Verfahren ohne Verschulden nicht geltend gemachter Umstände beantragen.</P><P>(8) In dringenden Fällen kann der Vorsitzende entscheiden.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **Absatz 2 Satz 1** (the Nummern 1 bis 4, including 3a, under which the aufschiebende Wirkung entfällt). Absatz 1, Absatz 2 Satz 2, Absätze 3 bis 8 are out of scope and not modelled.

Absatz 2 Satz 1 presupposes a Rechtsbehelf of the kind named in Absatz 1 Satz 1 ("Widerspruch und Anfechtungsklage"). That presupposition is the trigger E0. No numeric thresholds are stated in the modelled text, so every element is a BOOL.

| Element id | Statutory words (verbatim slice) | Kind |
|---|---|---|
| `rechtsbehelf_erhoben` (E0, trigger) | "Widerspruch und Anfechtungsklage" (Abs. 1 Satz 1), presupposed by "Die aufschiebende Wirkung entfällt" (Abs. 2 Satz 1) | BOOL |
| `abgaben_oder_kosten` (E1) | Nr. 1: "bei der Anforderung von öffentlichen Abgaben und Kosten" | BOOL |
| `polizei_unaufschiebbar` (E2) | Nr. 2: "bei unaufschiebbaren Anordnungen und Maßnahmen von Polizeivollzugsbeamten" | BOOL |
| `gesetzlich_vorgeschrieben` (E3) | Nr. 3: "in anderen durch Bundesgesetz oder für Landesrecht durch Landesgesetz vorgeschriebenen Fällen" | BOOL |
| `verkehrswege_mobilfunk_dritte` (E4) | Nr. 3a: "für Widersprüche und Klagen Dritter gegen Verwaltungsakte, die die Zulassung von Vorhaben betreffend Bundesverkehrswege und Mobilfunknetze zum Gegenstand haben und die nicht unter Nummer 3 fallen" | BOOL |
| `sofort_besonders_angeordnet` (E5) | Nr. 4: "in den Fällen, in denen die sofortige Vollziehung im öffentlichen Interesse oder im überwiegenden Interesse eines Beteiligten von der Behörde, die den Verwaltungsakt erlassen oder über den Widerspruch zu entscheiden hat, besonders angeordnet wird" | BOOL |

## Verdict rule

- **Silent:** `rechtsbehelf_erhoben` is false. The norm is not engaged.
- **Holds:** `rechtsbehelf_erhoben` is true and at least one of E1 to E5 is true. The aufschiebende Wirkung is lost under Absatz 2 Satz 1.
- **Negated:** `rechtsbehelf_erhoben` is true and none of E1 to E5 is true. The modelled exceptions do not apply.

Expressed in the manifest as `holds = all[rechtsbehelf_erhoben, any[E1..E5]]` and `trigger = rechtsbehelf_erhoben`.

"Negated" here means only that the listed exceptions are absent. It says nothing about whether the Rechtsbehelf is well-founded, and it does not cover Absatz 1 Satz 2, Absatz 2 Satz 2, Absatz 4 or Absatz 5.

## Witnesses

`core.lean`:
- `holds_witness`: Rechtsbehelf plus E1.
- `negated_witness`: Rechtsbehelf with E1 to E5 all false.
- `silent_witness`: no Rechtsbehelf, all other inputs false.
- `boundary_witness`: two inputs differing only in E1 (false versus true), with verdicts Negated and Holds.
- `holds_requires_rechtsbehelf` and `holds_requires_exception` as structural theorems.

`export.lean`: the same verdict restated, with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Scope limits

- Only Absatz 2 Satz 1 is modelled.
- Element E4 keeps the Nr. 3a words "nicht unter Nummer 3 fallen" as part of the element's description. The element is a single BOOL, so the Nr. 3 overlap is not separately modelled.
- The `Dritter`/`Behörde` seats are opposing-party projections of the same core facts. They add no new conditions.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
