"""Independent quantity-capped slicing model for SPECIFICATION.md §2.2."""

from dataclasses import dataclass
from typing import Optional, Tuple, Union


@dataclass(frozen=True)
class Order:
    total: int
    inc: int = 1
    minimum: Optional[int] = None
    maximum: Optional[int] = None
    cap: Optional[int] = None
    display: Optional[int] = None
    size_precision: int = 0
    qty_precision: int = 0
    kind: str = "Limit"
    tif: str = "Gtc"


Outcome = Union[str, Tuple[int, ...]]


def plan(order: Order) -> Outcome:
    """Return the lexicographically largest feasible prefix or an exact denial."""
    q, step = order.total, order.inc
    minimum, maximum = order.minimum, order.maximum
    if not step or (minimum is not None and maximum is not None and minimum > maximum):
        return "InvalidConfig"
    if order.qty_precision > order.size_precision:
        return "InvalidQuantityPrecision"
    if not q:
        return "QuantityNotPositive"
    if q % step:
        return "QuantityNotMultipleOfIncrement"
    if q < (minimum or 0):
        return "QuantityBelowMinimum"

    cap = min(x for x in (q, maximum, order.cap) if x is not None)
    upper = cap - cap % step
    if upper == 0:
        return "InvalidScheduleParams"
    n = (q + upper - 1) // upper
    if n > 1 and order.tif == "Fok":
        return "FokCannotSplit"
    if n > 4096:
        return "ExceedsMaxSlices"

    lower = max(step, minimum or 0, order.display or 0)
    lower += (-lower) % step
    surplus = q - n * lower
    if surplus < 0:
        return "CannotSatisfyMinQty"
    if lower == upper:
        return (lower,) * n

    # Give every slice its minimum, then spend the surplus from the front.
    full, partial = divmod(surplus, upper - lower)
    front = (upper,) * full
    if partial:
        front += (lower + partial,)
    return front + (lower,) * (n - len(front))
