//! Versioned little-endian binary event stream (`ROMS0001`) codec and input validation.
//!
//! Enforces magic, reserved zero bytes, exact byte length without overflow, and
//! single-pass monotonic timestamp ordering at the input boundary.

use std::fs::{self, File};
use std::io::{self, BufWriter, Write};
use std::path::Path;

use oms_core::types::{OrderSide, OrderType, TimeInForce, TradingState};
use sha2::{Digest, Sha256};

pub const MAGIC: [u8; 8] = *b"ROMS0001";
pub const HEADER_BYTES: usize = 32;
pub const RECORD_BYTES: usize = 64;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
#[repr(u8)]
pub enum StreamKind {
    Risk = 1,
    Slicing = 2,
    Stress = 3,
}

impl StreamKind {
    pub const fn from_u8(v: u8) -> Option<Self> {
        match v {
            1 => Some(Self::Risk),
            2 => Some(Self::Slicing),
            3 => Some(Self::Stress),
            _ => None,
        }
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct StreamHeader {
    pub kind: StreamKind,
    pub seed: u64,
    pub record_count: u64,
    pub flags: u32,
}

impl StreamHeader {
    pub fn encode(&self) -> [u8; HEADER_BYTES] {
        let mut out = [0u8; HEADER_BYTES];
        out[0..8].copy_from_slice(&MAGIC);
        out[8] = self.kind as u8;
        out[12..20].copy_from_slice(&self.seed.to_le_bytes());
        out[20..28].copy_from_slice(&self.record_count.to_le_bytes());
        out[28..32].copy_from_slice(&self.flags.to_le_bytes());
        out
    }

    pub fn decode(bytes: &[u8]) -> Result<Self, &'static str> {
        if bytes.len() < HEADER_BYTES {
            return Err("stream shorter than 32-byte header");
        }
        if bytes[0..8] != MAGIC {
            return Err("invalid stream magic (expected ROMS0001)");
        }
        let kind = StreamKind::from_u8(bytes[8]).ok_or("unknown stream kind")?;
        if bytes[9..12] != [0, 0, 0] {
            return Err("non-zero reserved bytes in stream header");
        }
        let seed = u64::from_le_bytes(bytes[12..20].try_into().unwrap());
        let record_count = u64::from_le_bytes(bytes[20..28].try_into().unwrap());
        let flags = u32::from_le_bytes(bytes[28..32].try_into().unwrap());
        Ok(Self {
            kind,
            seed,
            record_count,
            flags,
        })
    }
}

pub mod tag {
    pub const RISK_SET_STATE: u8 = 1;
    pub const RISK_SUBMIT: u8 = 2;
    pub const RISK_MODIFY: u8 = 3;
    pub const RISK_FILL: u8 = 4;
    pub const RISK_CANCEL: u8 = 5;
    pub const RISK_MODIFY_ACK: u8 = 6;
    pub const RISK_MODIFY_REJECT: u8 = 7;

    pub const TWAP_SUBMIT: u8 = 10;
    pub const TWAP_TICK: u8 = 11;
    pub const TWAP_CANCEL: u8 = 12;
    pub const SPLIT_PLAN_EMIT: u8 = 13;
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct EventRecord {
    pub tag: u8,
    pub side: u8,
    pub order_type: u8,
    pub tif: u8,
    pub flags: u8,
    pub precision: u8,
    pub id: u32,
    pub aux_u32: u32,
    pub ts_ns: u64,
    pub qty: u64,
    pub price: i64,
    pub param1: u64,
    pub param2: u64,
    pub param3: u64,
}

impl EventRecord {
    pub const fn zero(tag: u8, ts_ns: u64) -> Self {
        Self {
            tag,
            side: 0,
            order_type: 0,
            tif: 0,
            flags: 0,
            precision: 0,
            id: 0,
            aux_u32: 0,
            ts_ns,
            qty: 0,
            price: 0,
            param1: 0,
            param2: 0,
            param3: 0,
        }
    }

