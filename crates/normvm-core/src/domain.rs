// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

use core::fmt;

// Calendar / BGB §§ 187-193 domain bounds (ISO 8601 4-digit year range)
pub const MIN_DATE_YEAR: i64 = 1;
pub const MAX_DATE_YEAR: i64 = 9_999;
pub const MIN_DATE_MONTH: i64 = 1;
pub const MAX_DATE_MONTH: i64 = 12;
pub const MIN_DATE_DAY: i64 = 1;
pub const MAX_DATE_DAY: i64 = 31;
pub const MIN_MONTH_DELTA: i64 = -120_000;
pub const MAX_MONTH_DELTA: i64 = 120_000;
pub const MIN_YEAR_DELTA: i64 = -10_000;
pub const MAX_YEAR_DELTA: i64 = 10_000;
pub const MIN_DAY_DELTA: i64 = -3_652_425;
pub const MAX_DAY_DELTA: i64 = 3_652_425;
pub const MAX_HOLIDAY_MASK: i64 = 255;

// Household / EStG / SGB II / WoGG / BKGG / CliffMap 2026 domain bounds
pub const MIN_ADULTS: i64 = 0;
pub const MAX_ADULTS: i64 = 100;
pub const MAX_CHILDREN_PER_BRACKET: i64 = 100;
pub const MAX_HOUSEHOLD_CENTS: i64 = 1_000_000_000_000; // 10B EUR/month
pub const MAX_ZVE_EUR: i64 = 1_000_000_000_000; // 1T EUR/year
pub const MAX_KIZ_PER_CHILD_CENTS: i64 = 1_000_000_000; // 10M EUR/month
pub const MIN_MIETENSTUFE: i64 = 1;
pub const MAX_MIETENSTUFE: i64 = 7;
pub const MAX_BPS: i64 = 10_000;
pub const MAX_PENUMBRA_MODE: i64 = 2;

// Corporate Deal / Waterfall / Einheits-KG domain bounds
pub const MAX_MONETARY_CENTS: i64 = 1_000_000_000_000_000; // 10T EUR
pub const MAX_SHARE_COUNT: i64 = 1_000_000_000_000; // 1T shares/units
pub const MAX_MULTIPLE_BPS: i64 = 1_000_000; // 100x multiple
pub const MAX_GOVERNANCE_VOTES: i64 = 1_000_000_000_000_000; // 1e15 votes
pub const MAX_TOLLING_DAYS: i64 = 365_000; // ~1,000 years
pub const MAX_AS_OF_YMD: i64 = 99_991_231;
pub const MIN_GF_COUNT: i64 = 0;
pub const MAX_GF_COUNT: i64 = 1_000_000;

/// Structured, zero-allocation domain validation and checked arithmetic error.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum DomainError {
    OutOfRange {
        field: &'static str,
        value: i64,
        min: i64,
        max: i64,
    },
    ArithmeticOverflow {
        context: &'static str,
    },
}

impl fmt::Display for DomainError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match *self {
            DomainError::OutOfRange {
                field,
                value,
                min,
                max,
            } => write!(
                f,
                "domain error: field '{field}' value {value} out of allowed range [{min}, {max}]"
            ),
            DomainError::ArithmeticOverflow { context } => {
                write!(f, "domain error: arithmetic overflow in {context}")
            }
        }
    }
}

#[inline]
pub const fn check_range(
    field: &'static str,
    value: i64,
    min: i64,
    max: i64,
) -> Result<i64, DomainError> {
    if value < min || value > max {
        Err(DomainError::OutOfRange {
            field,
            value,
            min,
            max,
        })
    } else {
        Ok(value)
    }
}

#[inline]
pub const fn checked_i128_to_i64(
    v: i128,
    context: &'static str,
) -> Result<i64, DomainError> {
    if v < (i64::MIN as i128) || v > (i64::MAX as i128) {
        Err(DomainError::ArithmeticOverflow { context })
    } else {
        Ok(v as i64)
    }
}

#[inline]
pub const fn sat_i128_to_i64(v: i128) -> i64 {
    if v < (i64::MIN as i128) {
        i64::MIN
    } else if v > (i64::MAX as i128) {
        i64::MAX
    } else {
        v as i64
    }
}
