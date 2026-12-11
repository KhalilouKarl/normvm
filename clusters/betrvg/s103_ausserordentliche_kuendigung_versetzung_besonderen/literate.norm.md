# BetrVG § 103 — Außerordentliche Kündigung und Versetzung in besonderen Fällen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(betrvg, § 103, 183423, 184617, 5fdf7c393c9a7b7dc2c1bd21580c760d18e795c2134b1b179d098c80f017e43a) -->
```xml-slice
<Content><P>(1) Die außerordentliche Kündigung von Mitgliedern des Betriebsrats, der Jugend- und Auszubildendenvertretung, der Bordvertretung und des Seebetriebsrats, des Wahlvorstands sowie von Wahlbewerbern bedarf der Zustimmung des Betriebsrats.</P><P>(2) Verweigert der Betriebsrat seine Zustimmung, so kann das Arbeitsgericht sie auf Antrag des Arbeitgebers ersetzen, wenn die außerordentliche Kündigung unter Berücksichtigung aller Umstände gerechtfertigt ist. In dem Verfahren vor dem Arbeitsgericht ist der betroffene Arbeitnehmer Beteiligter.</P><P>(2a) Absatz 2 gilt entsprechend, wenn im Betrieb kein Betriebsrat besteht.</P><P>(3) Die Versetzung der in Absatz 1 genannten Personen, die zu einem Verlust des Amtes oder der Wählbarkeit führen würde, bedarf der Zustimmung des Betriebsrats; dies gilt nicht, wenn der betroffene Arbeitnehmer mit der Versetzung einverstanden ist. Absatz 2 gilt entsprechend mit der Maßgabe, dass das Arbeitsgericht die Zustimmung zu der Versetzung ersetzen kann, wenn diese auch unter Berücksichtigung der betriebsverfassungsrechtlichen Stellung des betroffenen Arbeitnehmers aus dringenden betrieblichen Gründen notwendig ist.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **Absatz 3** (Versetzung der in Absatz 1 genannten Personen). Absatz 1 (außerordentliche Kündigung), Absatz 2 and Absatz 2a (Ersetzung der Zustimmung durch das Arbeitsgericht) are out of scope for this cluster. The Absatz 2 reference in Absatz 3 Satz 2 (Ersetzung bei dringenden betrieblichen Gründen) is not modelled.

| Element (`id`) | Kind | Words of the slice (Absatz 3) |
|---|---|---|
| `versetzung` (trigger) | BOOL | "Die Versetzung" |
| `protected_person` | BOOL | "der in Absatz 1 genannten Personen" |
| `verlust_amt_oder_waehlbarkeit` | BOOL | "die zu einem Verlust des Amtes oder der Wählbarkeit führen würde" |
| `einverstanden` | BOOL | "dies gilt nicht, wenn der betroffene Arbeitnehmer mit der Versetzung einverstanden ist" |

The consent requirement ("bedarf der Zustimmung des Betriebsrats") is the legal consequence and is not an element. `holds` means that this consequence applies.

## Verdict rule

- `trigger`: `versetzung`. If false, the verdict is **Silent** (§ 103 Abs. 3 is not engaged).
- `holds`: `protected_person` AND `verlust_amt_oder_waehlbarkeit` AND NOT `einverstanden`. If all hold, the verdict is **Holds**.
- Otherwise the verdict is **Negated**.

The element `einverstanden` is the exception clause ("dies gilt nicht, wenn ...") in the first sentence of Absatz 3. It is encoded as a negated condition in `holds`.

## Witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no transfer ordered.
- `negated_witness`: transfer of a protected person where the employee agreed.
- `holds_witness`: transfer of a protected person causing loss of office, without agreement.
- `boundary_witness`: flipping only `einverstanden` moves the verdict from Holds to Negated.
- `holds_requires_all_elements` and `silent_requires_no_transfer` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds seven vectors: the Holds base vector, one isolated flip per element (`einverstanden`, `versetzung`, `protected_person`, `verlust_amt_oder_waehlbarkeit`), and two further distinct vectors (all false; trigger only).

## Opposing seats

`seats/arbeitgeber.json` (anordnende Stelle) and `seats/arbeitnehmer.json` (betroffener Arbeitnehmer) project onto the same four core fields. The protected-person question lists all six groups named in Absatz 1 (Betriebsrat, Jugend- und Auszubildendenvertretung, Bordvertretung, Seebetriebsrat, Wahlvorstand, Wahlbewerber).

## Scope limits

Only Absatz 3 is modelled. The Absatz 1 consent requirement for ordinary extraordinary dismissals and the Absatz 2 court substitution procedure are not elements of this cluster. The statutory notion of "Verlust des Amtes oder der Wählbarkeit" is taken as a Boolean input and is not decided here.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
