extends Node3D

class_name Cannon

#Codex
signal shoot_available(available: bool)
var active_ball: RigidBody3D
#Codex
var movement_pending := false

@onready var trunk: Node3D = $HeroObjectGroup/gun/trunk
@onready var cannon: Node3D = $HeroObjectGroup/gun
@onready var ballposition: Node3D = $HeroObjectGroup/gun/trunk/BallPosition

func _ready() -> void:
	_on_v_slider_value_changed(50)
	_on_h_slider_value_changed(50)

func _on_v_slider_value_changed(value: float) -> void:
	var angle_deg = lerp(-90.0, -20.0, value / 100.0)
	trunk.rotation.y = deg_to_rad(angle_deg)


func _on_h_slider_value_changed(value: float) -> void:
	var angle_deg = lerp(20.0, -20.0, value / 100.0)
	cannon.rotation.z = deg_to_rad(angle_deg)


func _on_button_shoot_button_down() -> void:
	#Codex
	if movement_pending or is_instance_valid(active_ball) or get_tree().paused:
		return
	var ball = preload("res://Scenes/Ball.tscn").instantiate()
	active_ball = ball
	ball.tree_exited.connect(_on_ball_exited, CONNECT_ONE_SHOT)
	shoot_available.emit(false)
	ballposition.add_child(ball)
	ball.global_position = ballposition.global_position - ballposition.global_transform.basis.z * 2.0
	ball.apply_central_impulse(ballposition.global_transform.basis.z * 2000.0)

#Codex
func _on_ball_exited() -> void:
	active_ball = null
	shoot_available.emit(true)
