//! `oms-core`: pure, zero-dependency, fixed-point deterministic OMS kernel.
//!
//! Covers pre-trade risk gating (`risk`), fixed ring-buffer rate limiting (`throttler`),
//! and quantity/time order slicing (`split`, `twap`) aligned with NautilusTrader.

mod indexing;

pub mod risk;
pub mod split;
pub mod throttler;
pub mod twap;
pub mod types;
