# ZPO § 522 — Zulässigkeitsprüfung; Zurückweisungsbeschluss

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(zpo, § 522, 627157, 628990, 184037a036715ca1c3c6640e82852f5fb81b69ff7bc92813ad0eeb57de8c435d) -->
```xml-slice
<Content><P>(1) Das Berufungsgericht hat von Amts wegen zu prüfen, ob die Berufung an sich statthaft und ob sie in der gesetzlichen Form und Frist eingelegt und begründet ist. Mangelt es an einem dieser Erfordernisse, so ist die Berufung als unzulässig zu verwerfen. Die Entscheidung kann durch Beschluss ergehen. Gegen den Beschluss findet die Rechtsbeschwerde statt.</P><P>(2) Das Berufungsgericht soll die Berufung durch Beschluss unverzüglich zurückweisen, wenn es einstimmig davon überzeugt ist, dass <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die Berufung offensichtlich keine Aussicht auf Erfolg hat,</LA></DD><DT>2.</DT><DD Font="normal"><LA Size="normal">die Rechtssache keine grundsätzliche Bedeutung hat,</LA></DD><DT>3.</DT><DD Font="normal"><LA Size="normal">die Fortbildung des Rechts oder die Sicherung einer einheitlichen Rechtsprechung eine Entscheidung des Berufungsgerichts nicht erfordert und</LA></DD><DT>4.</DT><DD Font="normal"><LA Size="normal">eine mündliche Verhandlung nicht geboten ist.</LA></DD></DL>Das Berufungsgericht oder der Vorsitzende hat zuvor die Parteien auf die beabsichtigte Zurückweisung der Berufung und die Gründe hierfür hinzuweisen und dem Berufungsführer binnen einer zu bestimmenden Frist Gelegenheit zur Stellungnahme zu geben. Der Beschluss nach Satz 1 ist zu begründen, soweit die Gründe für die Zurückweisung nicht bereits in dem Hinweis nach Satz 2 enthalten sind. Ein anfechtbarer Beschluss hat darüber hinaus eine Bezugnahme auf die tatsächlichen Feststellungen im angefochtenen Urteil mit Darstellung etwaiger Änderungen oder Ergänzungen zu enthalten.</P><P>(3) Gegen den Beschluss nach Absatz 2 Satz 1 steht dem Berufungsführer das Rechtsmittel zu, das bei einer Entscheidung durch Urteil zulässig wäre.</P></Content>
```

## Tatbestand → elements

### Modelled subsection

This cluster models **Abs. 2 Satz 1** only: the appellate court's power to reject the appeal by order when it is unanimously convinced of the four numbered conditions. Abs. 1 (examination of admissibility), Abs. 2 Satz 2 to 4 (prior notice, reasons, reference to findings) and Abs. 3 (remedy against the order) are out of scope for this cluster.

### Element mapping (element id → words of the slice)

| Element id | Kind | Words of the slice | Role |
|---|---|---|---|
| `unanimous_conviction` | BOOL | "wenn es einstimmig davon überzeugt ist, dass" | trigger |
| `no_prospect_of_success` | BOOL | Nr. 1: "die Berufung offensichtlich keine Aussicht auf Erfolg hat" | condition |
| `no_fundamental_significance` | BOOL | Nr. 2: "die Rechtssache keine grundsätzliche Bedeutung hat" | condition |
| `no_development_needed` | BOOL | Nr. 3: "die Fortbildung des Rechts oder die Sicherung einer einheitlichen Rechtsprechung eine Entscheidung des Berufungsgerichts nicht erfordert" | condition |
| `no_oral_hearing_required` | BOOL | Nr. 4: "eine mündliche Verhandlung nicht geboten ist" | condition |

All five elements are qualitative. The slice states no number, so no integer element is used.

### Verdict rule

- **`Silent`:** `unanimous_conviction` is false. The norm is not engaged (trigger).
- **`Holds`:** `unanimous_conviction` is true and all of Nr. 1 to Nr. 4 hold. The consequence named in Satz 1, rejection of the appeal by order ("durch Beschluss ... zurückweisen"), applies.
- **`Negated`:** `unanimous_conviction` is true and at least one of Nr. 1 to Nr. 4 fails.

The consequence itself is not an input element. The verdict `Holds` means that Satz 1 applies. The word "soll" in the slice is recorded as written; the verdict does not add a decision on how the court exercises the power.

### Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`, `negated_witness`, `holds_witness` (non-empty, decided by kernel evaluation).
- `boundary_witness`: two inputs that differ in exactly one element (Nr. 1 false versus true, all other elements unchanged), with verdicts Negated and Holds.
- `holds_requires_all_elements` and `silent_requires_no_conviction` as general lemmas.

`export.lean`: restated verdict with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

`tests/mirror_cases.json` holds eight fixtures: the Holds vector, one isolated flip per element (Nr. 1 to Nr. 4 give Negated; flipping the conviction gives Silent), and two further vectors (all false: Silent; conviction only: Negated).

### Opposing seats

`seats/berufungsfuehrer.json` (Berufungsführer) and `seats/berufungsgegner.json` (Berufungsgegner) map the same five core fields. The seat question for Nr. 3 keeps both alternatives of the slice: "Fortbildung des Rechts" and "Sicherung einer einheitlichen Rechtsprechung".

### Scope and open points

- Only Abs. 2 Satz 1 is modelled. Satz 2 requires a prior notice to the parties and an opportunity to comment. That duty is not an element here and is out of scope.
- The statutory text uses "soll" for the rejection. The model records the conditions only.
- Abs. 1 (examination of admissibility and rejection as inadmissible) is out of scope.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
