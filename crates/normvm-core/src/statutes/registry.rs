// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)
#![allow(unused_parens)]

//! Single-source verified statutory runtime dispatcher (`#![no_std]` + `alloc`, zero floats).

use alloc::format;
use alloc::string::String;

use super::ustg_1980::{eval_ustg_1980, Ustg1980Input, SOURCE_XML_SHA256 as USTG_XML_SHA256};

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct StatuteRegistryEntry {
    pub slug: &'static str,
    pub jurabk: &'static str,
    pub source_xml_sha256: &'static str,
}

pub const VERIFIED_STATUTE_DISPATCH_TABLE: &[StatuteRegistryEntry] = &[StatuteRegistryEntry {
    slug: "ustg_1980",
    jurabk: "UStG 1980",
    source_xml_sha256: USTG_XML_SHA256,
}];

fn extract_json_value_slice<'a>(json: &'a str, key: &str) -> Option<&'a str> {
    let bytes = json.as_bytes();
    let kbytes = key.as_bytes();
    let mut i = 0;
    while i < bytes.len() {
        if bytes[i] == b'"' {
            let start = i + 1;
            let mut end = start;
            while end < bytes.len() {
                if bytes[end] == b'\\' {
                    end += 2;
                    continue;
                }
                if bytes[end] == b'"' {
                    break;
                }
                end += 1;
            }
            let found_key = &bytes[start..end.min(bytes.len())];
            let mut j = end + 1;
            while j < bytes.len() && bytes[j].is_ascii_whitespace() {
                j += 1;
            }
            if found_key == kbytes && j < bytes.len() && bytes[j] == b':' {
                let mut val_start = j + 1;
                while val_start < bytes.len() && bytes[val_start].is_ascii_whitespace() {
                    val_start += 1;
                }
                return Some(&json[val_start..]);
            }
            i = end + 1;
        } else {
            i += 1;
        }
    }
    None
}

fn json_i64(json: &str, key: &str) -> Result<i64, &'static str> {
    let tail = extract_json_value_slice(json, key).ok_or("missing integer field")?;
    let bytes = tail.as_bytes();
    let mut end = 0;
    if end < bytes.len() && bytes[end] == b'-' {
        end += 1;
    }
    let digit_start = end;
    while end < bytes.len() && bytes[end].is_ascii_digit() {
        end += 1;
    }
    if end == digit_start {
        return Err("invalid integer field");
    }
    tail[..end].parse::<i64>().map_err(|_| "integer overflow")
}

fn json_bool(json: &str, key: &str) -> Result<bool, &'static str> {
    let tail = extract_json_value_slice(json, key).ok_or("missing boolean field")?;
    if tail.starts_with("true") {
        Ok(true)
    } else if tail.starts_with("false") {
        Ok(false)
    } else {
        Err("invalid boolean field")
    }
}

/// Evaluates a verified registered statute from strict JSON without leaving `#![no_std]`.
pub fn dispatch_statute_json(slug: &str, input_json: &str) -> Result<String, &'static str> {
    match slug {
        "ustg_1980" | "ustg" => {
            let inp = Ustg1980Input {
                prev_year_turnover_cents: json_i64(input_json, "prev_year_turnover_cents")?,
                curr_year_turnover_cents: json_i64(input_json, "curr_year_turnover_cents")?,
                std_taxable_supply_cents: json_i64(input_json, "std_taxable_supply_cents")?,
                reduced_taxable_supply_cents: json_i64(input_json, "reduced_taxable_supply_cents")?,
                inbound_13b_net_cents: json_i64(input_json, "inbound_13b_net_cents")?,
                input_vat_paid_cents: json_i64(input_json, "input_vat_paid_cents")?,
                improper_invoiced_vat_14c_cents: json_i64(
                    input_json,
                    "improper_invoiced_vat_14c_cents",
                )?,
                opted_out_19_3: json_bool(input_json, "opted_out_19_3")?,
                tax_exempt_4_no_option: json_bool(input_json, "tax_exempt_4_no_option")?,
                prev_year_vat_cents: json_i64(input_json, "prev_year_vat_cents")?,
                period_year: json_i64(input_json, "period_year")?,
                next_month: json_i64(input_json, "next_month")?,
                holiday_mask: json_i64(input_json, "holiday_mask")?,
            };
            let out = eval_ustg_1980(inp);
            Ok(format!(
                concat!(
                    "{{",
                    "\"slug\":\"ustg_1980\",",
                    "\"source_xml_sha256\":\"{}\",",
                    "\"kleinunternehmer_eligible\":{},",
                    "\"own_output_vat_cents\":{},",
                    "\"reverse_charge_13b_vat_cents\":{},",
                    "\"deductible_input_vat_cents\":{},",
                    "\"net_vat_payable_cents\":{},",
                    "\"filing_cadence_code\":{},",
                    "\"voranmeldung_deontic_status\":{},",
                    "\"due_date_ymd\":{}",
                    "}}"
                ),
                USTG_XML_SHA256,
                out.kleinunternehmer_eligible,
                out.own_output_vat_cents,
                out.reverse_charge_13b_vat_cents,
                out.deductible_input_vat_cents,
                out.net_vat_payable_cents,
                out.filing_cadence_code,
                out.voranmeldung_deontic_status,
                out.due_date_ymd,
            ))
        }
        _ => Err("unknown or unverified_quarantined statute slug"),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_dispatch_ustg_1980_exact_json() {
        let payload = r#"{
            "prev_year_turnover_cents": 2500001,
            "curr_year_turnover_cents": 5000000,
            "std_taxable_supply_cents": 5000000,
            "reduced_taxable_supply_cents": 0,
            "inbound_13b_net_cents": 0,
            "input_vat_paid_cents": 190000,
            "improper_invoiced_vat_14c_cents": 0,
            "opted_out_19_3": false,
            "tax_exempt_4_no_option": false,
            "prev_year_vat_cents": 950000,
            "period_year": 2026,
            "next_month": 6,
            "holiday_mask": 0
        }"#;
        let res = dispatch_statute_json("ustg_1980", payload).expect("dispatch ustg_1980");
        assert!(res.contains("\"net_vat_payable_cents\":760000"), "got {res}");
        assert!(res.contains("\"kleinunternehmer_eligible\":false"));
    }

    #[test]
    fn test_dispatch_quarantined_slug_rejected() {
        let err = dispatch_statute_json("lag", "{}").unwrap_err();
        assert!(err.contains("unknown"));
    }
}
