# StPO § 244 — Beweisaufnahme; Untersuchungsgrundsatz; Ablehnung von Beweisanträgen

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(stpo, § 244, 635745, 639411, c2ee21be59fb0cabc9570e8f5577fa1a105acce6b59e7689a4bb5e324ea393f9) -->
```xml-slice
<Content><P>(1) Nach der Vernehmung des Angeklagten folgt die Beweisaufnahme.</P><P>(2) Das Gericht hat zur Erforschung der Wahrheit die Beweisaufnahme von Amts wegen auf alle Tatsachen und Beweismittel zu erstrecken, die für die Entscheidung von Bedeutung sind.</P><P>(3) Ein Beweisantrag liegt vor, wenn der Antragsteller ernsthaft verlangt, Beweis über eine bestimmt behauptete konkrete Tatsache, die die Schuld- oder Rechtsfolgenfrage betrifft, durch ein bestimmt bezeichnetes Beweismittel zu erheben und dem Antrag zu entnehmen ist, weshalb das bezeichnete Beweismittel die behauptete Tatsache belegen können soll. Ein Beweisantrag ist abzulehnen, wenn die Erhebung des Beweises unzulässig ist. Im Übrigen darf ein Beweisantrag nur abgelehnt werden, wenn <DL Type="arabic"><DT>1.</DT><DD Font="normal"><LA>eine Beweiserhebung wegen Offenkundigkeit überflüssig ist,</LA></DD><DT>2.</DT><DD Font="normal"><LA>die Tatsache, die bewiesen werden soll, für die Entscheidung ohne Bedeutung ist,</LA></DD><DT>3.</DT><DD Font="normal"><LA>die Tatsache, die bewiesen werden soll, schon erwiesen ist,</LA></DD><DT>4.</DT><DD Font="normal"><LA>das Beweismittel völlig ungeeignet ist,</LA></DD><DT>5.</DT><DD Font="normal"><LA>das Beweismittel unerreichbar ist oder</LA></DD><DT>6.</DT><DD Font="normal"><LA>eine erhebliche Behauptung, die zur Entlastung des Angeklagten bewiesen werden soll, so behandelt werden kann, als wäre die behauptete Tatsache wahr.</LA></DD></DL></P><P>(4) Ein Beweisantrag auf Vernehmung eines Sachverständigen kann, soweit nichts anderes bestimmt ist, auch abgelehnt werden, wenn das Gericht selbst die erforderliche Sachkunde besitzt. Die Anhörung eines weiteren Sachverständigen kann auch dann abgelehnt werden, wenn durch das frühere Gutachten das Gegenteil der behaupteten Tatsache bereits erwiesen ist; dies gilt nicht, wenn die Sachkunde des früheren Gutachters zweifelhaft ist, wenn sein Gutachten von unzutreffenden tatsächlichen Voraussetzungen ausgeht, wenn das Gutachten Widersprüche enthält oder wenn der neue Sachverständige über Forschungsmittel verfügt, die denen eines früheren Gutachters überlegen erscheinen.</P><P>(5) Ein Beweisantrag auf Einnahme eines Augenscheins kann abgelehnt werden, wenn der Augenschein nach dem pflichtgemäßen Ermessen des Gerichts zur Erforschung der Wahrheit nicht erforderlich ist. Unter derselben Voraussetzung kann auch ein Beweisantrag auf Vernehmung eines Zeugen abgelehnt werden, dessen Ladung im Ausland zu bewirken wäre. Ein Beweisantrag auf Verlesung eines Ausgangsdokuments kann abgelehnt werden, wenn nach pflichtgemäßem Ermessen des Gerichts kein Anlass besteht, an der inhaltlichen Übereinstimmung mit dem übertragenen Dokument zu zweifeln.</P><P>(6) Die Ablehnung eines Beweisantrages bedarf eines Gerichtsbeschlusses. Einer Ablehnung nach Satz 1 bedarf es nicht, wenn die beantragte Beweiserhebung nichts Sachdienliches zu Gunsten des Antragstellers erbringen kann, der Antragsteller sich dessen bewusst ist und er die Verschleppung des Verfahrens bezweckt; die Verfolgung anderer verfahrensfremder Ziele steht der Verschleppungsabsicht nicht entgegen. Nach Abschluss der von Amts wegen vorgesehenen Beweisaufnahme kann der Vorsitzende eine angemessene Frist zum Stellen von Beweisanträgen bestimmen. Beweisanträge, die nach Fristablauf gestellt werden, können im Urteil beschieden werden; dies gilt nicht, wenn die Stellung des Beweisantrags vor Fristablauf nicht möglich war. Wird ein Beweisantrag nach Fristablauf gestellt, sind die Tatsachen, die die Einhaltung der Frist unmöglich gemacht haben, mit dem Antrag glaubhaft zu machen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 244 Abs. 6 Satz 2** (Ausnahme von der Pflicht zum Gerichtsbeschluss). Abs. 6 Satz 1 ("Die Ablehnung eines Beweisantrages bedarf eines Gerichtsbeschlusses.") serves as the trigger E0. Abs. 1 to 5 and the remaining sentences of Abs. 6 are out of scope for this cluster.

Satz 2 reads, in the slice: "Einer Ablehnung nach Satz 1 bedarf es nicht, wenn …" followed by three cumulative conditions. Each condition is one element:

| Element id | Statutory words in the slice | Kind |
|---|---|---|
| `ablehnung_nach_satz_1` (trigger, E0) | "Die Ablehnung eines Beweisantrages bedarf eines Gerichtsbeschlusses" (Satz 1) | BOOL |
| `beweiserhebung_ohne_sachdienlichkeit` (E1) | "die beantragte Beweiserhebung nichts Sachdienliches zu Gunsten des Antragstellers erbringen kann" | BOOL |
| `antragsteller_bewusst` (E2) | "der Antragsteller sich dessen bewusst ist" | BOOL |
| `verschleppungsabsicht` (E3) | "er die Verschleppung des Verfahrens bezweckt" | BOOL |

The clause "die Verfolgung anderer verfahrensfremder Ziele steht der Verschleppungsabsicht nicht entgegen" is not a separate element. It states that further unrelated goals do not preclude E3. The model takes E3 as a single Boolean and does not add a separate input for those other goals.

No integer element is used: the slice states no number that enters the test.

## Three-valued verdict

- **`Silent`:** E0 is false. The rejection under Satz 1 is not in question, so Satz 2 is not engaged.
- **`Holds`:** E0 to E3 all hold. The slice's consequence applies: a rejection under Satz 1 does not require a Gerichtsbeschluss.
- **`Negated`:** E0 holds but at least one of E1 to E3 fails. The exception in Satz 2 is not met, and the Satz 1 requirement stands.

The `holds` block is `all` over the four elements. The trigger is included in `holds`, as in the reference cluster.

## Verified witnesses

`core.lean` (imports `NormVM.DeonticCore`):
- `silent_witness`: no rejection in question (all elements false).
- `negated_witness`: E3 false, E0 to E2 true.
- `holds_witness`: all four elements true.
- `boundary_witness`: flipping only E3 changes the verdict from `Holds` to `Negated`, and E1 is unchanged.
- `holds_requires_all_elements` and `silent_requires_no_trigger` as general lemmas.

`export.lean` restates the verdict as `evalVerdict` with `export_holds_witness`, `export_negated_witness` and `export_silent_witness`.

Mirror cases (`tests/mirror_cases.json`): seven distinct input vectors. C1 is Holds. C2 flips the trigger and gives Silent. C3, C4 and C5 each flip one of E1 to E3 from the Holds vector and give Negated. C6 is all false (Silent). C7 is trigger only (Negated).

## Opposing seats

- `seats/antragsteller.json` (applicant) and `seats/gericht.json` (presiding court) both map the same four core fields under different questions. Each seat covers the single statutory alternative of each condition. E1 to E3 contain no "oder" alternatives in the slice.

## Scope limits

- Only Abs. 6 Satz 2 is modelled. Abs. 6 Satz 1 appears only as the trigger E0 ("bedarf eines Gerichtsbeschlusses"). The rules of Abs. 3 Satz 3 (grounds for rejection), Abs. 4 and Abs. 5, and the Frist rules in Abs. 6 Satz 3 and 4, are not modelled here.
- The verdict does not decide whether a given request is an *Beweisantrag* under Abs. 3 Satz 1. E0 is an input.
- Elements are conditions only. The legal consequence (no Gerichtsbeschluss needed) is the `Holds` verdict, not an input.

## Contested doctrine (*Streitstand*)

No recognized split is recorded for this subsection. `registers/forks.json` is not touched.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
