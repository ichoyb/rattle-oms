//! Isolated slice indexing layer for Safe vs `unsafe-unchecked` Experiment A attribution.
//!
//! Kept crate-private so no public API can expose unchecked indexing.

/// Reads `slice[idx]`, bypassing bounds checks only when `unsafe-unchecked` is enabled.
///
/// # Safety
/// Caller must guarantee `idx < slice.len()`.
#[inline(always)]
pub(crate) unsafe fn slice_get<T>(slice: &[T], idx: usize) -> &T {
    debug_assert!(idx < slice.len());
    #[cfg(feature = "unsafe-unchecked")]
    {
        // SAFETY: Upheld by caller precondition `idx < slice.len()`.
        unsafe { slice.get_unchecked(idx) }
    }
    #[cfg(not(feature = "unsafe-unchecked"))]
    {
        &slice[idx]
    }
}

/// Mutably indexes `slice[idx]`, bypassing bounds checks only when `unsafe-unchecked` is enabled.
///
/// # Safety
/// Caller must guarantee `idx < slice.len()`.
#[inline(always)]
pub(crate) unsafe fn slice_get_mut<T>(slice: &mut [T], idx: usize) -> &mut T {
    debug_assert!(idx < slice.len());
    #[cfg(feature = "unsafe-unchecked")]
    {
        // SAFETY: Upheld by caller precondition `idx < slice.len()`.
        unsafe { slice.get_unchecked_mut(idx) }
    }
    #[cfg(not(feature = "unsafe-unchecked"))]
    {
        &mut slice[idx]
    }
}
