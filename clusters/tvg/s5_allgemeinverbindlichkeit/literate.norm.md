# TVG § 5 — Allgemeinverbindlichkeit

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(tvg, § 5, 8462, 13025, 3fbea7dba027779232f044a844ca78ca427edfbd23a525bc11500fbb36fc9f8f) -->
```xml-slice
<Content><P>(1) Das Bundesministerium für Arbeit und Soziales kann einen Tarifvertrag im Einvernehmen mit einem aus je drei Vertretern der Spitzenorganisationen der Arbeitgeber und der Arbeitnehmer bestehenden Ausschuss (Tarifausschuss) auf gemeinsamen Antrag der Tarifvertragsparteien für allgemeinverbindlich erklären, wenn die Allgemeinverbindlicherklärung im öffentlichen Interesse geboten erscheint. Die Allgemeinverbindlicherklärung erscheint in der Regel im öffentlichen Interesse geboten, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">der Tarifvertrag in seinem Geltungsbereich für die Gestaltung der Arbeitsbedingungen überwiegende Bedeutung erlangt hat oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Absicherung der Wirksamkeit der tarifvertraglichen Normsetzung gegen die Folgen wirtschaftlicher Fehlentwicklung eine Allgemeinverbindlicherklärung verlangt.</LA></DD></DL></P><P>(1a) Das Bundesministerium für Arbeit und Soziales kann einen Tarifvertrag über eine gemeinsame Einrichtung zur Sicherung ihrer Funktionsfähigkeit im Einvernehmen mit dem Tarifausschuss auf gemeinsamen Antrag der Tarifvertragsparteien für allgemeinverbindlich erklären, wenn der Tarifvertrag die Einziehung von Beiträgen und die Gewährung von Leistungen durch eine gemeinsame Einrichtung mit folgenden Gegenständen regelt:<DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">den Erholungsurlaub, ein Urlaubsgeld oder ein zusätzliches Urlaubsgeld,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">eine betriebliche Altersversorgung im Sinne des Betriebsrentengesetzes,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">die Vergütung der Auszubildenden oder die Ausbildung in überbetrieblichen Bildungsstätten,</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">eine zusätzliche betriebliche oder überbetriebliche Vermögensbildung der Arbeitnehmer,</LA></DD><DT>5.</DT><DD Font="normal"><LA Size="normal">Lohnausgleich bei Arbeitszeitausfall, Arbeitszeitverkürzung oder Arbeitszeitverlängerung.</LA></DD></DL>Der Tarifvertrag kann alle mit dem Beitragseinzug und der Leistungsgewährung in Zusammenhang stehenden Rechte und Pflichten einschließlich der dem Verfahren zugrunde liegenden Ansprüche der Arbeitnehmer und Pflichten der Arbeitgeber regeln. § 7 Absatz 2 des Arbeitnehmer-Entsendegesetzes findet entsprechende Anwendung.</P><P>(2) Vor der Entscheidung über den Antrag ist Arbeitgebern und Arbeitnehmern, die von der Allgemeinverbindlicherklärung betroffen werden würden, den am Ausgang des Verfahrens interessierten Gewerkschaften und Vereinigungen der Arbeitgeber sowie den obersten Arbeitsbehörden der Länder, auf deren Bereich sich der Tarifvertrag erstreckt, Gelegenheit zur schriftlichen Stellungnahme sowie zur Äußerung in einer mündlichen und öffentlichen Verhandlung zu geben. In begründeten Fällen kann das Bundesministerium für Arbeit und Soziales eine Teilnahme an der Verhandlung mittels Video- oder Telefonkonferenz vorsehen.</P><P>(3) Erhebt die oberste Arbeitsbehörde eines beteiligten Landes Einspruch gegen die beantragte Allgemeinverbindlicherklärung, so kann das Bundesministerium für Arbeit und Soziales dem Antrag nur mit Zustimmung der Bundesregierung stattgeben.</P><P>(4) Mit der Allgemeinverbindlicherklärung erfassen die Rechtsnormen des Tarifvertrags in seinem Geltungsbereich auch die bisher nicht tarifgebundenen Arbeitgeber und Arbeitnehmer. Ein nach Absatz 1a für allgemeinverbindlich erklärter Tarifvertrag ist vom Arbeitgeber auch dann einzuhalten, wenn er nach § 3 an einen anderen Tarifvertrag gebunden ist.</P><P>(5) Das Bundesministerium für Arbeit und Soziales kann die Allgemeinverbindlicherklärung eines Tarifvertrags im Einvernehmen mit dem in Absatz 1 genannten Ausschuß aufheben, wenn die Aufhebung im öffentlichen Interesse geboten erscheint. Die Absätze 2 und 3 gelten entsprechend. Im übrigen endet die Allgemeinverbindlichkeit eines Tarifvertrags mit dessen Ablauf.</P><P>(6) Das Bundesministerium für Arbeit und Soziales kann der obersten Arbeitsbehörde eines Landes für einzelne Fälle das Recht zur Allgemeinverbindlicherklärung sowie zur Aufhebung der Allgemeinverbindlichkeit übertragen.</P><P>(7) Die Allgemeinverbindlicherklärung und die Aufhebung der Allgemeinverbindlichkeit bedürfen der öffentlichen Bekanntmachung. Die Bekanntmachung umfasst auch die von der Allgemeinverbindlicherklärung erfassten Rechtsnormen des Tarifvertrages.</P></Content>
```

