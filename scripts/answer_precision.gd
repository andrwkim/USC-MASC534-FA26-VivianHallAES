extends RefCounted
## Accept final answers rounded to hundredths. This is an entry allowance,
## not experimental uncertainty. Never round the physics or intermediate values.
const HALF_HUNDREDTH = 0.005
const FLOAT_EPSILON = 0.000000001

static func accepts(actual: float, expected: float, tolerance: float) -> bool:
	return is_finite(actual) and is_finite(expected) and abs(actual-expected) <= maxf(tolerance, HALF_HUNDREDTH) + FLOAT_EPSILON
