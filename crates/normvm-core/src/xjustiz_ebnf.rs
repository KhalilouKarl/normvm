// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

use alloc::format;
use alloc::string::{String, ToString};
use alloc::vec::Vec;

#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub struct XJustizRepInput {
    pub clause_text: String,
}

#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub struct XJustizRepOutput {
    pub status: String,
    pub authority_mode: String,
    pub exempt_181: String,
    pub abstain_reason: String,
    pub matched_rule_id: String,
}

#[inline]
fn parsed_output(
    authority_mode: &str,
    exempt_181: &str,
    rule_prefix: &str,
    rule_suffix: &str,
) -> XJustizRepOutput {
    XJustizRepOutput {
        status: "PARSED".to_string(),
        authority_mode: authority_mode.to_string(),
        exempt_181: exempt_181.to_string(),
        abstain_reason: String::new(),
        matched_rule_id: format!("{rule_prefix}_{rule_suffix}"),
    }
}

#[inline]
fn abstain_output(abstain_reason: &str, matched_rule_id: &str) -> XJustizRepOutput {
    XJustizRepOutput {
        status: "UNPARSED_ABSTAIN".to_string(),
        authority_mode: "NONE".to_string(),
        exempt_181: "UNKNOWN".to_string(),
        abstain_reason: abstain_reason.to_string(),
        matched_rule_id: matched_rule_id.to_string(),
    }
}

/// Stage 1: Deterministic Unicode whitespace trim, case/umlaut/ß folding, and whitespace collapse.
pub fn normalize_xjustiz_clause(raw: &str) -> String {
    let trimmed = raw.trim();
    let mut out = String::with_capacity(trimmed.len());
    let mut prev_space = false;

    for c in trimmed.chars() {
        if c.is_whitespace() {
            if !prev_space {
                out.push(' ');
                prev_space = true;
            }
        } else {
            prev_space = false;
            match c {
                'A'..='Z' => out.push(((c as u8) + 32) as char),
                'Ä' => out.push('ä'),
                'Ö' => out.push('ö'),
                'Ü' => out.push('ü'),
                'ß' | 'ẞ' => out.push_str("ss"),
                _ => out.push(c),
            }
        }
    }

    out
}

/// Stage 1.4: Extract lowercase word/symbol tokens for Stage 2 scan.
fn tokenize_for_stage2(norm: &str) -> Vec<&str> {
    let mut tokens = Vec::with_capacity(32);
    let mut tok_start: Option<usize> = None;

    for (idx, c) in norm.char_indices() {
        let is_sep = c.is_whitespace()
            || matches!(
                c,
                ',' | '.' | ';' | ':' | '(' | ')' | '/' | '-' | '"' | '\''
            );
        if is_sep {
            if let Some(start) = tok_start.take() {
                tokens.push(&norm[start..idx]);
            }
        } else if c == '§' || c == '€' {
            if let Some(start) = tok_start.take() {
                tokens.push(&norm[start..idx]);
            }
            tokens.push(&norm[idx..idx + c.len_utf8()]);
        } else if tok_start.is_none() {
            tok_start = Some(idx);
        }
    }

    if let Some(start) = tok_start {
        tokens.push(&norm[start..]);
    }

    tokens
}

