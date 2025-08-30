class_name NPC
extends CharacterBody3D

enum {IDLE, WALK, SPRINT, PUNCH}
var state := WALK
var interacting := false

signal queue_freed(look_pos: Vector3)
# exports
@export var nav_agent: NavigationAgent3D
# vars
var is_angry := false
var speed := 10.0
var device: Device
var look_dir: Vector3
var init_dest: Vector3
var shocked := false
var character = ["b", "c", "e", "f", "i", "k", "k", "m", "n", "q"].pick_random()
var anim = ["attack-kick-right", "attack-kick-left", "interact-left", "interact-right",
"attack-melee-right", "attack-melee-left"].pick_random()
# consts

# onreadys
@onready var character_c_2: Node3D 
@onready var marker_3d: Marker3D = $Marker3D
@onready var shock: Timer = $shock
@onready var game: Game = $"../../.."
@onready var player: Player = $"../../../Player"
@onready var ray_cast_3d: RayCast3D = $RayCast3D
@onready var anim_player: AnimationPlayer
 
func _ready() -> void:
	device = get_parent().get_child(1)
	init_dest = nav_agent.target_position
	character_c_2 = load("res://Scenes/characters/{0}.tscn".format([character])).instantiate()
	character_c_2.position.y = -1
	character_c_2.rotation.y = PI
	add_child(character_c_2)
	anim_player = character_c_2.get_child(-1)

func _process(delta: float) -> void:
	if !game.playing:
		return
	var dir	:= Vector3.ZERO
	if !is_on_floor():
		velocity += get_gravity() * delta
	if is_angry:
		nav_agent.target_position = player.global_position
		
	elif !shocked:
		device.global_position = marker_3d.global_position
		device.global_rotation = global_rotation
	dir = (nav_agent.get_next_path_position() - global_position).normalized()
	velocity = lerp(velocity, speed * dir, delta)
	
	look_at(Vector3(dir.x, 1.0, dir.z))
	if init_dest.distance_to(global_position) < 1:
		look_at(look_dir)
	if is_angry:
		#look_at(player.global_position)
		character_c_2.look_at(player.global_position, Vector3.UP, true)
	#if global_position.distance_to(look_dir) and !is_angry:
		#global_position = lerp(global_position, look_dir, delta)
	if ray_cast_3d.is_colliding():
		var body = ray_cast_3d.get_collider()
		if body is Door:
			body.open_n_close()
	
	
	move_and_slide()
	
func _interact() -> void:
	device.global_position = player.get_device().global_position
	shock.start()
	shocked = true
	

func _on_shock_timeout() -> void:
	is_angry = true
	shocked = false

func _on_area_3d_body_entered(body: Node3D) -> void:
	if is_angry:
		if (body is Player):
			on_capturing_player()
		#if (body is Device):
			#if body.captured:
				#on_capturing_player()
	else:
		if (body is Player):
			var dir = (global_position - body.global_position).normalized()
			velocity += -dir * speed

func on_capturing_player():
	player.is_holding = false
	player.been_punched += 1
	print("Captured")
	queue_freed.emit(look_dir)
	get_parent().queue_free()
	
func handle_anim():
	match state:
		IDLE:
			anim_player.play("idle")
		WALK:
			anim_player.play("walk")
		PUNCH:
			anim_player.play("anim")
		SPRINT:
			anim_player.play("sprint")
			#animation_player.play("emote-no")
			#await get_tree().create_timer(2).timeout
			#game.game_over()
			#$"../Timer".stop()
			#$"../Timer".timeout.emit()
		_:
			print("forgot to add")
