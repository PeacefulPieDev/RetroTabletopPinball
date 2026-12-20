#Codex
extends RigidBody3D

#Codex
@export var near_stop_speed: float = 0.1
const NEAR_STOP_DURATION := 3.0

#Codex
var slow_time := 0.0

#Codex
func _physics_process(delta: float) -> void:
	if sleeping:
		queue_free()
	elif linear_velocity.length() <= near_stop_speed:
		slow_time += delta
		if slow_time >= NEAR_STOP_DURATION:
			queue_free()
	else:
		slow_time = 0.0
