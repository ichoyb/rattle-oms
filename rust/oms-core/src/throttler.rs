//! Fixed-capacity sliding-window rate limiter (Drop mode).
//!
//! Aligns with NautilusTrader `crates/common/src/throttler.rs` window semantics
//! while replacing `VecDeque` + `UnsafeCell` callbacks with a zero-allocation
//! fixed ring buffer suitable for formal verification.

use crate::indexing::{slice_get, slice_get_mut};
use crate::types::{DenyReason, TimestampNs};

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct FixedThrottler {
    timestamps: Vec<TimestampNs>,
    head: usize,
    count: usize,
    limit: usize,
    interval_ns: u64,
    last_ts: TimestampNs,
    recv_count: u64,
    sent_count: u64,
    dropped_count: u64,
}

impl FixedThrottler {
    pub fn new(limit: usize, interval_ns: u64) -> Result<Self, DenyReason> {
        if limit == 0 || interval_ns == 0 {
            return Err(DenyReason::InvalidConfig);
        }
        let mut timestamps = Vec::new();
        timestamps
            .try_reserve_exact(limit)
            .map_err(|_| DenyReason::InvalidConfig)?;
        timestamps.resize(limit, 0);
        Ok(Self {
            timestamps,
            head: 0,
            count: 0,
            limit,
            interval_ns,
            last_ts: 0,
            recv_count: 0,
            sent_count: 0,
            dropped_count: 0,
        })
    }

    #[inline]
    pub const fn limit(&self) -> usize {
        self.limit
    }

    #[inline]
    pub const fn interval_ns(&self) -> u64 {
        self.interval_ns
    }

    #[inline]
    pub const fn last_ts(&self) -> TimestampNs {
        self.last_ts
    }

    #[inline]
    pub const fn recv_count(&self) -> u64 {
        self.recv_count
    }

    #[inline]
    pub const fn sent_count(&self) -> u64 {
        self.sent_count
    }

    #[inline]
    pub const fn dropped_count(&self) -> u64 {
        self.dropped_count
    }

    #[inline]
    pub const fn stored_count(&self) -> usize {
        self.count
    }

    /// Reads the `offset`-th active timestamp in chronological order (`0` = oldest).
    #[inline]
    pub fn timestamp_at(&self, offset: usize) -> Option<TimestampNs> {
        if offset >= self.count {
            return None;
        }
        let idx = (self.head + offset) % self.limit;
        // SAFETY: `self.limit == self.timestamps.len() >= 1`, so `idx < self.timestamps.len()`.
        Some(*unsafe { slice_get(&self.timestamps, idx) })
    }

    /// Counts recorded timestamps strictly inside `(now_ns - interval_ns, now_ns]`.
    /// Matches NautilusTrader `Throttler::count_in_window`: when `now_ns < interval_ns`,
    /// all stored timestamps fall inside the window.
    pub fn count_in_window(&self, now_ns: TimestampNs) -> usize {
        if self.count == 0 {
            return 0;
        }
        let Some(window_start) = now_ns.checked_sub(self.interval_ns) else {
            return self.count;
        };

        let mut active = 0usize;
        let mut i = 0usize;
        while i < self.count {
            let idx = (self.head + i) % self.limit;
            // SAFETY: `self.limit == self.timestamps.len() >= 1`, so `idx < self.timestamps.len()`.
            let ts = *unsafe { slice_get(&self.timestamps, idx) };
            if ts > window_start {
                active += 1;
            }
            i += 1;
        }
        active
    }

    /// Pure side-effect-free admission check for monotonic non-decreasing timestamps.
    #[inline]
    pub fn can_admit(&self, now_ns: TimestampNs) -> bool {
        if self.count > 0 && now_ns < self.last_ts {
            return false;
        }
        if self.count < self.limit {
            return true;
        }
        let Some(window_start) = now_ns.checked_sub(self.interval_ns) else {
            return false;
        };
        // SAFETY: `self.head < self.limit == self.timestamps.len()`.
        let oldest = *unsafe { slice_get(&self.timestamps, self.head) };
        oldest <= window_start
    }

