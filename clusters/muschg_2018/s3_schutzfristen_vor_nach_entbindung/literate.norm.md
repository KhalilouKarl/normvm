# MuSchG 2018 § 3 — Schutzfristen vor und nach der Entbindung

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(muschg_2018, § 3, 18602, 21898, 86e5885e53bbddbfda7733ac5a400a91b697ff361b7c607b81f5072205c5bbde) -->
```xml-slice
<Content><P>(1) Der Arbeitgeber darf eine schwangere Frau in den letzten sechs Wochen vor der Entbindung nicht beschäftigen (Schutzfrist vor der Entbindung), soweit sie sich nicht zur Arbeitsleistung ausdrücklich bereit erklärt. Sie kann die Erklärung nach Satz 1 jederzeit mit Wirkung für die Zukunft widerrufen. Für die Berechnung der Schutzfrist vor der Entbindung ist der voraussichtliche Tag der Entbindung maßgeblich, wie er sich aus dem ärztlichen Zeugnis oder dem Zeugnis einer Hebamme oder eines Entbindungspflegers ergibt. Entbindet eine Frau nicht am voraussichtlichen Tag, verkürzt oder verlängert sich die Schutzfrist vor der Entbindung entsprechend.</P><P>(2) Der Arbeitgeber darf eine Frau bis zum Ablauf von acht Wochen nach der Entbindung nicht beschäftigen (Schutzfrist nach der Entbindung). Die Schutzfrist nach der Entbindung verlängert sich auf zwölf Wochen <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">bei Frühgeburten,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">bei Mehrlingsgeburten und,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">wenn vor Ablauf von acht Wochen nach der Entbindung bei dem Kind eine Behinderung im Sinne von § 2 Absatz 1 Satz 1 des Neunten Buches Sozialgesetzbuch ärztlich festgestellt wird.</LA></DD></DL>Bei vorzeitiger Entbindung verlängert sich die Schutzfrist nach der Entbindung nach Satz 1 oder nach Satz 2 um den Zeitraum der Verkürzung der Schutzfrist vor der Entbindung nach Absatz 1 Satz 4. Nach Satz 2 Nummer 3 verlängert sich die Schutzfrist nach der Entbindung nur, wenn die Frau dies beantragt. Satz 2 gilt nicht bei einer Totgeburt.</P><P>(3) Die Ausbildungsstelle darf eine Frau im Sinne von § 1 Absatz 2 Satz 2 Nummer 8 bereits in der Schutzfrist nach der Entbindung im Rahmen der schulischen oder hochschulischen Ausbildung tätig werden lassen, wenn die Frau dies ausdrücklich gegenüber ihrer Ausbildungsstelle verlangt. Die Frau kann ihre Erklärung jederzeit mit Wirkung für die Zukunft widerrufen.</P><P>(4) Der Arbeitgeber darf eine Frau nach dem Tod ihres Kindes bereits nach Ablauf der ersten zwei Wochen nach der Entbindung beschäftigen, wenn <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Frau dies ausdrücklich verlangt und</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">nach ärztlichem Zeugnis nichts dagegen spricht.</LA></DD></DL>Sie kann ihre Erklärung nach Satz 1 Nummer 1 jederzeit mit Wirkung für die Zukunft widerrufen.</P><P>(5) Bei einer Fehlgeburt darf der Arbeitgeber eine Frau nicht beschäftigen, soweit sie sich nicht zur Arbeitsleistung ausdrücklich bereit erklärt, <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">bis zum Ablauf von zwei Wochen bei einer Fehlgeburt ab der 13. Schwangerschaftswoche oder</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">bis zum Ablauf von sechs Wochen bei einer Fehlgeburt ab der 17. Schwangerschaftswoche oder</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">bis zum Ablauf von acht Wochen bei einer Fehlgeburt ab der 20. Schwangerschaftswoche.</LA></DD></DL>Sie kann ihre Erklärung nach Satz 1 jederzeit mit Wirkung für die Zukunft widerrufen. Die Absätze 1 bis 3 gelten nicht.</P></Content>
```

## Modelled subsection

This cluster models **§ 3 Abs. 1 Satz 1** with the waiver of the protection by express declaration (revocable under Satz 2): an employer may not employ a pregnant woman in the last six weeks before delivery unless she expressly declared herself willing to work. Calculation of the expected date (Satz 3, 4) is left out.

## Tatbestand → elements

The statutory words are quoted from the slice above. Each element is a condition; the legal consequence ("darf eine schwangere Frau in den letzten sechs Wochen vor der Entbindung nicht beschäftigen") is the `Holds` verdict, not an input.

| Element id | Kind | Statutory words in the slice | Meaning |
|---|---|---|---|
| `schwanger` (trigger) | BOOL | "eine schwangere Frau" | The woman is pregnant. If false the verdict is `Silent`. |
| `tage_bis_entbindung` (trigger) | DAYS (0 to 300) | "in den letzten sechs Wochen vor der Entbindung" | Days remaining until the expected delivery. Six weeks = `le 42`; if more, the verdict is `Silent`. Per Satz 3 the expected date from the medical or midwife certificate is decisive; the shift under Satz 4 is out of scope. |
| `ausdruecklich_bereit` | BOOL | "soweit sie sich nicht zur Arbeitsleistung ausdrücklich bereit erklärt" | An express declaration of willingness is in effect; a revocation under Satz 2 with effect for the future ends it. |

## Verdict rule

- **`Silent`:** the trigger (`schwanger` and `tage_bis_entbindung` ≤ 42) is false. The norm is not engaged.
- **`Holds`:** the trigger is true and not `ausdruecklich_bereit` is true.
- **`Negated`:** the trigger is true and the condition above fails.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`) proves non-empty `holds_witness`, `negated_witness` and `silent_witness`, and the general lemmas `holds_requires_trigger_and_conditions`, `negated_means_condition_fails` and `silent_requires_no_trigger` for every input. `export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`. `tests/mirror_cases.json` holds 7 cases, including an isolated flip of each element from the `Holds` base.

## Opposing seats

`seats/arbeitgeber.json` (Employer) and `seats/schwangere.json` (Pregnant woman) map the same 3 core fields.

## Scope limits

- Only Abs. 1 Satz 1 and the revocation in Satz 2 are modelled.
- Abs. 2 to 5 and the calculation of the delivery date are out of scope.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