#[inline]
fn is_carveout_at(tokens: &[&str], i: usize) -> bool {
    let tok = tokens[i];
    let b0 = tok.as_bytes()[0];
    match b0 {
        b'a' => {
            if tok.starts_with("ausgenommen")
                || tok.starts_with("ausnahme")
                || tok.starts_with("ausser")
                || tok.starts_with("außer")
                || tok.starts_with("allerdings")
                || tok.starts_with("abweichend")
            {
                return true;
            }
            if (tok == "ausschliesslich" || tok == "ausschließlich")
                && matches!(tokens.get(i + 1).copied(), Some("fuer" | "für"))
            {
                return true;
            }
        }
        b'b' => {
            if (tok == "beschraenkt" || tok == "beschränkt")
                && tokens.get(i + 1).copied() == Some("auf")
            {
                return true;
            }
        }
        b'e' => {
            if tok == "es"
                && tokens.get(i + 1).copied() == Some("sei")
                && tokens.get(i + 2).copied() == Some("denn")
            {
                return true;
            }
        }
        b'i' => {
            if tok == "im" && matches!(tokens.get(i + 1).copied(), Some("uebrigen" | "übrigen")) {
                return true;
            }
        }
        b'j' => {
            if tok.starts_with("jedoch") {
                return true;
            }
        }
        b'm' => {
            if tok == "mit" {
                let next = tokens.get(i + 1).copied();
                if next == Some("ausnahme")
                    || (next == Some("der") && tokens.get(i + 2).copied() == Some("massgabe"))
                {
                    return true;
                }
            }
        }
        b'n' => {
            if tok == "nur" && matches!(tokens.get(i + 1).copied(), Some("fuer" | "für")) {
                return true;
            }
        }
        b's' => {
            if (tok == "soweit" || tok == "sofern") && tokens.get(i + 1).copied() == Some("nicht")
            {
                return true;
            }
        }
        b'u' => {
            if tok == "unter" && tokens.get(i + 1).copied() == Some("ausschluss") {
                return true;
            }
        }
        _ => {}
    }
    false
}

#[inline]
fn is_cap_at(tokens: &[&str], i: usize) -> bool {
    let tok = tokens[i];
    let b0 = tok.as_bytes()[0];
    match b0 {
        b'a' => {
            tok == "ab"
                && tokens.get(i + 1).copied() == Some("einem")
                && tokens.get(i + 2).copied() == Some("betrag")
        }
        b'b' => {
            tok.starts_with("betrag")
                || (tok == "bis" && tokens.get(i + 1).copied() == Some("zu"))
        }
        b'd' => tok.starts_with("dm"),
        b'e' => tok.starts_with("eur") || tok.starts_with("euro"),
        b'g' => {
            tok.starts_with("geschaeftswert")
                || tok.starts_with("geschäftswert")
                || tok.starts_with("grenzwert")
        }
        b'h' => tok.starts_with("hoechstens") || tok.starts_with("höchstens"),
        b'm' => tok.starts_with("maximal") || tok.starts_with("mindestens"),
        b'u' => tok.starts_with("uebersteigt"),
        0xc3 => tok.starts_with("übersteigt"),
        0xe2 => tok.starts_with("€"),
        _ => false,
    }
}

#[inline]
fn is_consent_at(tok: &str) -> bool {
    let b0 = tok.as_bytes()[0];
    match b0 {
        b'a' => tok.starts_with("aufsichtsrat"),
        b'b' => tok.starts_with("beirat"),
        b'e' => tok.starts_with("einwilligung"),
        b'g' => tok.starts_with("genehmigung") || tok.starts_with("gesellschafterversammlung"),
        b'v' => tok.starts_with("verwaltungsrat") || tok.starts_with("vorbehalt"),
        b'z' => tok.starts_with("zustimmung"),
        _ => false,
    }
}

#[inline]
fn is_temporal_at(tokens: &[&str], i: usize) -> bool {
    let tok = tokens[i];
    let b0 = tok.as_bytes()[0];
    match b0 {
        b'a' => {
            tok == "ab"
                || (tok == "ab" && tokens.get(i + 1).copied() == Some("dem"))
                || tok.starts_with("abwicklung")
        }
        b'b' => {
            tok.starts_with("befristet")
                || tok.starts_with("beschluss")
                || (tok == "bis" && tokens.get(i + 1).copied() == Some("zum"))
        }
        b'e' => tok.starts_with("einzelfall"),
        b'g' => {
            tok.starts_with("gesellschafterbeschluss")
                || tok.starts_with("gesellschaftsvertrag")
                || tok.starts_with("grundstueck")
                || tok.starts_with("grundstück")
        }
        b'i' => {
            tok.starts_with("immobilie")
                || tok.starts_with("innenverhaeltnis")
                || tok.starts_with("innenverhältnis")
                || tok.starts_with("insolvenz")
        }
        b'l' => tok.starts_with("liquidation"),
        b's' => tok.starts_with("solange") || tok.starts_with("satzung"),
        b'v' => tok.starts_with("vertretungsfall") || tok.starts_with("verhinderung"),
        _ => false,
    }
}

