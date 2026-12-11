# BeamtVG § 31 — Dienstunfall

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(beamtvg, § 31, 93441, 97958, f7e46d1eb8a40702d3251f8eb54b0272d3d16fbcd2c8b139f9fe5d32bf77a790) -->
```xml-slice
<Content><P>(1) Dienstunfall ist ein auf äußerer Einwirkung beruhendes, plötzliches, örtlich und zeitlich bestimmbares, einen Körperschaden verursachendes Ereignis, das in Ausübung des Dienstes eingetreten ist. Zum Dienst gehören auch <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Dienstreisen und die dienstliche Tätigkeit am Bestimmungsort,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Teilnahme an dienstlichen Veranstaltungen und</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">Nebentätigkeiten im öffentlichen Dienst oder in dem ihm gleichstehenden Dienst, zu deren Übernahme der Beamte gemäß § 98 des Bundesbeamtengesetzes verpflichtet ist, oder Nebentätigkeiten, deren Wahrnehmung von ihm im Zusammenhang mit den Dienstgeschäften erwartet wird, sofern der Beamte hierbei nicht in der gesetzlichen Unfallversicherung versichert ist (§ 2 Siebtes Buch Sozialgesetzbuch).</LA></DD></DL></P><P>(2) Als Dienst gilt auch das Zurücklegen des mit dem Dienst zusammenhängenden Weges zu und von der Dienststelle. Hat der Beamte wegen der Entfernung seiner ständigen Familienwohnung vom Dienstort an diesem oder in dessen Nähe eine Unterkunft, so gilt Satz 1 auch für den Weg zwischen der Familienwohnung und der Dienststelle. Der Zusammenhang mit dem Dienst gilt als nicht unterbrochen, wenn der Beamte <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">von dem unmittelbaren Weg zwischen der Wohnung und der Dienststelle in vertretbarem Umfang abweicht, <DL Font="normal" Type="alpha"><DT>a)</DT><DD Font="normal"><LA Size="normal">um ein eigenes Kind, für das ihm dem Grunde nach Kindergeld zusteht, wegen seiner eigenen Berufstätigkeit oder der Berufstätigkeit seines Ehegatten in fremde Obhut zu geben oder aus fremder Obhut abzuholen oder</LA></DD><DT>b)</DT><DD Font="normal"><LA Size="normal">weil er mit anderen berufstätigen oder in der gesetzlichen Unfallversicherung versicherten Personen gemeinsam ein Fahrzeug für den Weg zu und von der Dienststelle benutzt, oder</LA></DD></DL></LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">in seiner Wohnung Dienst leistet und Wege zurücklegt, um ein Kind im Sinne des Satzes 3 Nummer 1 Buchstabe a in fremde Obhut zu geben oder aus fremder Obhut abzuholen.</LA></DD></DL>Ein Unfall, den der Verletzte bei Durchführung des Heilverfahrens (§ 33) oder auf einem hierzu notwendigen Wege erleidet, gilt als Folge eines Dienstunfalles.</P><P>(3) Erkrankt ein Beamter, der wegen der Art seiner dienstlichen Verrichtungen der Gefahr der Erkrankung an einer bestimmten Krankheit besonders ausgesetzt ist, an dieser Krankheit, so gilt die Erkrankung als Dienstunfall, es sei denn, dass der Beamte sich die Krankheit außerhalb des Dienstes zugezogen hat. Die Erkrankung gilt jedoch stets als Dienstunfall, wenn sie durch gesundheitsschädigende Verhältnisse verursacht worden ist, denen der Beamte am Ort seines dienstlich angeordneten Aufenthalts im Ausland besonders ausgesetzt war. Als Krankheiten im Sinne des Satzes 1 kommen die in Anlage 1 zur Berufskrankheiten-Verordnung vom 31. Oktober 1997 (BGBl. I S. 2623) in der jeweils geltenden Fassung genannten Krankheiten mit den dort bezeichneten Maßgaben in Betracht. Für die Feststellung einer Krankheit als Dienstunfall sind auch den Versicherungsschutz nach § 2, § 3 oder § 6 des Siebten Buches Sozialgesetzbuch begründende Tätigkeiten zu berücksichtigen, wenn sie ihrer Art nach geeignet waren, die Krankheit zu verursachen, und die schädigende Einwirkung überwiegend durch dienstliche Verrichtungen nach Satz 1 verursacht worden ist.</P><P>(4) Dem durch Dienstunfall verursachten Körperschaden ist ein Körperschaden gleichzusetzen, den ein Beamter außerhalb seines Dienstes erleidet, wenn er im Hinblick auf sein pflichtgemäßes dienstliches Verhalten oder wegen seiner Eigenschaft als Beamter angegriffen wird. Gleichzuachten ist ferner ein Körperschaden, den ein Beamter im Ausland erleidet, wenn er bei Kriegshandlungen, Aufruhr oder Unruhen, denen er am Ort seines dienstlich angeordneten Aufenthaltes im Ausland besonders ausgesetzt war, angegriffen wird.</P><P>(5) Unfallfürsorge wie bei einem Dienstunfall kann auch gewährt werden, wenn ein Beamter, der zur Wahrnehmung einer Tätigkeit, die öffentlichen Belangen oder dienstlichen Interessen dient, beurlaubt worden ist und in Ausübung dieser Tätigkeit einen Körperschaden erleidet.</P><P>(6) (weggefallen)</P></Content>
```

## Tatbestand → elements

Modelled subsection: § 31 Abs. 1 Satz 1 (Definition des Dienstunfalls). Out of scope: Abs. 1 Satz 2 (Erweiterung des Dienstes um Nummern 1 bis 3), Abs. 2 (Weg zum und vom Dienst), Abs. 3 (Erkrankung), Abs. 4 (gleichgesetzter Körperschaden), Abs. 5 (Unfallfürsorge bei Beurlaubung) and Abs. 6.

### Element mapping

| Element id | Words of the slice (Abs. 1 Satz 1) | Role |
|---|---|---|
| `koerperschaden` | „einen Körperschaden verursachendes Ereignis" | trigger |
| `aeussere_einwirkung` | „auf äußerer Einwirkung beruhendes" | condition |
| `ploetzlich` | „plötzliches" | condition |
| `ort_zeit_bestimmbar` | „örtlich und zeitlich bestimmbares" | condition |
| `in_ausuebung_des_dienstes` | „das in Ausübung des Dienstes eingetreten ist" | condition |

The element `koerperschaden` is the trigger: without a bodily-injury event the definition is not engaged (Silent). The four other elements are the cumulative conditions of the definition. All five are Boolean because the slice states no number.

### Verdict rule

- **`Silent`:** `koerperschaden` is false. § 31 Abs. 1 Satz 1 is not engaged.
- **`Holds`:** `koerperschaden` is true and all four further conditions are true.
- **`Negated`:** `koerperschaden` is true and at least one of the other four conditions is false.

### Witnesses

`core.lean`: `silent_witness`, `negated_witness`, `holds_witness`, and `boundary_witness` (the Holds event versus the same event with `in_ausuebung_des_dienstes` false). Structural theorems: `holds_requires_all_elements` and `silent_requires_koerperschaden`.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

### Opposing seats

`seats/beamter.json` (injured person) and `seats/dienstherr.json` (employer authority) each ask one question per element. Both map the same five `core_field`s.

### Scope limits

The cluster does not decide whether a particular activity falls under Abs. 1 Satz 2 or Abs. 2. It takes `in_ausuebung_des_dienstes` as a given Boolean input.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
