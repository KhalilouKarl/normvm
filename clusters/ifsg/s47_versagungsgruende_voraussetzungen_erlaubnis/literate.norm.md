# IfSG § 47 — Versagungsgründe, Voraussetzungen für die Erlaubnis

> Forschungsartefakt. Keine Rechtsberatung, keine Steuerberatung (§ 2 RDG).

## Verbatim source (byte-exact, pinned)

<!-- @ref(ifsg, § 47, 341760, 344352, adf805a010ea86340579dda84192645c4c2253ab17bfb619dc59cdbaa74ddad5) -->
```xml-slice
<Content><P>(1) Die Erlaubnis ist zu versagen, wenn der Antragsteller <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">die erforderliche Sachkenntnis nicht besitzt oder</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">sich als unzuverlässig in Bezug auf die Tätigkeiten erwiesen hat, für deren Ausübung die Erlaubnis beantragt wird.</LA></DD> </DL> </P><P>(2) Die erforderliche Sachkenntnis wird durch <DL Font="normal" Type="arabic"><DT>1.</DT><DD Font="normal"><LA Size="normal">den Abschluss eines Studiums der Human-, Zahn- oder Veterinärmedizin, der Pharmazie oder den Abschluss eines naturwissenschaftlichen Fachhochschul- oder Universitätsstudiums mit mikrobiologischen Inhalten und</LA></DD> <DT>2.</DT><DD Font="normal"><LA Size="normal">eine mindestens zweijährige hauptberufliche Tätigkeit mit Krankheitserregern unter Aufsicht einer Person, die im Besitz der Erlaubnis zum Arbeiten mit Krankheitserregern ist,</LA></DD> </DL>nachgewiesen. Die zuständige Behörde hat auch eine andere, mindestens zweijährige hauptberufliche Tätigkeit auf dem Gebiet der Bakteriologie, Mykologie, Parasitologie oder Virologie als Nachweis der Sachkenntnis nach Nummer 2 anzuerkennen, wenn der Antragsteller bei dieser Tätigkeit eine gleichwertige Sachkenntnis erworben hat.</P><P>(3) Die Erlaubnis ist auf bestimmte Tätigkeiten und auf bestimmte Krankheitserreger zu beschränken und mit Auflagen zu verbinden, soweit dies zur Verhütung übertragbarer Krankheiten erforderlich ist. Die zuständige Behörde kann Personen, die ein naturwissenschaftliches Fachhochschul- oder Universitätsstudium ohne mikrobiologische Inhalte oder ein ingenieurwissenschaftliches Fachhochschul- oder Universitätsstudium mit mikrobiologischen Inhalten abgeschlossen haben oder die die Voraussetzungen nach Absatz 2 Satz 1 Nr. 2 nur teilweise erfüllen, eine Erlaubnis nach Satz 1 erteilen, wenn der Antragsteller für den eingeschränkten Tätigkeitsbereich eine ausreichende Sachkenntnis erworben hat.</P><P>(4) Bei Antragstellern, die nicht die Approbation oder Bestallung als Arzt, Zahnarzt oder Tierarzt besitzen, darf sich die Erlaubnis nicht auf den direkten oder indirekten Nachweis eines Krankheitserregers für die Feststellung einer Infektion oder übertragbaren Krankheit erstrecken. Satz 1 gilt nicht für Antragsteller, die Arbeiten im Auftrag eines Arztes, Zahnarztes oder Tierarztes, die im Besitz der Erlaubnis sind, oder Untersuchungen in Krankenhäusern für die unmittelbare Behandlung der Patienten des Krankenhauses durchführen.</P></Content>
```

## Tatbestand → elements

Modelled subsection: **§ 47 Abs. 1** (Versagung der Erlaubnis: `Die Erlaubnis ist zu versagen, wenn der Antragsteller 1. … oder 2. …`). The rule has two alternatives, joined by `oder`, and one applicant-side presupposition (the application). The consequence (`ist zu versagen`) is not an input element.

