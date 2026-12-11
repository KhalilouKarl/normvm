# IfSG § 45 — Ausnahmen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(ifsg, § 45, 338131, 341057, adf805a010ea86340579dda84192645c4c2253ab17bfb619dc59cdbaa74ddad5) -->
```xml-slice
<Content><P>(1) Einer Erlaubnis nach § 44 bedürfen nicht Personen, die zur selbständigen Ausübung des Berufs als Arzt, Zahnarzt oder Tierarzt berechtigt sind, für mikrobiologische Untersuchungen zur orientierenden medizinischen und veterinärmedizinischen Diagnostik mittels solcher kultureller Verfahren, die auf die primäre Anzucht und nachfolgender Subkultur zum Zwecke der Resistenzbestimmung beschränkt sind und bei denen die angewendeten Methoden nicht auf den spezifischen Nachweis meldepflichtiger Krankheitserreger gerichtet sind, soweit die Untersuchungen für die unmittelbare Behandlung der eigenen Patienten für die eigene Praxis durchgeführt werden.</P><P>(2) Eine Erlaubnis nach § 44 ist nicht erforderlich für <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">Sterilitätsprüfungen, Bestimmung der Koloniezahl und sonstige Arbeiten zur mikrobiologischen Qualitätssicherung bei der Herstellung, Prüfung und der Überwachung des Verkehrs mit<DL Font="normal" Type="arabic"><DT>a)</DT><DD Font="normal"><LA Size="normal">Arzneimitteln,</LA></DD><DT>b)</DT><DD Font="normal"><LA Size="normal">Tierarzneimitteln,</LA></DD><DT>c)</DT><DD Font="normal"><LA Size="normal">Medizinprodukten,</LA></DD></DL></LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">Sterilitätsprüfungen, Bestimmung der Koloniezahl und sonstige Arbeiten zur mikrobiologischen Qualitätssicherung, soweit diese nicht dem spezifischen Nachweis von Krankheitserregern dienen und dazu Verfahrensschritte zur gezielten Anreicherung oder gezielten Vermehrung von Krankheitserregern beinhalten,</LA></DD><DT>3.</DT><DD Font="normal"><LA>Sterilitätsprüfungen, Bestimmung der Koloniezahl und sonstige Arbeiten zur mikrobiologischen Qualitätssicherung, wenn <DL Type="alpha"><DT>a)</DT><DD Font="normal"><LA>diese durch die in Absatz 1 bezeichneten Personen durchgeführt werden,</LA></DD><DT>b)</DT><DD Font="normal"><LA>der Qualitätssicherung von mikrobiologischen Untersuchungen nach Absatz 1 dienen und</LA></DD><DT>c)</DT><DD Font="normal"><LA>von der jeweiligen Berufskammer vorgesehen sind.</LA></DD></DL></LA></DD></DL></P><P>(3) Die zuständige Behörde hat Personen für sonstige Arbeiten zur mikrobiologischen Qualitätssicherung, die auf die primäre Anzucht auf Selektivmedien beschränkt sind, von der Erlaubnispflicht nach § 44 freizustellen, wenn die Personen im Rahmen einer mindestens zweijährigen Tätigkeit auf dem Gebiet der mikrobiologischen Qualitätssicherung oder im Rahmen einer staatlich geregelten Ausbildung die zur Ausübung der beabsichtigten Tätigkeiten erforderliche Sachkunde erworben haben.</P><P>(4) Die zuständige Behörde hat Tätigkeiten im Sinne der Absätze 1, 2 und 3 zu untersagen, wenn eine Person, die die Arbeiten ausführt, sich bezüglich der erlaubnisfreien Tätigkeiten nach den Absätzen 1, 2 oder 3 als unzuverlässig erwiesen hat.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 45 Abs. 1** (Personen, die für bestimmte mikrobiologische Untersuchungen keiner Erlaubnis nach § 44 bedürfen). Out of scope: Abs. 2 (list of exempt quality-assurance activities), Abs. 3 (release by the competent authority for selective-media work after two years of activity or a state-regulated training), Abs. 4 (prohibition by the competent authority for unreliability). The purpose clauses `zur orientierenden medizinischen und veterinärmedizinischen Diagnostik` and `zum Zwecke der Resistenzbestimmung` describe the purpose of the examinations and are not modelled as elements.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `microbiological_culture_examination` (trigger) | BOOL | `mikrobiologische Untersuchungen` … `mittels solcher kultureller Verfahren, die auf die primäre Anzucht und nachfolgender Subkultur` … `beschränkt sind und bei denen die angewendeten Methoden nicht auf den spezifischen Nachweis meldepflichtiger Krankheitserreger gerichtet sind` | `microbiologicalCultureExamination` |
| `profession_physician_dentist_vet` | BOOL | `die zur selbständigen Ausübung des Berufs als Arzt, Zahnarzt oder Tierarzt berechtigt sind` | `professionPhysicianDentistVet` |
| `own_patients_own_practice` | BOOL | `soweit die Untersuchungen für die unmittelbare Behandlung der eigenen Patienten für die eigene Praxis durchgeführt werden` | `ownPatientsOwnPractice` |

No element is an integer: the slice states no amount, period or count for this subsection. The exemption itself (`Einer Erlaubnis nach § 44 bedürfen nicht`) is the consequence and is not an input element. `Holds` means that the exemption from the licence requirement applies.

## Verdict rule

- **`Holds`:** the trigger holds, the person is entitled as physician, dentist or veterinarian, and the examinations are carried out for own patients in own practice (`holds` = `all` of the three elements).
- **`Negated`:** the trigger holds but the person's entitlement or the own-patients scope is absent. Example: `Negated` with the own-patients condition absent (`factsNoOwnPatients`).
- **`Silent`:** the trigger fails. The examination is not a restricted culture examination, so § 45 Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.IfsgS45`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same examination with all conditions met, `Holds`, versus the same examination without own-patients scope, `Negated`. Only `own_patients_own_practice` differs.
- `holds_requires_all_elements`: `Holds` forces the trigger and both conditions.
- `silent_requires_no_examination`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/untersuchende_person.json` (Untersuchende Person) and `seats/zustaendige_behoerde.json` (Zuständige Behörde). `tests/mirror_cases.json` holds six cases: `Holds`, `Negated` (entitlement absent), `Negated` (own-patients scope absent), `Negated` (both absent), `Silent` (trigger absent), and `Silent` (nothing present). The isolated flips from the `Holds` vector are the entitlement flip (`Negated`), the own-patients flip (`Negated`) and the trigger flip (`Silent`).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model the licence regime of § 44, the professional-law status of physicians, dentists or veterinarians, or the reliability review under Abs. 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
