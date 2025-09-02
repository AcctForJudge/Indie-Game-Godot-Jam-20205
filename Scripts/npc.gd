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
var speed := 9.0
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
@onready var spawns: Node3D = $"../../../Spawns"
@onready var point_and_death: AudioStreamPlayer = $"../../../Audios/Point and Death"
@onready var music: AudioStreamPlayer = $"../../../Audios/Music"
func _ready() -> void:
	var spawn_destination = spawns.get_children()
	spawn_destination.pop_back()
	global_position = spawn_destination.pick_random().global_position
	device = get_parent().get_child(1)
	init_dest = nav_agent.target_position
	character_c_2 = load("res://Scenes/characters/{0}.tscn".format([character])).instantiate()
	character_c_2.position.y = -1
	character_c_2.rotation.y = PI
	character_c_2.scale.x *= 0.8
	character_c_2.scale.z *= 0.8
	add_child(character_c_2)
	anim_player = character_c_2.get_child(-1)
	anim_player.speed_scale = 0.5

func _process(delta: float) -> void:
	if !game.playing:
		return
	var dir	:= Vector3.ZERO
	if !is_on_floor():
		velocity += get_gravity() * delta
	if is_angry:
		nav_agent.target_position = player.get_device().global_position
		
	elif !shocked:
		device.global_position = marker_3d.global_position
		device.global_rotation = global_rotation
	dir = (nav_agent.get_next_path_position() - global_position).normalized()
	if is_angry and global_position.distance_to(player.global_position):
		velocity = lerp(velocity, (speed * 1.02) * dir, delta)
	else:
		velocity = lerp(velocity, speed * dir, delta)
		
	look_at(Vector3(dir.x, 1.0, dir.z))
	if init_dest.distance_to(global_position) < 1:
		look_at(look_dir)
	if is_angry and global_position.distance_to(player.global_position) > 0.5:
		character_c_2.look_at(Vector3(player.global_position.x, 0.0,player.global_position.z), Vector3.UP, true)

	if ray_cast_3d.is_colliding():
		var body = ray_cast_3d.get_collider()
		if body is Door:
			body.open_n_close()
	if !interacting:
		if abs(velocity.x) > 0.1 or abs(velocity.z) > 0.1:
			if is_angry:
				state = SPRINT
			else:
				state = WALK
		else:
			state = IDLE
	handle_anim()
	move_and_slide()
	
func _interact() -> void:
	interacting = true
	device.global_position = player.get_device().global_position
	shock.start()
	shocked = true
	var tween := get_tree().create_tween()
	tween.tween_property(self, "velocity:y", 5, 0.25)
	tween.tween_property(self, "velocity:y", 0, 0.25)
	if anim_player.animation_finished.is_connected(reset_interacting):
		anim_player.animation_finished.disconnect(reset_interacting)
	anim_player.animation_finished.connect(reset_interacting)

func _on_shock_timeout() -> void:
	is_angry = true
	shocked = false
	$AudioStreamPlayer3D.play()
	music.volume_db -= 15
	
func _on_area_3d_body_entered(body: Node3D) -> void:
	if is_angry:
		if (body is Player):
			on_capturing_player()
		#if body is Door:
			#if !body.opened:
				#var dir = character_c_2.global_position.direction_to(body.global_position)
				#velocity -= dir * speed
				#body.interact()
	else:
		if (body is Player):
			var dir = (global_position - body.global_position).normalized()
			velocity += -dir * speed

func on_capturing_player():
	music.volume_db += 15
	$AudioStreamPlayer3D.playing = false
	point_and_death.stream = load("res://Assets/Sounds/cartoon-trombone-sound-effect-241387.mp3")
	point_and_death.play()
	global_position = player.get_device().global_position
	player.is_holding = false
	player.been_punched += 1
	print("Captured")
	interacting = true
	state = PUNCH
	if anim_player.animation_finished.is_connected(reset_interacting):
		anim_player.animation_finished.disconnect(reset_interacting)
	anim_player.animation_finished.connect(reset_interacting)
	is_angry = false
	player.can_move = false
	var player_to_self = player.global_position.direction_to(character_c_2.global_position)
	var self_to_player = character_c_2.global_position.direction_to(player.global_position)
	player.look_at(Vector3(player_to_self.x * 100, 1.5, player_to_self.z * 100))
	character_c_2.look_at(Vector3(self_to_player.x * 100, 1.0, self_to_player.z * 100), Vector3.UP, true)
	await get_tree().create_timer(1.5).timeout
	player.can_move = true
	queue_freed.emit(look_dir)
	player.device.queue_free()
	queue_free()
	

func reset_interacting(_name: String):
	interacting = false
	if abs(velocity.x) > 0.1 or abs(velocity.z) > 0.1:
		state = WALK
	else:
		state = IDLE

func handle_anim():
	match state:
		IDLE:
			anim_player.play("idle")
		WALK:
			anim_player.play("walk")
		PUNCH:
			anim_player.play(anim)
		SPRINT:
			anim_player.play("sprint")
		_:
			print("forgot to add")
