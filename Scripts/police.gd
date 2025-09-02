class_name Police
extends CharacterBody3D

signal count_increased


enum {IDLE, WALK, YES, NO}

var state := IDLE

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
var next_pos: Vector3
var dir: Vector3
var interacting := false
var anim: String

const init_text := """I hate people who use DuckDuckGo as their search engine.
I need you to find as many of them as possible at the Cafe and bring their devices to me.
And DON'T bring any other device, or else I'll arrest you!"""

const good_text := "Nice"

const bad_text := "Where's DuckDuckGo? That's it! You're under arrest."

const bich_ko_text := "I believe I gave you an order. Or do you wanna get arrested?"

const no_animations := ["attack-kick-right", "attack-kick-left", "pick-up", "emote-no",
"attack-melee-right", "attack-melee-left"]

@onready var label: Label = $CanvasLayer/Panel/Label
@onready var canvas_layer: CanvasLayer = $CanvasLayer
@onready var text_timer: Timer = $"text timer"
@onready var animation_player: AnimationPlayer = $"character-j2/AnimationPlayer"

func _ready() -> void:
	label.text = init_text
	target_pos = global_position
	init_pos = global_position
	init_rot = global_rotation

func _physics_process(delta: float) -> void:
	if !game.playing:
		return
	if !is_on_floor():
		velocity += get_gravity() * delta
	if count == 0:
		text_timer.start()
		canvas_layer.show()
		count += 1
	if global_position != target_pos:
		nav_agent.target_position = target_pos
		dir	= Vector3.ZERO
		next_pos = nav_agent.get_next_path_position() 
		dir = (next_pos- global_position).normalized()
		velocity = dir * speed
		
	$"character-j2".look_at(Vector3(dir.x * 100, 1.0, dir.z * 100), Vector3.UP, true)
	if text_timer.time_left > 0:
		canvas_layer.show()
	
	#printt(velocity.x, velocity.z)
	if !interacting:
		if abs(velocity.x) > 0.1 or abs(velocity.z) > 0.1:
			state = WALK
		else:
			state = IDLE
	#print(interacting)
	handle_anim()
	if state != WALK:
		$"character-j2".look_at(Vector3(player.global_position.x, 0.75, player.global_position.z), Vector3.UP, true)
	if state == NO:
		await get_tree().create_timer(3).timeout
		game.game_over()
		$"../Timer".stop()
		$"../Timer".timeout.emit()
	move_and_slide()

func interact():
	interacting = true
	player.can_move = false
	text_timer.start()
	canvas_layer.show()
	if animation_player.animation_finished.is_connected(reset_interacting):
		animation_player.animation_finished.disconnect(reset_interacting)
	animation_player.animation_finished.connect(reset_interacting)
	if player.is_holding:
		device = player.device
		var npc: NPC = device.get_parent().get_child(0)
		npc.is_angry = false
		player.is_holding = false
		if device.is_ddg:
			label.text = good_text
			player.ddgs_captured += 1
			count_increased.emit()
			state = YES
			$"../Audios/Music".play()
			$"../Audios/Music".volume_db = -20
			npc.queue_freed.emit(npc.look_dir)
			npc.get_parent().queue_free()
		else:
			label.text = bad_text
			$"../Audios/Point and Death".stream = load("res://Assets/Sounds/cartoon-trombone-sound-effect-241387.mp3")
			$"../Audios/Point and Death".play()
			npc.get_parent().queue_free()
			state = NO
			anim = no_animations.pick_random()
			
			
	else:
		label.text = bich_ko_text


func _on_text_timer_timeout() -> void:
	player.can_move = true
	canvas_layer.hide()
	if count != 0:
		target_pos = locations.get_children().pick_random().global_position
	text_timer.wait_time = 3
	
	
func reset():
	global_position = init_pos
	nav_agent.target_position = global_position 
	global_rotation = init_rot
	count = 0 
	label.text = init_text
	text_timer.stop()
	text_timer.start()

func reset_interacting(_name: String):
	interacting = false
	if abs(velocity.x) > 0.1 or abs(velocity.z) > 0.1:
		state = WALK
	else:
		state = IDLE
		
func handle_anim():
	match state:
		IDLE:
			animation_player.play("idle")
		WALK:
			animation_player.play("walk")
		YES:
			animation_player.play("emote-yes")
		NO:
			animation_player.play(anim)
		_:
			print("forgot to add")
