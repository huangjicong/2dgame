## Power gauge + stock tracker.
##
## kof97react only exposes the POWER MAX *visual* (EffectRoutine2B in
## 20_effect.s); the meter logic lives in the unbundled P2-ROM, so this is a
## fresh implementation following KOF'97 rules:
##   - gauge fills as you attack/get hit/get blocked (0..MAX_POWER)
##   - when gauge reaches MAX_POWER it converts into 1 stock (gauge resets)
##   - up to MAX_STOCK stocks accumulate; reaching MAX_STOCK + full gauge = MAX
##   - supers spend 1+ stock; MAX mode (all 3 stock) buffs damage temporarily
class_name PowerGauge
extends Resource

const MAX_POWER := 100
const MAX_STOCK := 3

@export var gauge: int = 0
@export var stock: int = 0
@export var max_active: bool = false


func gain(amount: int) -> void:
	if max_active:
		return
	gauge = mini(MAX_POWER, gauge + amount)
	while gauge >= MAX_POWER and stock < MAX_STOCK:
		gauge -= MAX_POWER
		stock += 1
	if stock >= MAX_STOCK and gauge >= MAX_POWER:
		max_active = true


func spend(count: int) -> bool:
	if stock < count:
		return false
	stock -= count
	if max_active and stock == 0:
		max_active = false
	return true


func is_max() -> bool:
	return max_active


func reset() -> void:
	gauge = 0
	stock = 0
	max_active = false


func gauge_ratio() -> float:
	return float(gauge) / float(MAX_POWER)