## Modelled subsection

This cluster models **§ 5 Abs. 1 Satz 1** only: the Bundesministerium für Arbeit und Soziales may declare a Tarifvertrag allgemeinverbindlich on a joint application, in agreement with the Tarifausschuss, where the declaration appears in the public interest. Out of scope: § 5 Abs. 1 Satz 2 (the "in der Regel" presumption, modelled only through the element `public_interest`), Abs. 1a (gemeinsame Einrichtung), Abs. 2 and 3 (hearing and objection procedure), Abs. 4 (effects), Abs. 5 (repeal), Abs. 6 (delegation) and Abs. 7 (publication).

## Tatbestand → elements

| Element id | Statutory words (slice) | Kind |
|---|---|---|
| `joint_application` (trigger) | "auf gemeinsamen Antrag der Tarifvertragsparteien" | BOOL |
| `committee_agreement` | "im Einvernehmen mit einem … Ausschuss (Tarifausschuss)" | BOOL |
| `public_interest` | "wenn die Allgemeinverbindlicherklärung im öffentlichen Interesse geboten erscheint" | BOOL |
| `collective_agreement` | "einen Tarifvertrag … für allgemeinverbindlich erklären" | BOOL |

The Tarifausschuss composition ("aus je drei Vertretern") is not modelled as an integer element: it describes the committee's make-up rather than a threshold on the declaration. The Satz 2 grounds (Nr. 1 "überwiegende Bedeutung", Nr. 2 "Absicherung … gegen die Folgen wirtschaftlicher Fehlentwicklung") are alternatives of the element `public_interest`; they are not separate elements.

## Verdict rule

- **`Silent`:** `joint_application` is false. The norm is not engaged (trigger).
- **`Holds`:** `joint_application`, `committee_agreement`, `public_interest` and `collective_agreement` all hold.
- **`Negated`:** `joint_application` holds, but at least one of the other three elements fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness` (joint application without committee agreement), `holds_witness` (all four elements).
- `boundary_witness`: 3 of 4 elements (Negated) versus 4 of 4 elements (Holds), the count rising by exactly one.
- `holds_requires_all_elements` and `silent_requires_no_joint_application` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats and tests

`seats/antragsteller.json` (applicants, the collective bargaining parties) and `seats/betroffene.json` (affected employers and employees not bound by the agreement) map the same four core fields with the same polarity. `tests/mirror_cases.json` holds seven fixtures: the Holds vector, one isolated flip per element (the trigger flip gives Silent, the other three give Negated), an all-false Silent vector and a Negated vector with only the Tarifvertrag element true.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
