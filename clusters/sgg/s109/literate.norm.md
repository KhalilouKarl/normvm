# SGG § 109 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(sgg, § 109, 147774, 148536, f02eacbe11a6ac4ae4b8b1f1546296a874552426091276c8187677a4462f39a0) -->
```xml-slice
<Content><P>(1) Auf Antrag des Versicherten, des Menschen mit Behinderungen, des Berechtigten nach dem Vierzehnten Buch Sozialgesetzbuch, des Berechtigten nach dem Soldatenentschädigungsgesetz oder Hinterbliebenen muß ein bestimmter Arzt gutachtlich gehört werden. Die Anhörung kann davon abhängig gemacht werden, daß der Antragsteller die Kosten vorschießt und vorbehaltlich einer anderen Entscheidung des Gerichts endgültig trägt.</P><P>(2) Das Gericht kann einen Antrag ablehnen, wenn durch die Zulassung die Erledigung des Rechtsstreits verzögert werden würde und der Antrag nach der freien Überzeugung des Gerichts in der Absicht, das Verfahren zu verschleppen, oder aus grober Nachlässigkeit nicht früher vorgebracht worden ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **Abs. 1 Satz 1** only. Abs. 1 Satz 2 (Kostenvorschuss) and Abs. 2 (Ablehnung des Antrags) are out of scope and are not modelled.

### Element mapping (Abs. 1 Satz 1)

| Element id | Words of the slice | Kind |
|---|---|---|
| `auf_antrag` (trigger, E1) | „Auf Antrag“ | BOOL |
| `antragsteller_kreis` (E2) | „des Versicherten, des Menschen mit Behinderungen, des Berechtigten nach dem Vierzehnten Buch Sozialgesetzbuch, des Berechtigten nach dem Soldatenentschädigungsgesetz oder Hinterbliebenen“ | BOOL |
| `antrag_benennt_arzt` (E3) | „ein bestimmter Arzt“ | BOOL |

Interpretation flag: E3 reads „ein bestimmter Arzt“ as requiring that the application designates one specific doctor. The slice does not state how the doctor is designated, so this reading is a modelling choice and is open to dispute.

Consequence („muß ein bestimmter Arzt gutachtlich gehört werden“) is not an element. It is what `Holds` already means.

### Verdict rule

- **Silent:** `auf_antrag` is false. No application, so Abs. 1 is not engaged.
- **Holds:** `auf_antrag`, `antragsteller_kreis` and `antrag_benennt_arzt` all hold.
- **Negated:** `auf_antrag` holds but `antragsteller_kreis` or `antrag_benennt_arzt` fails.

### Witnesses (`core.lean`)

- `silent_witness`: no application.
- `negated_witness`: listed applicant, application without a named doctor.
- `holds_witness`: listed applicant, application naming a doctor.
- `boundary_witness`: the Holds and Negated witnesses differ in exactly one element (`antrag_benennt_arzt`), and that one change moves the verdict from Negated to Holds.
- `holds_requires_all_elements`, `silent_requires_no_application`: general lemmas.

No integer element is used, because the slice states no numeric threshold.

### Scope limits

- Only Abs. 1 Satz 1 is formalized. Abs. 1 Satz 2 (advance payment of costs) and Abs. 2 (court may refuse an application) are out of scope.
- The verdict does not decide whether a particular doctor is suitable, whether the hearing is granted, or whether costs are borne by the applicant.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
