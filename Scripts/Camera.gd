extends Camera3D

#Codex
var _touches: Dictionary[int, Vector2] = {}
var _initial_span := 0.0
var _initial_tangent := 0.0

#Codex
@export var move_speed: float = 10.0

@onready var main_dummy: Node3D = $"../CameraMainDummy"
@onready var marker_dummy: Node3D = $"../Arena/Marker/CameraMarkerDummy"

func _ready() -> void:
	main_dummy.position = position
	main_dummy.rotation = rotation
	position = Vector3()
	rotation = Vector3()
	reparent.call_deferred(main_dummy, false)


func switch_camera_to(target_dummy: Node3D, on_camera_switched: Callable, duration: float = 1.0) -> void:
	var tween = create_tween()
	tween.tween_property(
		self,
		"global_transform",
		target_dummy.global_transform,
		duration
	).set_trans(Tween.TRANS_QUAD)
	#Codex
	if on_camera_switched.is_valid():
		tween.tween_callback(on_camera_switched)

#Codex
func swtich_camera_to_default(on_camera_switched: Callable = Callable(), duration: float = 1.0):
	switch_camera_to(main_dummy, on_camera_switched)

#Codex
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed and not event.canceled:
		_touches[event.index] = event.position
		_begin_pinch()

#Codex
func _begin_pinch() -> void:
	_initial_span = 0.0
	if _touches.size() == 2:
		var points := _touches.values()
		_initial_span = points[0].distance_to(points[1])
		_initial_tangent = tan(deg_to_rad(fov) * 0.5)

#Codex
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and (not event.pressed or event.canceled):
		if _touches.erase(event.index):
			_begin_pinch()
	elif event is InputEventScreenDrag and _touches.has(event.index):
		_touches[event.index] = event.position
		if _touches.size() != 2:
			return
		if _initial_span < 1.0:
			_begin_pinch()
			return
		var points := _touches.values()
		var span: float = points[0].distance_to(points[1])
		var tangent := _initial_tangent * _initial_span / maxf(span, 1.0)
		fov = clampf(rad_to_deg(2.0 * atan(tangent)), 25.0, 100.0)
		get_viewport().set_input_as_handled()

#Codex
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_touches.clear()

#Codex
func _process(delta: float) -> void:
	#Codex
	var movement := Input.get_vector("camera_left", "camera_right", "camera_backward", "camera_forward")
	if movement.is_zero_approx():
		return
	var right := global_basis.x.slide(Vector3.UP).normalized()
	var forward := Vector3.UP.cross(right)
	#Codex
	var world_step := (right * movement.x + forward * movement.y) * move_speed * delta
	position += main_dummy.global_basis.inverse() * world_step
