extends RigidBody3D

class_name Marker

#Codex
signal MovementFinished
signal won

#Codex
const FINISH_INDEX := 100
var has_won := false

@onready var route: Route = $"../Routes".get_node("Route_Main")
@onready var currentCheckpoint: int = 0
#Codex
@onready var camera: Camera3D = get_viewport().get_camera_3d()

#Codex
func move_by(points: int):
	#Codex
	if has_won:
		return
	camera.switch_camera_to($CameraMarkerDummy, start_movement.bind(points))
	print("[Marker] Points received: ", points)

func start_movement(points: int):
	#Codex
	if has_won:
		return
	if currentCheckpoint < FINISH_INDEX - 1:
		currentCheckpoint += 1
		var tween = create_tween()
		tween.tween_property(self, "position", route.getCheckpointByIndex(currentCheckpoint).position, 0.4)
		tween.tween_callback(_on_movement_finished.bind(points - 1))
	else:
		_on_movement_finished(0)

func _on_movement_finished(pointsLeft:int):

	var checkpoint = route.getCheckpointByIndex(currentCheckpoint) as Checkpoint
	#Codex
	if checkpoint.index == FINISH_INDEX:
		_finish_game()
		return

	if checkpoint.exit_checkpoint:
		route = checkpoint.exit_checkpoint.get_parent().get_parent()
		currentCheckpoint = checkpoint.exit_checkpoint.index - 1

	if pointsLeft > 0:
		#Codex
		move_by(pointsLeft)
		return

	if checkpoint.skip_turn:
		pass
	elif checkpoint.jump_checkpoint:
		var tween = create_tween()
		tween.tween_property(self, "position", checkpoint.jump_checkpoint.position, 3)
		currentCheckpoint = checkpoint.jump_checkpoint.index - 1
		#Codex
		await tween.finished
		if checkpoint.jump_checkpoint.index == FINISH_INDEX:
			_finish_game()
			return
	elif checkpoint.secondary_route:
		route = checkpoint.secondary_route
		currentCheckpoint = -1 # not 0 becuase secondary route doesn't include first checkpoint
	#Codex
	camera.swtich_camera_to_default(MovementFinished.emit)

#Codex
func _finish_game():
	if has_won:
		return
	has_won = true
	freeze = true
	won.emit()

#Cheat:
func _on_button_button_up():
	#Codex
	if has_won:
		return
	var target = int($"../../CanvasLayer/HBoxContainer/LineEdit".text)
	#Codex
	if target < 1 or target > FINISH_INDEX:
		return
	route = $"../Routes/Route_Main"
	currentCheckpoint = target - 1
	#Codex
	position = route.getCheckpointByIndex(currentCheckpoint).position
	if target == FINISH_INDEX:
		_finish_game()

func set_color(color:Color):
	var new_mesh = get_node("MeshInstance3D")
	if new_mesh:
		var mat = StandardMaterial3D.new()
		mat.albedo_color = color
		new_mesh.material_override = mat
