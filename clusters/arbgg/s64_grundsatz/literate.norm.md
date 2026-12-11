# ArbGG § 64 — Grundsatz

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(arbgg, § 64, 118051, 122236, 50e6cb2e74891b81469a2c2cb370d1ac5eda662313436f10939fba74425c21a8) -->
```xml-slice
<Content><P>(1) Gegen die Urteile der Arbeitsgerichte findet, soweit nicht nach § 78 das Rechtsmittel der sofortigen Beschwerde gegeben ist, die Berufung an die Landesarbeitsgerichte statt.</P><P>(2) Die Berufung kann nur eingelegt werden, <DL Font="normal" Type="arabic"><DT>a)</DT><DD Font="normal"><LA Size="normal">wenn sie in dem Urteil des Arbeitsgerichts zugelassen worden ist,</LA></DD><DT>b)</DT><DD Font="normal"><LA Size="normal">wenn der Wert des Beschwerdegegenstandes 600 Euro übersteigt,</LA></DD><DT>c)</DT><DD Font="normal"><LA Size="normal">in Rechtsstreitigkeiten über das Bestehen, das Nichtbestehen oder die Kündigung eines Arbeitsverhältnisses oder</LA></DD><DT>d)</DT><DD Font="normal"><LA Size="normal">wenn es sich um ein Versäumnisurteil handelt, gegen das der Einspruch an sich nicht statthaft ist, wenn die Berufung oder Anschlussberufung darauf gestützt wird, dass der Fall der schuldhaften Versäumung nicht vorgelegen habe.</LA></DD></DL></P><P>(3) Das Arbeitsgericht hat die Berufung zuzulassen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Rechtssache grundsätzliche Bedeutung hat,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Rechtssache Rechtsstreitigkeiten betrifft<DL Font="normal" Type="arabic"><DT>a)</DT><DD Font="normal"><LA Size="normal">zwischen Tarifvertragsparteien aus Tarifverträgen oder über das Bestehen oder Nichtbestehen von Tarifverträgen,</LA></DD><DT>b)</DT><DD Font="normal"><LA Size="normal">über die Auslegung eines Tarifvertrags, dessen Geltungsbereich sich über den Bezirk eines Arbeitsgerichts hinaus erstreckt, oder</LA></DD><DT>c)</DT><DD Font="normal"><LA Size="normal">zwischen tariffähigen Parteien oder zwischen diesen und Dritten aus unerlaubten Handlungen, soweit es sich um Maßnahmen zum Zwecke des Arbeitskampfs oder um Fragen der Vereinigungsfreiheit einschließlich des hiermit im Zusammenhang stehenden Betätigungsrechts der Vereinigungen handelt, oder</LA></DD></DL></LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">das Arbeitsgericht in der Auslegung einer Rechtsvorschrift von einem ihm im Verfahren vorgelegten Urteil, das für oder gegen eine Partei des Rechtsstreits ergangen ist, oder von einem Urteil des im Rechtszug übergeordneten Landesarbeitsgerichts abweicht und die Entscheidung auf dieser Abweichung beruht.</LA></DD></DL></P><P>(3a) Die Entscheidung des Arbeitsgerichts, ob die Berufung zugelassen oder nicht zugelassen wird, ist in den Urteilstenor aufzunehmen. Ist dies unterblieben, kann binnen zwei Wochen ab Verkündung des Urteils eine entsprechende Ergänzung beantragt werden. Über den Antrag kann die Kammer ohne mündliche Verhandlung entscheiden.</P><P>(4) Das Landesarbeitsgericht ist an die Zulassung gebunden.</P><P>(5) Ist die Berufung nicht zugelassen worden, hat der Berufungskläger den Wert des Beschwerdegegenstands glaubhaft zu machen; zur Versicherung an Eides Statt darf er nicht zugelassen werden.</P><P>(6) Für das Verfahren vor den Landesarbeitsgerichten gelten, soweit dieses Gesetz nichts anderes bestimmt, die Vorschriften der Zivilprozeßordnung über die Berufung entsprechend. Die Vorschriften über das Verfahren vor dem Einzelrichter finden keine Anwendung.</P><P>(7) Die Vorschriften der §§ 46c bis 46g, 49 Abs. 1 und 3, der §§ 50 bis 51 Absatz 1, der §§ 52, 53, 55 Abs. 1 Nr. 1 bis 9, Abs. 2 und 4, des § 54 Absatz 6, des § 54a, der §§ 56 bis 59, 61 Abs. 2 und 3 und der §§ 62 und 63 über den elektronischen Rechtsverkehr, Ablehnung von Gerichtspersonen, Zustellungen, Videoverhandlung, persönliches Erscheinen der Parteien, Öffentlichkeit, Befugnisse des Vorsitzenden und der ehrenamtlichen Richter, Güterichter, Mediation und außergerichtliche Konfliktbeilegung, Vorbereitung der streitigen Verhandlung, Verhandlung vor der Kammer, Beweisaufnahme, Versäumnisverfahren, Inhalt des Urteils, Zwangsvollstreckung und Übersendung von Urteilen in Tarifvertragssachen gelten entsprechend.</P><P>(8) Berufungen in Rechtsstreitigkeiten über das Bestehen, das Nichtbestehen oder die Kündigung eines Arbeitsverhältnisses sind vorrangig zu erledigen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 64 Abs. 2** (Zulässigkeit der Berufung: `Die Berufung kann nur eingelegt werden, …`). Abs. 1, Abs. 3, Abs. 3a, Abs. 4 bis 8 are out of scope for this cluster and are not modelled.

The subsection has one trigger and four alternatives (Buchst. a to d), joined by "oder" in the slice. The alternatives are combined with `any`.

| Element id | Kind | Slice words (Abs. 2) | Role |
|---|---|---|---|
| `appeal_against_arbg_judgment` | BOOL | „Die Berufung kann nur eingelegt werden" against „Urteile der Arbeitsgerichte" (Abs. 1 Satzanfang, quoted in the slice) | trigger |
| `admitted_in_judgment` | BOOL | „wenn sie in dem Urteil des Arbeitsgerichts zugelassen worden ist" (Buchst. a) | alternative |
| `beschwerdewert_cents` | EUR_CENTS (0 to 100000000) | „wenn der Wert des Beschwerdegegenstandes 600 Euro übersteigt" (Buchst. b) | alternative, `gt` 60000 |
| `employment_relationship_dispute` | BOOL | „in Rechtsstreitigkeiten über das Bestehen, das Nichtbestehen oder die Kündigung eines Arbeitsverhältnisses" (Buchst. c) | alternative |
| `default_judgment_appeal` | BOOL | „wenn es sich um ein Versäumnisurteil handelt, gegen das der Einspruch an sich nicht statthaft ist, wenn die Berufung oder Anschlussberufung darauf gestützt wird, dass der Fall der schuldhaften Versäumung nicht vorgelegen habe" (Buchst. d) | alternative |

Buchst. d is a compound condition in the slice (Versäumnisurteil, Einspruch nicht statthaft, Berufung darauf gestützt). It is collapsed into one BOOL that holds when all three parts of the sentence hold together. The compound is not split into separate elements in this cluster.

The integer threshold is the only numeric text in Abs. 2. The slice states `600 Euro`, stored as `60000` EUR cents, with the strict comparison `übersteigt` (`gt`). The boundary pair is 60000 (not admitted by value) and 60001 (admitted by value).

## Verdict rule

- **`Silent`:** the trigger is false. No appeal against a judgment of the Arbeitsgericht, so Abs. 2 is not engaged.
- **`Holds`:** the trigger is true and at least one alternative holds (`any` over Buchst. a to d).
- **`Negated`:** the trigger is true and no alternative holds.

Manifest form: `trigger = appeal_against_arbg_judgment`; `holds = all[ trigger, any[ admitted_in_judgment, beschwerdewert_cents > 60000, employment_relationship_dispute, default_judgment_appeal ] ]`.

The verdict `Holds` means that the consequence of Abs. 2 applies (the appeal may be lodged). It is not a finding about any concrete appeal.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.ArbggS64`, imports `NormVM.DeonticCore`), kernel-decided:
- `silent_witness`: no trigger, `Silent`.
- `negated_witness`: trigger, amount 60000 cents, no other alternative, `Negated`.
- `holds_witness`: trigger, amount 60001 cents, `Holds`.
- `boundary_witness`: 60000 gives `Negated`, 60001 gives `Holds`, and the amounts differ by exactly one cent.
- `holds_requires_trigger`: a general lemma that `Holds` forces the trigger.

`export.lean` restates `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

## Opposing seats and mirror invariance

Two seats project onto the same five core fields: `seats/berufungsklaeger.json` (appellant) and `seats/berufungsbeklagter.json` (respondent). Both use `eval_tatbestand_v1`. `tests/mirror_cases.json` holds eight fixtures covering Holds, Negated and Silent, including both sides of the 600-Euro boundary.

## Scope limits

- Only § 64 Abs. 2 is modelled. Abs. 1 (general appealability, with the § 78 exception), Abs. 3 (Zulassung durch das Arbeitsgericht and its grounds), Abs. 3a (Tenorierung der Zulassung), Abs. 4 (Bindung des Landesarbeitsgerichts), Abs. 5 (Glaubhaftmachung des Werts), Abs. 6 to 8 (procedure and priority) are out of scope.
- Abs. 3 Nr. 1 to 3 (grounds for admission by the Arbeitsgericht) and Abs. 2 Buchst. a (admission in the judgment) are separate questions. This cluster takes the admission fact as a Boolean input only.
- The verdict does not decide whether a given appeal was filed in time, by the right party, or with the required content. Those rules lie outside § 64 Abs. 2.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
