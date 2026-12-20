extends Node3D

#Codex
@export var enable_debug_jump := false

#Codex
const PLAYER_COLORS = {
	"Червоний": Color.RED,
	"Жовтий": Color.YELLOW,
	"Зелений": Color.GREEN,
	"Синій": Color.BLUE,
	"Фіолетовий": Color.PURPLE,
}
var player_markers: Array[Marker] = []
@onready var victory = $Victory
#Codex
@onready var cannon: Cannon = $Arena/Cannon
var current_player := 0
var shot_scored := false
#Codex
@onready var player_bar: HBoxContainer = $CanvasLayer/PlayerBar
@onready var turn_frame: Panel = $CanvasLayer/TurnFrame
var frame_tween: Tween

#Codex
func _ready():
	#Codex
	$CanvasLayer/HBoxContainer.visible = enable_debug_jump
	cannon.shoot_available.connect(_on_ball_availability_changed)
	for hole in get_tree().get_nodes_in_group("Holes"):
		hole.hole_triggered.connect(_on_hole_triggered)
	get_tree().paused = true
	$CanvasLayer.hide()
	$Arena/Marker.hide()
	var counts = $Startup/Center/Menu/Counts
	#Codex
	get_window().title = "Пінбол"
	for count in range(1, PLAYER_COLORS.size() + 1):
		var button := Button.new()
		button.text = str(count)
		button.custom_minimum_size = Vector2(56, 64)
		button.add_theme_font_size_override("font_size", 26)
		button.pressed.connect(_start_game.bind(count))
		counts.add_child(button)
	counts.get_child(0).grab_focus()

#Codex
func _start_game(count: int):
	if not player_markers.is_empty():
		return
	var first_marker: Marker = $Arena/Marker
	var start := first_marker.position
	#Codex
	var first_panel = player_bar.get_child(0)
	#Codex
	var color_names := PLAYER_COLORS.keys()
	for i in range(count):
		var color_name = color_names[i]
		var color: Color = PLAYER_COLORS[color_name]
		var panel = first_panel
		var marker := first_marker
		if i > 0:
			panel = first_panel.duplicate()
			#Codex
			player_bar.add_child(panel)
			marker = first_marker.duplicate()
			marker.name = "Marker_Player%d" % (i + 1)
			$Arena.add_child(marker)
		#Codex
		panel.get_node("Content/PlayerName").text = "Гравець %d" % (i + 1)
		panel.get_node("Content/ColorRect").color = color
		marker.position = start + Vector3.RIGHT * (i - (count - 1) * 0.5) * 1.1
		marker.set_color(color)
		marker.won.connect(_on_player_won.bind(color_name))
		marker.show()
		player_markers.append(marker)
	$Startup.hide()
	$CanvasLayer.show()
	#Codex
	player_bar.sort_children.connect(_position_turn_frame)
	player_bar.queue_sort()
	get_tree().paused = false

#Codex
func _position_turn_frame(animate := false):
	var card: Control = player_bar.get_child(current_player)
	var target := player_bar.position + card.position
	turn_frame.size = card.size
	if frame_tween:
		frame_tween.kill()
	if animate and player_markers.size() > 1:
		frame_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		frame_tween.tween_property(turn_frame, "position", target, 0.24)
	else:
		turn_frame.position = target

#Codex
func _on_ball_availability_changed(available: bool):
	if not available:
		$CanvasLayer/Button_Shoot.hide()
	else:
		_try_end_turn()

#Codex
func _on_hole_triggered(points: int, body: Node3D):
	if body == cannon.active_ball and not shot_scored and points > 0:
		_move_current_player(points)

#Codex
func _move_current_player(points: int):
	shot_scored = true
	cannon.movement_pending = true
	$CanvasLayer/Button_Shoot.hide()
	var marker := player_markers[current_player]
	marker.MovementFinished.connect(_on_move_finished, CONNECT_ONE_SHOT)
	marker.move_by(points)

#Codex
func _on_move_finished():
	cannon.movement_pending = false
	_try_end_turn()

#Codex
func _try_end_turn():
	if cannon.movement_pending or is_instance_valid(cannon.active_ball) or victory.visible:
		return
	shot_scored = false
	current_player = (current_player + 1) % player_markers.size()
	#Codex
	_position_turn_frame(true)
	$CanvasLayer/Button_Shoot.show()

#Codex
func _input(event):
	if event is InputEventKey and not event.pressed and not event.echo:
		if event.keycode >= KEY_KP_1 and event.keycode <= KEY_KP_9:
			if not cannon.movement_pending and not is_instance_valid(cannon.active_ball):
				_move_current_player(event.keycode - KEY_KP_1 + 1)

#Codex
func _jump_active_marker():
	#Codex
	if not enable_debug_jump:
		return
	if not cannon.movement_pending and not is_instance_valid(cannon.active_ball):
		player_markers[current_player]._on_button_button_up()

#Codex
func _on_player_won(color_name: String):
	if victory.visible:
		return
	get_tree().paused = true
	#Codex
	$Victory/Center/Panel/Margin/Buttons/Message.text = "%s гравець переміг!!!" % color_name
	victory.show()
	var center = $Victory/Center
	center.position.y = -get_viewport().get_visible_rect().size.y
	var tween = victory.create_tween()
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(center, "position:y", 0.0, 0.55)
	$Victory/Center/Panel/Margin/Buttons/Restart.grab_focus()

#Codex
func _on_restart_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()

#Codex
func _on_quit_pressed():
	get_tree().quit()
