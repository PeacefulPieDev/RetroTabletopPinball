extends RigidBody3D

#var shootDir = Vector3(3, 0, randi()%4-2   )
var shootDir = Vector3(-7, 0, 0 )

#Codex
var _tap_index := -1
var _tap_start := Vector2.ZERO
#Codex
var _inside_tap_area := false

#Codex
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		if _tap_index != -1:
			_tap_index = -1
			return
		var size := get_viewport().get_visible_rect().size
		var tap_area := Rect2(0.0, size.y * 0.27, size.x * 0.5, size.y * 0.37)
		#Codex
		_inside_tap_area = tap_area.has_point(event.position)
		_tap_index = event.index
		_tap_start = event.position
	elif event is InputEventScreenDrag and event.index == _tap_index:
		if event.position.distance_to(_tap_start) > 20.0:
			_inside_tap_area = false
	elif event is InputEventScreenTouch and event.index == _tap_index:
		_tap_index = -1
		#Codex
		if _inside_tap_area and not event.canceled and event.position.distance_to(_tap_start) <= 20.0:
			apply_torque_impulse(Vector3.DOWN)
			get_viewport().set_input_as_handled()

func _integrate_forces(state):
	sleeping = false
	if Input.is_key_pressed(KEY_LEFT):
		state.apply_torque_impulse(Vector3(0, 1, 0 ))
		state.apply_force(Vector3(0, 1, 0 ))
	elif Input.is_key_pressed(KEY_RIGHT):
		state.apply_torque_impulse(Vector3(0, -1, 0 ))
		state.apply_force(Vector3(0, -1, 0 ))
