extends Node
class_name SafetySystem

var requires_emergency_braking: bool = false


func enable_emergency_brakes() -> void:
	requires_emergency_braking = true
	Log.verbose("Emergency braking enabled.", self)


func release_emergency_brakes() -> void:
	requires_emergency_braking = false
	Log.verbose("Emergency braking released.", self)