Out of scope: Abs. 2 (how die erforderliche Sachkenntnis is proven, including the Studium and the Tätigkeit under supervision), Abs. 3 (Beschränkung und Auflagen, Ausnahme für bestimmte Studienabschlüsse) and Abs. 4 (Approbation requirement for direct or indirect pathogen detection, Ausnahmen für Arbeiten im Auftrag und Krankenhausuntersuchungen). These subsections define or qualify the conditions and are not modelled here.

| Element id | Kind | Words of the slice | Lean field |
|---|---|---|---|
| `erlaubnis_beantragt` (trigger) | BOOL | `Die Erlaubnis ist zu versagen, wenn der Antragsteller` and `für deren Ausübung die Erlaubnis beantragt wird` (Nr. 2) | `erlaubnisBeantragt` |
| `sachkenntnis_fehlt` | BOOL | `die erforderliche Sachkenntnis nicht besitzt` (Nr. 1) | `sachkenntnisFehlt` |
| `unzuverlaessig` | BOOL | `sich als unzuverlässig in Bezug auf die Tätigkeiten erwiesen hat, für deren Ausübung die Erlaubnis beantragt wird` (Nr. 2) | `unzuverlaessig` |

No element is an integer: Abs. 1 states no amount, period or count. The two alternatives are kept as separate BOOL elements and combined by `any` inside `holds`, since the text joins them with `oder`. The trigger is the application for the Erlaubnis; it is not a split of the alternatives.

## Verdict rule

- **`Holds`:** the trigger holds and at least one of `sachkenntnis_fehlt` or `unzuverlaessig` holds (`holds` = `all` of the trigger and `any` of the two alternatives). The Erlaubnis is to be refused under Abs. 1.
- **`Negated`:** the trigger holds but neither alternative holds.
- **`Silent`:** the trigger fails. No Erlaubnis is applied for, so Abs. 1 is not engaged.

## Verified witnesses

`core.lean` (namespace `NormVM.Clusters.IfsgS47`):
- `silent_witness`, `negated_witness`, `holds_witness` (decided by kernel evaluation).
- `boundary_witness`: the application with only Nr. 1 present (`Holds`) versus the same application with Nr. 1 absent (`Negated`). Only `sachkenntnis_fehlt` differs.
- `holds_requires_trigger_and_alternative`: `Holds` forces the trigger and at least one alternative.
- `silent_requires_no_application`: `Silent` is reached only when the trigger fails.

`export.lean`: `evalVerdict` with `export_holds_witness`, `export_negated_witness`, `export_silent_witness`.

## Opposing seats and mirror cases

Two seats project onto the same three core fields: `seats/antragsteller.json` (Antragsteller) and `seats/behoerde.json` (Zuständige Behörde). Each seat asks one question per element, and the Nr. 1 and Nr. 2 alternatives each have their own question.

`tests/mirror_cases.json` holds six cases: `Holds` with Nr. 1 alone, `Holds` with Nr. 2 alone, `Holds` with both, `Negated` with neither, and `Silent` with no application. The isolated flips are covered: flipping the trigger from the `Holds` vector gives `Silent` (case C5), and flipping Nr. 1 from the Nr. 1 `Holds` vector gives `Negated`, which is the same vector as the Nr. 2 flip of the Nr. 2 `Holds` vector (case C4, counted once).

## Scope and limits

The verdict only states whether the conditions of Abs. 1 are met in the input facts. It does not model how Sachkenntnis or Unzuverlässigkeit is established, the Abs. 2 to 4 requirements, the content of any Erlaubnis, or the procedure of the authority.

> **Verification Notice (§ 2 RDG · §§ 2, 5 StBerG · § 203 StGB):** Scientific *research artifact* providing **no legal or tax advice** (keine Rechtsberatung, keine Steuerberatung) and creating no confidentiality obligation under § 203 StGB. Verbatim statutory slice quoted under § 5 UrhG.
