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

/// Howard Hinnant civil-from/to-days algorithm using Euclidean division.
/// 1970-01-01 maps to 0.
#[inline]
pub const fn days_from_civil(y: i64, m: i64, d: i64) -> i64 {
    let y_adj = y - if m <= 2 { 1 } else { 0 };
    let era = y_adj.div_euclid(400);
    let yoe = y_adj.rem_euclid(400);
    let m_adj = if m > 2 { m - 3 } else { m + 9 };
    let doy = (153 * m_adj + 2) / 5 + d - 1;
    let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
    era * 146_097 + doe - 719_468
}

#[inline]
pub const fn civil_from_days(z: i64) -> DateYMD {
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
    DateYMD {
        year: y_final,
        month: m,
        day: d,
    }
}

/// Returns weekday in 0..=6 where 0=Sun, 1=Mon, ..., 6=Sat.
/// 1970-01-01 (days=0) is Thursday (4).
#[inline]
pub const fn weekday_sun0(d: DateYMD) -> i64 {
    (days_from_civil(d.year, d.month, d.day) + 4).rem_euclid(7)
}

#[inline]
pub const fn add_days(d: DateYMD, delta: i64) -> DateYMD {
    civil_from_days(days_from_civil(d.year, d.month, d.day) + delta)
}

#[inline]
pub const fn add_months_clamped(d: DateYMD, months: i64) -> DateYMD {
    let add_m = if months > 0 { months } else { 0 };
    let total_m = d.year * 12 + (d.month - 1) + add_m;
    let ty = total_m.div_euclid(12);
    let tm = total_m.rem_euclid(12) + 1;
    let dim = days_in_month(ty, tm);
    let td = if d.day < dim { d.day } else { dim };
    DateYMD {
        year: ty,
        month: tm,
        day: td,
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
                    day: start.day - 1,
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

/// BGB § 189 Abs. 2: half-month (15 days) is added AFTER full months.
#[inline]
pub const fn bgb_189_2(base: DateYMD, extra_half_month: bool) -> DateYMD {
    if extra_half_month {
        add_days(base, 15)
    } else {
        base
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

/// BGB § 191: non-contiguous periods (1 month = 30 days, 1 year = 365 days).
#[inline]
pub const fn bgb_191(noncontig_months: i64, noncontig_years: i64) -> i64 {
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
    m * 30 + y * 365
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
