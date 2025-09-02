extends Control

signal play_again

@export var game: Game
@export var player: Player
@export var police: Police

var on_credits := false

@onready var main_menu: Panel = $"Main Menu"
@onready var score: Panel = $Score
@onready var time_left: Panel = $"Time Left"
@onready var pause: Button = $Pause
@onready var game_over: Panel = $"Game Over"
@onready var settings: Panel = $"Settings"
@onready var timer: Timer = $"../Timer"
@onready var time_left_label: Label = $"Time Left/Label"
@onready var score_label: Label = $Score/Label
@onready var ui: AudioStreamPlayer = $"../Audios/UI"
@onready var point_and_death: AudioStreamPlayer = $"../Audios/Point and Death"

func _on_timer_timeout() -> void:
	main_menu.hide()
	score.hide()
	time_left.hide()
	pause.hide()
	settings.hide()
	game_over.show()
	game.camera_3d.make_current()

func _process(delta: float) -> void:
	time_left_label.text = "Time Left: %ds" % timer.time_left

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_play_pressed() -> void:
	# for trailer
	#score.hide()
	#time_left.hide()
	#pause.hide()
	play_sound()
	main_menu.hide()
	score.show()
	time_left.show()
	pause.show()
	
	settings.hide()
	game_over.hide()
	game.playing = true
	get_tree().paused = false
	player.pointer.show()
	player.cam.make_current()

func _on_settings_pressed() -> void:
	play_sound()
	on_credits = true
	main_menu.hide()
	score.hide()
	time_left.hide()
	pause.show()
	pause.text = "<"
	settings.show()
	game_over.hide()
	game.camera_3d.make_current()
	#bg.show()
	

func _on_police_count_increased() -> void:
	score_label.text = "Devices Captured: %d" % player.ddgs_captured
	point_and_death.stream = load("res://Assets/Sounds/notification-sound-effect-372475.mp3")
	point_and_death.play()
func _on_pause_pressed() -> void:
	play_sound()
	main_menu.show()
	score.hide()
	time_left.hide()
	pause.hide()
	settings.hide()
	game_over.hide()
	police.canvas_layer.hide()
	if on_credits:
		pause.text = "||"
	else:
		game.playing = false
		get_tree().paused = true
	if !game.init:
		$"Main Menu/MarginContainer/VBoxContainer/Play".text = "RESUME"
	else:
		$"Main Menu/MarginContainer/VBoxContainer/Play".text = "PLAY"
	player.pointer.hide()
	game.camera_3d.make_current()


func _on_replay_pressed() -> void:
	#main_menu.hide()
	#score.show()
	#time_left.show()
	#pause.show()
	#settings.hide()
	#game_over.hide()
	play_sound()
	#get_tree().paused = false
	#play_again.emit()
	get_tree().reload_current_scene()
	main_menu.hide()
	score.show()
	time_left.show()
	pause.show()
	settings.hide()
	game_over.hide()
	game.playing = true
	player.pointer.show()
	player.cam.make_current()

func play_sound():
	ui.play()
