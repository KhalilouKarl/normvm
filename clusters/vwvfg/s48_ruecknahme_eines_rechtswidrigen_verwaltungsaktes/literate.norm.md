# VwVfG § 48 — Rücknahme eines rechtswidrigen Verwaltungsaktes

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 48, 127317, 130327, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Ein rechtswidriger Verwaltungsakt kann, auch nachdem er unanfechtbar geworden ist, ganz oder teilweise mit Wirkung für die Zukunft oder für die Vergangenheit zurückgenommen werden. Ein Verwaltungsakt, der ein Recht oder einen rechtlich erheblichen Vorteil begründet oder bestätigt hat (begünstigender Verwaltungsakt), darf nur unter den Einschränkungen der Absätze 2 bis 4 zurückgenommen werden.</P><P>(2) Ein rechtswidriger Verwaltungsakt, der eine einmalige oder laufende Geldleistung oder teilbare Sachleistung gewährt oder hierfür Voraussetzung ist, darf nicht zurückgenommen werden, soweit der Begünstigte auf den Bestand des Verwaltungsaktes vertraut hat und sein Vertrauen unter Abwägung mit dem öffentlichen Interesse an einer Rücknahme schutzwürdig ist. Das Vertrauen ist in der Regel schutzwürdig, wenn der Begünstigte gewährte Leistungen verbraucht oder eine Vermögensdisposition getroffen hat, die er nicht mehr oder nur unter unzumutbaren Nachteilen rückgängig machen kann. Auf Vertrauen kann sich der Begünstigte nicht berufen, wenn er <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">den Verwaltungsakt durch arglistige Täuschung, Drohung oder Bestechung erwirkt hat;</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">den Verwaltungsakt durch Angaben erwirkt hat, die in wesentlicher Beziehung unrichtig oder unvollständig waren;</LA></DD> <DT>3.</DT><DD Font="normal"><LA Size="normal">die Rechtswidrigkeit des Verwaltungsaktes kannte oder infolge grober Fahrlässigkeit nicht kannte.</LA></DD> </DL>In den Fällen des Satzes 3 wird der Verwaltungsakt in der Regel mit Wirkung für die Vergangenheit zurückgenommen.</P><P>(3) Wird ein rechtswidriger Verwaltungsakt, der nicht unter Absatz 2 fällt, zurückgenommen, so hat die Behörde dem Betroffenen auf Antrag den Vermögensnachteil auszugleichen, den dieser dadurch erleidet, dass er auf den Bestand des Verwaltungsaktes vertraut hat, soweit sein Vertrauen unter Abwägung mit dem öffentlichen Interesse schutzwürdig ist. Absatz 2 Satz 3 ist anzuwenden. Der Vermögensnachteil ist jedoch nicht über den Betrag des Interesses hinaus zu ersetzen, das der Betroffene an dem Bestand des Verwaltungsaktes hat. Der auszugleichende Vermögensnachteil wird durch die Behörde festgesetzt. Der Anspruch kann nur innerhalb eines Jahres geltend gemacht werden; die Frist beginnt, sobald die Behörde den Betroffenen auf sie hingewiesen hat.</P><P>(4) Erhält die Behörde von Tatsachen Kenntnis, welche die Rücknahme eines rechtswidrigen Verwaltungsaktes rechtfertigen, so ist die Rücknahme nur innerhalb eines Jahres seit dem Zeitpunkt der Kenntnisnahme zulässig. Dies gilt nicht im Falle des Absatzes 2 Satz 3 Nr. 1.</P><P>(5) Über die Rücknahme entscheidet nach Unanfechtbarkeit des Verwaltungsaktes die nach § 3 zuständige Behörde; dies gilt auch dann, wenn der zurückzunehmende Verwaltungsakt von einer anderen Behörde erlassen worden ist.</P></Content>
```

## Modelled subsection

Modelled: **§ 48 Abs. 4 Satz 1 und 2**. The one-year limit on withdrawal after the authority learns the facts, and the exception in Satz 2 for the case of Abs. 2 Satz 3 Nr. 1.

Out of scope: Abs. 1 (general permission to withdraw), Abs. 2 (protection of trust for money and divisible benefits), Abs. 3 (compensation claim), Abs. 5 (competent authority). Those subsections are not modelled in this cluster.

## Tatbestand → elements

| Element id | Kind | Statutory words (Abs. 4) | Role |
|---|---|---|---|
| `knowledge_of_withdrawal_facts` | BOOL | „Erhält die Behörde von Tatsachen Kenntnis, welche die Rücknahme eines rechtswidrigen Verwaltungsaktes rechtfertigen" (Satz 1) | trigger (E1) |
| `within_one_year_of_knowledge` | BOOL | „nur innerhalb eines Jahres seit dem Zeitpunkt der Kenntnisnahme zulässig" (Satz 1) | E2 |
| `obtained_by_fraud_threat_or_bribery` | BOOL | „Dies gilt nicht im Falle des Absatzes 2 Satz 3 Nr. 1", which refers to „den Verwaltungsakt durch arglistige Täuschung, Drohung oder Bestechung erwirkt hat" (Abs. 2 Satz 3 Nr. 1) | E3 (exception) |

A period in years is modelled as a BOOL („innerhalb eines Jahres"), not as an integer.

## Verdict rule

- **`Silent`:** E1 is false. The authority has no knowledge of facts that justify withdrawal, so Abs. 4 is not engaged.
- **`Holds`:** E1 is true and (E2 or E3) is true. Withdrawal is permitted under Abs. 4 Satz 1 and Satz 2.
- **`Negated`:** E1 is true and both E2 and E3 are false. The one-year limit has passed and the fraud exception does not apply.

Lean: `section48Verdict` in `core.lean`. `evalVerdict` in `export.lean` has the same three-way rule.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `holds_witness`, `negated_witness`, `silent_witness`: non-empty witnesses, decided by kernel evaluation.
- `boundary_witness`: E2 flips from true (Holds) to false (Negated) with E1 true and E3 false.
- `holds_requires_knowledge_and_time_or_fraud` and `silent_requires_no_knowledge` as general lemmas.

`export.lean`: `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats

`seats/behoerde.json` (withdrawing authority) and `seats/adressat.json` (addressee) each map the three core fields. Element E3 covers all three alternatives named in Abs. 2 Satz 3 Nr. 1: arglistige Täuschung, Drohung and Bestechung.

`tests/mirror_cases.json` holds seven input vectors, all distinct. E1 and E2 and E3 each have an isolated flip from a Holds vector. E2 and E3 flip to the same vector, so that vector is one shared case.

## Scope and limits

- The cluster does not decide whether the act is unlawful (rechtswidrig). The object of E1 is taken as given.
- The cluster does not model the time of knowledge (Zeitpunkt der Kenntnisnahme) as a date. It takes the timing as the BOOL E2.
- The cluster does not model Abs. 1 Satz 2, which refers to the limits of Abs. 2 to 4 for begünstigende Verwaltungsakte. Only Abs. 4 is evaluated.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
