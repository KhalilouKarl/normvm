# VwVfG § 17 — Vertreter bei gleichförmigen Eingaben

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(vwvfg, § 17, 64686, 66583, 312cfa3f96f6be9af207a875bc0495140f696fadb0615e5076beef5ae5617a9e) -->
```xml-slice
<Content><P>(1) Bei Anträgen und Eingaben, die in einem Verwaltungsverfahren von mehr als 50 Personen auf Unterschriftslisten unterzeichnet oder in Form vervielfältigter gleichlautender Texte eingereicht worden sind (gleichförmige Eingaben), gilt für das Verfahren derjenige Unterzeichner als Vertreter der übrigen Unterzeichner, der darin mit seinem Namen, seinem Beruf und seiner Anschrift als Vertreter bezeichnet ist, soweit er nicht von ihnen als Bevollmächtigter bestellt worden ist. Vertreter kann nur eine natürliche Person sein.</P><P>(2) Die Behörde kann gleichförmige Eingaben, die die Angaben nach Absatz 1 Satz 1 nicht deutlich sichtbar auf jeder mit einer Unterschrift versehenen Seite enthalten oder dem Erfordernis des Absatzes 1 Satz 2 nicht entsprechen, unberücksichtigt lassen. Will die Behörde so verfahren, so hat sie dies durch ortsübliche Bekanntmachung mitzuteilen. Die Behörde kann ferner gleichförmige Eingaben insoweit unberücksichtigt lassen, als Unterzeichner ihren Namen oder ihre Anschrift nicht oder unleserlich angegeben haben.</P><P>(3) Die Vertretungsmacht erlischt, sobald der Vertreter oder der Vertretene dies der Behörde schriftlich erklärt; der Vertreter kann eine solche Erklärung nur hinsichtlich aller Vertretenen abgeben. Gibt der Vertretene eine solche Erklärung ab, so soll er der Behörde zugleich mitteilen, ob er seine Eingabe aufrechterhält und ob er einen Bevollmächtigten bestellt hat.</P><P>(4) Endet die Vertretungsmacht des Vertreters, so kann die Behörde die nicht mehr Vertretenen auffordern, innerhalb einer angemessenen Frist einen gemeinsamen Vertreter zu bestellen. Sind mehr als 50 Personen aufzufordern, so kann die Behörde die Aufforderung ortsüblich bekannt machen. Wird der Aufforderung nicht fristgemäß entsprochen, so kann die Behörde von Amts wegen einen gemeinsamen Vertreter bestellen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 17 Abs. 1** (Vertreter bei gleichförmigen Eingaben, Satz 1 and Satz 2). Sentence 1 carries the conditions of the rule (`Bei Anträgen und Eingaben, die in einem Verwaltungsverfahren von mehr als 50 Personen auf Unterschriftslisten unterzeichnet oder in Form vervielfältigter gleichlautender Texte eingereicht worden sind (gleichförmige Eingaben), gilt für das Verfahren derjenige Unterzeichner als Vertreter …, der darin mit seinem Namen, seinem Beruf und seiner Anschrift als Vertreter bezeichnet ist, soweit er nicht von ihnen als Bevollmächtigter bestellt worden ist.`). Sentence 2 (`Vertreter kann nur eine natürliche Person sein.`) is a further condition on the representative.

Out of scope: Abs. 2 (the authority may disregard uniform submissions and the publication duty), Abs. 3 (expiry of the Vertretungsmacht by written declaration), and Abs. 4 (the call for a joint representative and its publication). These subsections are not modelled.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `uniform_submission` (trigger) | BOOL | `Bei Anträgen und Eingaben, die in einem Verwaltungsverfahren … auf Unterschriftslisten unterzeichnet oder in Form vervielfältigter gleichlautender Texte eingereicht worden sind (gleichförmige Eingaben)` | `uniformSubmission` |
| `more_than_50_persons` | BOOL | `von mehr als 50 Personen` | `moreThan50Persons` |
| `representative_named` | BOOL | `derjenige Unterzeichner … der darin mit seinem Namen, seinem Beruf und seiner Anschrift als Vertreter bezeichnet ist` | `representativeNamed` |
| `representative_natural_person` | BOOL | `Vertreter kann nur eine natürliche Person sein.` (Satz 2) | `representativeNaturalPerson` |
| `appointed_as_bevollmaechtigter` | BOOL | `soweit er nicht von ihnen als Bevollmächtigter bestellt worden ist` (exception) | `appointedAsBevollmaechtigter` |

The threshold `mehr als 50 Personen` is modelled as a BOOL element and not as an integer. The unit kinds available to the kernel (EUR_CENTS, BPS, DAYS, ISO_DATE, ENUM) do not fit a headcount, and ENUM is not used for counting. The boundary between 50 and 51 persons is therefore expressed as the flip of `more_than_50_persons` in the witnesses and tests.

The consequence (`gilt … als Vertreter`) is not an input element. `Holds` means that the conditions of Abs. 1 are met.

## Verdict rule

- **`Holds`:** the trigger holds, `more_than_50_persons`, `representative_named` and `representative_natural_person` hold, and `appointed_as_bevollmaechtigter` does not hold (`holds` = `all` of the four positive elements and `not` of the exception).
- **`Negated`:** the trigger holds but at least one condition fails or the exception applies.
- **`Silent`:** the trigger fails. The submissions are not uniform submissions in the sense of Abs. 1, so the norm is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.VwvfgS17`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the same submission set with all conditions met, `Holds`, versus the same set with the Bevollmächtigter exception present, `Negated`. Only `appointed_as_bevollmaechtigter` differs.
- `holds_requires_all_elements`: `Holds` forces every condition and the absence of the exception.
- `silent_requires_no_uniform_submission`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same five core fields: `seats/behoerde.json` (Behörde) and `seats/unterzeichner.json` (Unterzeichner einer Eingabe). Every statutory alternative of the trigger (signature list, and duplicated texts with the same wording) is covered in one seat question.

`tests/mirror_cases.json` holds nine cases: `Holds`, `Negated` (multiple failures), `Silent` (trigger absent, two variants), and one isolated flip per element from the `Holds` vector (the trigger flip gives `Silent`; the other four flips give `Negated`). No two cases share an input vector.

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how the signatures or the number of signatories are established, the form requirements of Abs. 2, the expiry of the Vertretungsmacht under Abs. 3, or the joint representative under Abs. 4.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
