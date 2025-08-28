class_name Police
extends CharacterBody3D

signal count_increased

@export var player: Player
@export var locations: Node3D
@export var nav_agent: NavigationAgent3D
@export var game: Game

var device: Device
var target_pos: Vector3
var speed: float = 10.0
var count := 0
var init_pos:Vector3 
var init_rot: Vector3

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
	target_pos = global_position
	init_pos = global_position
	init_rot = global_rotation

func _physics_process(delta: float) -> void:
	if !game.playing:
		return
	if count == 0:
		text_timer.start()
		canvas_layer.show()
		count += 1
	if global_position != target_pos:
		nav_agent.target_position = target_pos
		var dir	:= Vector3.ZERO
		dir = (nav_agent.get_next_path_position() - global_position).normalized()
		velocity = dir * speed
	if text_timer.time_left > 0:
		canvas_layer.show()
	look_at(Vector3.ZERO)
	move_and_slide()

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
			count_increased.emit()
			npc.queue_freed.emit(npc.look_dir)
			npc.get_parent().queue_free()
		else:
			label.text = bad_text
			npc.get_parent().queue_free()
			await get_tree().create_timer(2).timeout
			game.game_over()
			$"../Timer".stop()
			$"../Timer".timeout.emit()
	else:
		label.text = bich_ko_text


func _on_text_timer_timeout() -> void:
	player.can_move = true
	canvas_layer.hide()
	if count != 0:
		target_pos = locations.get_children().pick_random().global_position
	
	
func reset():
	global_position = init_pos
	nav_agent.target_position = global_position 
	global_rotation = init_rot
	count = 0 
	label.text = init_text
	text_timer.stop()
	text_timer.start()