    pub fn encode(&self) -> [u8; RECORD_BYTES] {
        let mut out = [0u8; RECORD_BYTES];
        out[0] = self.tag;
        out[1] = self.side;
        out[2] = self.order_type;
        out[3] = self.tif;
        out[4] = self.flags;
        out[5] = self.precision;
        // out[6..8] reserved zero padding
        out[8..12].copy_from_slice(&self.id.to_le_bytes());
        out[12..16].copy_from_slice(&self.aux_u32.to_le_bytes());
        out[16..24].copy_from_slice(&self.ts_ns.to_le_bytes());
        out[24..32].copy_from_slice(&self.qty.to_le_bytes());
        out[32..40].copy_from_slice(&self.price.to_le_bytes());
        out[40..48].copy_from_slice(&self.param1.to_le_bytes());
        out[48..56].copy_from_slice(&self.param2.to_le_bytes());
        out[56..64].copy_from_slice(&self.param3.to_le_bytes());
        out
    }

    pub fn decode(bytes: &[u8]) -> Result<Self, &'static str> {
        if bytes.len() < RECORD_BYTES {
            return Err("truncated 64-byte event record");
        }
        if bytes[6..8] != [0, 0] {
            return Err("non-zero reserved bytes in event record");
        }
        Ok(Self {
            tag: bytes[0],
            side: bytes[1],
            order_type: bytes[2],
            tif: bytes[3],
            flags: bytes[4],
            precision: bytes[5],
            id: u32::from_le_bytes(bytes[8..12].try_into().unwrap()),
            aux_u32: u32::from_le_bytes(bytes[12..16].try_into().unwrap()),
            ts_ns: u64::from_le_bytes(bytes[16..24].try_into().unwrap()),
            qty: u64::from_le_bytes(bytes[24..32].try_into().unwrap()),
            price: i64::from_le_bytes(bytes[32..40].try_into().unwrap()),
            param1: u64::from_le_bytes(bytes[40..48].try_into().unwrap()),
            param2: u64::from_le_bytes(bytes[48..56].try_into().unwrap()),
            param3: u64::from_le_bytes(bytes[56..64].try_into().unwrap()),
        })
    }
}

/// Typed event constructors eliminating hand-filled boilerplate in generators and tests.
#[derive(Clone, Copy, Debug)]
pub enum TypedEvent {
    RiskSetState {
        ts_ns: u64,
        state: TradingState,
    },
    RiskSubmit {
        ts_ns: u64,
        side: OrderSide,
        price: i64,
        price_precision: u8,
        qty: u64,
        qty_precision: u8,
        reduce_only: bool,
    },
    RiskModify {
        ts_ns: u64,
        order_id: u32,
        new_price: i64,
        new_price_precision: u8,
        new_qty: u64,
        new_qty_precision: u8,
    },
    RiskModifyAck {
        ts_ns: u64,
        order_id: u32,
    },
    RiskModifyReject {
        ts_ns: u64,
        order_id: u32,
    },
    RiskFill {
        ts_ns: u64,
        order_id: u32,
        qty: u64,
    },
    RiskCancel {
        ts_ns: u64,
        order_id: u32,
    },
    TwapSubmit {
        ts_ns: u64,
        side: OrderSide,
        order_type: OrderType,
        qty: u64,
        qty_precision: u8,
        horizon_ns: u64,
        interval_ns: u64,
    },
    TwapTick {
        ts_ns: u64,
        schedule_id: u32,
    },
    TwapCancel {
        ts_ns: u64,
        schedule_id: u32,
    },
    SplitPlanEmit {
        ts_ns: u64,
        side: OrderSide,
        order_type: OrderType,
        tif: TimeInForce,
        qty: u64,
        qty_precision: u8,
        max_child_qty: u64,
        display_qty: u64,
    },
}

impl TypedEvent {
    pub const fn to_record(self) -> EventRecord {
        match self {
            Self::RiskSetState { ts_ns, state } => {
                let mut r = EventRecord::zero(tag::RISK_SET_STATE, ts_ns);
                r.flags = state as u8;
                r
            }
            Self::RiskSubmit {
                ts_ns,
                side,
                price,
                price_precision,
                qty,
                qty_precision,
                reduce_only,
            } => {
                let mut r = EventRecord::zero(tag::RISK_SUBMIT, ts_ns);
                r.side = side as u8;
                r.order_type = OrderType::Limit as u8;
                r.tif = TimeInForce::Gtc as u8;
                r.flags = reduce_only as u8;
                r.precision = price_precision;
                r.aux_u32 = qty_precision as u32;
                r.qty = qty;
                r.price = price;
                r
            }
            Self::RiskModify {
                ts_ns,
                order_id,
                new_price,
                new_price_precision,
                new_qty,
                new_qty_precision,
            } => {
                let mut r = EventRecord::zero(tag::RISK_MODIFY, ts_ns);
                r.order_type = OrderType::Limit as u8;
                r.tif = TimeInForce::Gtc as u8;
                r.precision = new_price_precision;
                r.id = order_id;
                r.aux_u32 = new_qty_precision as u32;
                r.qty = new_qty;
                r.price = new_price;
                r
            }
            Self::RiskModifyAck { ts_ns, order_id } => {
                let mut r = EventRecord::zero(tag::RISK_MODIFY_ACK, ts_ns);
                r.id = order_id;
                r
            }
            Self::RiskModifyReject { ts_ns, order_id } => {
                let mut r = EventRecord::zero(tag::RISK_MODIFY_REJECT, ts_ns);
                r.id = order_id;
                r
            }
            Self::RiskFill {
                ts_ns,
                order_id,
                qty,
            } => {
                let mut r = EventRecord::zero(tag::RISK_FILL, ts_ns);
                r.id = order_id;
                r.qty = qty;
                r
            }
            Self::RiskCancel { ts_ns, order_id } => {
                let mut r = EventRecord::zero(tag::RISK_CANCEL, ts_ns);
                r.id = order_id;
                r
            }
            Self::TwapSubmit {
                ts_ns,
                side,
                order_type,
                qty,
                qty_precision,
                horizon_ns,
                interval_ns,
            } => {
                let mut r = EventRecord::zero(tag::TWAP_SUBMIT, ts_ns);
                r.side = side as u8;
                r.order_type = order_type as u8;
                r.tif = TimeInForce::Ioc as u8;
                r.precision = qty_precision;
                r.qty = qty;
                r.param1 = horizon_ns;
                r.param2 = interval_ns;
                r
            }
            Self::TwapTick { ts_ns, schedule_id } => {
                let mut r = EventRecord::zero(tag::TWAP_TICK, ts_ns);
                r.id = schedule_id;
                r
            }
            Self::TwapCancel { ts_ns, schedule_id } => {
                let mut r = EventRecord::zero(tag::TWAP_CANCEL, ts_ns);
                r.id = schedule_id;
                r
            }
            Self::SplitPlanEmit {
                ts_ns,
                side,
                order_type,
                tif,
                qty,
                qty_precision,
                max_child_qty,
                display_qty,
            } => {
                let mut r = EventRecord::zero(tag::SPLIT_PLAN_EMIT, ts_ns);
                r.side = side as u8;
                r.order_type = order_type as u8;
                r.tif = tif as u8;
                r.precision = qty_precision;
                r.qty = qty;
                r.param1 = max_child_qty;
                r.param2 = display_qty;
                r
            }
        }
    }
}

pub fn write_stream(
    path: &Path,
    header: StreamHeader,
    records: &[EventRecord],
) -> io::Result<[u8; 32]> {
    let file = File::create(path)?;
    let mut writer = BufWriter::new(file);
    let mut hasher = Sha256::new();

    let hdr = header.encode();
    writer.write_all(&hdr)?;
    hasher.update(hdr);

    for rec in records {
        let enc = rec.encode();
        writer.write_all(&enc)?;
        hasher.update(enc);
    }
    writer.flush()?;
    Ok(hasher.finalize().into())
}

/// Decodes and validates a binary stream in a single pass (magic, reserved bytes,
/// overflow-safe length, and monotonic non-decreasing timestamps).
pub fn decode_stream_bytes(
    raw: &[u8],
) -> Result<(StreamHeader, Vec<EventRecord>, [u8; 32]), String> {
    let file_sha: [u8; 32] = Sha256::digest(raw).into();

    let header = StreamHeader::decode(raw).map_err(|e| format!("header decode error: {e}"))?;
    let count = usize::try_from(header.record_count)
        .map_err(|_| format!("record_count {} exceeds host usize", header.record_count))?;
    let expected_len = count
        .checked_mul(RECORD_BYTES)
        .and_then(|n| n.checked_add(HEADER_BYTES))
        .ok_or_else(|| format!("record_count {} overflows byte length", header.record_count))?;

    if raw.len() != expected_len {
        return Err(format!(
            "file length mismatch: got {} bytes, expected {} bytes for {} records",
            raw.len(),
            expected_len,
            header.record_count
        ));
    }

    let mut records = Vec::new();
    records
        .try_reserve_exact(count)
        .map_err(|_| format!("cannot allocate vector for {count} records"))?;

    let mut off = HEADER_BYTES;
    let mut prev_ts: Option<u64> = None;
    for idx in 0..count {
        let rec = EventRecord::decode(&raw[off..off + RECORD_BYTES])
            .map_err(|e| format!("record {idx} decode error: {e}"))?;
        if let Some(prev) = prev_ts
            && rec.ts_ns < prev
        {
            return Err(format!(
                "non-monotonic timestamp at record {idx}: ts_ns={} < prev_ts_ns={prev}",
                rec.ts_ns
            ));
        }
        prev_ts = Some(rec.ts_ns);
        records.push(rec);
        off += RECORD_BYTES;
    }

    Ok((header, records, file_sha))
}

pub fn load_stream(path: &Path) -> Result<(StreamHeader, Vec<EventRecord>, [u8; 32]), String> {
    let raw = fs::read(path).map_err(|e| format!("failed to read {}: {e}", path.display()))?;
    decode_stream_bytes(&raw)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn header_record_roundtrip_and_reserved_byte_rejection() {
        let h = StreamHeader {
            kind: StreamKind::Risk,
            seed: 42,
            record_count: 1,
            flags: 3,
        };
        assert_eq!(StreamHeader::decode(&h.encode()).unwrap(), h);

        let r = TypedEvent::RiskSubmit {
            ts_ns: 123,
            side: OrderSide::Sell,
            price: -42,
            price_precision: 2,
            qty: 500,
            qty_precision: 0,
            reduce_only: true,
        }
        .to_record();
        assert_eq!(EventRecord::decode(&r.encode()).unwrap(), r);

        let mut bad_hdr = h.encode();
        bad_hdr[9] = 1;
        assert!(StreamHeader::decode(&bad_hdr).is_err());

        let mut bad_rec = r.encode();
        bad_rec[6] = 1;
        assert!(EventRecord::decode(&bad_rec).is_err());
    }

    #[test]
    fn decode_stream_rejects_non_monotonic_timestamps_and_length_overflow() {
        let h = StreamHeader {
            kind: StreamKind::Risk,
            seed: 1,
            record_count: 2,
            flags: 0,
        };
        let r1 = TypedEvent::RiskSetState {
            ts_ns: 2,
            state: TradingState::Halted,
        }
        .to_record();
        let r2 = TypedEvent::RiskSetState {
            ts_ns: 1,
            state: TradingState::Active,
        }
        .to_record();
        let mut bytes = Vec::new();
        bytes.extend_from_slice(&h.encode());
        bytes.extend_from_slice(&r1.encode());
        bytes.extend_from_slice(&r2.encode());
        assert!(decode_stream_bytes(&bytes).is_err());

        let ovf = StreamHeader {
            kind: StreamKind::Risk,
            seed: 1,
            record_count: 1u64 << 58,
            flags: 0,
        };
        assert!(decode_stream_bytes(&ovf.encode()).is_err());
    }
}
