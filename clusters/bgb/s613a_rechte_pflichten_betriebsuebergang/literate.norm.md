# BGB § 613a — Rechte und Pflichten bei Betriebsübergang

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(bgb, § 613a, 929167, 932117, a23b44376676f54567a3e219d5c188b3fdcb7b5acc1408a43cdfcff4a7fe503c) -->
```xml-slice
<Content><P>(1) Geht ein Betrieb oder Betriebsteil durch Rechtsgeschäft auf einen anderen Inhaber über, so tritt dieser in die Rechte und Pflichten aus den im Zeitpunkt des Übergangs bestehenden Arbeitsverhältnissen ein. Sind diese Rechte und Pflichten durch Rechtsnormen eines Tarifvertrags oder durch eine Betriebsvereinbarung geregelt, so werden sie Inhalt des Arbeitsverhältnisses zwischen dem neuen Inhaber und dem Arbeitnehmer und dürfen nicht vor Ablauf eines Jahres nach dem Zeitpunkt des Übergangs zum Nachteil des Arbeitnehmers geändert werden. Satz 2 gilt nicht, wenn die Rechte und Pflichten bei dem neuen Inhaber durch Rechtsnormen eines anderen Tarifvertrags oder durch eine andere Betriebsvereinbarung geregelt werden. Vor Ablauf der Frist nach Satz 2 können die Rechte und Pflichten geändert werden, wenn der Tarifvertrag oder die Betriebsvereinbarung nicht mehr gilt oder bei fehlender beiderseitiger Tarifgebundenheit im Geltungsbereich eines anderen Tarifvertrags dessen Anwendung zwischen dem neuen Inhaber und dem Arbeitnehmer vereinbart wird.</P><P>(2) Der bisherige Arbeitgeber haftet neben dem neuen Inhaber für Verpflichtungen nach Absatz 1, soweit sie vor dem Zeitpunkt des Übergangs entstanden sind und vor Ablauf von einem Jahr nach diesem Zeitpunkt fällig werden, als Gesamtschuldner. Werden solche Verpflichtungen nach dem Zeitpunkt des Übergangs fällig, so haftet der bisherige Arbeitgeber für sie jedoch nur in dem Umfang, der dem im Zeitpunkt des Übergangs abgelaufenen Teil ihres Bemessungszeitraums entspricht.</P><P>(3) Absatz 2 gilt nicht, wenn eine juristische Person oder eine Personenhandelsgesellschaft durch Umwandlung erlischt.</P><P>(4) Die Kündigung des Arbeitsverhältnisses eines Arbeitnehmers durch den bisherigen Arbeitgeber oder durch den neuen Inhaber wegen des Übergangs eines Betriebs oder eines Betriebsteils ist unwirksam. Das Recht zur Kündigung des Arbeitsverhältnisses aus anderen Gründen bleibt unberührt.</P><P>(5) Der bisherige Arbeitgeber oder der neue Inhaber hat die von einem Übergang betroffenen Arbeitnehmer vor dem Übergang in Textform zu unterrichten über: <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">den Zeitpunkt oder den geplanten Zeitpunkt des Übergangs,</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">den Grund für den Übergang,</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">die rechtlichen, wirtschaftlichen und sozialen Folgen des Übergangs für die Arbeitnehmer und</LA></DD> <DT>4.</DT><DD Font="normal"><LA Size="normal">die hinsichtlich der Arbeitnehmer in Aussicht genommenen Maßnahmen.</LA></DD> </DL> </P><P>(6) Der Arbeitnehmer kann dem Übergang des Arbeitsverhältnisses innerhalb eines Monats nach Zugang der Unterrichtung nach Absatz 5 schriftlich widersprechen. Der Widerspruch kann gegenüber dem bisherigen Arbeitgeber oder dem neuen Inhaber erklärt werden.</P></Content>
```

## Tatbestand → elements

### Modelled subsection

This cluster models **§ 613a Abs. 4 Satz 1** only (the sentence that declares a termination "wegen des Übergangs eines Betriebs oder eines Betriebsteils" unwirksam). Abs. 1, 2, 3, 5 and 6 of the verbatim slice are out of scope and are not modelled.

### Element mapping (Abs. 4 Satz 1)

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `kuendigung_erklaert` | BOOL | "Die Kündigung des Arbeitsverhältnisses eines Arbeitnehmers" | trigger (E1) |
| `durch_uebergangsbeteiligten` | BOOL | "durch den bisherigen Arbeitgeber oder durch den neuen Inhaber" | E2 |
| `wegen_uebergang` | BOOL | "wegen des Übergangs eines Betriebs oder eines Betriebsteils" | E3 |

The consequence words "ist unwirksam" are not an element. They are what `Holds` expresses.

### Verdict rule

- **`Silent`:** `kuendigung_erklaert` is false. No termination is declared, so Abs. 4 is not engaged (trigger).
- **`Holds`:** `kuendigung_erklaert`, `durch_uebergangsbeteiligten` and `wegen_uebergang` all hold. The consequence "unwirksam" applies.
- **`Negated`:** a termination is declared but at least one of E2 or E3 fails. Example: a termination for a reason other than the transfer (E3 fails).

The integer kinds are not used: the Abs. 4 Satz 1 text states no number.

### Verified witnesses

`core.lean`: `silent_witness`, `negated_witness` and `holds_witness` (decided by kernel evaluation). `boundary_witness` shows that flipping `wegen_uebergang` from false to true turns `Negated` into `Holds`, with the other two elements unchanged. `holds_requires_all_elements` is a structural theorem.

`export.lean`: `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

### Opposing seats

`seats/arbeitgeber.json` (previous employer or new owner) and `seats/arbeitnehmer.json` (employee) map the same three core fields under different wording. `tests/mirror_cases.json` holds six fixtures covering Holds, Negated and Silent and the boundary of each element.

### Scope limits

- Abs. 4 Satz 2 ("Das Recht zur Kündigung des Arbeitsverhältnisses aus anderen Gründen bleibt unberührt") is not an element. A termination for another reason is represented by `wegen_uebergang` = false, which gives `Negated`. The verdict does not say whether such a termination is effective under other rules.
- Abs. 1 (transfer of rights and obligations), Abs. 2 (liability of the previous employer), Abs. 3, Abs. 5 (information in text form) and Abs. 6 (objection within one month) are out of scope.
- The verdict is a formal test on Boolean inputs. It does not establish whether a transfer under § 613a occurred or whether the stated reason is the real one.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