const PARTIAL_181_PHRASES: &[&str] = &[
    "181",
    "eigenen namen",
    "vertreter eines dritten",
    "selbstkontrahieren",
    "mehrvertretung",
];

const SOLE_AUTH: &[&str] = &[
    "einzelvertretungsberechtigt",
    "alleinvertretungsberechtigt",
    "alleinvertretungsbefugt",
    "einzelvertretungsbefugnis",
    "vertritt allein",
    "vertritt die gesellschaft allein",
    "vertritt stets allein",
    "vertritt stets einzeln",
    "jeder geschäftsführer vertritt einzeln",
    "jeder geschaeftsfuehrer vertritt einzeln",
    "jeder geschäftsführer vertritt stets einzeln",
    "jeder geschaeftsfuehrer vertritt stets einzeln",
    "jeder geschäftsführer vertritt die gesellschaft allein",
    "jeder geschaeftsfuehrer vertritt die gesellschaft allein",
    "ist nur ein geschäftsführer bestellt, so vertritt er die gesellschaft allein",
    "ist nur ein geschäftsführer bestellt, vertritt er die gesellschaft allein",
];

const JOINT_GF_OR_PROK_AUTH: &[&str] = &[
    "gesamtvertretungsberechtigt mit einem anderen geschäftsführer oder einem prokuristen",
    "gesamtvertretungsberechtigt mit einem weiteren geschäftsführer oder einem prokuristen",
    "vertritt gemeinsam mit einem anderen geschäftsführer oder einem prokuristen",
    "vertritt gemeinsam mit einem weiteren geschäftsführer oder einem prokuristen",
    "vertretung gemeinsam mit einem anderen geschäftsführer oder einem prokuristen",
    "sind mehrere geschäftsführer bestellt, so wird die gesellschaft durch zwei geschäftsführer oder durch einen geschäftsführer gemeinsam mit einem prokuristen vertreten",
    "sind mehrere geschäftsführer bestellt, wird die gesellschaft durch zwei geschäftsführer oder durch einen geschäftsführer gemeinsam mit einem prokuristen vertreten",
    "sind mehrere geschäftsführer bestellt, so wird die gesellschaft durch zwei geschäftsführer oder durch einen geschäftsführer in gemeinschaft mit einem prokuristen vertreten",
];

const JOINT_GF_AUTH: &[&str] = &[
    "gesamtvertretungsberechtigt mit einem anderen geschäftsführer",
    "gesamtvertretungsberechtigt mit einem weiteren geschäftsführer",
    "vertritt gemeinsam mit einem anderen geschäftsführer",
    "vertritt gemeinsam mit einem weiteren geschäftsführer",
    "vertretung gemeinsam mit einem anderen geschäftsführer",
    "vertretung gemeinsam mit einem weiteren geschäftsführer",
    "gemeinschaftlich mit einem anderen geschäftsführer",
    "gemeinschaftlich mit einem weiteren geschäftsführer",
    "durch zwei geschäftsführer",
    "wird durch zwei geschäftsführer vertreten",
];

const JOINT_PROK_AUTH: &[&str] = &[
    "gesamtvertretungsberechtigt mit einem prokuristen",
    "vertritt gemeinsam mit einem prokuristen",
    "vertretung gemeinsam mit einem prokuristen",
    "gemeinschaftlich mit einem prokuristen",
    "durch einen geschäftsführer gemeinsam mit einem prokuristen",
];

