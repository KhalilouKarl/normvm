# VwVfG § 3a — Elektronische Kommunikation

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 3a, 37421, 40982, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Die Übermittlung elektronischer Dokumente ist zulässig, soweit der Empfänger hierfür einen Zugang eröffnet.</P><P>(2) Eine durch Rechtsvorschrift angeordnete Schriftform kann, soweit nicht durch Rechtsvorschrift etwas anderes bestimmt ist, durch die elektronische Form ersetzt werden. Der elektronischen Form genügt ein elektronisches Dokument, das mit einer qualifizierten elektronischen Signatur versehen ist. Die Signierung mit einem Pseudonym, das die Identifizierung der Person des Signaturschlüsselinhabers nicht unmittelbar durch die Behörde ermöglicht, ist nicht zulässig.</P><P>(3) Die Schriftform kann auch ersetzt werden <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">durch unmittelbare Abgabe der Erklärung in einem elektronischen Formular, das von der Behörde in einem Eingabegerät oder über öffentlich zugängliche Netze zur Verfügung gestellt wird; bei einer Eingabe über öffentlich zugängliche Netze muss ein elektronischer Identitätsnachweis nach § 18 des Personalausweisgesetzes, nach § 12 des eID-Karte-Gesetzes oder nach § 78 Absatz 5 des Aufenthaltsgesetzes erfolgen;</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">durch Übermittlung einer von dem Erklärenden elektronisch signierten Erklärung an die Behörde <DL Font="normal" Type="alpha"><DT>a)</DT><DD Font="normal"><LA Size="normal">aus einem besonderen elektronischen Anwaltspostfach nach den §§ 31a und 31b der Bundesrechtsanwaltsordnung oder aus einem entsprechenden, auf gesetzlicher Grundlage errichteten elektronischen Postfach;</LA></DD><DT>b)</DT><DD Font="normal"><LA Size="normal">aus einem elektronischen Postfach einer Behörde oder einer juristischen Person des öffentlichen Rechts, das nach Durchführung eines Identifizierungsverfahrens nach den Regelungen der auf Grund des § 130a Absatz 2 Satz 2 der Zivilprozessordnung erlassenen Rechtsverordnung eingerichtet wurde;</LA></DD><DT>c)</DT><DD Font="normal"><LA Size="normal">aus einem elektronischen Postfach einer natürlichen oder juristischen Person oder einer sonstigen Vereinigung, das nach Durchführung eines Identifizierungsverfahrens nach den Regelungen der auf Grund des § 130a Absatz 2 Satz 2 der Zivilprozessordnung erlassenen Rechtsverordnung eingerichtet wurde;</LA></DD><DT>d)</DT><DD Font="normal"><LA Size="normal">(weggefallen)</LA></DD></DL></LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">bei elektronischen Verwaltungsakten oder sonstigen elektronischen Dokumenten der Behörde, indem diese mit dem qualifizierten elektronischen Siegel der Behörde versehen werden.</LA></DD></DL></P><P>(4) Ist ein der Behörde übermitteltes elektronisches Dokument für sie zur Bearbeitung nicht geeignet, teilt sie dies dem Absender unter Angabe der für sie geltenden technischen Rahmenbedingungen unverzüglich mit. Macht ein Empfänger geltend, er könne das von der Behörde übermittelte elektronische Dokument nicht bearbeiten, hat sie es ihm erneut in einem geeigneten elektronischen Format oder als Schriftstück zu übermitteln.</P><P>(5) Ermöglicht die Behörde die unmittelbare Abgabe einer Erklärung in einem elektronischen Formular, das von der Behörde in einem Eingabegerät oder über öffentlich zugängliche Netze zur Verfügung gestellt wird, so hat sie dem Erklärenden vor Abgabe der Erklärung Gelegenheit zu geben, die gesamte Erklärung auf Vollständigkeit und Richtigkeit zu prüfen. Nach der Abgabe ist dem Erklärenden eine Kopie der Erklärung zur Verfügung zu stellen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 3a Abs. 2** (Ersetzung der durch Rechtsvorschrift angeordneten Schriftform durch die elektronische Form). Sentence 1 carries the rule and its exception (`soweit nicht durch Rechtsvorschrift etwas anderes bestimmt ist`). Sentence 2 defines the electronic form by a qualifizierte elektronische Signatur. Sentence 3 excludes a signature with a pseudonym that does not allow the authority to identify the person directly.

Out of scope: Abs. 1 (Zulässigkeit der Übermittlung, a single condition `soweit der Empfänger hierfür einen Zugang eröffnet`), Abs. 3 (alternative forms: Formular, Anwaltspostfach and other Postfächer, qualifiziertes elektronisches Siegel), Abs. 4 (unsuitable documents) and Abs. 5 (Formular Vollständigkeitsprüfung and copy). Abs. 3 is a list of further alternatives to the written form, and modelling it would require a second rule with its own element set.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `written_form_required` (trigger) | BOOL | `Eine durch Rechtsvorschrift angeordnete Schriftform` (Abs. 2 Satz 1) | `writtenFormRequired` |
| `other_rule_determined` | BOOL | `soweit nicht durch Rechtsvorschrift etwas anderes bestimmt ist` (Abs. 2 Satz 1) | `otherRuleDetermined` |
| `qes_signed` | BOOL | `Der elektronischen Form genügt ein elektronisches Dokument, das mit einer qualifizierten elektronischen Signatur versehen ist.` (Abs. 2 Satz 2) | `qesSigned` |
| `pseudonym_signature` | BOOL | `Die Signierung mit einem Pseudonym, das die Identifizierung der Person des Signaturschlüsselinhabers nicht unmittelbar durch die Behörde ermöglicht` (Abs. 2 Satz 3) | `pseudonymSignature` |

No element is an integer: the subsection states no amount, period or count. The consequence (`kann ... durch die elektronische Form ersetzt werden`, `ist nicht zulässig`) is not an input element. `Holds` means that the conditions of Abs. 2 are met.

## Verdict rule

- **`Holds`:** the trigger holds, `other_rule_determined` does not hold, `qes_signed` holds and `pseudonym_signature` does not hold (`holds` = `all` of the trigger, `not` of the other-rule element, `qes_signed`, and `not` of the pseudonym element).
- **`Negated`:** the trigger holds but the other-rule element holds, the qualified signature is absent, or the pseudonym element holds. Example: `Negated` with the qualified signature absent (`factsNoQes`).
- **`Silent`:** the trigger fails. No written form is ordered by Rechtsvorschrift, so Abs. 2 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwvfgS3a`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same document with a qualified electronic signature, `Holds`, versus the same document without it, `Negated`. Only `qes_signed` differs.
- `holds_requires_all_elements`: `Holds` forces every condition and the absence of the other-rule element and of the pseudonym element.
- `silent_requires_no_written_form`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same four core fields: `seats/behoerde.json` (Behörde) and `seats/buerger.json` (Bürgerin oder Bürger). `tests/mirror_cases.json` holds seven cases: `Holds`, `Negated` (multiple failures), `Silent` (no written form, all false), and one isolated flip per element from the `Holds` vector (trigger flip gives `Silent`, the other three give `Negated`).

## Scope and limits

The verdict only states whether the conditions of Abs. 2 are met in the input facts. It does not model whether a document is in fact signed, whether a pseudonym identifies a person for the authority, or which Rechtsvorschrift orders a written form.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
