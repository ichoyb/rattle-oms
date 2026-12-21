//! Pure fixed-point domain types, enums, and explicit denial codes.

pub type QuantityRaw = u64;
pub type PriceRaw = i64;
pub type NotionalRaw = u128;
pub type TimestampNs = u64;
pub type OrderId = u32;
pub type ScheduleId = u32;

/// Maximum slices allowed by NautilusTrader `SPLIT` and bounded `TWAP` schedules.
pub const MAX_SLICES: usize = 4_096;

#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
#[repr(u8)]
pub enum OrderSide {
    Buy = 0,
    Sell = 1,
}

impl OrderSide {
    #[inline]
    pub const fn from_u8(v: u8) -> Option<Self> {
        match v {
            0 => Some(Self::Buy),
            1 => Some(Self::Sell),
            _ => None,
        }
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
#[repr(u8)]
pub enum OrderType {
    Market = 0,
    Limit = 1,
}

impl OrderType {
    #[inline]
    pub const fn from_u8(v: u8) -> Option<Self> {
        match v {
            0 => Some(Self::Market),
            1 => Some(Self::Limit),
            _ => None,
        }
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
#[repr(u8)]
pub enum TimeInForce {
    Gtc = 0,
    Ioc = 1,
    Fok = 2,
}

impl TimeInForce {
    #[inline]
    pub const fn from_u8(v: u8) -> Option<Self> {
        match v {
            0 => Some(Self::Gtc),
            1 => Some(Self::Ioc),
            2 => Some(Self::Fok),
            _ => None,
        }
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
#[repr(u8)]
pub enum TradingState {
    Active = 0,
    Reducing = 1,
    Halted = 2,
}

impl TradingState {
    #[inline]
    pub const fn from_u8(v: u8) -> Option<Self> {
        match v {
            0 => Some(Self::Active),
            1 => Some(Self::Reducing),
            2 => Some(Self::Halted),
            _ => None,
        }
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub struct InstrumentSpec {
    pub price_precision: u8,
    pub size_precision: u8,
    pub size_increment: QuantityRaw,
    pub allow_negative_price: bool,
    pub min_qty: Option<QuantityRaw>,
    pub max_qty: Option<QuantityRaw>,
    pub min_notional: Option<NotionalRaw>,
    pub max_notional: Option<NotionalRaw>,
}

impl InstrumentSpec {
    pub fn validate(&self) -> Result<(), DenyReason> {
        if self.size_increment == 0 {
            return Err(DenyReason::InvalidConfig);
        }
        if let (Some(min_q), Some(max_q)) = (self.min_qty, self.max_qty)
            && min_q > max_q
        {
            return Err(DenyReason::InvalidConfig);
        }
        if let (Some(min_n), Some(max_n)) = (self.min_notional, self.max_notional)
            && min_n > max_n
        {
            return Err(DenyReason::InvalidConfig);
        }
        Ok(())
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
#[repr(u8)]
pub enum DenyReason {
    InvalidConfig = 1,
    TradingHalted = 2,
    TradingReducingOnly = 3,
    ReduceOnlyWouldIncreasePosition = 4,
    InvalidPricePrecision = 5,
    PriceNotPositive = 6,
    InvalidQuantityPrecision = 7,
    QuantityNotPositive = 8,
    QuantityNotMultipleOfIncrement = 9,
    QuantityBelowMinimum = 10,
    QuantityExceedsMaximum = 11,
    NotionalBelowMinimum = 12,
    NotionalExceedsMaxPerOrder = 13,
    NotionalExceedsInstrumentMax = 14,
    ExceedsMaxPosition = 15,
    InsufficientFreeBalance = 16,
    RateLimitExceeded = 17,
    ReservationTableFull = 18,
    OrderNotFound = 19,
    OrderAlreadyTerminal = 20,
    InvalidFillQty = 21,
    UnsupportedOrderType = 22,
    InvalidScheduleParams = 23,
    FokCannotSplit = 24,
    ExceedsMaxSlices = 25,
    CannotSatisfyMinQty = 26,
    TimestampOverflow = 27,
    ScheduleTableFull = 28,
    OutputBufferTooSmall = 29,
    AmendAlreadyPending = 30,
    NoPendingAmend = 31,
}

impl DenyReason {
    #[inline]
    pub const fn tag(self) -> u8 {
        self as u8
    }
}

/// Exact overflow-free notional magnitude: `|price| * qty`.
/// `i64::MIN.unsigned_abs() as u128 * u64::MAX as u128` fits in `u128`.
#[inline]
pub const fn calc_notional(price: PriceRaw, qty: QuantityRaw) -> NotionalRaw {
    (price.unsigned_abs() as u128) * (qty as u128)
}
