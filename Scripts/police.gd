class_name Police
extends CharacterBody3D

@export var player: Player

var device: Device

const init_text := """I hate people who use DuckDuckGo as their search engine.
I need you to find as many of them as possible at the Cafe and bring their devices to me."""

const good_text := "Nice"

const bad_text := "Where's DuckDuckGo? That's it! You're under arrest."

const bich_ko_text := "I believe I gave you an order. Or do you wanna get arrested?"


@onready var label: Label = $CanvasLayer/Panel/Label
@onready var canvas_layer: CanvasLayer = $CanvasLayer
@onready var text_timer: Timer = $"text timer"

func _ready() -> void:
	label.text = init_text
	text_timer.start()

func interact():
	player.can_move = false
	text_timer.start()
	canvas_layer.show()
	if player.is_holding:
		device = player.device
		var npc: NPC = device.get_parent().get_child(0)
		npc.is_angry = false
		player.is_holding = false
		if device.is_ddg:
			label.text = good_text
			player.ddgs_captured += 1
		else:
			label.text = bad_text
			# game over function
		npc.get_parent().queue_free()
	else:
		label.text = bich_ko_text


func _on_text_timer_timeout() -> void:
	player.can_move = true
	canvas_layer.hide()
