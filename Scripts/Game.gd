extends Node3D

var players = ["First"]
var player_panels = []
var player_markers = []
#Codex
const COLOR_NAMES = ["Red", "Yellow", "Green", "Blue", "Purple"]
@onready var victory = $Victory

func _ready():
	var first_panel = $CanvasLayer/VBoxContainer_Players/HBoxContainer_Player
	player_panels.append(first_panel)
	var first_color_rect = first_panel.get_node("ColorRect")
	if first_color_rect:
		#Codex
		first_color_rect.color = Color.from_string(COLOR_NAMES[0], Color.RED)

	var first_marker = $Arena/Marker
	player_markers.append(first_marker)
	#Codex
	first_marker.set_color(first_color_rect.color)
	first_marker.won.connect(_on_player_won.bind(COLOR_NAMES[0]))

func _on_button_add_pressed():
	var player_num = players.size() + 1
	var new_player = "Player" + str(player_num)
	players.append(new_player)

	var new_panel = player_panels[0].duplicate()
	new_panel.name = "HBoxContainer_Player_" + new_player
	$CanvasLayer/VBoxContainer_Players.add_child(new_panel)
	player_panels.append(new_panel)

	#Codex
	var color_name = COLOR_NAMES[(players.size() - 1) % COLOR_NAMES.size()]
	var color = Color.from_string(color_name, Color.RED)
	var color_rect = new_panel.get_node("ColorRect")
	if color_rect:
		color_rect.color = color

	var new_marker = player_markers[0].duplicate()
	new_marker.name = "Marker_" + new_player
	$Arena.add_child(new_marker)
	player_markers.append(new_marker)
	new_marker.set_color(color)
	#Codex
	new_marker.won.connect(_on_player_won.bind(color_name))

#Codex
func _on_player_won(color_name: String):
	if victory.visible:
		return
	get_tree().paused = true
	$Victory/Center/Panel/Margin/Buttons/Message.text = "Player %s won!!!" % color_name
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


func _on_button_remove_pressed():
	if players.size() <= 1:
		return
	players.remove_at(players.size() - 1)
	var last_panel = player_panels[player_panels.size() - 1]
	last_panel.queue_free()
	player_panels.remove_at(player_panels.size() - 1)
	var last_marker = player_markers[player_markers.size() - 1]
	last_marker.queue_free()
	player_markers.remove_at(player_markers.size() - 1)