const EXEMPT_FULL_181: &[&str] = &[
    "mit der befugnis, im namen der gesellschaft mit sich im eigenen namen oder als vertreter eines dritten rechtsgeschäfte abzuschliessen",
    "mit der befugnis, im namen der gesellschaft mit sich im eigenen namen und als vertreter eines dritten rechtsgeschäfte abzuschliessen",
    "mit der befugnis im namen der gesellschaft mit sich im eigenen namen oder als vertreter eines dritten rechtsgeschäfte abzuschliessen",
    "mit der befugnis, rechtsgeschäfte mit sich selbst oder als vertreter dritter abzuschliessen",
    "mit der befugnis, im namen der gesellschaft mit sich im eigenen namen oder als vertreter eines dritten rechtsgeschäfte vorzunehmen",
    "von den beschränkungen des § 181 bgb befreit",
    "von § 181 bgb befreit",
    "befreit von den beschränkungen des § 181 bgb",
    "befreiung von § 181 bgb",
    "befreiung von den beschränkungen des § 181 bgb",
];

const NOT_EXEMPT_181: &[&str] = &[
    "ohne befreiung von § 181 bgb",
    "ohne befreiung von den beschränkungen des § 181 bgb",
    "nicht von § 181 bgb befreit",
    "nicht von den beschränkungen des § 181 bgb befreit",
    "keine befreiung von § 181 bgb",
];

fn match_rep_clause_ebnf(norm: &str) -> Option<XJustizRepOutput> {
    let body = norm.strip_suffix('.').unwrap_or(norm);

    let auth_groups: &[(&[&str], &str, &str)] = &[
        (SOLE_AUTH, "ALLEIN", "EBNF_ALLEIN"),
        (
            JOINT_GF_OR_PROK_AUTH,
            "GESAMT_GF_ODER_PROKURIST",
            "EBNF_GESAMT_GF_ODER_PROKURIST",
        ),
        (JOINT_GF_AUTH, "GESAMT_GF", "EBNF_GESAMT_GF"),
        (JOINT_PROK_AUTH, "GESAMT_PROKURIST", "EBNF_GESAMT_PROKURIST"),
    ];

    for &(patterns, authority_mode, rule_prefix) in auth_groups {
        for &auth in patterns {
            if body == auth {
                return Some(parsed_output(
                    authority_mode,
                    "NOT_EXEMPT",
                    rule_prefix,
                    "NO181",
                ));
            }
            if let Some(rest) = body.strip_prefix(auth) {
                let after_sep = if let Some(r) = rest.strip_prefix(';') {
                    Some(r.trim_start_matches(' '))
                } else if let Some(r) = rest.strip_prefix(',') {
                    Some(r.trim_start_matches(' '))
                } else if let Some(r) = rest.strip_prefix(' ') {
                    let r_trim = r.trim_start_matches(' ');
                    if let Some(r2) = r_trim.strip_prefix(';').or_else(|| r_trim.strip_prefix(','))
                    {
                        Some(r2.trim_start_matches(' '))
                    } else {
                        Some(r_trim)
                    }
                } else {
                    None
                };

                if let Some(exempt_part) = after_sep {
                    for &pat in EXEMPT_FULL_181 {
                        if exempt_part == pat {
                            return Some(parsed_output(
                                authority_mode,
                                "EXEMPT",
                                rule_prefix,
                                "EXEMPT181",
                            ));
                        }
                    }
                    for &pat in NOT_EXEMPT_181 {
                        if exempt_part == pat {
                            return Some(parsed_output(
                                authority_mode,
                                "NOT_EXEMPT",
                                rule_prefix,
                                "NOTEXEMPT181",
                            ));
                        }
                    }
                }
            }
        }
    }

    None
}

