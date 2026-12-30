class_name FightMath
extends RefCounted
## Whole-number helpers. Directions are arrows on the floor with length 1000.


## Square root rounded down, by Newton's steps. Never uses a float, so it is the same on every machine.
static func root(n: int) -> int:
	if n <= 0:
		return 0
	var x: int = 1
	var m: int = n
	while m > 0:
		m >>= 2
		x <<= 1
	while true:
		@warning_ignore("integer_division")
		var y: int = (x + n / x) >> 1
		if y >= x:
			return x
		x = y
	return x


static func length(x: int, z: int) -> int:
	if z == 0:
		return absi(x)
	return root(x * x + z * z)


## A number that changes when any part of the state changes. Same on every machine.
static func check_number(values: PackedInt64Array) -> int:
	var h: int = 1469598103934665603
	for v in values:
		h = (h ^ v) * 1099511628211
		h ^= h >> 29
	return h