    /// Commits an already-checked admission. Crate-private so callers cannot bypass
    /// `can_admit(now_ns)` in Release builds; public callers use [`Self::try_admit`].
    #[inline]
    pub(crate) fn record_admit(&mut self, now_ns: TimestampNs) {
        debug_assert!(self.can_admit(now_ns));
        if self.count < self.limit {
            let idx = (self.head + self.count) % self.limit;
            // SAFETY: `idx < self.limit == self.timestamps.len()`.
            *unsafe { slice_get_mut(&mut self.timestamps, idx) } = now_ns;
            self.count += 1;
        } else {
            // SAFETY: `self.head < self.limit == self.timestamps.len()`.
            *unsafe { slice_get_mut(&mut self.timestamps, self.head) } = now_ns;
            let next = self.head + 1;
            self.head = if next == self.limit { 0 } else { next };
        }
        self.last_ts = now_ns;
        self.recv_count = self.recv_count.saturating_add(1);
        self.sent_count = self.sent_count.saturating_add(1);
    }

    /// Drop-mode admission: admits and records `now_ns`, or increments `dropped_count`.
    #[inline]
    pub fn try_admit(&mut self, now_ns: TimestampNs) -> bool {
        if self.can_admit(now_ns) {
            self.record_admit(now_ns);
            true
        } else {
            self.recv_count = self.recv_count.saturating_add(1);
            self.dropped_count = self.dropped_count.saturating_add(1);
            false
        }
    }

    pub fn reset(&mut self) {
        self.timestamps.fill(0);
        self.head = 0;
        self.count = 0;
        self.last_ts = 0;
        self.recv_count = 0;
        self.sent_count = 0;
        self.dropped_count = 0;
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn exact_window_boundary_matches_nautilus() {
        let mut t = FixedThrottler::new(3, 1_000).unwrap();
        assert!(t.try_admit(100));
        assert!(t.try_admit(500));
        assert!(t.try_admit(900));
        assert_eq!(t.count_in_window(900), 3);
        assert!(!t.try_admit(1_099));
        assert_eq!(t.dropped_count(), 1);
        assert_eq!(t.count_in_window(1_100), 2);
        assert!(t.try_admit(1_100));
        assert_eq!(t.sent_count(), 4);
        assert_eq!(t.timestamp_at(0), Some(500));
        assert_eq!(t.timestamp_at(2), Some(1_100));
    }

    #[test]
    fn underflow_near_epoch_keeps_all_entries_in_window() {
        let mut t = FixedThrottler::new(2, 10_000).unwrap();
        assert!(t.try_admit(0));
        assert!(t.try_admit(5));
        assert_eq!(t.count_in_window(5), 2);
        assert!(!t.try_admit(9_999));
        assert!(t.try_admit(10_000));
    }

    #[test]
    fn rejects_unallocatable_limit_without_panicking() {
        assert_eq!(
            FixedThrottler::new(usize::MAX, 1),
            Err(DenyReason::InvalidConfig)
        );
        assert_eq!(FixedThrottler::new(0, 1), Err(DenyReason::InvalidConfig));
        assert_eq!(FixedThrottler::new(1, 0), Err(DenyReason::InvalidConfig));
    }

    #[test]
    fn differential_against_full_history_model() {
        let mut seed: u64 = 0x1234_5678_9ABC_DEF0;
        let mut next_u64 = || {
            seed ^= seed << 13;
            seed ^= seed >> 7;
            seed ^= seed << 17;
            seed
        };

        for &limit in &[1usize, 2, 5, 16] {
            for &interval in &[1u64, 10, 1_000] {
                let mut throttler = FixedThrottler::new(limit, interval).unwrap();
                let mut admitted_history: Vec<u64> = Vec::new();
                let mut now: u64 = 0;

                for _ in 0..2_000 {
                    now = now.saturating_add(next_u64() % (interval + 2));
                    let expected_in_window = match now.checked_sub(interval) {
                        None => admitted_history.len(),
                        Some(start) => admitted_history.iter().filter(|&&ts| ts > start).count(),
                    };
                    assert_eq!(throttler.count_in_window(now), expected_in_window);

                    let expected_admit = expected_in_window < limit;
                    let actual_admit = throttler.try_admit(now);
                    assert_eq!(actual_admit, expected_admit);
                    if actual_admit {
                        admitted_history.push(now);
                    }
                    assert!(throttler.count_in_window(now) <= limit);
                }
            }
        }
    }
}