pub fn parse_xjustiz_rep_clause(clause_text: &str) -> XJustizRepOutput {
    // Stage 1: Normalization
    let norm = normalize_xjustiz_clause(clause_text);

    // Stage 2: Mandatory fail-closed abstain triggers in exact evaluation order
    if norm.is_empty() {
        return abstain_output("EMPTY_CLAUSE", "ABSTAIN_EMPTY");
    }

    let tokens = tokenize_for_stage2(&norm);

    let mut earliest_rank: u8 = u8::MAX;
    for i in 0..tokens.len() {
        if is_carveout_at(&tokens, i) {
            earliest_rank = 1;
            break;
        }
        if earliest_rank > 2 && is_cap_at(&tokens, i) {
            earliest_rank = 2;
        } else if earliest_rank > 3 && is_consent_at(tokens[i]) {
            earliest_rank = 3;
        } else if earliest_rank > 4 && is_temporal_at(&tokens, i) {
            earliest_rank = 4;
        }
    }

    match earliest_rank {
        1 => return abstain_output("CARVEOUT_OR_EXCEPTION_PRESENT", "ABSTAIN_CARVEOUT"),
        2 => return abstain_output("MONETARY_CAP_OR_THRESHOLD_PRESENT", "ABSTAIN_CAP"),
        3 => return abstain_output("INTERNAL_CONSENT_OR_ORGAN_VETO_PRESENT", "ABSTAIN_CONSENT"),
        4 => {
            return abstain_output(
                "TEMPORAL_RESOLUTION_OR_SCOPE_GUARD_PRESENT",
                "ABSTAIN_TEMPORAL_OR_GUARD",
            )
        }
        _ => {}
    }

    // Stage 3: Finite EBNF match
    if let Some(parsed) = match_rep_clause_ebnf(&norm) {
        return parsed;
    }

    // Stage 2 post-EBNF partial § 181 check
    for &p in PARTIAL_181_PHRASES {
        if norm.contains(p) {
            return abstain_output("AMBIGUOUS_OR_PARTIAL_181_SCOPE", "ABSTAIN_PARTIAL_181");
        }
    }

    // Fallback: unrecognized phrasing
    abstain_output("UNRECOGNIZED_EBNF_PHRASE", "ABSTAIN_UNKNOWN")
}

#[inline]
pub fn eval_xjustiz_rep_clause(input: &XJustizRepInput) -> XJustizRepOutput {
    parse_xjustiz_rep_clause(&input.clause_text)
}

#[cfg(test)]
mod tests {
    extern crate std;
    use super::*;
    use std::time::Instant;

