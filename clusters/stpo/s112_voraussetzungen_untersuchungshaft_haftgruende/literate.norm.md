# StPO § 112 — Voraussetzungen der Untersuchungshaft; Haftgründe

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stpo, § 112, 397287, 399296, c2ee21be59fb0cabc9570e8f5577fa1a105acce6b59e7689a4bb5e324ea393f9) -->
```xml-slice
<Content><P>(1) Die Untersuchungshaft darf gegen den Beschuldigten angeordnet werden, wenn er der Tat dringend verdächtig ist und ein Haftgrund besteht. Sie darf nicht angeordnet werden, wenn sie zu der Bedeutung der Sache und der zu erwartenden Strafe oder Maßregel der Besserung und Sicherung außer Verhältnis steht.</P><P>(2) Ein Haftgrund besteht, wenn auf Grund bestimmter Tatsachen <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">festgestellt wird, daß der Beschuldigte flüchtig ist oder sich verborgen hält,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">bei Würdigung der Umstände des Einzelfalles die Gefahr besteht, daß der Beschuldigte sich dem Strafverfahren entziehen werde (Fluchtgefahr), oder</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">das Verhalten des Beschuldigten den dringenden Verdacht begründet, er werde<DL Font="normal" Type="arabic"><DT>a)</DT><DD Font="normal"><LA Size="normal">Beweismittel vernichten, verändern, beiseite schaffen, unterdrücken oder fälschen oder</LA></DD><DT>b)</DT><DD Font="normal"><LA Size="normal">auf Mitbeschuldigte, Zeugen oder Sachverständige in unlauterer Weise einwirken oder</LA></DD><DT>c)</DT><DD Font="normal"><LA Size="normal">andere zu solchem Verhalten veranlassen,</LA></DD></DL></LA><LA Size="normal">und wenn deshalb die Gefahr droht, daß die Ermittlung der Wahrheit erschwert werde (Verdunkelungsgefahr).</LA></DD></DL></P><P>(3) Gegen den Beschuldigten, der einer Straftat nach § 6 Absatz 1 Nummer 1 oder § 13 Absatz 1 des Völkerstrafgesetzbuches oder § 129a Abs. 1 oder Abs. 2, auch in Verbindung mit § 129b Abs. 1, oder nach den §§ 176c, 176d, 211, 212, 226, 306b oder 306c des Strafgesetzbuches oder, soweit durch die Tat Leib oder Leben eines anderen gefährdet worden ist, nach § 308 Absatz 1 bis 4 des Strafgesetzbuches dringend verdächtig ist, darf die Untersuchungshaft auch angeordnet werden, wenn ein Haftgrund nach Absatz 2 nicht besteht.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 112 Abs. 1 Satz 1 und Satz 2**. The other subsections are out of scope: Abs. 2 (the individual Haftgründe Nr. 1 to 3) is carried as the single element `detention_ground`, and Abs. 3 (the alternative route without a Haftgrund for listed offences) is not modelled.

| Element id | Statutory words (verbatim slice) | Kind | Role |
|---|---|---|---|
| `against_suspect` | „die Untersuchungshaft darf gegen den Beschuldigten angeordnet werden“ | BOOL | trigger |
| `urgent_suspicion` | „wenn er der Tat dringend verdächtig ist“ | BOOL | condition |
| `detention_ground` | „und ein Haftgrund besteht“ | BOOL | condition |
| `disproportionate` | „Sie darf nicht angeordnet werden, wenn sie zu der Bedeutung der Sache und der zu erwartenden Strafe oder Maßregel der Besserung und Sicherung außer Verhältnis steht“ | BOOL | condition (negative: its truth blocks Holds) |

The trigger is the element that engages the norm at all. Without a proceeding against a Beschuldigter, the verdict is Silent.

## Verdict rule

- `Silent`: `against_suspect` is false. § 112 is not engaged.
- `Holds`: `against_suspect` is true, `urgent_suspicion` is true, `detention_ground` is true, and `disproportionate` is false.
- `Negated`: `against_suspect` is true and the `holds` combination fails.

The consequence (that detention may be ordered) is not an element. `Holds` means the condition set of Abs. 1 is met.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: Holds versus Negated, differing only in `detention_ground`.
- `holds_requires_all_elements` and `silent_requires_no_suspect` as structural lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

`tests/mirror_cases.json` holds seven vectors: the Holds vector, one isolated flip per element from it (`urgent_suspicion`, `detention_ground`, `disproportionate` give Negated; `against_suspect` gives Silent), a further Negated vector with two conditions absent, and an all-absent Silent vector.

## Opposing seats

`seats/staatsanwaltschaft.json` and `seats/beschuldigter.json` map the same four core fields. The `detention_ground` questions list all three alternatives of Abs. 2 Nr. 1 to 3, including Nr. 3 letters a to c.

## Scope and limits

- Only Abs. 1 is decided as a verdict. The Haftgründe of Abs. 2 are not decomposed into separate elements.
- Abs. 3 is not modelled.
- Proportionality (`disproportionate`) is taken as a Boolean input. The text gives no numeric threshold.
- Procedural requirements outside § 112 (for example the judicial order itself) are not modelled.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
