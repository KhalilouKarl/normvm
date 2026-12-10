// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

pub const NORMVM_PROVENANCE_TAG: &str =
    "NormVM::v2.2::EUPL-1.2::KhalilOunzarni::https://github.com/KhalilouKarl/normvm";
pub const NORMVM_LICENSE_SPDX: &str = "EUPL-1.2";
pub const NORMVM_DATA_LICENSE_SPDX: &str = "CC-BY-4.0";
pub const NORMVM_AUTHOR: &str = "Khalil Ounzarni";
pub const NORMVM_REPOSITORY: &str = "https://github.com/KhalilouKarl/normvm";
pub const NORMVM_DOMAIN_SALT: &[u8] = b"NORMVM-DE-v2.2::KhalilOunzarni::EUPL-1.2";

const FNV_OFFSET_BASIS: u64 = 0xcbf2_9ce4_8422_2325;
const FNV_PRIME: u64 = 0x0100_0000_01b3;

#[inline]
const fn fnv1a_update(mut h: u64, bytes: &[u8]) -> u64 {
    let mut i = 0usize;
    while i < bytes.len() {
        h ^= bytes[i] as u64;
        h = h.wrapping_mul(FNV_PRIME);
        i += 1;
    }
    h
}

/// Deterministic FNV-1a 64-bit domain-salted commitment binding an artifact tag and integer payload
/// to `NORMVM_DOMAIN_SALT`. Auditable, zero-dependency, `#![no_std]` safe.
#[inline]
pub const fn normvm_domain_commitment(tag: &[u8], payload: u64) -> u64 {
    let mut h = fnv1a_update(FNV_OFFSET_BASIS, NORMVM_DOMAIN_SALT);
    h = fnv1a_update(h, &[0x1f]);
    h = fnv1a_update(h, tag);
    h = fnv1a_update(h, &[0x1f]);
    fnv1a_update(h, &payload.to_le_bytes())
}

#[inline]
pub fn normvm_provenance_banner() -> &'static str {
    NORMVM_PROVENANCE_TAG
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_provenance_constants_and_commitment_determinism() {
        assert_eq!(NORMVM_LICENSE_SPDX, "EUPL-1.2");
        assert_eq!(NORMVM_DATA_LICENSE_SPDX, "CC-BY-4.0");
        assert_eq!(NORMVM_AUTHOR, "Khalil Ounzarni");
        assert_eq!(normvm_provenance_banner(), NORMVM_PROVENANCE_TAG);

        let c1 = normvm_domain_commitment(b"UStG_19", 2500000);
        let c2 = normvm_domain_commitment(b"UStG_19", 2500000);
        let c3 = normvm_domain_commitment(b"UStG_19", 2500001);
        let c4 = normvm_domain_commitment(b"UStG_12", 2500000);

        assert_eq!(c1, c2);
        assert_ne!(c1, c3);
        assert_ne!(c1, c4);
        assert_ne!(c1, 0);
        assert_ne!(c1, FNV_OFFSET_BASIS);
    }
}
