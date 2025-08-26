extends Control

@export var game: Game

@onready var bg: Sprite2D = $Sprite2D
@onready var main_menu: Panel = $"Main Menu"
@onready var score: Panel = $Score
@onready var time_left: Panel = $"Time Left"
@onready var pause: Panel = $Pause
@onready var game_over: Panel = $"Game Over"
@onready var settings: Panel = $"Settings"

func _on_timer_timeout() -> void:
	score.hide()
	time_left.hide()
	pause.hide()
	settings.hide()
	game_over.show()
	bg.show()
	
	game.playing = false



func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_play_pressed() -> void:
	score.show()
	time_left.show()
	pause.show()
	settings.hide()
	game_over.hide()
	bg.hide()
	
	
