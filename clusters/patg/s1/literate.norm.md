# PatG § 1 — 

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(patg, § 1, 3480, 4877, c6503f7fea18b652a582c7426a2e6b6d9855e71f9dff07307ec9cb33e5222bae) -->
```xml-slice
<Content><P>(1) Patente werden für Erfindungen auf allen Gebieten der Technik erteilt, sofern sie neu sind, auf einer erfinderischen Tätigkeit beruhen und gewerblich anwendbar sind.</P><P>(2) Patente werden für Erfindungen im Sinne von Absatz 1 auch dann erteilt, wenn sie ein Erzeugnis, das aus biologischem Material besteht oder dieses enthält, oder wenn sie ein Verfahren, mit dem biologisches Material hergestellt oder bearbeitet wird oder bei dem es verwendet wird, zum Gegenstand haben. Biologisches Material, das mit Hilfe eines technischen Verfahrens aus seiner natürlichen Umgebung isoliert oder hergestellt wird, kann auch dann Gegenstand einer Erfindung sein, wenn es in der Natur schon vorhanden war.</P><P>(3) Als Erfindungen im Sinne des Absatzes 1 werden insbesondere nicht angesehen: <DL><DT>1.</DT><DD><LA>Entdeckungen sowie wissenschaftliche Theorien und mathematische Methoden;</LA></DD> <DT>2.</DT><DD><LA>ästhetische Formschöpfungen;</LA></DD> <DT>3.</DT><DD><LA>Pläne, Regeln und Verfahren für gedankliche Tätigkeiten, für Spiele oder für geschäftliche Tätigkeiten sowie Programme für Datenverarbeitungsanlagen;</LA></DD> <DT>4.</DT><DD><LA>die Wiedergabe von Informationen.</LA></DD> </DL> </P><P>(4) Absatz 3 steht der Patentfähigkeit nur insoweit entgegen, als für die genannten Gegenstände oder Tätigkeiten als solche Schutz begehrt wird.</P></Content>
```

## Modelled subsection

This cluster models **§ 1 Abs. 1**: patents are granted for inventions in all fields of technology if they are new, involve an inventive step and are industrially applicable. Abs. 2 to 4 (biological material, excluded subject matter) are left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("Patente werden für Erfindungen auf allen Gebieten der Technik erteilt") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `erfindung_technik` (trigger) | BOOL | "Erfindungen auf allen Gebieten der Technik" | The subject matter is an invention in a field of technology. If false the verdict is `Silent`. Subject matter listed in Abs. 3 claimed as such (Abs. 4) is not an invention; answer false. Biological material (Abs. 2) can be an invention. |
| `neu` | BOOL | "sofern sie neu sind" | The invention is new. |
| `erfinderische_taetigkeit` | BOOL | "auf einer erfinderischen Tätigkeit beruhen" | The invention involves an inventive step. |
| `gewerblich_anwendbar` | BOOL | "gewerblich anwendbar sind" | The invention is industrially applicable. |

## Verdict rule

- **`Silent`:** the trigger `erfindung_technik` is false. The norm is not engaged.
- **`Holds`:** the trigger is true and (`neu` and `erfinderische_taetigkeit` and `gewerblich_anwendbar`) is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `holds_requires_each_condition`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 6 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/anmelder.json` (Applicant) and `seats/patentamt.json` (Patent office) map the same 4 core fields.

## Scope limits

- Only Abs. 1 is modelled; Abs. 2 to 4 are out of scope.
- Procedural grant requirements outside this section are not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