    #[test]
    fn test_golden_fixtures_b3_17_through_b3_24() {
        // B3-17
        let b17 = parse_xjustiz_rep_clause(
            "Einzelvertretungsberechtigt; mit der Befugnis, im Namen der Gesellschaft mit sich im eigenen Namen oder als Vertreter eines Dritten Rechtsgeschäfte abzuschließen.",
        );
        assert_eq!(b17.status, "PARSED");
        assert_eq!(b17.authority_mode, "ALLEIN");
        assert_eq!(b17.exempt_181, "EXEMPT");
        assert_eq!(b17.abstain_reason, "");
        assert_eq!(b17.matched_rule_id, "EBNF_ALLEIN_EXEMPT181");

        // B3-18
        let b18 = parse_xjustiz_rep_clause(
            "Einzelvertretungsberechtigt; ohne Befreiung von § 181 BGB.",
        );
        assert_eq!(b18.status, "PARSED");
        assert_eq!(b18.authority_mode, "ALLEIN");
        assert_eq!(b18.exempt_181, "NOT_EXEMPT");
        assert_eq!(b18.abstain_reason, "");
        assert_eq!(b18.matched_rule_id, "EBNF_ALLEIN_NOTEXEMPT181");

        // B3-19
        let b19 =
            parse_xjustiz_rep_clause("Gesamtvertretungsberechtigt mit einem anderen Geschäftsführer.");
        assert_eq!(b19.status, "PARSED");
        assert_eq!(b19.authority_mode, "GESAMT_GF");
        assert_eq!(b19.exempt_181, "NOT_EXEMPT");
        assert_eq!(b19.abstain_reason, "");
        assert_eq!(b19.matched_rule_id, "EBNF_GESAMT_GF_NO181");

        // B3-20
        let b20 = parse_xjustiz_rep_clause(
            "Gesamtvertretungsberechtigt mit einem anderen Geschäftsführer oder einem Prokuristen; von den Beschränkungen des § 181 BGB befreit.",
        );
        assert_eq!(b20.status, "PARSED");
        assert_eq!(b20.authority_mode, "GESAMT_GF_ODER_PROKURIST");
        assert_eq!(b20.exempt_181, "EXEMPT");
        assert_eq!(b20.abstain_reason, "");
        assert_eq!(
            b20.matched_rule_id,
            "EBNF_GESAMT_GF_ODER_PROKURIST_EXEMPT181"
        );

        // B3-21
        let b21 = parse_xjustiz_rep_clause(
            "Einzelvertretungsberechtigt, mit Ausnahme von Grundstücksgeschäften; von den Beschränkungen des § 181 BGB befreit.",
        );
        assert_eq!(b21.status, "UNPARSED_ABSTAIN");
        assert_eq!(b21.authority_mode, "NONE");
        assert_eq!(b21.exempt_181, "UNKNOWN");
        assert_eq!(b21.abstain_reason, "CARVEOUT_OR_EXCEPTION_PRESENT");
        assert_eq!(b21.matched_rule_id, "ABSTAIN_CARVEOUT");

        // B3-22
        let b22 = parse_xjustiz_rep_clause(
            "Einzelvertretungsberechtigt bis zu einem Geschäftswert von 50.000 EUR.",
        );
        assert_eq!(b22.status, "UNPARSED_ABSTAIN");
        assert_eq!(b22.authority_mode, "NONE");
        assert_eq!(b22.exempt_181, "UNKNOWN");
        assert_eq!(b22.abstain_reason, "MONETARY_CAP_OR_THRESHOLD_PRESENT");
        assert_eq!(b22.matched_rule_id, "ABSTAIN_CAP");

        // B3-23
        let b23 = parse_xjustiz_rep_clause(
            "Einzelvertretungsberechtigt; Rechtsgeschäfte mit verbundenen Unternehmen bedürfen der Zustimmung des Beirats.",
        );
        assert_eq!(b23.status, "UNPARSED_ABSTAIN");
        assert_eq!(b23.authority_mode, "NONE");
        assert_eq!(b23.exempt_181, "UNKNOWN");
        assert_eq!(
            b23.abstain_reason,
            "INTERNAL_CONSENT_OR_ORGAN_VETO_PRESENT"
        );
        assert_eq!(b23.matched_rule_id, "ABSTAIN_CONSENT");

        // B3-24
        let b24 = parse_xjustiz_rep_clause(
            "Einzelvertretungsberechtigt, befristet bis zum 31.12.2027 gemäß Gesellschafterbeschluss.",
        );
        assert_eq!(b24.status, "UNPARSED_ABSTAIN");
        assert_eq!(b24.authority_mode, "NONE");
        assert_eq!(b24.exempt_181, "UNKNOWN");
        assert_eq!(
            b24.abstain_reason,
            "TEMPORAL_RESOLUTION_OR_SCOPE_GUARD_PRESENT"
        );
        assert_eq!(b24.matched_rule_id, "ABSTAIN_TEMPORAL_OR_GUARD");
    }

