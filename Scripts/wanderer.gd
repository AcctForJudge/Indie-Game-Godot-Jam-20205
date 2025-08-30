class_name Wanderer
extends CharacterBody3D
@onready var character_c_2: Node3D
@onready var anim_player: AnimationPlayer 
@onready var timer: Timer = $Timer
@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var wanderer_dests: Node3D = $"../../WandererDestinations"
var character = ["b", "c", "e", "f", "i", "k", "k", "m", "n", "q"].pick_random()
var speed:= 7.0

func _ready() -> void:
	global_position = wanderer_dests.get_children().pick_random().global_position
	nav_agent.target_position = wanderer_dests.get_children().pick_random().global_position
	character_c_2 = load("res://Scenes/characters/{0}.tscn".format([character])).instantiate()
	character_c_2.position.y = -1
	character_c_2.rotation.y = PI
	character_c_2.scale.x *= 0.8
	character_c_2.scale.z *= 0.8
	add_child(character_c_2)
	
	anim_player = character_c_2.get_child(-1)
	timer.start()
	$CollisionShape3D.disabled = false

func _process(delta: float) -> void:
	anim_player.play("walk")
	var dir	:= Vector3.ZERO
	dir = (nav_agent.get_next_path_position() - global_position).normalized()
	velocity = lerp(velocity, speed * dir, delta)
	look_at(Vector3(dir.x * 100, 1.0, dir.z * 100))
	if global_position.distance_to(Vector3.ZERO) < 10:
		queue_free()
	move_and_slide()
	
func _on_timer_timeout() -> void:
	nav_agent.target_position = wanderer_dests.get_children().pick_random().global_position
	timer.start()
 
