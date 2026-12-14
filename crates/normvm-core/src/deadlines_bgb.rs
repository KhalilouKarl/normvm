// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct DateYMD {
    pub year: i64,
    pub month: i64,
    pub day: i64,
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum FristKind {
    Ereignisfrist187Abs1 = 0,
    Beginnfrist187Abs2 = 1,
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum LegalActKind {
    DeclarationOrPerformance193 = 0,
    AgeOrStatusThresholdNo193 = 1,
}

#[repr(u8)]
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum MonthMarker192 {
    Anfang192 = 0,
    Mitte192 = 1,
    Ende192 = 2,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct BgbInput {
    pub start_year: i64,
    pub start_month: i64,
    pub start_day: i64,
    pub add_months: i64,
    pub extra_half_month: bool,
    pub ext_months: i64,
    pub noncontig_months: i64,
    pub noncontig_years: i64,
    pub frist_kind: i64,
    pub act_kind: i64,
    pub holiday_mask: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct BgbOutput {
    pub base_year: i64,
    pub base_month: i64,
    pub base_day: i64,
    pub ext_year: i64,
    pub ext_month: i64,
    pub ext_day: i64,
    pub final_year: i64,
    pub final_month: i64,
    pub final_day: i64,
    pub noncontig_days: i64,
}

#[inline]
pub const fn is_leap_year(y: i64) -> bool {
    (y.rem_euclid(4) == 0 && y.rem_euclid(100) != 0) || y.rem_euclid(400) == 0
}

#[inline]
pub const fn days_in_month(y: i64, m: i64) -> i64 {
    match m {
        1 | 3 | 5 | 7 | 8 | 10 | 12 => 31,
        4 | 6 | 9 | 11 => 30,
        2 => {
            if is_leap_year(y) {
                29
            } else {
                28
            }
        }
        _ => 30,
    }
}

#[inline]
pub const fn is_valid_date(d: DateYMD) -> bool {
    d.month >= 1 && d.month <= 12 && d.day >= 1 && d.day <= days_in_month(d.year, d.month)
}

#[inline]
const fn date_to_ymd_i128(d: DateYMD) -> i128 {
    (d.year as i128) * 10_000 + (d.month as i128) * 100 + (d.day as i128)
}

#[inline]
pub const fn checked_date_to_ymd(d: DateYMD) -> Result<i64, DomainError> {
    checked_i128_to_i64(date_to_ymd_i128(d), "deadlines_bgb.date_to_ymd")
}

#[inline]
pub const fn date_to_ymd(d: DateYMD) -> i64 {
    sat_i128_to_i64(date_to_ymd_i128(d))
}

/// BGB § 192: Anfang (0 -> 1), Mitte (1 -> 15), Ende (2 -> days_in_month).
#[inline]
pub const fn bgb_192_month_marker(year: i64, month: i64, marker: i64) -> Option<DateYMD> {
    if month < 1 || month > 12 {
        return None;
    }
    let day = match marker {
        0 => 1,
        1 => 15,
        2 => days_in_month(year, month),
        _ => return None,
    };
    Some(DateYMD { year, month, day })
}

use crate::domain::{
    check_range, checked_i128_to_i64, sat_i128_to_i64, DomainError, MAX_DATE_DAY, MAX_DATE_MONTH,
    MAX_DATE_YEAR, MAX_HOLIDAY_MASK, MAX_MONTH_DELTA, MAX_YEAR_DELTA, MIN_DATE_DAY, MIN_DATE_MONTH,
    MIN_DATE_YEAR, MIN_MONTH_DELTA, MIN_YEAR_DELTA,
};

/// Validate all fields of `BgbInput` against safe calendar and arithmetic domain bounds.
#[inline]
pub const fn validate_bgb_input(input: &BgbInput) -> Result<(), DomainError> {
    if let Err(e) = check_range("start_year", input.start_year, MIN_DATE_YEAR, MAX_DATE_YEAR) {
        return Err(e);
    }
    if let Err(e) = check_range("start_month", input.start_month, MIN_DATE_MONTH, MAX_DATE_MONTH) {
        return Err(e);
    }
    if let Err(e) = check_range("start_day", input.start_day, MIN_DATE_DAY, MAX_DATE_DAY) {
        return Err(e);
    }
    if let Err(e) = check_range("add_months", input.add_months, MIN_MONTH_DELTA, MAX_MONTH_DELTA) {
        return Err(e);
    }
    if let Err(e) = check_range("ext_months", input.ext_months, MIN_MONTH_DELTA, MAX_MONTH_DELTA) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "noncontig_months",
        input.noncontig_months,
        MIN_MONTH_DELTA,
        MAX_MONTH_DELTA,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range(
        "noncontig_years",
        input.noncontig_years,
        MIN_YEAR_DELTA,
        MAX_YEAR_DELTA,
    ) {
        return Err(e);
    }
    if let Err(e) = check_range("frist_kind", input.frist_kind, 0, 1) {
        return Err(e);
    }
    if let Err(e) = check_range("act_kind", input.act_kind, 0, 1) {
        return Err(e);
    }
    if let Err(e) = check_range("holiday_mask", input.holiday_mask, 0, MAX_HOLIDAY_MASK) {
        return Err(e);
    }
    Ok(())
}

/// Howard Hinnant civil-from/to-days algorithm using Euclidean division in widened `i128`.
/// 1970-01-01 maps to 0.
#[inline]
const fn days_from_civil_i128(y: i64, m: i64, d: i64) -> i128 {
    let y128 = y as i128;
    let m128 = m as i128;
    let d128 = d as i128;
    let y_adj = y128 - if m128 <= 2 { 1 } else { 0 };
    let era = y_adj.div_euclid(400);
    let yoe = y_adj.rem_euclid(400);
    let m_adj = if m128 > 2 { m128 - 3 } else { m128 + 9 };
    let doy = (153 * m_adj + 2) / 5 + d128 - 1;
    let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
    era * 146_097 + doe - 719_468
}

#[inline]
pub const fn checked_days_from_civil(y: i64, m: i64, d: i64) -> Result<i64, DomainError> {
    checked_i128_to_i64(days_from_civil_i128(y, m, d), "deadlines_bgb.days_from_civil")
}

/// Howard Hinnant civil-from/to-days algorithm using Euclidean division.
/// 1970-01-01 maps to 0.
#[inline]
pub const fn days_from_civil(y: i64, m: i64, d: i64) -> i64 {
    sat_i128_to_i64(days_from_civil_i128(y, m, d))
}

#[inline]
const fn civil_from_days_i128(z: i128) -> (i128, i64, i64) {
    let z_adj = z + 719_468;
    let era = z_adj.div_euclid(146_097);
    let doe = z_adj.rem_euclid(146_097);
    let yoe = (doe - doe / 1_460 + doe / 36_524 - doe / 146_096) / 365;
    let y = yoe + era * 400;
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    let mp = (5 * doy + 2) / 153;
    let d = doy - (153 * mp + 2) / 5 + 1;
    let m = if mp < 10 { mp + 3 } else { mp - 9 };
    let y_final = y + if m <= 2 { 1 } else { 0 };
    (y_final, m as i64, d as i64)
}

#[inline]
pub const fn checked_civil_from_days(z: i64) -> Result<DateYMD, DomainError> {
    let (y_final, m, d) = civil_from_days_i128(z as i128);
    match checked_i128_to_i64(y_final, "deadlines_bgb.civil_from_days") {
        Ok(year) => Ok(DateYMD {
            year,
            month: m,
            day: d,
        }),
        Err(e) => Err(e),
    }
}

#[inline]
pub const fn civil_from_days(z: i64) -> DateYMD {
    let (y_final, m, d) = civil_from_days_i128(z as i128);
    DateYMD {
        year: sat_i128_to_i64(y_final),
        month: m,
        day: d,
    }
}

/// Returns weekday in 0..=6 where 0=Sun, 1=Mon, ..., 6=Sat.
/// 1970-01-01 (days=0) is Thursday (4).
#[inline]
pub const fn weekday_sun0(d: DateYMD) -> i64 {
    (days_from_civil_i128(d.year, d.month, d.day) + 4).rem_euclid(7) as i64
}

#[inline]
pub const fn checked_add_days(d: DateYMD, delta: i64) -> Result<DateYMD, DomainError> {
    let base = match checked_days_from_civil(d.year, d.month, d.day) {
        Ok(v) => v,
        Err(e) => return Err(e),
    };
    let Some(shifted) = base.checked_add(delta) else {
        return Err(DomainError::ArithmeticOverflow {
            context: "deadlines_bgb.add_days",
        });
    };
    checked_civil_from_days(shifted)
}

#[inline]
pub const fn add_days(d: DateYMD, delta: i64) -> DateYMD {
    let base = days_from_civil_i128(d.year, d.month, d.day);
    let (y_final, m, day) = civil_from_days_i128(base + (delta as i128));
    DateYMD {
        year: sat_i128_to_i64(y_final),
        month: m,
        day,
    }
}

#[inline]
pub const fn checked_add_months_clamped(d: DateYMD, months: i64) -> Result<DateYMD, DomainError> {
    let add_m: i128 = if months > 0 { months as i128 } else { 0 };
    let total_m = (d.year as i128) * 12 + ((d.month as i128) - 1) + add_m;
    let ty = match checked_i128_to_i64(
        total_m.div_euclid(12),
        "deadlines_bgb.add_months_clamped",
    ) {
        Ok(v) => v,
        Err(e) => return Err(e),
    };
    let tm = (total_m.rem_euclid(12) + 1) as i64;
    let dim = days_in_month(ty, tm);
    let td = if d.day < dim { d.day } else { dim };
    Ok(DateYMD {
        year: ty,
        month: tm,
        day: td,
    })
}

#[inline]
pub const fn add_months_clamped(d: DateYMD, months: i64) -> DateYMD {
    let add_m: i128 = if months > 0 { months as i128 } else { 0 };
    let total_m = (d.year as i128) * 12 + ((d.month as i128) - 1) + add_m;
    let ty = sat_i128_to_i64(total_m.div_euclid(12));
    let tm = (total_m.rem_euclid(12) + 1) as i64;
    let dim = days_in_month(ty, tm);
    let td = if d.day < dim { d.day } else { dim };
    DateYMD {
        year: ty,
        month: tm,
        day: td,
    }
}

/// Checked BGB §§ 187, 188 Abs. 2-3 month addition.
#[inline]
pub const fn checked_bgb_188_months(
    start: DateYMD,
    months: i64,
    frist_kind: i64,
) -> Result<DateYMD, DomainError> {
    if frist_kind == 1 && months > 0 {
        if start.day == 1 {
            let shifted = match checked_add_months_clamped(start, months) {
                Ok(v) => v,
                Err(e) => return Err(e),
            };
            checked_add_days(shifted, -1)
        } else {
            let Some(prev_day) = start.day.checked_sub(1) else {
                return Err(DomainError::ArithmeticOverflow {
                    context: "deadlines_bgb.bgb_188_months",
                });
            };
            checked_add_months_clamped(
                DateYMD {
                    day: prev_day,
                    ..start
                },
                months,
            )
        }
    } else if frist_kind == 1 {
        Ok(start)
    } else {
        checked_add_months_clamped(start, months)
    }
}

/// BGB §§ 187, 188 Abs. 2-3 month addition with Ereignisfrist (0) vs Beginnfrist (1).
#[inline]
pub const fn bgb_188_months(start: DateYMD, months: i64, frist_kind: i64) -> DateYMD {
    if frist_kind == 1 && months > 0 {
        if start.day == 1 {
            add_days(add_months_clamped(start, months), -1)
        } else {
            add_months_clamped(
                DateYMD {
                    day: start.day.saturating_sub(1),
                    ..start
                },
                months,
            )
        }
    } else if frist_kind == 1 {
        start
    } else {
        add_months_clamped(start, months)
    }
}

/// Checked BGB § 189 Abs. 2: half-month (15 days) added AFTER full months.
#[inline]
pub const fn checked_bgb_189_2(
    base: DateYMD,
    extra_half_month: bool,
) -> Result<DateYMD, DomainError> {
    if extra_half_month {
        checked_add_days(base, 15)
    } else {
        Ok(base)
    }
}

/// BGB § 189 Abs. 2: half-month (15 days) is added AFTER full months.
#[inline]
pub const fn bgb_189_2(base: DateYMD, extra_half_month: bool) -> DateYMD {
    if extra_half_month {
        add_days(base, 15)
    } else {
        base
    }
}

/// Checked BGB § 190: extension computed from the UNSHIFTED base deadline.
#[inline]
pub const fn checked_bgb_190(
    unshifted_base: DateYMD,
    ext_months: i64,
) -> Result<DateYMD, DomainError> {
    if ext_months > 0 {
        checked_add_months_clamped(unshifted_base, ext_months)
    } else {
        Ok(unshifted_base)
    }
}

/// BGB § 190: extension is computed from the UNSHIFTED base deadline.
#[inline]
pub const fn bgb_190(unshifted_base: DateYMD, ext_months: i64) -> DateYMD {
    if ext_months > 0 {
        add_months_clamped(unshifted_base, ext_months)
    } else {
        unshifted_base
    }
}

/// Checked BGB § 191: non-contiguous periods (1 month = 30 days, 1 year = 365 days).
#[inline]
pub const fn checked_bgb_191(
    noncontig_months: i64,
    noncontig_years: i64,
) -> Result<i64, DomainError> {
    let m = if noncontig_months > 0 {
        noncontig_months
    } else {
        0
    };
    let y = if noncontig_years > 0 {
        noncontig_years
    } else {
        0
    };
    let Some(m_days) = m.checked_mul(30) else {
        return Err(DomainError::ArithmeticOverflow {
            context: "deadlines_bgb.bgb_191.months",
        });
    };
    let Some(y_days) = y.checked_mul(365) else {
        return Err(DomainError::ArithmeticOverflow {
            context: "deadlines_bgb.bgb_191.years",
        });
    };
    match m_days.checked_add(y_days) {
        Some(total) => Ok(total),
        None => Err(DomainError::ArithmeticOverflow {
            context: "deadlines_bgb.bgb_191.total",
        }),
    }
}

/// BGB § 191: non-contiguous periods (1 month = 30 days, 1 year = 365 days).
#[inline]
pub const fn bgb_191(noncontig_months: i64, noncontig_years: i64) -> i64 {
    let m = if noncontig_months > 0 {
        noncontig_months as i128
    } else {
        0
    };
    let y = if noncontig_years > 0 {
        noncontig_years as i128
    } else {
        0
    };
    sat_i128_to_i64(m * 30 + y * 365)
}

/// Checked BGB § 193: shift Saturday/Sunday/holiday to next business day unless act_kind == 1.
#[inline]
pub const fn checked_bgb_193_shift(
    d: DateYMD,
    act_kind: i64,
    holiday_mask: i64,
) -> Result<DateYMD, DomainError> {
    if act_kind == 1 {
        return Ok(d);
    }
    let mut offset: i64 = 0;
    while offset < 11 {
        let cur = match checked_add_days(d, offset) {
            Ok(v) => v,
            Err(e) => return Err(e),
        };
        let wd = weekday_sun0(cur);
        let is_hol = offset < 8 && (((holiday_mask as u64) >> (offset as u32)) & 1) != 0;
        if wd != 0 && wd != 6 && !is_hol {
            return Ok(cur);
        }
        offset += 1;
    }
    checked_add_days(d, 10)
}

/// BGB § 193: shift Saturday/Sunday/holiday to next business day unless act_kind == 1
/// (AgeOrStatusThresholdNo193, e.g. § 187 Abs. 2 S. 2 age threshold).
#[inline]
pub const fn bgb_193_shift(d: DateYMD, act_kind: i64, holiday_mask: i64) -> DateYMD {
    if act_kind == 1 {
        return d;
    }
    let mut offset: i64 = 0;
    while offset < 11 {
        let cur = add_days(d, offset);
        let wd = weekday_sun0(cur);
        let is_hol = offset < 8 && (((holiday_mask as u64) >> (offset as u32)) & 1) != 0;
        if wd != 0 && wd != 6 && !is_hol {
            return cur;
        }
        offset += 1;
    }
    add_days(d, 10)
}

/// Validated, overflow-checked BGB §§ 187-193 deadline evaluator.
#[inline]
pub const fn try_eval_bgb_deadline(input: BgbInput) -> Result<BgbOutput, DomainError> {
    if let Err(e) = validate_bgb_input(&input) {
        return Err(e);
    }
    let start = DateYMD {
        year: input.start_year,
        month: input.start_month,
        day: input.start_day,
    };
    let step1 = match checked_bgb_188_months(start, input.add_months, input.frist_kind) {
        Ok(v) => v,
        Err(e) => return Err(e),
    };
    let base = match checked_bgb_189_2(step1, input.extra_half_month) {
        Ok(v) => v,
        Err(e) => return Err(e),
    };
    let ext = match checked_bgb_190(base, input.ext_months) {
        Ok(v) => v,
        Err(e) => return Err(e),
    };
    let fin = match checked_bgb_193_shift(ext, input.act_kind, input.holiday_mask) {
        Ok(v) => v,
        Err(e) => return Err(e),
    };
    let noncontig_days = match checked_bgb_191(input.noncontig_months, input.noncontig_years) {
        Ok(v) => v,
        Err(e) => return Err(e),
    };

    Ok(BgbOutput {
        base_year: base.year,
        base_month: base.month,
        base_day: base.day,
        ext_year: ext.year,
        ext_month: ext.month,
        ext_day: ext.day,
        final_year: fin.year,
        final_month: fin.month,
        final_day: fin.day,
        noncontig_days,
    })
}

#[inline]
pub const fn eval_bgb_deadline(input: BgbInput) -> BgbOutput {
    let start = DateYMD {
        year: input.start_year,
        month: input.start_month,
        day: input.start_day,
    };
    let step1 = bgb_188_months(start, input.add_months, input.frist_kind);
    let base = bgb_189_2(step1, input.extra_half_month);
    let ext = bgb_190(base, input.ext_months);
    let fin = bgb_193_shift(ext, input.act_kind, input.holiday_mask);
    let noncontig_days = bgb_191(input.noncontig_months, input.noncontig_years);

    BgbOutput {
        base_year: base.year,
        base_month: base.month,
        base_day: base.day,
        ext_year: ext.year,
        ext_month: ext.month,
        ext_day: ext.day,
        final_year: fin.year,
        final_month: fin.month,
        final_day: fin.day,
        noncontig_days,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_civil_roundtrip_and_weekday() {
        let epoch = DateYMD {
            year: 1970,
            month: 1,
            day: 1,
        };
        assert_eq!(days_from_civil(1970, 1, 1), 0);
        assert_eq!(civil_from_days(0), epoch);
        assert_eq!(weekday_sun0(epoch), 4); // Thursday

        // Test leap years 1900 (non-leap), 2000 (leap), 2024 (leap), 2026 (non-leap)
        assert!(!is_leap_year(1900));
        assert!(is_leap_year(2000));
        assert!(is_leap_year(2024));
        assert!(!is_leap_year(2026));
        assert_eq!(days_in_month(1900, 2), 28);
        assert_eq!(days_in_month(2000, 2), 29);
        assert_eq!(days_in_month(2024, 2), 29);
        assert_eq!(days_in_month(2026, 2), 28);

        for z in -10_000..=30_000 {
            let d = civil_from_days(z);
            assert_eq!(days_from_civil(d.year, d.month, d.day), z);
        }
    }

    #[test]
    fn test_bgb_fixtures_and_edge_cases() {
        // B1-01: 2026-01-31 + 1m -> 2026-02-28 (Sat) -> 2026-03-02 (Mon)
        let out01 = eval_bgb_deadline(BgbInput {
            start_year: 2026,
            start_month: 1,
            start_day: 31,
            add_months: 1,
            extra_half_month: false,
            ext_months: 0,
            noncontig_months: 0,
            noncontig_years: 0,
            frist_kind: 0,
            act_kind: 0,
            holiday_mask: 0,
        });
        assert_eq!(
            out01,
            BgbOutput {
                base_year: 2026,
                base_month: 2,
                base_day: 28,
                ext_year: 2026,
                ext_month: 2,
                ext_day: 28,
                final_year: 2026,
                final_month: 3,
                final_day: 2,
                noncontig_days: 0,
            }
        );

        // B1-02: 2024-01-31 + 1m -> 2024-02-29 (Thu, leap year)
        let out02 = eval_bgb_deadline(BgbInput {
            start_year: 2024,
            start_month: 1,
            start_day: 31,
            add_months: 1,
            extra_half_month: false,
            ext_months: 0,
            noncontig_months: 0,
            noncontig_years: 0,
            frist_kind: 0,
            act_kind: 0,
            holiday_mask: 0,
        });
        assert_eq!(out02.final_year, 2024);
        assert_eq!(out02.final_month, 2);
        assert_eq!(out02.final_day, 29);

        // B1-03: 18th birthday from 2008-03-01 (Beginnfrist=1, AgeThreshold=1) -> 2026-02-28 Sat (NO 193 shift)
        let out03 = eval_bgb_deadline(BgbInput {
            start_year: 2008,
            start_month: 3,
            start_day: 1,
            add_months: 216,
            extra_half_month: false,
            ext_months: 0,
            noncontig_months: 0,
            noncontig_years: 0,
            frist_kind: 1,
            act_kind: 1,
            holiday_mask: 0,
        });
        assert_eq!(out03.base_year, 2026);
        assert_eq!(out03.base_month, 2);
        assert_eq!(out03.base_day, 28);
        assert_eq!(out03.final_year, 2026);
        assert_eq!(out03.final_month, 2);
        assert_eq!(out03.final_day, 28);

        // B1-05: 2026-01-16 + 1m + 15d -> 2026-03-03 (order sensitivity)
        let out05 = eval_bgb_deadline(BgbInput {
            start_year: 2026,
            start_month: 1,
            start_day: 16,
            add_months: 1,
            extra_half_month: true,
            ext_months: 0,
            noncontig_months: 0,
            noncontig_years: 0,
            frist_kind: 0,
            act_kind: 0,
            holiday_mask: 0,
        });
        assert_eq!(out05.final_year, 2026);
        assert_eq!(out05.final_month, 3);
        assert_eq!(out05.final_day, 3);

        // B1-06: § 190 extension from unshifted 2026-02-28 -> 2026-03-28 Sat -> 2026-03-30 Mon
        let out06 = eval_bgb_deadline(BgbInput {
            start_year: 2026,
            start_month: 1,
            start_day: 31,
            add_months: 1,
            extra_half_month: false,
            ext_months: 1,
            noncontig_months: 0,
            noncontig_years: 0,
            frist_kind: 0,
            act_kind: 0,
            holiday_mask: 0,
        });
        assert_eq!(out06.ext_year, 2026);
        assert_eq!(out06.ext_month, 3);
        assert_eq!(out06.ext_day, 28);
        assert_eq!(out06.final_year, 2026);
        assert_eq!(out06.final_month, 3);
        assert_eq!(out06.final_day, 30);

        // B1-07: Good Friday + Easter Monday holiday_mask=9 + noncontig 3m + 1y = 455
        let out07 = eval_bgb_deadline(BgbInput {
            start_year: 2026,
            start_month: 4,
            start_day: 3,
            add_months: 0,
            extra_half_month: false,
            ext_months: 0,
            noncontig_months: 3,
            noncontig_years: 1,
            frist_kind: 0,
            act_kind: 0,
            holiday_mask: 9,
        });
        assert_eq!(out07.final_year, 2026);
        assert_eq!(out07.final_month, 4);
        assert_eq!(out07.final_day, 7);
        assert_eq!(out07.noncontig_days, 455);

        // Full 7-day holiday mask fallback shifts +7 days
        let full_mask = eval_bgb_deadline(BgbInput {
            start_year: 2026,
            start_month: 4,
            start_day: 3,
            add_months: 0,
            extra_half_month: false,
            ext_months: 0,
            noncontig_months: -2,
            noncontig_years: -1,
            frist_kind: 0,
            act_kind: 0,
            holiday_mask: 0b111_1111,
        });
        assert_eq!(full_mask.final_year, 2026);
        assert_eq!(full_mask.final_month, 4);
        assert_eq!(full_mask.final_day, 10);
        assert_eq!(full_mask.noncontig_days, 0);

        // B1-21 (CRIT-06): Leapling born 2008-02-29 turning 18 (Beginnfrist, act_kind=1) -> 2026-02-28
        let out21 = eval_bgb_deadline(BgbInput {
            start_year: 2008,
            start_month: 2,
            start_day: 29,
            add_months: 216,
            extra_half_month: false,
            ext_months: 0,
            noncontig_months: 0,
            noncontig_years: 0,
            frist_kind: 1,
            act_kind: 1,
            holiday_mask: 0,
        });
        assert_eq!(out21.base_year, 2026);
        assert_eq!(out21.base_month, 2);
        assert_eq!(out21.base_day, 28);
        assert_eq!(out21.final_year, 2026);
        assert_eq!(out21.final_month, 2);
        assert_eq!(out21.final_day, 28);

        // B1-22 (CRIT-06): Beginnfrist 2026-01-31 + 1m -> base 2026-02-28 Sat -> final 2026-03-02 Mon
        let out22 = eval_bgb_deadline(BgbInput {
            start_year: 2026,
            start_month: 1,
            start_day: 31,
            add_months: 1,
            extra_half_month: false,
            ext_months: 0,
            noncontig_months: 0,
            noncontig_years: 0,
            frist_kind: 1,
            act_kind: 0,
            holiday_mask: 0,
        });
        assert_eq!(out22.base_year, 2026);
        assert_eq!(out22.base_month, 2);
        assert_eq!(out22.base_day, 28);
        assert_eq!(out22.final_year, 2026);
        assert_eq!(out22.final_month, 3);
        assert_eq!(out22.final_day, 2);

        // Beginnfrist with 0 months -> start
        let zero_beginn = bgb_188_months(
            DateYMD {
                year: 2026,
                month: 5,
                day: 10,
            },
            0,
            1,
        );
        assert_eq!(
            zero_beginn,
            DateYMD {
                year: 2026,
                month: 5,
                day: 10,
            }
        );

        // B1-23 (CRIT-10): 8-bit holiday_mask=255 from Sat 2026-04-04 -> Mon 2026-04-13 (offset 9)
        let out23 = eval_bgb_deadline(BgbInput {
            start_year: 2026,
            start_month: 4,
            start_day: 4,
            add_months: 0,
            extra_half_month: false,
            ext_months: 0,
            noncontig_months: 0,
            noncontig_years: 0,
            frist_kind: 0,
            act_kind: 0,
            holiday_mask: 255,
        });
        assert_eq!(out23.final_year, 2026);
        assert_eq!(out23.final_month, 4);
        assert_eq!(out23.final_day, 13);
    }

    #[test]
    fn test_bgb_192_and_is_valid_date() {
        assert_eq!(
            bgb_192_month_marker(2026, 2, MonthMarker192::Anfang192 as i64),
            Some(DateYMD {
                year: 2026,
                month: 2,
                day: 1
            })
        );
        assert_eq!(
            bgb_192_month_marker(2026, 2, MonthMarker192::Mitte192 as i64),
            Some(DateYMD {
                year: 2026,
                month: 2,
                day: 15
            })
        );
        assert_eq!(
            bgb_192_month_marker(2026, 2, MonthMarker192::Ende192 as i64),
            Some(DateYMD {
                year: 2026,
                month: 2,
                day: 28
            })
        );
        assert_eq!(
            bgb_192_month_marker(2024, 2, 2),
            Some(DateYMD {
                year: 2024,
                month: 2,
                day: 29
            })
        );
        assert_eq!(bgb_192_month_marker(2026, 0, 0), None);
        assert_eq!(bgb_192_month_marker(2026, 13, 0), None);
        assert_eq!(bgb_192_month_marker(2026, 5, 3), None);

        assert!(is_valid_date(DateYMD {
            year: 1900,
            month: 2,
            day: 28
        }));
        assert!(!is_valid_date(DateYMD {
            year: 1900,
            month: 2,
            day: 29
        }));
        assert!(is_valid_date(DateYMD {
            year: 2000,
            month: 2,
            day: 29
        }));
        assert!(!is_valid_date(DateYMD {
            year: 2100,
            month: 2,
            day: 29
        }));
        assert!(is_valid_date(DateYMD {
            year: 2400,
            month: 2,
            day: 29
        }));
        assert!(!is_valid_date(DateYMD {
            year: 2026,
            month: 13,
            day: 1
        }));
        assert!(!is_valid_date(DateYMD {
            year: 2026,
            month: 4,
            day: 31
        }));
        assert!(!is_valid_date(DateYMD {
            year: 2026,
            month: 0,
            day: 10
        }));
        assert!(!is_valid_date(DateYMD {
            year: 2026,
            month: 1,
            day: 0
        }));
    }
}