    #[test]
    fn test_all_abstain_paths_and_canonical_variants() {
        // Empty
        let e = parse_xjustiz_rep_clause("   \t\n  ");
        assert_eq!(e.status, "UNPARSED_ABSTAIN");
        assert_eq!(e.abstain_reason, "EMPTY_CLAUSE");
        assert_eq!(e.matched_rule_id, "ABSTAIN_EMPTY");

        // Carveout beats partial 181
        let p = parse_xjustiz_rep_clause(
            "Einzelvertretungsberechtigt; nur für das Selbstkontrahieren befreit, nicht für Mehrvertretung.",
        );
        assert_eq!(p.matched_rule_id, "ABSTAIN_CARVEOUT");

        // Partial 181
        let p2 = parse_xjustiz_rep_clause(
            "Einzelvertretungsberechtigt mit Befreiung für Selbstkontrahieren.",
        );
        assert_eq!(p2.status, "UNPARSED_ABSTAIN");
        assert_eq!(p2.abstain_reason, "AMBIGUOUS_OR_PARTIAL_181_SCOPE");
        assert_eq!(p2.matched_rule_id, "ABSTAIN_PARTIAL_181");

        // Unknown fallback
        let u = parse_xjustiz_rep_clause("Vertritt gemeinsam mit einem Handlungsbevollmächtigten.");
        assert_eq!(u.status, "UNPARSED_ABSTAIN");
        assert_eq!(u.abstain_reason, "UNRECOGNIZED_EBNF_PHRASE");
        assert_eq!(u.matched_rule_id, "ABSTAIN_UNKNOWN");

        // JointProkAuth + ExemptFull181
        let jp = parse_xjustiz_rep_clause(
            "Vertritt gemeinsam mit einem Prokuristen, Befreiung von § 181 BGB.",
        );
        assert_eq!(jp.status, "PARSED");
        assert_eq!(jp.authority_mode, "GESAMT_PROKURIST");
        assert_eq!(jp.exempt_181, "EXEMPT");
        assert_eq!(jp.matched_rule_id, "EBNF_GESAMT_PROKURIST_EXEMPT181");

        // JointGFOrProkAuth long BNotK form
        let long_clause = parse_xjustiz_rep_clause(
            "Sind mehrere Geschäftsführer bestellt, so wird die Gesellschaft durch zwei Geschäftsführer oder durch einen Geschäftsführer gemeinsam mit einem Prokuristen vertreten.",
        );
        assert_eq!(long_clause.status, "PARSED");
        assert_eq!(long_clause.authority_mode, "GESAMT_GF_ODER_PROKURIST");
        assert_eq!(long_clause.exempt_181, "NOT_EXEMPT");
        assert_eq!(
            long_clause.matched_rule_id,
            "EBNF_GESAMT_GF_ODER_PROKURIST_NO181"
        );

        // Standalone "ab" vs "abzuschließen"
        let ab = parse_xjustiz_rep_clause("Einzelvertretungsberechtigt ab 01.01.2026.");
        assert_eq!(ab.matched_rule_id, "ABSTAIN_TEMPORAL_OR_GUARD");
    }

    #[test]
    fn test_parse_xjustiz_latency_under_50us() {
        let sample = "Einzelvertretungsberechtigt; mit der Befugnis, im Namen der Gesellschaft mit sich im eigenen Namen oder als Vertreter eines Dritten Rechtsgeschäfte abzuschließen.";
        let t0 = Instant::now();
        let mut len_acc = 0usize;
        for _ in 0..10_000 {
            let out = parse_xjustiz_rep_clause(std::hint::black_box(sample));
            len_acc += out.matched_rule_id.len();
        }
        let elapsed_ns = t0.elapsed().as_nanos();
        std::hint::black_box(len_acc);
        let avg_ns = elapsed_ns / 10_000;
        let budget_ns = if cfg!(debug_assertions) { 250_000 } else { 50_000 };
        assert!(avg_ns < budget_ns, "avg latency {avg_ns} ns exceeded {budget_ns} ns");
    }
}
